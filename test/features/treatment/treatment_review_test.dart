// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'plan_support.dart';

// Находките от независимия преглед на етап C, по една.

final _today = Day(2026, 12, 22);
const _eight = ClockTime(8, 0);
const _nine = ClockTime(9, 0);

PlanItemsCompanion _example({List<ClockTime> times = const [_eight]}) =>
    PlanItemsCompanion(
      name: const Value('Example'),
      amount: const Value('3'),
      unit: const Value(DoseUnit.ml),
      times: Value(times),
      reminder: const Value(true),
      startedOn: Value(Day(2026, 12, 1)),
    );

void main() {
  setUpAll(loadAppFonts);

  Future<List<Intake>> intakes(TestDiary diary) async => diary.container
      .read(intakesRepositoryProvider)
      .forChild((await diary.child()).id);

  Future<List<PlanChange>> changes(TestDiary diary) async => diary.container
      .read(planChangesRepositoryProvider)
      .forChild((await diary.child()).id);

  group('1. нов час при вече отбелязан прием', () {
    Future<(TestDiary, PlanItem)> open(WidgetTester tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final item = await diary.addItem(_example());
      final repository = diary.container.read(intakesRepositoryProvider);
      for (final day in [21, 22]) {
        await repository.mark(
          item,
          Day(2026, 12, day),
          _eight,
          IntakeStatus.given,
        );
      }
      await diary.go(TreatmentRoutes.treatment);
      await tester.tapOn(find.text('Example'));
      await tester.setTime('Time', _nine);
      return (diary, item);
    }

    /// Какво се дължи и не е отбелязано: по това се напомня.
    Future<List<ClockTime>> pending(
      TestDiary diary,
      PlanItem item,
      Day day,
    ) async {
      final fresh = (await diary.items.byId(item.id))!;
      final marks = await intakes(diary);
      return [
        for (final time in dueTimesOn(fresh, await changes(diary), day))
          if (!marks.any((i) => i.day == day && i.plannedTime == time)) time,
      ];
    }

    testWidgets('поправка: отметките отиват в новия час', (tester) async {
      final (diary, item) = await open(tester);
      await tester.tapOn(find.text('I am fixing a typing mistake'));
      await tester.tapOn(find.text('Save'));
      expect({for (final i in await intakes(diary)) i.plannedTime}, {_nine});
      expect(await pending(diary, item, _today), isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect({for (final i in await intakes(diary)) i.plannedTime}, {_eight});
    });

    testWidgets('промяна от днес: по подразбиране важи от утре', (
      tester,
    ) async {
      final (diary, item) = await open(tester);
      await tester.tapOn(find.text('The treatment changed'));
      await tester.setDate('Change applies from', _today);
      await tester.tapOn(find.text('Save'));
      expect(
        find.text('A dose is already marked on 22 December 2026'),
        findsOneWidget,
      );
      await tester.tap(find.text('From 23 December 2026'));
      await tester.pumpAndSettle();
      expect((await changes(diary)).last.changedOn, Day(2026, 12, 23));
      expect({for (final i in await intakes(diary)) i.plannedTime}, {_eight});
      expect(await pending(diary, item, _today), isEmpty);
      expect(await pending(diary, item, Day(2026, 12, 23)), [_nine]);
      expect(
        find.textContaining('from 23 December 2026: 3 ml, 09:00'),
        findsOneWidget,
      );
      await diary.push(TreatmentRoutes.intakes());
      expect(noRecord, findsNothing);
    });

    testWidgets('при избор на по-ранната дата даденото се мести', (
      tester,
    ) async {
      final (diary, item) = await open(tester);
      await tester.tapOn(find.text('The treatment changed'));
      await tester.setDate('Change applies from', _today);
      await tester.tapOn(find.text('Save'));
      await tester.tap(find.text('From 22 December 2026'));
      await tester.pumpAndSettle();
      expect(
        {for (final i in await intakes(diary)) (i.day.day, i.plannedTime)},
        {(21, _eight), (22, _nine)},
      );
      expect(await pending(diary, item, _today), isEmpty);
    });
  });

  testWidgets('4. насрочено спиране не пренаписва миналото', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(_example());
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.setDate('First day without it', Day(2026, 12, 30));
    await tester.tapOn(find.text('Stopped from this date'));
    expect(find.textContaining('stops on 30 December 2026'), findsOneWidget);

    await tester.tapOn(find.text('Example'));
    expect(
      find.textContaining('stops on 30 December', findRichText: true),
      findsOneWidget,
    );
    await tester.enterText(fieldOf('Amount per dose'), '4');
    await tester.pumpAndSettle();
    await tester.tapOn(find.text('The treatment changed'));
    await tester.setDate('Change applies from', _today);
    await tester.tapOn(find.text('Save'));
    final history = await changes(diary);
    expect(
      [for (final c in history) (c.type, c.before)],
      [
        (PlanChangeType.doseChanged, '3 ml, 08:00'),
        (PlanChangeType.stopped, '4 ml, 08:00'),
      ],
    );
    final fresh = (await diary.items.byId(item.id))!;
    expect(fresh.endedOn, Day(2026, 12, 30));
    await diary.push(TreatmentRoutes.intakes(Day(2026, 12, 20)));
    expect(find.textContaining('3 ml'), findsOneWidget);
  });

  group('5. прием след полунощ', () {
    // 00:30 на 23.12 по софийско време.
    DateTime night() => DateTime.utc(2026, 12, 22, 22, 30);

    testWidgets('реалният час е на следващия ден', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо'], clock: night);
      await diary.addItem(_example(times: const [ClockTime(23, 30)]));
      await diary.go(TodayRoutes.today);
      await tester.tapOn(find.text('Yesterday evening: 1 dose without a mark'));
      expect(find.text('22 December 2026'), findsOneWidget);
      await tester.tapOn(find.text('Example'));
      await tester.tapOn(find.text('Given').last);
      await tester.setTime('Actual time, optional', const ClockTime(0, 20));
      expect(find.text('Same day, 22.12'), findsOneWidget);
      await tester.tapOn(find.text('Next day, 23.12'));
      await tester.tapOn(find.text('Save'));
      final saved = (await intakes(diary)).single;
      expect(saved.day, _today);
      expect(saved.takenAt, at('2026-12-23', '00:20').utc);
      expect(find.textContaining('at 23.12, 00:20'), findsOneWidget);
    });
  });

  test('6. и 7. количеството следва езика, непознатото е дословно', () {
    final bg = lookupAppLocalizations(const Locale('bg'));
    final en = lookupAppLocalizations(const Locale('en'));
    for (final (stored, bulgarian, english) in [
      ('2,5 капки', '2,5 капки', '2.5 drops'),
      ('2.5 drops', '2,5 капки', '2.5 drops'),
      ('1,5 л/мин, 15 мин', '1,5 л/мин, 15 мин', '1.5 L/min, 15 min'),
      ('1 + 0,5 табл.', '1 + 0,5 табл.', '1 + 0.5 tabs.'),
      ('10–15 ml', '10–15 ml', '10–15 ml'),
      ('2,5 лъжички', '2,5 лъжички', '2.5 лъжички'),
      ('половин ампула', 'половин ампула', 'половин ампула'),
    ]) {
      expect(bg.amountText(stored), bulgarian);
      expect(en.amountText(stored), english);
    }
    // В историята числото остава, както е въведено.
    expect(en.draftSchedule(planDraft(amount: '2,5')), '2,5 ml');
  });

  testWidgets('8. започва отново: прекъсването остава', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(
      _example().copyWith(endedOn: Value(Day(2026, 12, 10))),
    );
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('Start again from this date'));
    expect(await diary.items.forChild(item.childId), hasLength(1));
    await tester.setDate('Starts again from', Day(2026, 12, 20));
    await tester.tapOn(find.text('Start again from this date'));
    final items = await diary.items.forChild(item.childId);
    expect(items, hasLength(2));
    bool given(int day) =>
        items.any((item) => item.isActiveOn(Day(2026, 12, day)));
    expect(
      [
        for (final day in [9, 10, 19, 20]) given(day),
      ],
      [true, false, false, true],
    );
    expect(items.last.amount, '3');
  });

  testWidgets('9. отбелязано от двама: два часа и точна отмяна', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(_example());
    final repository = diary.container.read(intakesRepositoryProvider);
    for (final (status, time) in [
      (IntakeStatus.given, '08:05'),
      (IntakeStatus.missed, '08:20'),
    ]) {
      final moment = at('2026-12-22', time);
      await repository.add(
        IntakesCompanion(
          childId: Value(item.childId),
          planItemId: Value(item.id),
          day: Value(_today),
          plannedTime: const Value(_eight),
          status: Value(status),
          takenAt: Value(moment.utc),
          takenAtOffset: Value(moment.offsetMinutes),
        ),
      );
    }
    Future<Set<Object?>> state() async => {
      for (final i in await intakes(diary)) (i.id, i.status, i.takenAt),
    };
    final before = await state();
    await diary.push(TreatmentRoutes.intakes());
    expect(
      find.textContaining(
        RegExp('marked by two people: Given 08:05.*; Missed 08:20'),
      ),
      findsOneWidget,
    );
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('Remove the mark'));
    expect(await intakes(diary), isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await state(), before);
  });

  testWidgets('отметка само от другия родител: казва се чия е', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(_example());
    final other = IntakesRepository(
      diary.database,
      RecordStamp(
        deviceId: 'other-phone',
        author: 'Татко',
        clock: () => testNow,
      ),
    );
    await other.mark(item, _today, _eight, IntakeStatus.given);
    await diary.push(TreatmentRoutes.intakes());
    await tester.tapOn(find.text('Example'));
    expect(find.textContaining('Marked by Татко.'), findsOneWidget);
    expect(find.text('Remove the mark'), findsNothing);
  });

  testWidgets('11. „не се спира внезапно“ се отбелязва във формата', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(_example());
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('The doctor said not to stop it suddenly'));
    await tester.tapOn(find.text('Save'));
    expect((await diary.items.byId(item.id))!.doNotStopAbruptly, isTrue);
    expect(await changes(diary), isEmpty);
  });

  test('15. обхват „10–15“ се приема, и с интервали', () {
    for (final text in ['10–15', '10-15', '10 – 15', '2,5 - 5']) {
      expect(isNumber(tidyNumber(text)), isTrue, reason: text);
    }
    expect(tidyNumber('10 – 15'), '10–15');
    expect(isNumber('10–'), isFalse);
    expect(splitAmount('10–15 spoons'), (number: '10–15', unit: 'spoons'));
  });

  testWidgets('17. и 19. мярката от плана и името в съобщението', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.addItem(_example());
    await diary.push(TreatmentRoutes.intakes());
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('Partly'));
    expect(find.text('ml'), findsOneWidget);
    await tester.enterText(fieldOf('Amount actually given, optional'), '1,5');
    await tester.tapOn(find.text('Save'));
    expect((await intakes(diary)).single.actualAmount, '1,5 ml');
    expect(find.text('Saved: Example, 08:00, partly.'), findsOneWidget);
    expect(find.textContaining('1.5 ml'), findsOneWidget);
  });

  testWidgets('18. за час, който не е дошъл, първо се пита', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.addItem(_example(times: const [ClockTime(20, 0)]));
    await diary.push(TreatmentRoutes.intakes());
    await tester.tapOn(find.text('Given'));
    expect(find.text('20:00 has not come yet'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await intakes(diary), isEmpty);
    await tester.tapOn(find.text('Given'));
    await tester.tap(find.text('Mark it'));
    await tester.pumpAndSettle();
    expect((await intakes(diary)).single.status, IntakeStatus.given);
  });

  group('неуспешен запис', () {
    const failed = 'This could not be saved. Please try again.';

    testWidgets('формата остава отворена с въведеното', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final item = await diary.addItem(_example());
      await diary.go(TreatmentRoutes.treatment);
      await tester.tapOn(find.text('Example'));
      await tester.enterText(fieldOf('Amount per dose'), '4');
      await tester.pumpAndSettle();
      await tester.tapOn(find.text('The treatment changed'));
      await tester.setDate('Change applies from', _today);
      // Историята отказва: и продуктът не бива да се промени.
      await diary.failWrites('plan_changes');
      await tester.tapOn(find.text('Save'));
      expect(find.text(failed), findsOneWidget);
      expect(find.text('4'), findsWidgets);
      expect((await diary.items.byId(item.id))!.amount, '3');
    });

    testWidgets('приемът остава „няма запис“', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      await diary.addItem(_example());
      await diary.push(TreatmentRoutes.intakes());
      await diary.failWrites('intakes');
      await tester.tapOn(find.text('Given'));
      expect(find.text(failed), findsOneWidget);
      expect(noRecord, findsOneWidget);
      await tester.tapOn(find.text('Example'));
      await tester.tapOn(find.text('Missed').last);
      await tester.tapOn(find.text('Save'));
      expect(find.text(failed), findsOneWidget);
      expect(await intakes(diary), isEmpty);
    });
  });
}
