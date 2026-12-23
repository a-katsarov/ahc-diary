// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/backup/diary_rows.dart';
import 'package:ahc_diary/data/backup/file_exchange.dart';
import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/video/video_providers.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../data/backup/backup_support.dart';
import '../../support/pump_app.dart';

/// Системните диалози, които само запомнят какво са получили.
class FakeExchange implements FileExchange {
  final shared = <OutgoingFile>[];
  final saved = <OutgoingFile>[];
  IncomingFile? incoming;
  bool accepts = true;

  /// Родителят се отказва след толкова файла.
  int? savesOnly;
  Object? failure;

  @override
  Future<bool> share(List<OutgoingFile> files, {Rect? origin}) async {
    if (failure case final failure?) throw failure;
    shared.addAll(files);
    return accepts;
  }

  @override
  Future<int> save(List<OutgoingFile> files) async {
    final done = accepts ? savesOnly ?? files.length : 0;
    saved.addAll(files.take(done));
    return done;
  }

  @override
  Future<IncomingFile?> pick() async => incoming;

  /// Отворените от друго приложение, по име.
  final opened = <String>[];

  @override
  Future<IncomingFile> open(File file, String name) async {
    if (failure case final failure?) throw failure;
    opened.add(name);
    return (name: name, bytes: file.readAsBytesSync());
  }

  @override
  File? pickedVideos;

  /// Архивът с видеа, който би се споделил или запазил.
  final written = <String>[];

  @override
  Future<void> clearPicked() async => pickedVideos = null;

  @override
  Future<File> newFile(String name) async => File('/tmp/$name');

  @override
  Future<bool> shareFile(File file, {Rect? origin}) async {
    written.add(file.path);
    return accepts;
  }

  @override
  Future<bool> saveFile(File file) async {
    written.add(file.path);
    return accepts;
  }

  @override
  Future<void> clean() async {}
}

/// Копието за отмяна в паметта: в екранен тест няма истински файлове.
class MemoryUndoStore implements UndoStore {
  ImportUndo? _next;
  ImportUndo? _last;

  @override
  Future<void> prepare(ImportUndo undo) async => _next = undo;

  @override
  Future<void> commit() async => _last = _next;

  @override
  Future<void> discard() async => _next = null;

  @override
  Future<ImportUndo?> read() async => _last;

  @override
  Future<void> clear() async => _last = null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Екраните с истинското шифроване, но с евтина парола и без isolate.
List<Override> backupOverrides(
  FakeExchange exchange, {
  MemoryUndoStore? undo,
  BackgroundRunner background = runHere,
}) => [
  fileExchangeProvider.overrideWithValue(exchange),
  backgroundRunnerProvider.overrideWithValue(background),
  undoStoreProvider.overrideWithValue(undo ?? MemoryUndoStore()),
  backupServiceProvider.overrideWith(
    (ref) => BackupService(
      db: ref.watch(databaseProvider),
      settings: ref.watch(settingsStoreProvider),
      deviceId: ref.watch(settingsProvider.select((s) => s.deviceId)),
      clock: ref.watch(clockProvider),
      undo: ref.watch(undoStoreProvider),
      run: runHere,
      cost: cheapCost,
      hasVideo: (name) => ref.read(videoStoreProvider).has(name),
    ),
  ),
];

/// Архив от телефона на татко, към който тук има конфликт, повторение и
/// нови записи. Първо общото минава през [diary].
Future<Uint8List> fileFromDad(
  TestDiary diary, {
  String author = 'татко',
}) async {
  Phone.now = DateTime.utc(2026, 12, 20, 8);
  final dad = Phone(author)..undo = MemoryUndoStore();
  final evening = DateTime.utc(2026, 12, 20, 15, 5);
  final episodes = diary.container.read(episodesRepositoryProvider);
  final service = diary.container.read(backupServiceProvider);
  final child = (await diary.container.read(childrenProvider.future)).first.id;
  EpisodesCompanion episode(DateTime start, int minutes) => EpisodesCompanion(
    childId: Value(child),
    startedAt: Value(start),
    startedAtOffset: const Value(120),
    startPrecision: const Value(StartPrecision.seen),
    endedAt: Value(start.add(Duration(minutes: minutes))),
    endedAtOffset: const Value(120),
    type: const Value(EpisodeType.dystonia),
  );
  final common = await episodes.add(
    episode(evening.subtract(const Duration(days: 3)), 25),
  );
  await dad.import(await service.create(password: testPassword, author: null));
  await episodes.patch(
    common,
    const EpisodesCompanion(severity: Value(Severity.mild)),
  );
  await dad.episodes.patch(
    common,
    const EpisodesCompanion(severity: Value(Severity.moderate)),
  );
  await episodes.add(episode(evening, 40));
  await dad.addEpisode(
    child,
    evening.add(const Duration(minutes: 5)),
    minutes: 35,
  );
  for (final day in [18, 19]) {
    await dad.entries.save(
      child,
      Day(2026, 12, day),
      const DayEntriesCompanion(episodeStatus: Value(EpisodeDayStatus.none)),
    );
  }
  Phone.now = DateTime.utc(2026, 12, 21, 18);
  return dad.export();
}

Future<DiaryRows> readRowsOf(TestDiary diary) => readRows(diary.database);

AppLocalizations backupTexts(AppLanguage language) =>
    lookupAppLocalizations(Locale(language.code));
