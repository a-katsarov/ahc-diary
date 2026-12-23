// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/backup/archive_content.dart';
import 'package:ahc_diary/data/backup/backup_failure.dart';
import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/backup/diary_rows.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/days_repository.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

const testPassword = 'облак-мост-круша-лампа-север-чук';

/// Най-евтината допустима работа, за да са бързи тестовете.
const cheapCost = (operations: 1, memory: 8 * 1024 * 1024);

Future<T> runHere<T>(Future<T> Function() work) => work();

class MemoryKeyStore implements DatabaseKeyStore {
  MemoryKeyStore([String? key]) : key = key ?? generateDatabaseKey();

  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String key) async => this.key = key;
}

/// Телефонът на един родител: база, настройки и часовник.
class Phone {
  Phone(this.name) {
    directory = Directory.systemTemp.createTempSync('backup_test');
    addTearDown(() async {
      await db.close();
      directory.deleteSync(recursive: true);
    });
  }

  final String name;
  final deviceId = const Uuid().v7();
  final db = AppDatabase(NativeDatabase.memory());
  late final settings = SettingsStore.inMemory({'app.author': name});
  final keys = MemoryKeyStore();
  late final Directory directory;

  /// Общ за всички телефони в теста; всяко четене е минута по-късно.
  static var now = DateTime.utc(2026, 12, 20, 8);

  static DateTime tick() => now = now.add(const Duration(minutes: 1));

  late final stamp = RecordStamp(deviceId: deviceId, author: name, clock: tick);
  late final children = ChildrenRepository(db, stamp);
  late final episodes = EpisodesRepository(db, stamp);
  late final entries = DayEntriesRepository(db, stamp);
  late final states = DayStatesRepository(db, stamp);
  late final exposures = ExposuresRepository(db, stamp);
  late final plan = PlanItemsRepository(db, stamp);
  late final intakes = IntakesRepository(db, stamp);
  late final observations = ObservationsRepository(db, stamp);
  late final attachments = AttachmentsRepository(db, stamp);
  late UndoStore undo = UndoStore(directory, keys, runHere);
  late final service = BackupService(
    db: db,
    settings: settings,
    deviceId: deviceId,
    clock: tick,
    undo: undo,
    run: runHere,
    cost: cheapCost,
  );

  Future<String> addChild([String name = 'Първо', Day? birthDate]) =>
      children.add(
        ChildrenCompanion(
          name: Value(name),
          birthDate: Value(birthDate ?? Day(2019, 5, 4)),
          avatarColor: const Value(0),
        ),
      );

  Future<String> addEpisode(
    String childId,
    DateTime start, {
    int? minutes = 40,
    EpisodeType type = EpisodeType.dystonia,
    String? note,
  }) => episodes.add(
    EpisodesCompanion(
      childId: Value(childId),
      startedAt: Value(start),
      startedAtOffset: const Value(120),
      startPrecision: const Value(StartPrecision.seen),
      endedAt: Value(
        minutes == null ? null : start.add(Duration(minutes: minutes)),
      ),
      endedAtOffset: Value(minutes == null ? null : 120),
      type: Value(type),
      note: Value(note),
    ),
  );

  Future<String> addAid(String childId, String episodeId, DateTime at) =>
      episodes.aid.add(
        AidGivenTableCompanion(
          childId: Value(childId),
          episodeId: Value(episodeId),
          freeText: const Value('Примерен продукт'),
          actualAmount: const Value('1'),
          givenAt: Value(at),
          givenAtOffset: const Value(120),
        ),
      );

  Future<String> addPlanItem(String childId) => plan.add(
    PlanItemsCompanion(
      childId: Value(childId),
      role: const Value(PlanRole.ongoing),
      category: const Value(PlanCategory.medicine),
      name: const Value('Примерен продукт'),
      times: const Value([ClockTime(8, 0), ClockTime(20, 0)]),
      reminder: const Value(true),
    ),
  );

