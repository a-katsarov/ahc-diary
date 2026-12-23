// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:ahc_diary/features/video/video_cleanup.dart';
import 'package:ahc_diary/features/video/video_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../backup/backup_support.dart';
import 'video_support.dart';

/// Базата я няма, а видеата и ключът им са цели.
void main() {
  late VideoPhone phone;
  late Directory data;
  final keys = MemoryKeyStore();
  setUp(() {
    phone = VideoPhone();
    data = phone.videos.parent;
  });

  /// Едно пускане на приложението, с истинска шифрована база.
  Future<T> run<T>(Future<T> Function(ProviderContainer) work) async {
    final container = ProviderContainer(
      overrides: [
        dataDirectoryProvider.overrideWithValue(data),
        databaseKeyStoreProvider.overrideWithValue(keys),
        settingsStoreProvider.overrideWithValue(await SettingsStore.load(data)),
        backgroundRunnerProvider.overrideWithValue(runHere),
        videoStoreProvider.overrideWithValue(phone.store),
        childDeletedHooksProvider.overrideWith(
          (ref) => {
            'videos': (traces) => ref.read(videoCleanupProvider)(traces),
          },
        ),
      ],
    );
    try {
      return await work(container);
    } finally {
      await container.read(settingsStoreProvider).saved;
      // Файловете на базата се освобождават чак след затварянето.
      final opening = container.read(databaseOpeningProvider);
      if (opening.hasValue) await opening.requireValue.close();
      container.dispose();
      await pumpEventQueue();
    }
  }

  BackupService serviceOf(ProviderContainer container) => BackupService(
    db: container.read(databaseProvider),
    settings: container.read(settingsStoreProvider),
    deviceId: container.read(settingsProvider).deviceId,
    clock: DateTime.now,
    undo: container.read(undoStoreProvider),
    run: runHere,
    cost: cheapCost,
  );

  /// Отваряне, както го прави приложението: базата, после почистването.
  Future<void> open(ProviderContainer container) async {
    await container.read(databaseOpeningProvider.future);
    await container.read(videoSweepProvider)(Duration.zero);
  }

  Future<String> addVideo(ProviderContainer container, String childId) async {
    final saved = await phone.store.save(phone.recording());
    await container
        .read(attachmentsRepositoryProvider)
        .add(
          AttachmentsCompanion(
            childId: Value(childId),
            kind: const Value(AttachmentKind.video),
            fileName: Value(saved.fileName),
            byteSize: Value(saved.byteSize),
            takenAt: Value(DateTime.utc(2026, 12, 1)),
            takenAtOffset: const Value(120),
          ),
        );
    phone.store.settle([saved.fileName]);
    return saved.fileName;
  }

  void lose({bool settings = false}) {
    for (final file in data.listSync().whereType<File>()) {
      final name = p.basename(file.path);
      if (name.startsWith(databaseFileName) ||
          settings && name.startsWith(SettingsStore.fileName)) {
        file.deleteSync();
      }
    }
  }

  late Uint8List backup;
  late String inBackup, later;

  /// Дневник с две видеа; архивът е без видеа и е отпреди второто.
  Future<void> keepDiary() => run((container) async {
    await open(container);
    final child = await container
        .read(childrenRepositoryProvider)
        .add(
          ChildrenCompanion(
            name: const Value('Първо'),
            birthDate: Value(Day(2020, 1, 1)),
            avatarColor: const Value(0),
          ),
        );
    inBackup = await addVideo(container, child);
    backup = await serviceOf(container).create(password: testPassword);
    later = await addVideo(container, child);
    await container.read(videoSweepProvider)(Duration.zero);
  });

  Future<void> import(
    ProviderContainer container, {
    Set<String> returned = const {},
  }) async {
    final service = serviceOf(container);
    await service.apply(
      await service.preview(
        await service.open(backup, testPassword),
        MergeAnswers(returnedChildren: returned),
      ),
    );
  }

  final isMissing = throwsA(
    isA<DatabaseOpenException>().having(
      (e) => e.problem,
      'problem',
      DatabaseProblem.missing,
    ),
  );

  Future<void> startNew(ProviderContainer container) async {
    await expectLater(
      container.read(databaseOpeningProvider.future),
      isMissing,
    );
    await container.read(settingsProvider.notifier).startNewDiary();
    container.invalidate(databaseOpeningProvider);
    await open(container);
  }

  void expectFiles(Set<String> names) =>
      expect(phone.names(phone.videos), names);

  for (final settings in [false, true]) {
    test('нов дневник${settings ? ', и настройките ги няма' : ''}: видеата '
        'остават, внасянето ги връща', () async {
      await keepDiary();
      lose(settings: settings);
      await run(startNew);
      expectFiles({inBackup, later});
      // Рестарт преди внасянето, и още едно почистване при връщане.
      await run((container) async {
        await open(container);
        await container.read(videoSweepProvider)(const Duration(hours: 1));
        expectFiles({inBackup, later});
        expect(
          await container.read(videoServiceProvider).unlinked(),
          unorderedEquals([inBackup, later]),
        );
        await import(container);
        await container.read(videoSweepProvider)(Duration.zero);
        expectFiles({inBackup, later});
        expect(await container.read(videoServiceProvider).unlinked(), [later]);
        final copy = await phone.store.openCopy(inBackup);
        expect(copy.readAsBytesSync(), VideoPhone.content());
        await phone.store.closeCopy(copy);
      });
      // Отмененото внасяне не ги отнася.
      await run((container) async {
        await open(container);
        final undo = container.read(undoStoreProvider);
        await serviceOf(container).undoLast((await undo.read())!);
        await undo.clear();
        await container.read(videoSweepProvider)(Duration.zero);
        expectFiles({inBackup, later});
      });
    });
  }

  test('изричният избор трие само файловете без запис', () async {
    await keepDiary();
    lose();
    await run(startNew);
    await run((container) async {
      await open(container);
      final videos = container.read(videoServiceProvider);
      final before = await videos.unlinked();
      await import(container);
      // Свързаното междувременно не е сред изтритите.
      await videos.deleteUnlinked(before);
      expectFiles({inBackup});
      await container.read(undoStoreProvider).clear();
      await container.read(videoSweepProvider)(Duration.zero);
      expectFiles({inBackup});
      expect(container.read(settingsProvider).keepsUnlinkedVideos, isFalse);
    });
  });

  test('празна база без белег също не трие', () async {
    await keepDiary();
    lose();
    await run((container) async {
      await openAppDatabase(
        directory: data,
        keyStore: keys,
      ).then((database) => database.close());
      await open(container);
      expectFiles({inBackup, later});
      expect(container.read(settingsProvider).keepsUnlinkedVideos, isTrue);
    });
  });

  test('повредени настройки не махат белега', () async {
    await keepDiary();
    lose();
    await run(startNew);
    File(p.join(data.path, SettingsStore.fileName)).writeAsStringSync('{');
    await run((container) async {
      await container.read(databaseOpeningProvider.future);
      await import(container);
      await container.read(videoSweepProvider)(Duration.zero);
      expectFiles({inBackup, later});
    });
  });

  test('незаписан белег не започва нов дневник', () async {
    await keepDiary();
    lose();
    // На мястото на временния файл има папка: записът се проваля.
    final blocked = Directory(
      p.join(data.path, '${SettingsStore.fileName}.tmp'),
    );
    await run((container) async {
      await expectLater(
        container.read(databaseOpeningProvider.future),
        isMissing,
      );
      blocked.createSync();
      await expectLater(
        container.read(settingsProvider.notifier).startNewDiary(),
        throwsA(isA<FileSystemException>()),
      );
      blocked.deleteSync();
      // Следващият запис пак минава.
      await container
          .read(settingsProvider.notifier)
          .setLanguage(AppLanguage.bulgarian);
    });
    expect(File(p.join(data.path, databaseFileName)).existsSync(), isFalse);
  });

  test(
    'пълното изтриване на дете чисти докрай и докато белегът стои',
    () async {
      await keepDiary();
      lose();
      await run(startNew);
      await run((container) async {
        await open(container);
        await import(container);
        final child =
            (await container.read(childrenRepositoryProvider).own()).single;
        final deletion = container.read(childDeletionProvider);
        // Чие е видеото без запис, не се знае: остава, ако не е избрано.
        await deletion.delete(child.id);
        expectFiles({later});
        await import(container, returned: {child.id});
        await deletion.delete(
          child.id,
          unlinked: await container.read(videoServiceProvider).unlinked(),
        );
        expectFiles({});
      });
    },
  );

  test('без загуба файл без запис се чисти както досега', () async {
    await keepDiary();
    final stray = await phone.store.save(phone.recording());
    phone.store.settle([stray.fileName]);
    await run(open);
    expectFiles({inBackup, later});
  });
}
