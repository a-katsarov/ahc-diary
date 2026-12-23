// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/days_repository.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/records.dart' show at;

void main() {
  late AppDatabase db;
  late DateTime now;
  late RecordStamp stamp;
  late ChildrenRepository children;
  late EpisodesRepository episodes;
  late String childId;

  Future<String> addChild(String name) => children.add(
    ChildrenCompanion(
      name: Value(name),
      birthDate: Value(Day(2020, 5, 4)),
      avatarColor: const Value(0),
    ),
  );

  Future<Episode> addEpisode() async {
    final start = at('2026-12-01', '10:00');
    final id = await episodes.add(
      EpisodesCompanion(
        childId: Value(childId),
        startedAt: Value(start.utc),
        startedAtOffset: Value(start.offsetMinutes),
        startPrecision: const Value(StartPrecision.seen),
        type: const Value(EpisodeType.mixed),
      ),
    );
    return (await episodes.byId(id))!;
  }

  Future<PlanItem> addPlanItem() async {
    final items = PlanItemsRepository(db, stamp);
    final id = await items.add(
      PlanItemsCompanion(
        childId: Value(childId),
        role: const Value(PlanRole.ongoing),
        category: const Value(PlanCategory.other),
        name: const Value('Примерен продукт'),
        times: const Value([ClockTime(8, 0), ClockTime(20, 0)]),
        reminder: const Value(false),
        startedOn: Value(Day(2026, 12, 1)),
      ),
    );
    return (await items.byId(id))!;
  }

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 1, 9);
    stamp = RecordStamp(deviceId: 'phone', author: 'родител', clock: () => now);
    children = ChildrenRepository(db, stamp);
    episodes = EpisodesRepository(db, stamp);
    childId = await addChild('Първо');
  });
  tearDown(() => db.close());

  test('новият запис получава общите полета', () async {
    final child = (await children.byId(childId))!;
    expect(child.id[14], '7', reason: 'UUIDv7');
    expect(child.createdAt, now);
    expect(child.updatedAt, now);
    expect(child.revision, 1);
    expect(child.deviceId, 'phone');
    expect(child.author, 'родител');
    expect(child.isDeleted, isFalse);
    expect(child.birthDate, Day(2020, 5, 4));
  });

  test(
    'промяна: само подадените полета, нова ревизия и по-късен час',
    () async {
      await children.patch(
        childId,
        const ChildrenCompanion(variant: Value('x')),
      );
      final first = (await children.byId(childId))!;
      expect(first.name, 'Първо');
      expect(first.variant, 'x');
      expect(first.revision, 2);
      expect(first.updatedAt.isAfter(first.createdAt), isTrue);
      // Часовникът е върнат назад: часът е верният, а по-нова е ревизията.
      now = now.subtract(const Duration(days: 1));
      await children.patch(
        childId,
        const ChildrenCompanion(variant: Value(null)),
      );
      final second = (await children.byId(childId))!;
      expect(second.variant, isNull);
      expect(second.revision, 3);
      expect(second.updatedAt, now);
    },
  );

  test('екранът не може да подмени общите полета', () async {
    await children.patch(
      childId,
      ChildrenCompanion(
        revision: const Value(99),
        createdAt: Value(DateTime.utc(2000)),
        name: const Value('Ново'),
      ),
    );
    final child = (await children.byId(childId))!;
    expect(child.revision, 2);
    expect(child.createdAt, now);
    expect(child.name, 'Ново');
  });

  test('промяна на липсващ или изтрит запис е грешка', () async {
    const values = ChildrenCompanion(name: Value('Ново'));
    final missing = throwsA(isA<RecordNotFoundException>());
    await expectLater(children.patch('няма', values), missing);
    await children.remove(childId);
    await expectLater(children.patch(childId, values), missing);
  });

  test('изтриването е отметка и се връща', () async {
    await children.remove(childId);
    expect(await children.byId(childId), isNull);
    expect(await children.watchAll().first, isEmpty);
    expect((await children.allWithDeleted()).single.isDeleted, isTrue);
    await children.restore(childId);
    expect((await children.byId(childId))!.name, 'Първо');
  });

  test('чуждо childId се отказва от базата', () async {
    childId = 'няма такова дете';
    await expectLater(addEpisode(), throwsA(isA<Exception>()));
  });

  test('записите на двете деца не се смесват', () async {
    await addEpisode();
    final first = childId;
    childId = await addChild('Второ');
    expect(await episodes.forChild(childId), isEmpty);
    expect(await episodes.forChild(first), hasLength(1));
    expect((await children.watchAll().first).map((c) => c.name), [
      'Първо',
      'Второ',
    ]);
  });

  test('пристъп: времето се връща с отместването си', () async {
    final episode = await addEpisode();
    expect(episode.start, at('2026-12-01', '10:00'));
    expect(episode.isOpen, isTrue);
    expect(await episodes.watchOpen(childId).first, hasLength(1));
    final end = at('2026-12-01', '11:00');
    await episodes.patch(
      episode.id,
      EpisodesCompanion(
        endedAt: Value(end.utc),
        endedAtOffset: Value(end.offsetMinutes),
      ),
    );
    expect(await episodes.watchOpen(childId).first, isEmpty);
    expect((await episodes.byId(episode.id))!.end, end);
  });

  test('потокът съобщава за нов пристъп', () async {
    final counts = episodes
        .watchForChild(childId)
        .map((list) => list.length)
        .take(2);
    final seen = expectLater(counts, emitsInOrder([0, 1]));
    await pumpEventQueue();
    await addEpisode();
    await seen;
  });

  test('частите се подменят без повторения', () async {
    final episode = await addEpisode();
    final parts = episodes.parts;
    await parts.setForEpisode(episode, BodySide.left.limbs);
    await parts.setForEpisode(episode, {BodyPart.leftArm, BodyPart.face});
    expect(await parts.watchForEpisode(episode.id).first, {
      BodyPart.leftArm,
      BodyPart.face,
    });
    expect(await parts.forChild(childId), hasLength(2));
    expect(await parts.allWithDeleted(), hasLength(3));
  });

  test('изтрит пристъп взима със себе си хода и даденото и ги връща', () async {
    final episode = await addEpisode();
    Future<String> addEvent() => episodes.events.add(
      EpisodeEventsCompanion(
        childId: Value(childId),
        episodeId: Value(episode.id),
        happenedAt: Value(now),
        happenedAtOffset: const Value(120),
        type: const Value(EpisodeEventType.fellAsleep),
      ),
    );
    final kept = await addEvent();
    final removedEarlier = await addEvent();
    await episodes.parts.setForEpisode(episode, {BodyPart.face});
    await episodes.aid.add(
      AidGivenTableCompanion(
        childId: Value(childId),
        episodeId: Value(episode.id),
        freeText: const Value('нещо'),
        givenAt: Value(now),
        givenAtOffset: const Value(120),
      ),
    );
    await episodes.events.remove(removedEarlier);
    now = now.add(const Duration(minutes: 5));
    await episodes.remove(episode.id);
    expect(await episodes.forChild(childId), isEmpty);
    expect(await episodes.events.forChild(childId), isEmpty);
    expect(await episodes.parts.forChild(childId), isEmpty);
    expect(await episodes.aid.forChild(childId), isEmpty);

    await episodes.restore(episode.id);
    expect(await episodes.forChild(childId), hasLength(1));
    expect((await episodes.events.forChild(childId)).single.id, kept);
    expect(await episodes.parts.forChild(childId), hasLength(1));
    expect(await episodes.aid.forChild(childId), hasLength(1));
  });

  group('събран пристъп', () {
    late String kept, dropped;
    setUp(() async {
      kept = (await addEpisode()).id;
      dropped = (await addEpisode()).id;
      await episodes.patch(
        dropped,
        EpisodesCompanion(joinedIntoId: Value(kept)),
      );
      await episodes.remove(dropped);
    });

    Future<String?> target() async => (await episodes.allWithDeleted())
        .singleWhere((e) => e.id == dropped)
        .joinedIntoId;

    test('пази с кой е събран, и когато той е изтрит с отметка', () async {
      expect(await target(), kept);
      await episodes.remove(kept);
      expect(await target(), kept);
    });

    test('върнат вече не е събран', () async {
      await episodes.restore(dropped);
      expect(await target(), isNull);
    });

    test('изтриването на детето не среща пречка от връзката', () async {
      await children.deleteForever(childId);
      expect(await episodes.allWithDeleted(), isEmpty);
    });

    test('към непознат пристъп се отказва', () async {
      final other = (await addEpisode()).id;
      await expectLater(
        episodes.patch(
          other,
          const EpisodesCompanion(joinedIntoId: Value('няма')),
        ),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('изтрита средна част на верига', () {
    late String first, second, third;
    Future<String?> linkOf(String id) async =>
        (await episodes.byId(id))!.continuesEpisodeId;
    Future<void> link(String id, String? to) =>
        episodes.patch(id, EpisodesCompanion(continuesEpisodeId: Value(to)));

    setUp(() async {
      first = (await addEpisode()).id;
      second = (await addEpisode()).id;
      third = (await addEpisode()).id;
      await link(second, first);
      await link(third, second);
      now = now.add(const Duration(minutes: 5));
    });

    test('следващата се връзва към предишната, а отмяната я връща', () async {
      await episodes.remove(second);
      expect(await linkOf(third), first);
      now = now.add(const Duration(seconds: 3));
      await episodes.restore(second);
      expect((await linkOf(third), await linkOf(second)), (second, first));
    });

    test('кръг: останалият не сочи към себе си', () async {
      await link(third, null);
      await link(first, second);
      await episodes.remove(second);
      expect(await linkOf(first), isNull);
      await episodes.restore(second);
      // Върнатият пак е продължение, но кръгът не се възстановява.
      expect((await linkOf(first), await linkOf(second)), (null, first));
    });

    test('при изтрита първа част връзката чака отмяната', () async {
      await episodes.remove(first);
      expect((await linkOf(second), await linkOf(third)), (first, second));
      await episodes.restore(first);
      expect(await linkOf(second), first);
    });

    test('избраното от родителя след изтриването не се променя', () async {
      final other = (await addEpisode()).id;
      await episodes.remove(second);
      now = now.add(const Duration(minutes: 1));
      await link(third, other);
      await link(third, first);
      await episodes.restore(second);
      expect(await linkOf(third), first);
      // И другото продължение на същата част си остава нейно.
      await link(other, first);
      await episodes.remove(second);
      await episodes.restore(second);
      expect(await linkOf(other), first);
    });

    test('две изтрити една след друга части се връщат в обратен ред', () async {
      final fourth = (await addEpisode()).id;
      await link(fourth, third);
      now = now.add(const Duration(minutes: 1));
      await episodes.remove(second);
      await episodes.remove(third);
      expect(await linkOf(fourth), first);
      await episodes.restore(third);
      await episodes.restore(second);
      expect(
        (await linkOf(fourth), await linkOf(third), await linkOf(second)),
        (third, second, first),
      );
    });
  });

  test('денят се допълва в един и същи запис', () async {
    final days = DayEntriesRepository(db, stamp);
    final day = Day(2026, 12, 1);
    await days.save(
      childId,
      day,
      const DayEntriesCompanion(episodeStatus: Value(EpisodeDayStatus.none)),
    );
    await days.save(
      childId,
      day,
      const DayEntriesCompanion(sleepHours: Value(9.5)),
    );
    final entry = (await days.forChild(childId)).single;
    expect(entry.episodeStatus, EpisodeDayStatus.none);
    expect(entry.sleepHours, 9.5);
    expect(await days.watchDay(childId, day.addDays(1)).first, isNull);
  });

  test(
    'състояние: „няма“ чисти частите, а изчистване е „няма данни“',
    () async {
      final states = DayStatesRepository(db, stamp);
      final day = Day(2026, 12, 1);
      Future<DayState?> read() =>
          states.watchDay(childId, day, StateKind.weakness).first;
      await states.save(
        childId,
        day,
        StateKind.weakness,
        grade: StateGrade.moderate,
        parts: {BodyPart.leftArm},
        dayParts: {DayPart.morning},
      );
      expect((await read())!.parts, {BodyPart.leftArm});
      await states.save(
        childId,
        day,
        StateKind.weakness,
        grade: StateGrade.none,
        parts: {BodyPart.leftArm},
      );
      expect((await read())!.parts, isEmpty);
      await states.clear(childId, day, StateKind.weakness);
      expect(await read(), isNull);
    },
  );

  test('факторът за деня не се повтаря', () async {
    final exposures = ExposuresRepository(db, stamp);
    final day = Day(2026, 12, 1);
    for (var i = 0; i < 2; i++) {
      await exposures.setFactor(childId, day, 'water', present: true);
    }
    expect(await exposures.watchDay(childId, day).first, hasLength(1));
    await exposures.setFactor(childId, day, 'water', present: false);
    expect(await exposures.watchDay(childId, day).first, isEmpty);
  });

  test('прием: по един за час, а без отметка няма запис', () async {
    final item = await addPlanItem();
    final intakes = IntakesRepository(db, stamp);
    final day = Day(2026, 12, 2);
    await intakes.mark(item, day, item.times.first, IntakeStatus.given);
    await intakes.mark(item, day, item.times.first, IntakeStatus.missed);
    await intakes.mark(item, day, item.times.last, IntakeStatus.given);
    await intakes.mark(item, day, null, IntakeStatus.given);
    final marked = await intakes.watchDay(childId, day).first;
    expect(marked, hasLength(3));
    expect(
      marked.singleWhere((i) => i.plannedTime == item.times.first).status,
      IntakeStatus.missed,
    );
    await intakes.mark(item, day, item.times.first, null);
    expect(await intakes.watchDay(childId, day).first, hasLength(2));
  });

  test('промяна на плана пази историята, или не променя нищо', () async {
    final item = await addPlanItem();
    final items = PlanItemsRepository(db, stamp);
    await items.change(
      item,
      const PlanItemsCompanion(amount: Value('друго')),
      type: PlanChangeType.doseChanged,
      changedOn: Day(2026, 12, 5),
      after: 'друго',
    );
    expect((await items.byId(item.id))!.amount, 'друго');
    final changes = PlanChangesRepository(db, stamp);
    expect((await changes.forChild(childId)).single.after, 'друго');

    await items.remove(item.id);
    await expectLater(
      items.change(
        item,
        const PlanItemsCompanion(amount: Value('трето')),
        type: PlanChangeType.doseChanged,
        changedOn: Day(2026, 12, 6),
      ),
      throwsA(isA<RecordNotFoundException>()),
    );
    expect(await changes.forChild(childId), hasLength(1));
  });

  test('планът важи от началото до деня на спиране', () async {
    final item = await addPlanItem();
    expect(item.isActiveOn(Day(2026, 11, 30)), isFalse);
    expect(item.isActiveOn(Day(2026, 12, 1)), isTrue);
    final items = PlanItemsRepository(db, stamp);
    await items.patch(
      item.id,
      PlanItemsCompanion(endedOn: Value(Day(2026, 12, 10))),
    );
    final stopped = (await items.byId(item.id))!;
    expect(stopped.isActiveOn(Day(2026, 12, 9)), isTrue);
    expect(stopped.isActiveOn(Day(2026, 12, 10)), isFalse);
  });
}