  /// Поне по един запис във всяка таблица, част от тях изтрити.
  Future<String> fill() async {
    final child = await addChild();
    final day = Day(2026, 12, 1);
    final start = DateTime.utc(2026, 12, 1, 15, 5);
    final item = await addPlanItem(child);
    await plan.change(
      (await plan.byId(item))!,
      const PlanItemsCompanion(amount: Value('2')),
      type: PlanChangeType.doseChanged,
      changedOn: day,
      before: '1',
      after: '2',
    );
    final episode = await addEpisode(child, start, note: '=1+1\n„бележка“ 🌧');
    await episodes.parts.setForEpisode((await episodes.byId(episode))!, {
      BodyPart.leftArm,
      BodyPart.face,
    });
    await episodes.events.add(
      EpisodeEventsCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        happenedAt: Value(start.add(const Duration(minutes: 5))),
        happenedAtOffset: const Value(120),
        type: const Value(EpisodeEventType.typeChanged),
        value: Value(EpisodeType.mixed.name),
      ),
    );
    await addAid(child, episode, start.add(const Duration(minutes: 10)));
    await entries.save(
      child,
      day,
      const DayEntriesCompanion(
        episodeStatus: Value(EpisodeDayStatus.allRecorded),
        sleepHours: Value(8),
        awakenings: Value(0),
      ),
    );
    await states.save(
      child,
      day,
      StateKind.weakness,
      grade: StateGrade.mild,
      parts: {BodyPart.leftLeg},
      dayParts: {DayPart.evening},
    );
    await exposures.setFactor(child, day, Factor.water.name, present: true);
    await exposures.setFactor(child, day, 'custom:Панаир', present: true);
    await intakes.mark(
      (await plan.byId(item))!,
      day,
      const ClockTime(8, 0),
      IntakeStatus.given,
    );
    await observations.add(
      ObservationsCompanion(
        childId: Value(child),
        planItemId: Value(item),
        day: Value(day),
        kind: const Value(ObservationKind.temperature),
        numericValue: const Value(37.5),
      ),
    );
    await attachments.add(
      AttachmentsCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        kind: const Value(AttachmentKind.video),
        fileName: Value('${const Uuid().v7()}.vid'),
        byteSize: const Value(1000),
        takenAt: Value(start),
        takenAtOffset: const Value(120),
      ),
    );
    // Изтрито: пристъп с частите и даденото, и фактор.
    final removed = await addEpisode(child, start.add(const Duration(days: 1)));
    await episodes.parts.setForEpisode((await episodes.byId(removed))!, {
      BodyPart.trunk,
    });
    await addAid(child, removed, start.add(const Duration(days: 1)));
    await episodes.remove(removed);
    await exposures.setFactor(child, day, Factor.water.name, present: false);
    return child;
  }

  Future<DiaryRows> rows() => readRows(db);

  Future<Uint8List> export({Set<String>? childIds}) =>
      service.create(password: testPassword, childIds: childIds, author: name);

  Future<ArchiveContent> open(Uint8List file) =>
      service.open(file, testPassword);

  /// Внася файла с тези отговори и връща какво е станало.
  Future<MergeResult> import(
    Uint8List file, [
    MergeAnswers answers = const MergeAnswers(),
  ]) async {
    final preview = await service.preview(await open(file), answers);
    await service.apply(preview);
    return preview.result;
  }

  Future<MergeResult> look(
    Uint8List file, [
    MergeAnswers answers = const MergeAnswers(),
  ]) async => (await service.preview(await open(file), answers)).result;
}

/// Записите без подписа: кое се вижда на екрана.
Map<String, Map<String, Row>> contentOf(DiaryRows rows) => {
  for (final MapEntry(key: table, value: all) in rows.entries)
    table: {
      for (final row in all.values)
        row.id: {
          for (final MapEntry(:key, :value) in row.entries)
            if (key == 'deleted_at')
              key: value != null
            else if (!envelopeColumns.contains(key))
              key: value,
        },
    },
};

Matcher failsWith(BackupProblem problem) => throwsA(
  isA<BackupException>().having((e) => e.problem, 'problem', problem),
);
