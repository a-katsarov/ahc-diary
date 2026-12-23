// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CheckboxListTile;

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'plan_support.dart';

// О1: дозата на помощта при пристъп след промяна или поправка на плана.

final _today = Day(2026, 12, 22);
const _eight = ClockTime(8, 0);

void main() {
  setUpAll(loadAppFonts);

  RecordStamp father() => RecordStamp(
    deviceId: 'other-phone',
    author: 'Татко',
    clock: () => testNow.subtract(const Duration(hours: 1)),
  );

  Future<(TestDiary, PlanItem)> open(
    WidgetTester tester, {
    PlanRole role = PlanRole.duringEpisode,
  }) async {
    final diary = await pumpDiary(
      tester,
      size: const Size(390, 3000),
      children: ['Първо'],
    );
    final item = await diary.addItem(
      PlanItemsCompanion(
        role: Value(role),
        name: const Value('Example'),
        amount: const Value('5'),
        unit: const Value(DoseUnit.ml),
        concentration: const Value('1 mg/ml'),
        times: Value([if (role == PlanRole.ongoing) _eight]),
        startedOn: Value(Day(2026, 12, 1)),
      ),
    );
    return (diary, item);
  }

  AidRepository aidOf(TestDiary diary) =>
      diary.container.read(episodesRepositoryProvider).aid;

  /// Помощ при нов пристъп; [amount] е въведеното от родителя.
  Future<String> give(
    TestDiary diary,
    PlanItem item,
    String day,
    String time, {
    String? amount,
    AidRepository? by,
  }) async {
    final start = at(day, time);
    final episode = await diary.container
        .read(episodesRepositoryProvider)
        .add(
          EpisodesCompanion(
            childId: Value(item.childId),
            startedAt: Value(start.utc),
            startedAtOffset: Value(start.offsetMinutes),
            startPrecision: const Value(StartPrecision.seen),
            type: const Value(EpisodeType.plegia),
            endedAt: Value(start.utc.add(const Duration(minutes: 5))),
          ),
        );
    return (by ?? aidOf(diary)).add(
      AidGivenTableCompanion(
        childId: Value(item.childId),
        episodeId: Value(episode),
        planItemId: Value(item.id),
        actualAmount: Value(amount),
        givenAt: Value(start.utc),
        givenAtOffset: Value(start.offsetMinutes),
      ),
    );
  }

  Future<Map<String, (String?, String?, String?)>> doses(
    TestDiary diary,
  ) async => {
    for (final given in await aidOf(diary).forChild((await diary.child()).id))
      given.id: (
        given.dose.amount,
        given.dose.concentration,
        given.actualAmount,
      ),
  };

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  /// Във формата: нова концентрация или количество, без запис.
  Future<void> edit(
    WidgetTester tester,
    TestDiary diary, {
    String label = 'Strength',
    String text = '2 mg/ml',
  }) async {
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.enterText(fieldOf(label), text);
    await tester.pumpAndSettle();
  }

  Future<void> change(WidgetTester tester, Day from) async {
    await tester.tapOn(find.text('The treatment changed'));
    await tester.setDate('Change applies from', from);
    await tester.tapOn(find.text('Save'));
  }

  const old = '1 mg/ml', now = '2 mg/ml';

  group('стара дата', () {
    late String before, own, his, plain;

    Future<TestDiary> openGiven(WidgetTester tester) async {
      final (diary, item) = await open(tester);
      before = await give(diary, item, '2026-12-05', '10:00', amount: '1 ml');
      own = await give(diary, item, '2026-12-22', '10:00', amount: '1 ml');
      his = await give(
        diary,
        item,
        '2026-12-15',
        '09:00',
        amount: '3 ml',
        by: AidRepository(diary.database, father()),
      );
      plain = await give(diary, item, '2026-12-12', '09:00');
      await edit(tester, diary);
      await change(tester, Day(2026, 12, 10));
      expect(
        find.text(
          'From 10 December 2026 to 22 December 2026 it was given 3 times '
          'during an episode',
        ),
        findsOneWidget,
      );
      expect(find.text('Were they given with 5 ml (2 mg/ml)?'), findsOneWidget);
      expect(
        find.text('The amount you entered does not change.'),
        findsOneWidget,
      );
      return diary;
    }

    Map<String, (String?, String?, String?)> expected(Set<String> fixed) => {
      for (final (id, amount) in [
        (before, '1 ml'),
        (own, '1 ml'),
        (his, '3 ml'),
        (plain, null),
      ])
        id: ('5', fixed.contains(id) ? now : old, amount),
    };

    testWidgets('„да“: картата казва новата концентрация; „Отмени“', (
      tester,
    ) async {
      final diary = await openGiven(tester);
      await tap(tester, 'Yes, all with the new one');
      expect(await doses(diary), expected({own, his, plain}));
      // Подписът на другия родител остава, а поправката личи в историята.
      final given = (await aidOf(diary).byId(his))!;
      expect((given.author, given.deviceId), ('Татко', 'other-phone'));
      final log = (await aidOf(diary).history(his)).single;
      expect(log.before, {'dose_concentration': old});
      expect(log.deviceId, isNot('other-phone'));

      await tap(tester, 'Undo');
      expect(await doses(diary), expected({}));
      expect(await aidOf(diary).history(his), hasLength(2));
    });

    testWidgets('„да“ и „не“ в картата', (tester) async {
      final diary = await openGiven(tester);
      await tap(tester, 'Yes, all with the new one');
      await diary.push(EmergencyRoutes.card);
      expect(
        find.text('Example, 1 ml (2 mg/ml), 22 December 2026 at 10:00'),
        findsOneWidget,
      );
    });

    testWidgets('„не“: даденото остава', (tester) async {
      final diary = await openGiven(tester);
      await tap(tester, 'No, with the old one');
      expect(await doses(diary), expected({}));
      expect((await diary.child()).id, isNotEmpty);
      await diary.push(EmergencyRoutes.card);
      expect(
        find.text('Example, 1 ml (1 mg/ml), 22 December 2026 at 10:00'),
        findsOneWidget,
      );
      expect(find.text('Strength: 2 mg/ml'), findsOneWidget);
    });

    testWidgets('„не всички“: избира се кои', (tester) async {
      final diary = await openGiven(tester);
      await tap(tester, 'Not all');
      expect(
        find.text('Which were given with 5 ml (2 mg/ml)?'),
        findsOneWidget,
      );
      expect(find.byType(CheckboxListTile), findsNWidgets(3));
      await tap(tester, '22 December 2026 at 10:00');
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
      expect(await doses(diary), expected({own}));
    });

    testWidgets('„отказ“ и при избора: нищо не се записва', (tester) async {
      final diary = await openGiven(tester);
      await tap(tester, 'Not all');
      await tap(tester, 'Cancel');
      expect(await doses(diary), expected({}));
      expect(
        (await diary.items.forChild((await diary.child()).id))
            .single
            .concentration,
        old,
      );
    });
  });

  testWidgets('от днес, а днес вече е дадено: пита се само концентрацията', (
    tester,
  ) async {
    final (diary, item) = await open(tester);
    final id = await give(diary, item, '2026-12-22', '10:00', amount: '1 ml');
    await edit(tester, diary);
    await change(tester, _today);
    expect(
      find.text('It was already given once during an episode today'),
      findsOneWidget,
    );
    expect(find.text('Recorded with: 1 mg/ml.'), findsOneWidget);
    await tap(tester, 'Yes, all with the new one');
    expect(await doses(diary), {id: ('5', now, '1 ml')});
  });

  testWidgets('само ново количество не пита за въведено количество', (
    tester,
  ) async {
    final (diary, item) = await open(tester);
    final id = await give(diary, item, '2026-12-22', '10:00', amount: '1 ml');
    await edit(tester, diary, label: 'Amount per dose', text: '9');
    await change(tester, _today);
    expect(find.textContaining('Were they given'), findsNothing);
    expect(await doses(diary), {id: ('5', old, '1 ml')});
    expect((await diary.items.byId(item.id))!.amount, '9');
  });

  for (final yes in [true, false]) {
    testWidgets('поправка на грешка: ${yes ? 'да' : 'не'}, и „Отмени“', (
      tester,
    ) async {
      final (diary, item) = await open(tester);
      final id = await give(diary, item, '2026-12-22', '10:00', amount: '1 ml');
      await edit(tester, diary);
      await tester.tapOn(find.text('I am fixing a typing mistake'));
      await tester.tapOn(find.text('Save'));
      expect(
        find.text(
          'Aid during an episode is recorded once with the old dose or '
          'strength',
        ),
        findsOneWidget,
      );
      await tap(tester, yes ? 'Correct those too' : 'Leave them as recorded');
      expect(await doses(diary), {id: ('5', yes ? now : old, '1 ml')});
      expect((await diary.items.byId(item.id))!.concentration, now);
      await tap(tester, 'Undo');
      expect(await doses(diary), {id: ('5', old, '1 ml')});
      expect((await diary.items.byId(item.id))!.concentration, old);
    });
  }

  group('приеми', () {
    IntakesRepository own(TestDiary diary) =>
        diary.container.read(intakesRepositoryProvider);

    testWidgets('поправената чужда отметка оставя ред в историята', (
      tester,
    ) async {
      final (diary, item) = await open(tester, role: PlanRole.ongoing);
      await IntakesRepository(
        diary.database,
        father(),
      ).mark(item, _today, _eight, IntakeStatus.given);
      final before = (await own(diary).forChild(item.childId)).single;
      await edit(tester, diary);
      await tester.tapOn(find.text('I am fixing a typing mistake'));
      await tester.tapOn(find.text('Save'));
      await tap(tester, 'Correct those too');
      final after = (await own(diary).byId(before.id))!;
      expect(after.dose.concentration, now);
      expect((after.author, after.deviceId), ('Татко', 'other-phone'));
      expect(after.revision, before.revision + 1);
      final log = (await own(diary).history(before.id)).single;
      expect(log.before, {'dose_concentration': old});
      expect(log.author, isNot('Татко'));
      // Истинският час на поправката, а не часът на отметката.
      expect(log.changedAt.difference(testNow).inSeconds, 0);
      await tap(tester, 'Undo');
      expect((await own(diary).byId(before.id))!.dose.concentration, old);
      expect(await own(diary).history(before.id), hasLength(2));
    });

    for (final (label, text, asks) in [
      ('Strength', now, true),
      ('Amount per dose', '9', false),
    ]) {
      testWidgets('поправка при въведено количество: $label', (tester) async {
        final (diary, item) = await open(tester, role: PlanRole.ongoing);
        await own(
          diary,
        ).mark(item, _today, _eight, IntakeStatus.given, actualAmount: '1 ml');
        Future<(String?, String?, String?)> mark() async {
          final mark = (await own(diary).forChild(item.childId)).single;
          return (mark.actualAmount, mark.dose.amount, mark.dose.concentration);
        }

        await edit(tester, diary, label: label, text: text);
        await tester.tapOn(find.text('I am fixing a typing mistake'));
        await tester.tapOn(find.text('Save'));
        expect(
          find.text('Correct those too'),
          asks ? findsOneWidget : findsNothing,
        );
        if (asks) await tap(tester, 'Correct those too');
        expect(await mark(), ('1 ml', '5', asks ? now : old));
        await tap(tester, 'Undo');
        expect(await mark(), ('1 ml', '5', old));
      });
    }

    for (final role in PlanRole.values) {
      testWidgets('поправка на спрян продукт пита: ${role.name}', (
        tester,
      ) async {
        final (diary, item) = await open(tester, role: role);
        final ongoing = role == PlanRole.ongoing;
        if (ongoing) {
          await own(diary)
              .mark(item, Day(2026, 12, 15), _eight, IntakeStatus.given);
        } else {
          await give(diary, item, '2026-12-15', '10:00', amount: '1 ml');
        }
        await diary.items.patch(
          item.id,
          PlanItemsCompanion(endedOn: Value(Day(2026, 12, 20))),
        );
        Future<String?> strength() async => ongoing
            ? (await own(diary).forChild(item.childId))
                  .single
                  .dose
                  .concentration
            : (await aidOf(diary).forChild(item.childId))
                  .single
                  .dose
                  .concentration;
        await tester.pumpAndSettle();
        await edit(tester, diary);
        await tester.tapOn(find.text('Save'));
        await tap(tester, 'Correct those too');
        expect(await strength(), now);
        await tap(tester, 'Undo');
        expect(await strength(), old);
      });
    }

    testWidgets('известният час се вижда и когато последният е без час', (
      tester,
    ) async {
      final (diary, item) = await open(tester, role: PlanRole.ongoing);
      await IntakesRepository(diary.database, father()).mark(
        item,
        _today,
        _eight,
        IntakeStatus.given,
        takenAt: at('2026-12-22', '08:05'),
      );
      await own(diary).mark(item, _today, _eight, IntakeStatus.given);
      await diary.push(EmergencyRoutes.card);
      expect(find.textContaining('at 08:05'), findsOneWidget);
      expect(find.textContaining('marked by two people'), findsNothing);
    });

    testWidgets('две „пропуснато“ с различна доза са без бележка', (
      tester,
    ) async {
      final (diary, item) = await open(tester, role: PlanRole.ongoing);
      await IntakesRepository(
        diary.database,
        father(),
      ).mark(item, _today, _eight, IntakeStatus.missed);
      await diary.items.patch(
        item.id,
        const PlanItemsCompanion(amount: Value('9')),
      );
      await own(diary).mark(
        (await diary.items.byId(item.id))!,
        _today,
        _eight,
        IntakeStatus.missed,
      );
      await diary.go(TodayRoutes.today);
      expect(find.text('Example'), findsWidgets);
      expect(find.textContaining('5 ml'), findsNothing);
    });

    testWidgets('нов час от стара дата: без „от утре“, отметките се местят', (
      tester,
    ) async {
      final (diary, item) = await open(tester, role: PlanRole.ongoing);
      await own(diary).mark(item, _today, _eight, IntakeStatus.given);
      await diary.go(TreatmentRoutes.treatment);
      await tester.tapOn(find.text('Example'));
      await tester.setTime('Time', const ClockTime(9, 0));
      await change(tester, Day(2026, 12, 10));
      expect(find.textContaining('From 23 December'), findsNothing);
      expect(
        (await own(diary).forChild(item.childId)).single.plannedTime,
        const ClockTime(9, 0),
      );
    });

    testWidgets('„беше“ в спирането следва махнатата промяна', (tester) async {
      final (diary, item) = await open(tester, role: PlanRole.ongoing);
      await edit(tester, diary, label: 'Amount per dose', text: '9');
      await change(tester, Day(2026, 12, 23));
      final changes = diary.container.read(planChangesRepositoryProvider);
      await diary.items.patch(
        item.id,
        PlanItemsCompanion(endedOn: Value(Day(2026, 12, 30))),
      );
      await changes.add(
        PlanChangesCompanion(
          childId: Value(item.childId),
          planItemId: Value(item.id),
          changedOn: Value(Day(2026, 12, 30)),
          type: const Value(PlanChangeType.stopped),
          before: const Value('9 ml, 08:00'),
        ),
      );
      await tester.pumpAndSettle();
      Future<String?> was() async =>
          (await changes.forChild(item.childId))
              .singleWhere((c) => c.type == PlanChangeType.stopped)
              .before;
      await tester.tapOn(find.text('Example'));
      await tester.tapOn(find.text('Remove the planned change'));
      await tester.tap(find.text('Remove the planned change').last);
      await tester.pumpAndSettle();
      expect(await was(), '5 ml, 08:00');
      await tap(tester, 'Undo');
      expect(await was(), '9 ml, 08:00');
    });
  });
}
