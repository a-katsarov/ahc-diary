// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/backup/backup_service.dart';
import '../../data/backup/diary_rows.dart' show countMovedAway;
import '../../data/backup/file_exchange.dart';
import '../../data/backup/passphrase.dart';
import '../../data/backup/undo_store.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../video/video_providers.dart';
import 'export_sheets.dart';

/// Тежкото е в отделен isolate, за да не замръзва екранът.
final backgroundRunnerProvider = Provider<BackgroundRunner>((ref) => _isolated);

Future<T> _isolated<T>(Future<T> Function() work) => Isolate.run(work);

final fileExchangeProvider = Provider<FileExchange>(
  (ref) => SystemFileExchange(),
);

final undoStoreProvider = Provider<UndoStore>(
  (ref) => UndoStore(
    ref.watch(dataDirectoryProvider),
    ref.watch(databaseKeyStoreProvider),
    ref.watch(backgroundRunnerProvider),
  ),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    db: ref.watch(databaseProvider),
    settings: ref.watch(settingsStoreProvider),
    deviceId: ref.watch(settingsProvider.select((s) => s.deviceId)),
    clock: ref.watch(clockProvider),
    undo: ref.watch(undoStoreProvider),
    run: ref.watch(backgroundRunnerProvider),
    zone: ref.watch(dayZoneProvider),
    hasVideo: (name) => ref.read(videoStoreProvider).has(name),
    deleteVideo: (name) => ref.read(videoServiceProvider).deleteFile(name),
  ),
);

/// Последното внасяне, ако още може да се отмени.
final importUndoProvider = FutureProvider.autoDispose<ImportUndo?>(
  (ref) => ref.watch(undoStoreProvider).read(),
);

final passphraseListProvider = FutureProvider<List<String>>((ref) async {
  final code = ref.watch(settingsProvider.select((s) => s.language.code));
  return parseWords(
    await rootBundle.loadString('assets/backup/words_$code.txt'),
  );
});

/// Маха временните файлове, останали от прекъснато споделяне.
Future<void> cleanExportFiles([FileExchange? exchange]) async {
  try {
    await (exchange ?? SystemFileExchange()).clean();
  } on FileSystemException {
    // Ще се опита пак при следващото споделяне и при следващия старт.
  } on PlatformException {
    // Също.
  }
}

/// За всяко дете: кога е последният му архив, `id` и ден.
final lastBackupProvider = NotifierProvider<LastBackup, Map<String, Day>>(
  LastBackup.new,
);

class LastBackup extends Notifier<Map<String, Day>> {
  static const _key = 'backup.lastByChild';

  @override
  Map<String, Day> build() {
    final zone = ref.watch(dayZoneProvider);
    return {
      for (final MapEntry(:key, :value) in _saved.entries)
        if (value is int)
          '$key': zone.dayOf(
            DateTime.fromMillisecondsSinceEpoch(value, isUtc: true),
          ),
    };
  }

  Map<Object?, Object?> get _saved =>
      ref.read(settingsStoreProvider).get<Map<Object?, Object?>>(_key) ??
      const {};

  Future<void> remember(Iterable<String> childIds) async {
    final now = ref.read(clockProvider)().millisecondsSinceEpoch;
    await ref.read(settingsStoreProvider).set(_key, {
      ..._saved,
      for (final id in childIds) id: now,
    });
    ref.invalidateSelf();
  }

  Future<void> forget(String childId) async {
    await ref
        .read(settingsStoreProvider)
        .set(_key, {..._saved}..remove(childId));
    ref.invalidateSelf();
  }
}

/// Нова предложена парола. Пази се от екрана, а не от provider: иначе се
/// сменя, без родителят да разбере.
Future<String> newPassphrase(WidgetRef ref) async => generatePassphrase(
  await ref.read(passphraseListProvider.future),
  Random.secure(),
);

String _visitKey(List<Child> children) =>
    'backup.periodStart.${children.length == 1 ? children.single.id : 'all'}';

/// Датата под номера на детето е здравна следа, затова е в базата.
final _lastVisitProvider = StreamProvider.autoDispose.family<Day?, String>(
  (ref, key) => ref
      .watch(localValuesProvider)
      .watch<String>(key)
      .map((saved) => saved == null ? null : Day.parse(saved)),
);

/// Последният преглед, който родителят е въвел; `null`, докато не е питан.
/// При рисуване се подава [watch], за да се обнови екранът.
Day? lastVisitDay(WidgetRef ref, List<Child> children, {bool watch = false}) {
  final provider = _lastVisitProvider(_visitKey(children));
  return (watch ? ref.watch(provider) : ref.read(provider)).value;
}

Future<void> rememberVisit(WidgetRef ref, List<Child> children, Day day) =>
    ref.read(localValuesProvider).set(_visitKey(children), day.iso);

/// Преместени при друго дете пристъпи; ключът е `id` на децата със запетая.
final movedAwayProvider = FutureProvider.autoDispose.family<int, String>(
  (ref, ids) =>
      countMovedAway(ref.watch(databaseProvider), ids.split(',').toSet()),
);

/// Всичко неизтрито за [child], за таблиците.
Future<ChildRecords> loadRecords(WidgetRef ref, Child child) async {
  final id = child.id;
  final episodes = ref.read(episodesRepositoryProvider);
  return ChildRecords(
    child: child,
    episodes: await episodes.forChild(id),
    events: await episodes.events.forChild(id),
    parts: await episodes.parts.forChild(id),
    aid: await episodes.aid.forChild(id),
    entries: await ref.read(dayEntriesRepositoryProvider).forChild(id),
    states: await ref.read(dayStatesRepositoryProvider).forChild(id),
    exposures: await ref.read(exposuresRepositoryProvider).forChild(id),
    observations: await ref.read(observationsRepositoryProvider).forChild(id),
    planItems: await ref.read(planItemsRepositoryProvider).forChild(id),
    planChanges: await ref.read(planChangesRepositoryProvider).forChild(id),
    intakes: await ref.read(intakesRepositoryProvider).forChild(id),
  );
}
