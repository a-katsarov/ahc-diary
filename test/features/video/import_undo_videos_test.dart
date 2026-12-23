// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/backup/sync_state.dart';
import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/video/video_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../data/backup/backup_support.dart';
import '../../data/video/video_support.dart';

const _brought = '01890000-0000-7000-8000-000000000001.vid';
const _here = '01890000-0000-7000-8000-000000000002.vid';
const _stray = '01890000-0000-7000-8000-000000000003.vid';

/// Отмяната на внасяне трие само файловете, които то е донесло.
void main() {
  late VideoPhone phone;
  late ProviderContainer container;
  late UndoStore undo;
  late Phone parent;

  void put(String name) {
    phone.videos.createSync(recursive: true);
    File('${phone.videos.path}/$name').writeAsBytesSync([1, 2, 3]);
  }

  setUp(() async {
    phone = VideoPhone();
    parent = Phone('Близък');
    final child = await parent.addChild();
    for (final name in [_brought, _here]) {
      await parent.attachments.add(
        AttachmentsCompanion(
          childId: Value(child),
          kind: const Value(AttachmentKind.video),
          fileName: Value(name),
          byteSize: const Value(3),
          takenAt: Value(DateTime.utc(2026, 12, 1)),
          takenAtOffset: const Value(120),
        ),
      );
    }
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    undo = UndoStore(phone.root, MemoryKeyStore(), runHere);
    container = ProviderContainer(
      overrides: [
        dataDirectoryProvider.overrideWithValue(phone.videos.parent),
        databaseOpeningProvider.overrideWith((ref) => db),
        settingsStoreProvider.overrideWithValue(SettingsStore.inMemory()),
        backgroundRunnerProvider.overrideWithValue(runHere),
        videoStoreProvider.overrideWithValue(phone.store),
        undoStoreProvider.overrideWithValue(undo),
      ],
    );
    addTearDown(container.dispose);
    await container.read(databaseOpeningProvider.future);
    put(_here);
    put(_stray);
  });

  Future<void> import() async {
    final service = container.read(backupServiceProvider);
    await service.apply(
      await service.preview(
        await service.open(await parent.export(), testPassword),
      ),
    );
    // Файлът идва след записите.
    put(_brought);
  }

  test('донесеното се трие, завареното остава', () async {
    await import();
    final last = (await undo.read())!;
    expect(await container.read(backupServiceProvider).undoLast(last), 0);
    expect(phone.names(phone.videos), {_here, _stray});
    // И следващото почистване не ги отнася.
    await container.read(videoSweepProvider)(Duration.zero);
    expect(phone.names(phone.videos), {_here, _stray});
  });

  test('пациент: отмяната не оставя чужди видеа', () async {
    final service = container.read(backupServiceProvider);
    final file = await service.open(await parent.export(), testPassword);
    await service.applyPatient(
      await service.previewPatient(file),
      consentAt: DateTime.utc(2026, 12, 2),
    );
    final attachments = container.read(attachmentsRepositoryProvider);
    final names = {
      for (final row in await attachments.allWithDeleted()) row.fileName,
    };
    expect(names, hasLength(2));
    names.forEach(put);
    await service.undoLast((await undo.read())!);
    expect(phone.names(phone.videos), {_here, _stray});
  });

  test('старо копие без списъка значи „нито едно“, а не „всички“', () async {
    await import();
    final json = (await undo.read())!.toJson()..remove('videos');
    final old = ImportUndo.fromJson(json);
    await container.read(backupServiceProvider).undoLast(old);
    expect(phone.names(phone.videos), {_brought, _here, _stray});
    expect(
      ImportUndo.fromJson(
        ImportUndo(
          importedAt: DateTime.utc(2026),
          author: null,
          sync: const SyncState(),
          entries: const [],
        ).toJson(),
      ).importedAt,
      DateTime.utc(2026),
    );
  });
}
