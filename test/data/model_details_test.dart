// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/days_repository.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/local_values.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/records.dart' show at, zone;

void main() {
  late AppDatabase db;
  late RecordStamp stamp;
  late ChildrenRepository children;
  late EpisodesRepository episodes;
  late ObservationsRepository observations;
  late AttachmentsRepository attachments;
  late String childId;
  var now = DateTime.utc(2026, 12, 1, 9);
  final day = Day(2026, 12, 1);

  Future<String> addChild(String name) => children.add(
    ChildrenCompanion(
      name: Value(name),
      birthDate: Value(Day(2020, 5, 4)),
      avatarColor: const Value(0),
    ),
  );

  EpisodesCompanion episodeOf(String child) => EpisodesCompanion(
    childId: Value(child),
    startedAt: Value(at('2026-12-01', '10:00').utc),
    startedAtOffset: const Value(120),
    startPrecision: const Value(StartPrecision.seen),
    type: const Value(EpisodeType.other),
  );

  /// По един запис във всяка таблица на детето.
  Future<String> fill(String child) async {
    final episode = await episodes.add(episodeOf(child));
    final next = await episodes.add(episodeOf(child));
    await episodes.patch(
      next,
      EpisodesCompanion(continuesEpisodeId: Value(episode)),
    );
    await episodes.parts.setForEpisode((await episodes.byId(episode))!, {
      BodyPart.face,
    });
    await episodes.events.add(
      EpisodeEventsCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        happenedAt: Value(now),
        happenedAtOffset: const Value(120),
        type: const Value(EpisodeEventType.pain),
      ),
    );
    final item = await PlanItemsRepository(db, stamp).add(
      PlanItemsCompanion(
        childId: Value(child),
        role: const Value(PlanRole.ongoing),
        category: const Value(PlanCategory.other),
        name: const Value('Примерен продукт'),
        times: const Value([]),
        reminder: const Value(false),
        form: const Value('капки'),
        dropsPerMl: const Value(20.5),
        expiresOn: Value(day),
      ),
    );
    await PlanChangesRepository(db, stamp).add(
      PlanChangesCompanion(
        childId: Value(child),
        planItemId: Value(item),
        changedOn: Value(day),
        type: const Value(PlanChangeType.started),
      ),
    );
    await IntakesRepository(db, stamp).add(
      IntakesCompanion(
        childId: Value(child),
        planItemId: Value(item),
        day: Value(day),
        status: const Value(IntakeStatus.missed),
        missedReason: const Value('заспа'),
        givenBy: const Value('баба'),
      ),
    );
    await episodes.aid.add(
      AidGivenTableCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        planItemId: Value(item),
        givenAt: Value(now),
        givenAtOffset: const Value(120),
        stopReason: const Value('не търпи'),
        afterEffects: const Value('сънливост'),
      ),
    );
    await DayEntriesRepository(db, stamp).save(
      child,
      day,
      const DayEntriesCompanion(
        fatigue: Value(StateGrade.mild),
        falls: Value(2),
        choking: Value(0),
        bowelMovement: Value(Answer.no),
        vomiting: Value(Answer.unknown),
        pain: Value(StateGrade.none),
      ),
    );
    await DayStatesRepository(
      db,
      stamp,
    ).save(child, day, StateKind.weakness, grade: StateGrade.mild);
    await ExposuresRepository(
      db,
      stamp,
    ).setFactor(child, day, 'water', present: true);
    await observations.add(
      ObservationsCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        planItemId: Value(item),
        day: Value(day),
        time: const Value(ClockTime(10, 5)),
        kind: const Value(ObservationKind.temperature),
        numericValue: const Value(38.4),
      ),
    );
    await attachments.add(
      AttachmentsCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        planItemId: Value(item),
        kind: const Value(AttachmentKind.video),
        fileName: const Value('a.bin'),
        byteSize: const Value(10),
        durationSeconds: const Value(3),
        takenAt: Value(at('2026-12-01', '10:05').utc),
        takenAtOffset: const Value(120),
      ),
    );
    return episode;
  }

  Future<Map<String, int>> rowsOf(String child) async => {
    for (final table in db.allTables)
      if (!const {
        'deleted_children',
        'local_values',
      }.contains(table.actualTableName))
        table.actualTableName:
            (await db
                    .customSelect('SELECT * FROM "${table.actualTableName}"')
                    .get())
                .where(
                  (row) => (row.data['child_id'] ?? row.data['id']) == child,
                )
                .length,
  };

  /// Прави детето пациент така, както го прави внасянето.
  Future<void> makePatient(String child) async {
    final row = (await children.byId(child))!;
    await children.writeAsIs(
      ChildrenCompanion.insert(
        id: row.id,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
        revision: row.revision,
        deviceId: row.deviceId,
        name: row.name,
        birthDate: row.birthDate,
        avatarColor: row.avatarColor,
        origin: const Value(ChildOrigin.patient),
        archiveDate: Value(day),
        consentConfirmedAt: Value(now),
      ),
    );
  }

  setUp(() async {
    now = DateTime.utc(2026, 12, 1, 9);
    db = AppDatabase(NativeDatabase.memory());
    stamp = RecordStamp(deviceId: 'phone', author: 'родител', clock: () => now);
    children = ChildrenRepository(db, stamp);
    episodes = EpisodesRepository(db, stamp);
    observations = ObservationsRepository(db, stamp);
    attachments = AttachmentsRepository(db, stamp);
    childId = await addChild('Първо');
    await db.customSelect('PRAGMA foreign_keys').get();
  });
  tearDown(() => db.close());

  test('без нови полета важат безопасните стойности', () async {
    final child = (await children.byId(childId))!;
    expect(child.origin, ChildOrigin.own);
    expect(child.isPatient, isFalse);
    expect(child.enabledDetails, isEmpty);
    final episode = (await episodes.byId(
      await episodes.add(episodeOf(childId)),
    ))!;
    expect(episode.endPrecision, isNull);
    expect(episode.beforeAnswer, isNull);
    expect(episode.responds, isNull);
  });

  test('новите полета се връщат, както са записани', () async {
    final id = await fill(childId);
    await episodes.patch(
      id,
      const EpisodesCompanion(
        beforeAnswer: Value(BeforeAnswer.nothing),
        endPrecision: Value(EndPrecision.approximate),
        ownType: Value('отнесеност'),
        approximateCount: Value(12),
        place: Value(Place.away),
        doctorConfirmed: Value(Answer.yes),
        responds: Value(Answer.no),
        colourChange: Value(Answer.yes),
        breathingPause: Value(Answer.no),
        stridor: Value(Answer.unknown),
        swallowing: Value(Answer.yes),
        backToUsual: Value(Answer.no),
      ),
    );
    final episode = (await episodes.byId(id))!;
    expect(episode.beforeAnswer, BeforeAnswer.nothing);
    expect(episode.endPrecision, EndPrecision.approximate);
    expect(episode.ownType, 'отнесеност');
    expect(episode.approximateCount, 12);
    expect(episode.place, Place.away);
    expect(
      [
        episode.doctorConfirmed,
        episode.responds,
        episode.colourChange,
        episode.breathingPause,
        episode.stridor,
        episode.swallowing,
        episode.backToUsual,
      ],
      [
        Answer.yes,
        Answer.no,
        Answer.yes,
        Answer.no,
        Answer.unknown,
        Answer.yes,
        Answer.no,
      ],
    );
    final entry = (await DayEntriesRepository(db, stamp).forChild(childId))
        .single;
    expect(
      (entry.fatigue, entry.falls, entry.choking),
      (StateGrade.mild, 2, 0),
    );
    expect(
      (entry.bowelMovement, entry.vomiting, entry.pain),
      (Answer.no, Answer.unknown, StateGrade.none),
    );
    final item = (await PlanItemsRepository(db, stamp).forChild(childId))
        .single;
    expect((item.form, item.dropsPerMl, item.expiresOn), ('капки', 20.5, day));
    final aid = (await episodes.aid.forChild(childId)).single;
    expect((aid.stopReason, aid.afterEffects), ('не търпи', 'сънливост'));
    final intake = (await IntakesRepository(db, stamp).forChild(childId))
        .single;
    expect((intake.missedReason, intake.givenBy), ('заспа', 'баба'));
    await children.patch(
      childId,
      const ChildrenCompanion(
        usualEpisode: Value('а'),
        calming: Value('б'),
        feeding: Value('в'),
        enabledDetails: Value(['falls', 'place']),
      ),
    );
    final child = (await children.byId(childId))!;
    expect((child.usualEpisode, child.calming, child.feeding), ('а', 'б', 'в'));
    expect(child.enabledDetails, ['falls', 'place']);
  });

  test('процедура: упойка и усложнения, без отговор е null', () async {
    final id = await observations.add(
      ObservationsCompanion(
        childId: Value(childId),
        day: Value(day),
        kind: const Value(ObservationKind.procedure),
      ),
    );
    final before = (await observations.byId(id))!;
    expect((before.anaesthesia, before.hadComplications), (null, null));
    await observations.patch(
      id,
      const ObservationsCompanion(
        anaesthesia: Value(Answer.yes),
        hadComplications: Value(Answer.no),
        complications: Value('няма'),
      ),
    );
    final after = (await observations.byId(id))!;
    expect(
      (after.anaesthesia, after.hadComplications, after.complications),
      (Answer.yes, Answer.no, 'няма'),
    );
  });

  test('наблюдение и прикачен файл вървят с пристъпа', () async {
    final id = await fill(childId);
    final seen = (await observations.watchForEpisode(id).first).single;
    expect((seen.numericValue, seen.time), (38.4, const ClockTime(10, 5)));
    expect(await observations.watchDay(childId, day).first, hasLength(1));
    final file = (await attachments.watchForEpisode(id).first).single;
    expect(file.taken, at('2026-12-01', '10:05'));
    expect(
      await attachments.watchForPlanItem(file.planItemId!).first,
      hasLength(1),
    );
    await episodes.remove(id);
    expect(await observations.forChild(childId), isEmpty);
    expect(await attachments.forChild(childId), isEmpty);
    await episodes.restore(id);
    expect(await observations.forChild(childId), hasLength(1));
    expect(await attachments.forChild(childId), hasLength(1));
  });

  test('продължение към непознат пристъп се отказва', () async {
    await expectLater(
      episodes.add(
        episodeOf(childId).copyWith(continuesEpisodeId: const Value('няма')),
      ),
      throwsA(isA<Exception>()),
    );
    expect(await episodes.forChild(childId), isEmpty);
  });

  group('история на поправките', () {
    test('пази само старите стойности на сменените полета', () async {
      await children.patch(
        childId,
        const ChildrenCompanion(name: Value('Друго'), variant: Value(null)),
      );
      now = now.add(const Duration(minutes: 1));
      await children.patch(
        childId,
        const ChildrenCompanion(variant: Value('x')),
      );
      final history = await children.history(childId);
      expect(history.map((c) => c.before), [
        {'variant': null},
        {'name': 'Първо'},
      ]);
      final last = history.first;
      expect(last.changedTable, 'children');
      expect(last.fromImport, isFalse);
      expect((last.deviceId, last.author), ('phone', 'родител'));
      expect(last.changedAt, (await children.byId(childId))!.updatedAt);
    });

    test('без разлика няма история', () async {
      await children.patch(
        childId,
        const ChildrenCompanion(name: Value('Първо')),
      );
      expect(await children.history(childId), isEmpty);
    });

    test('изтриване и връщане оставят следа и за свързаните записи', () async {
      final id = await fill(childId);
      final event = (await episodes.events.forChild(childId)).single.id;
      await episodes.remove(id);
      expect((await episodes.history(id)).single.before, {'deleted_at': null});
      expect(await episodes.events.history(event), hasLength(1));
      await episodes.restore(id);
      expect(
        (await episodes.history(id)).first.before['deleted_at'],
        isA<int>(),
      );
    });

    test('внасянето и неуспешната промяна не пишат история', () async {
      await makePatient(childId);
      expect(await children.history(childId), isEmpty);
      final other = await addChild('Второ');
      final id = await episodes.add(episodeOf(other));
      await expectLater(
        episodes.patch(
          id,
          const EpisodesCompanion(continuesEpisodeId: Value('няма')),
        ),
        throwsA(isA<Exception>()),
      );
      expect(await episodes.history(id), isEmpty);
    });
  });

  group('пациент', () {
    final readOnly = throwsA(isA<ReadOnlyChildException>());

    test('нищо негово не се добавя, променя, трие или връща', () async {
      final id = await fill(childId);
      final deleted = await episodes.add(episodeOf(childId));
      await episodes.remove(deleted);
      await makePatient(childId);
      final before = await rowsOf(childId);
      await expectLater(episodes.add(episodeOf(childId)), readOnly);
      await expectLater(
        episodes.patch(id, const EpisodesCompanion(note: Value('x'))),
        readOnly,
      );
      await expectLater(episodes.remove(id), readOnly);
      await expectLater(episodes.restore(deleted), readOnly);
      await expectLater(
        children.patch(childId, const ChildrenCompanion(name: Value('x'))),
        readOnly,
      );
      await expectLater(children.remove(childId), readOnly);
      await expectLater(
        DayStatesRepository(db, stamp).clear(childId, day, StateKind.weakness),
        readOnly,
      );
      expect(await rowsOf(childId), before);
      expect((await episodes.byId(id))!.note, isNull);
      expect((await children.byId(childId))!.name, 'Първо');
    });

    test('екранът не може да направи дете пациент', () async {
      const patient = ChildrenCompanion(origin: Value(ChildOrigin.patient));
      await expectLater(children.patch(childId, patient), readOnly);
      expect((await children.byId(childId))!.isPatient, isFalse);
    });

    test('собствените деца и пациентите са отделно', () async {
      final own = await addChild('Второ');
      await makePatient(childId);
      expect((await children.watchOwn().first).map((c) => c.id), [own]);
      final patient = (await children.watchPatients().first).single;
      expect(patient.id, childId);
      expect(patient.archiveDate, day);
      expect(patient.consentConfirmedAt, now);
      expect(await children.watchAll().first, hasLength(2));
    });
  });

  group('окончателно изтриване', () {
    for (final patient in [false, true]) {
      test(patient ? 'на пациент' : 'на свое дете', () async {
        await fill(childId);
        final other = await addChild('Второ');
        await fill(other);
        final kept = await rowsOf(other);
        if (patient) await makePatient(childId);
        expect((await rowsOf(childId)).values, everyElement(greaterThan(0)));
        await children.deleteForever(childId);
        expect((await rowsOf(childId)).values, everyElement(0));
        expect(await rowsOf(other), kept);
        final marks = await children.deletedForever();
        expect(marks.map((m) => m.id), patient ? isEmpty : [childId]);
        await children.forgetDeletion(childId);
        expect(await children.deletedForever(), isEmpty);
      });
    }

    test('в базата не остава нищо от написаното за детето', () async {
      const secret = 'Измислено-Име-За-Проверка';
      final id = await addChild(secret);
      final episode = await fill(id);
      await children.patch(
        id,
        const ChildrenCompanion(
          name: Value('Друго име'),
          calming: Value(secret),
        ),
      );
      await episodes.patch(
        episode,
        const EpisodesCompanion(note: Value(secret)),
      );
      await episodes.patch(episode, const EpisodesCompanion(note: Value('x')));
      // Дребните стойности само за този телефон също си отиват.
      await LocalValuesStore(db).set('visit.$id', '2026-12-01');
      await LocalValuesStore(db).set('visit.other', secret.length);
      await LocalValuesStore(db).set('recent', ['x', id]);
      Future<String> dump() async => [
        for (final table in db.allTables)
          for (final row
              in await db
                  .customSelect('SELECT * FROM "${table.actualTableName}"')
                  .get())
            '${row.data}',
      ].join('\n');
      expect(await dump(), contains(secret));
      await children.deleteForever(id);
      final left = await dump();
      expect(left, isNot(contains(secret)));
      expect(left, isNot(contains('Друго име')));
      expect(await LocalValuesStore(db).get<String>('visit.$id'), isNull);
      expect(await LocalValuesStore(db).get<List<Object?>>('recent'), isNull);
      expect(await LocalValuesStore(db).get<int>('visit.other'), isNotNull);
      final mark = await db
          .customSelect('SELECT * FROM deleted_children')
          .get();
      expect(mark.single.data, {
        'id': id,
        'deleted_at': now.millisecondsSinceEpoch,
      });
    });

    test('непознато дете е грешка и нищо не се трие', () async {
      await expectLater(
        children.deleteForever('няма'),
        throwsA(isA<RecordNotFoundException>()),
      );
      expect(await children.watchAll().first, hasLength(1));
    });
  });

  test('контактите, забраните и „не се спира внезапно“', () async {
    final before = (await children.byId(childId))!;
    expect(before.contactList, isEmpty);
    expect(before.doNotGive, isNull);
    const contacts = [
      EmergencyContact(name: 'Първи', phone: '+000 1'),
      EmergencyContact(name: 'Втори "две"', phone: '002'),
    ];
    await children.patch(
      childId,
      ChildrenCompanion(
        contactList: const Value(contacts),
        doNotGive: const Value('нещо'),
        doctorPlanChangedOn: Value(day),
      ),
    );
    final child = (await children.byId(childId))!;
    expect(child.contactList, contacts);
    expect((child.doNotGive, child.doctorPlanChangedOn), ('нещо', day));
    await fill(childId);
    final items = PlanItemsRepository(db, stamp);
    final item = (await items.forChild(childId)).single;
    expect(item.doNotStopAbruptly, isFalse);
    await items.patch(
      item.id,
      const PlanItemsCompanion(doNotStopAbruptly: Value(true)),
    );
    expect((await items.byId(item.id))!.doNotStopAbruptly, isTrue);
  });

  group('приеми през деня', () {
    const morning = ClockTime(8, 0);
    const noon = ClockTime(13, 0);
    const night = ClockTime(20, 30);

    Future<PlanItem> addItem({
      Map<ClockTime, String>? amounts,
      Set<int>? weekdays,
    }) async {
      final items = PlanItemsRepository(db, stamp);
      final id = await items.add(
        PlanItemsCompanion(
          childId: Value(childId),
          role: const Value(PlanRole.ongoing),
          category: const Value(PlanCategory.other),
          name: const Value('Примерен продукт'),
          amount: const Value('1'),
          times: const Value([morning, noon, night]),
          amountsByTime: Value(amounts),
          weekdays: Value(weekdays),
          reminder: const Value(false),
          startedOn: Value(day),
        ),
      );
      return (await items.byId(id))!;
    }

    test('три приема с различни количества, всеки отбелязан отделно', () async {
      final item = await addItem(
        amounts: {night: '3', morning: '2', noon: '1/2'},
      );
      expect(
        [for (final time in item.times) item.amountAt(time)],
        ['2', '1/2', '3'],
      );
      final intakes = IntakesRepository(db, stamp);
      await intakes.mark(item, day, morning, IntakeStatus.given);
      await intakes.mark(item, day, noon, IntakeStatus.missed);
      await intakes.mark(item, day, night, IntakeStatus.given);
      final marked = await intakes.watchDay(childId, day).first;
      expect(marked, hasLength(3));
      final counts = countDoses(marked, item.id, [
        day,
      ], dueAt: (_) => item.times);
      expect((counts.given, counts.missed, counts.due), (2, 1, 3));
      expect(countMissedDays(marked, [day]), (missed: 1, marked: 1));
    });

    test('отметката пази дозата и след промяна на плана', () async {
      final item = await addItem(
        amounts: {morning: '2', noon: '1', night: '3'},
      );
      final items = PlanItemsRepository(db, stamp);
      final intakes = IntakesRepository(db, stamp);
      await items.patch(
        item.id,
        const PlanItemsCompanion(
          unit: Value(DoseUnit.ml),
          concentration: Value('5 mg/ml'),
        ),
      );
      final before = (await items.byId(item.id))!;
      await intakes.mark(before, day, morning, IntakeStatus.given);
      await items.patch(
        item.id,
        const PlanItemsCompanion(
          amount: Value('9'),
          amountsByTime: Value(null),
          concentration: Value('10 mg/ml'),
        ),
      );
      final after = (await items.byId(item.id))!;
      // Нов отговор за същия прием не сменя записаното.
      await intakes.mark(after, day, morning, IntakeStatus.partly);
      await intakes.mark(after, day, noon, IntakeStatus.given);
      final marked = {
        for (final intake in await intakes.watchDay(childId, day).first)
          intake.plannedTime: intake,
      };
      expect(marked[morning]!.status, IntakeStatus.partly);
      expect(
        [marked[morning]!.doseAmount, marked[morning]!.doseConcentration],
        ['2', '5 mg/ml'],
      );
      expect(marked[morning]!.doseUnit, DoseUnit.ml);
      expect(
        [marked[noon]!.doseAmount, marked[noon]!.doseConcentration],
        ['9', '10 mg/ml'],
      );
    });

    test('капките в 1 ml са част от дозата само при мярка капки', () async {
      final item = await addItem();
      final items = PlanItemsRepository(db, stamp);
      final intakes = IntakesRepository(db, stamp);
      Future<Intake> markAt(ClockTime time) async {
        await intakes.mark(
          (await items.byId(item.id))!,
          day,
          time,
          IntakeStatus.given,
        );
        return (await intakes.watchDay(childId, day).first).singleWhere(
          (intake) => intake.plannedTime == time,
        );
      }

      await items.patch(
        item.id,
        const PlanItemsCompanion(
          unit: Value(DoseUnit.drops),
          dropsPerMl: Value(20),
        ),
      );
      final first = await markAt(morning);
      expect(first.dose.dropsPerMl, 20);
      await items.patch(
        item.id,
        const PlanItemsCompanion(dropsPerMl: Value(30)),
      );
      expect((await markAt(morning)).doseDropsPerMl, 20);
      expect((await markAt(noon)).doseDropsPerMl, 30);
      await items.patch(
        item.id,
        const PlanItemsCompanion(unit: Value(DoseUnit.ml)),
      );
      expect((await markAt(night)).doseDropsPerMl, isNull);
      await intakes.amend(
        first.id,
        const IntakesCompanion(doseDropsPerMl: Value(25)),
      );
      expect((await intakes.byId(first.id))!.doseDropsPerMl, 25);
    });

    test('дадената помощ пази дозата и след промяна на плана', () async {
      final item = await addItem();
      final items = PlanItemsRepository(db, stamp);
      await items.patch(
        item.id,
        const PlanItemsCompanion(
          unit: Value(DoseUnit.drops),
          dropsPerMl: Value(20),
        ),
      );
      final episodes = EpisodesRepository(db, stamp);
      final at = DateTime.utc(2026, 3, 4, 10);
      final episode = await episodes.add(
        EpisodesCompanion(
          childId: Value(childId),
          startedAt: Value(at),
          startPrecision: const Value(StartPrecision.seen),
          type: const Value(EpisodeType.other),
          startedAtOffset: const Value(120),
        ),
      );
      final id = await episodes.aid.add(
        AidGivenTableCompanion(
          childId: Value(childId),
          episodeId: Value(episode),
          planItemId: Value(item.id),
          givenAt: Value(at),
          givenAtOffset: const Value(120),
        ),
      );
      await items.patch(item.id, const PlanItemsCompanion(amount: Value('9')));
      final given = (await episodes.aid.byId(id))!;
      expect(given.doseAmount, '1');
      expect(given.doseDropsPerMl, 20);
      expect(given.actualAmount, isNull);
      expect(
        (given.productName, given.productCategory),
        ('Примерен продукт', PlanCategory.other),
      );
      final told = await episodes.aid.add(
        AidGivenTableCompanion(
          childId: Value(childId),
          episodeId: Value(episode),
          planItemId: Value(item.id),
          givenAt: Value(at),
          givenAtOffset: const Value(120),
          doseAmount: const Value('4'),
          productName: const Value('Друго име'),
        ),
      );
      final kept = (await episodes.aid.byId(told))!;
      expect((kept.doseAmount, kept.productName), ('4', 'Друго име'));
    });

    test('без отделни количества общото важи за всички часове', () async {
      final item = await addItem();
      expect(item.amountsByTime, isNull);
      expect(item.amountAt(noon), '1');
      expect(item.amountAt(null), '1');
    });

    test('количествата съвпадат с часовете, иначе нищо не се пази', () async {
      final mismatch = throwsA(isA<PlanTimesMismatchException>());
      await expectLater(addItem(amounts: {morning: '2'}), mismatch);
      final items = PlanItemsRepository(db, stamp);
      expect(await items.forChild(childId), isEmpty);
      final item = await addItem(
        amounts: {morning: '1', noon: '1', night: '1'},
      );
      await expectLater(
        items.patch(item.id, const PlanItemsCompanion(times: Value([morning]))),
        mismatch,
      );
      expect((await items.byId(item.id))!.times, hasLength(3));
      await items.patch(
        item.id,
        PlanItemsCompanion(
          times: const Value([morning]),
          amountsByTime: Value({morning: '4'}),
        ),
      );
      expect((await items.byId(item.id))!.amountAt(morning), '4');
    });

    test('избрани дни: дължи се само в тях и в срока', () async {
      // 01.12.2026 е вторник.
      final item = await addItem(weekdays: {5, 1, 3});
      final due = daysBetween(
        Day(2026, 11, 29),
        Day(2026, 12, 7),
      ).where(item.isDueOn);
      expect(due.map((d) => d.day), [2, 4, 7]);
      expect(item.isActiveOn(day), isTrue);
      final daily = await addItem(weekdays: const {});
      expect(daily.isDueOn(day), isTrue);
      expect(() => addItem(weekdays: {8}), throwsA(isA<FormatException>()));
    });

    test('недължим ден се брои само ако има отбелязан прием', () async {
      final item = await addItem(weekdays: {3});
      final intakes = IntakesRepository(db, stamp);
      final week = daysBetween(day, day.addDays(6));
      final wednesday = day.addDays(1);
      await intakes.mark(item, wednesday, morning, IntakeStatus.given);
      Iterable<ClockTime?> dueAt(Day day) =>
          item.isDueOn(day) ? item.times : const [];
      final first = countDoses(
        await intakes.forChild(childId),
        item.id,
        week,
        dueAt: dueAt,
      );
      expect((first.given, first.offPlan), (1, 0));
      expect(item.isDueOn(day), isFalse);
      await intakes.mark(item, day, morning, IntakeStatus.missed);
      final all = await intakes.forChild(childId);
      final second = countDoses(all, item.id, week, dueAt: dueAt);
      expect((second.given, second.missed, second.offPlan), (1, 0, 1));
      expect(countMissedDays(all, week).missed, 1);
    });

    test('смяната на дните остава в историята на лечението', () async {
      final item = await addItem(weekdays: {1});
      final items = PlanItemsRepository(db, stamp);
      await items.change(
        item,
        const PlanItemsCompanion(weekdays: Value({6, 2})),
        type: PlanChangeType.daysChanged,
        changedOn: day,
        before: '1',
        after: '2,6',
      );
      expect((await items.byId(item.id))!.weekdays, {2, 6});
      final change = (await PlanChangesRepository(db, stamp).forChild(childId))
          .single;
      expect(change.type, PlanChangeType.daysChanged);
      expect((await items.history(item.id)).single.before, {'weekdays': '[1]'});
    });
  });

  test('приблизителното време се казва, но не сменя часовете', () async {
    final context = RuleContext(zone: zone, now: DateTime.utc(2026, 12, 22));
    final end = at('2026-12-01', '11:00');
    Future<Episode> withEnd(EndPrecision? precision) async =>
        (await episodes.byId(
          await episodes.add(
            episodeOf(childId).copyWith(
              endedAt: Value(end.utc),
              endedAtOffset: const Value(120),
              endPrecision: Value(precision),
            ),
          ),
        ))!;
    for (final (precision, approximate) in [
      (null, false),
      (EndPrecision.exact, false),
      (EndPrecision.approximate, true),
      (EndPrecision.unknown, true),
    ]) {
      final episode = await withEnd(precision);
      expect(hasApproximateTime(episode), approximate);
      expect(timeIsApproximate([episode], [day], context), approximate);
      expect(
        timeInEpisodes([episode], day, context).total,
        const Duration(hours: 1),
      );
      expect(timeIsApproximate([episode], [day.addDays(1)], context), isFalse);
      expect(
        timeIsApproximate(
          [episode],
          [day],
          context,
          filter: EpisodeFilter.plegia,
        ),
        isFalse,
      );
    }
  });
}
