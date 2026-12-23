// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/backup/sync_state.dart';
import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/local_values.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';

/// Чистенето извън базата се довършва и след прекъсване.
void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<ProviderContainer> start(
    Map<String, ChildDeletedHook> hooks, [
    List<Override> overrides = const [],
  ]) async {
    final container = ProviderContainer(
      overrides: [
        databaseOpeningProvider.overrideWith((ref) => db),
        settingsStoreProvider.overrideWithValue(SettingsStore.inMemory()),
        childDeletedHooksProvider.overrideWithValue(hooks),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);
    await container.read(databaseOpeningProvider.future);
    return container;
  }

  Future<List<String>> marks() async => [
    for (final row in await db.select(db.localValues).get())
      if (row.key.startsWith(ChildrenRepository.cleanupPrefix)) row.key,
  ];

  Future<String> addChild(ProviderContainer container) async {
    final id = await container
        .read(childrenRepositoryProvider)
        .add(
          ChildrenCompanion(
            name: const Value('Първо'),
            birthDate: Value(Day(2020, 1, 1)),
            avatarColor: const Value(0),
          ),
        );
    await container
        .read(attachmentsRepositoryProvider)
        .add(
          AttachmentsCompanion(
            childId: Value(id),
            kind: const Value(AttachmentKind.video),
            fileName: const Value('video.vid'),
            byteSize: const Value(5),
            takenAt: Value(DateTime.utc(2026, 12, 1)),
            takenAtOffset: const Value(120),
          ),
        );
    return id;
  }

  test('успешното чистене не оставя белег', () async {
    final container = await start({'a': (_) async {}});
    await container
        .read(childDeletionProvider)
        .delete(await addChild(container));
    expect(await marks(), isEmpty);
  });

  test('недовършеното се повтаря при следващото отваряне', () async {
    var other = 0;
    final first = await start({
      'broken': (_) async => throw StateError('прекъснато'),
      'fine': (_) async => other++,
    });
    final id = await addChild(first);
    await first.read(childDeletionProvider).delete(id);
    expect(await marks(), ['${ChildrenRepository.cleanupPrefix}$id']);

    final again = <DeletedChildTraces>[];
    final second = await start({
      'broken': (traces) async => again.add(traces),
      'fine': (_) async => other++,
    });
    await second.read(childDeletionProvider).finishPending();
    expect(again.single.childId, id);
    expect(again.single.attachmentFiles, ['video.vid']);
    expect(await marks(), isEmpty);
    await second.read(childDeletionProvider).finishPending();
    expect(again, hasLength(1));
    expect(other, 1, reason: 'станалото не се повтаря');
  });

  test('повторението пази копието от по-късно внасяне', () async {
    final undo = _Undo()..failure = StateError('зает файл');
    Future<ProviderContainer> run() => start(
      {'importUndo': (_) => undo.clear()},
      [undoStoreProvider.overrideWithValue(undo)],
    );
    final first = await run();
    final id = await addChild(first);
    await first.read(childDeletionProvider).delete(id);
    expect(await marks(), hasLength(1));
    undo
      ..failure = null
      ..importedAt = DateTime.now().toUtc().add(const Duration(minutes: 1));
    await (await run()).read(childDeletionProvider).finishPending();
    expect(undo.cleared, 0);
    expect(await marks(), isEmpty);

    // Копие отпреди изтриването се трие.
    undo.failure = StateError('зает файл');
    final other = await addChild(first);
    await first.read(childDeletionProvider).delete(other);
    undo
      ..failure = null
      ..importedAt = DateTime.utc(2020);
    await (await run()).read(childDeletionProvider).finishPending();
    expect(undo.cleared, 1);
    expect(await marks(), isEmpty);
  });

  testWidgets('приложението довършва чистенето при старт', (tester) async {
    final database = memoryDatabase();
    await LocalValuesStore(database)
        .set('${ChildrenRepository.cleanupPrefix}gone', {
          'files': <String>[],
          'left': ['a'],
          'at': 0,
        });
    final cleaned = <String>[];
    await pumpDiary(
      tester,
      existing: database,
      overrides: [
        childDeletedHooksProvider.overrideWithValue({
          'a': (traces) async => cleaned.add(traces.childId),
        }),
      ],
    );
    expect(cleaned, ['gone']);
    expect(await database.select(database.localValues).get(), isEmpty);
  });
}

class _Undo implements UndoStore {
  Object? failure;
  DateTime importedAt = DateTime.utc(2020);
  int cleared = 0;

  @override
  Future<void> clear() async {
    if (failure case final failure?) throw failure;
    cleared++;
  }

  @override
  Future<ImportUndo?> read() async => ImportUndo(
    importedAt: importedAt,
    author: null,
    sync: const SyncState(),
    entries: const [],
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
