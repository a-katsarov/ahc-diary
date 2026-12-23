// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/intakes_page.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'plan_support.dart';

// Четвъртият преглед на етап C: С1–С5 и дребните след тях.

final _today = Day(2026, 12, 22);
const _eight = ClockTime(8, 0);

PlanItemsCompanion _example() => PlanItemsCompanion(
  name: const Value('Example'),
  amount: const Value('5'),
  unit: const Value(DoseUnit.ml),
  concentration: const Value('1 mg/ml'),
  times: const Value([_eight]),
  startedOn: Value(Day(2026, 12, 1)),
);

void main() {
  setUpAll(loadAppFonts);

  Future<(TestDiary, PlanItem)> open(WidgetTester tester) async {
    final diary = await pumpDiary(
      tester,
      size: const Size(390, 3000),
      children: ['Първо'],
    );
    final item = await diary.addItem(_example());
    await diary.go(TreatmentRoutes.treatment);
    return (diary, item);
  }

  IntakesRepository own(TestDiary diary) =>
      diary.container.read(intakesRepositoryProvider);

  IntakesRepository father(TestDiary diary) => IntakesRepository(
    diary.database,
    RecordStamp(
      deviceId: 'other-phone',
      author: 'Татко',
      clock: () => testNow.subtract(const Duration(hours: 1)),
    ),
  );

  Future<List<Intake>> intakes(TestDiary diary) async =>
      own(diary).forChild((await diary.child()).id);

  Future<List<PlanChange>> changes(TestDiary diary) async => diary.container
      .read(planChangesRepositoryProvider)
      .forChild((await diary.child()).id);

  Future<void> edit(WidgetTester tester, String label, String text) async {
    await tester.enterText(fieldOf(label), text);
    await tester.pumpAndSettle();
  }

  Future<void> change(WidgetTester tester, Day day, [String? answer]) async {
    await tester.tapOn(find.text('The treatment changed'));
    await tester.setDate('Change applies from', day);
    await tester.tapOn(find.text('Save'));
    if (answer == null) return;
    await tester.tap(find.text(answer));
    await tester.pumpAndSettle();
  }

  Future<void> fix(WidgetTester tester) async {
    await tester.tapOn(find.text('I am fixing a typing mistake'));
    await tester.tapOn(find.text('Save'));
  }

  for (final before in [IntakeStatus.missed, IntakeStatus.unknown]) {
    testWidgets('С1. „${before.name}“, нова доза, „дадено“, „Отмени“', (
      tester,
    ) async {
      final (diary, item) = await open(tester);
      await own(diary).mark(item, _today, _eight, before);
      expect((await intakes(diary)).single.dose.amount, '5');
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await change(tester, _today, 'From 22 December 2026');
      await diary.push(TreatmentRoutes.intakes());
      await tester.tapOn(find.text('Example'));
      await tester.tapOn(find.text('Given').last);
      await tester.tapOn(find.text('Save'));
      var mark = (await intakes(diary)).single;
      expect((mark.status, mark.dose.amount), (IntakeStatus.given, '9'));
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      mark = (await intakes(diary)).single;
      expect((mark.status, mark.dose.amount), (before, '5'));
      expect(mark.dose.concentration, '1 mg/ml');
    });
  }

  group('С2. един и същ отговор с различни подробности', () {
    testWidgets('различна доза: и двете в картата и в „Днес“', (tester) async {
      final (diary, item) = await open(tester);
      await father(diary).mark(item, _today, _eight, IntakeStatus.given);
      await diary.items.patch(
        item.id,
        const PlanItemsCompanion(amount: Value('9')),
      );
      final fresh = (await diary.items.byId(item.id))!;
      await own(diary).mark(fresh, _today, _eight, IntakeStatus.given);

      await diary.go(TodayRoutes.today);
      final row = find.textContaining('marked by two people: ');
      expect(row, findsOneWidget);
      expect(
        find.textContaining(RegExp('Given .*5 ml \\(1 mg/ml\\) \\(Татко\\)')),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          RegExp('Given .*9 ml \\(1 mg/ml\\) \\(this phone\\)'),
        ),
        findsOneWidget,
      );

      await diary.push(EmergencyRoutes.card);
      final line = find.textContaining('Example: marked by two people: ');
      expect(line, findsOneWidget);
      expect(find.textContaining('given 5 ml (1 mg/ml)'), findsOneWidget);
      expect(find.textContaining('given 9 ml (1 mg/ml)'), findsOneWidget);
      expect(find.textContaining('marked it differently'), findsNothing);
    });

    testWidgets('различен реален час: и двата в картата и в „Днес“', (
      tester,
    ) async {
      final (diary, item) = await open(tester);
      await father(diary).mark(
        item,
        _today,
        _eight,
        IntakeStatus.given,
        takenAt: at('2026-12-22', '08:05'),
      );
      await own(diary).mark(
        item,
        _today,
        _eight,
        IntakeStatus.given,
        takenAt: at('2026-12-22', '10:30'),
      );
      await diary.go(TodayRoutes.today);
      expect(
        find.textContaining(RegExp('Given 08:05.*Given 10:30')),
        findsOneWidget,
      );
      await diary.push(EmergencyRoutes.card);
      expect(
        find.textContaining(
          RegExp('marked by two people: .*at 08:05.*at 10:30'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('напълно еднакви отметки са един ред в картата', (
      tester,
    ) async {
      final (diary, item) = await open(tester);
      await father(diary).mark(item, _today, _eight, IntakeStatus.given);
      await own(diary).mark(item, _today, _eight, IntakeStatus.given);
      await diary.push(EmergencyRoutes.card);
      expect(find.textContaining('marked by two people'), findsNothing);
      expect(
        find.textContaining('Example: given 5 ml (1 mg/ml); planned time'),
        findsOneWidget,
      );
    });
  });

  group('С3. промяна от минала дата', () {
    /// Четири дадени: един от другия родител и един с изрично количество.
    Future<(TestDiary, PlanItem)> openMarked(WidgetTester tester) async {
      final (diary, item) = await open(tester);
      await own(diary).mark(item, Day(2026, 12, 5), _eight, IntakeStatus.given);
      await own(diary)
          .mark(item, Day(2026, 12, 11), _eight, IntakeStatus.given);
      await own(diary)
          .mark(item, Day(2026, 12, 12), _eight, IntakeStatus.vomited);
      await father(diary)
          .mark(item, Day(2026, 12, 13), _eight, IntakeStatus.given);
      await own(diary).mark(
        item,
        Day(2026, 12, 14),
        _eight,
        IntakeStatus.partly,
        actualAmount: '1 ml',
      );
      await own(diary)
          .mark(item, Day(2026, 12, 15), _eight, IntakeStatus.missed);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '10');
      await edit(tester, 'Strength', '2 mg/ml');
      await change(tester, Day(2026, 12, 10));
      expect(
        find.text(
          'From 10 December 2026 to 22 December 2026 there are 4 doses '
          'marked with 5 ml (1 mg/ml)',
        ),
        findsOneWidget,
      );
      expect(
        find.text('Were they given with 10 ml (2 mg/ml)?'),
        findsOneWidget,
      );
      expect(
        find.text('The amount you entered does not change.'),
        findsOneWidget,
      );
      expect(find.textContaining('From 23 December'), findsNothing);
      return (diary, item);
    }

    Future<Map<int, String?>> doses(TestDiary diary) async => {
      for (final mark in await intakes(diary)) mark.day.day: mark.dose.amount,
    };
    const old = {5: '5', 11: '5', 12: '5', 13: '5', 14: '5', 15: '5'};

    Future<void> answer(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets(
      '„Да, всички“: сменя ги, без въведеното количество и чуждия подпис',
      (tester) async {
        final (diary, item) = await openMarked(tester);
        await answer(tester, 'Yes, all with the new one');
        expect(await doses(diary), {
          ...old,
          11: '10',
          12: '10',
          13: '10',
          14: '10',
        });
        final marks = await intakes(diary);
        final other = marks.singleWhere((mark) => mark.day.day == 13);
        expect((other.author, other.deviceId), ('Татко', 'other-phone'));
        expect(other.dose.concentration, '2 mg/ml');
        final entered = marks.singleWhere((mark) => mark.day.day == 14);
        expect(
          (entered.actualAmount, entered.dose.concentration),
          ('1 ml', '2 mg/ml'),
        );
        expect((await changes(diary)).first.changedOn, Day(2026, 12, 10));
        await answer(tester, 'Undo');
        expect(await doses(diary), old);
        expect((await diary.items.byId(item.id))!.amount, '5');
        expect(await changes(diary), isEmpty);
      },
    );

    testWidgets('„Не, със старата“: записва промяната и пази отметките', (
      tester,
    ) async {
      final (diary, item) = await openMarked(tester);
      await answer(tester, 'No, with the old one');
      expect(await doses(diary), old);
      expect((await diary.items.byId(item.id))!.amount, '10');
      expect(find.byType(IntakesPage), findsNothing);
    });

    testWidgets('„Не всички“: пази ги и отваря приемите от тази дата', (
      tester,
    ) async {
      final (diary, item) = await openMarked(tester);
      await answer(tester, 'Not all');
      expect(await doses(diary), old);
      expect((await diary.items.byId(item.id))!.amount, '10');
      final page = tester.widget<IntakesPage>(find.byType(IntakesPage));
      expect(page.day, Day(2026, 12, 10));
    });

    testWidgets('„Отказ“: нищо не се записва', (tester) async {
      final (diary, item) = await openMarked(tester);
      await answer(tester, 'Cancel');
      expect(await doses(diary), old);
      expect((await diary.items.byId(item.id))!.amount, '5');
      expect(await changes(diary), isEmpty);
    });
  });

  group('С4. поправка след промяна само на концентрацията', () {
    testWidgets('дозата се дописва към същата промяна', (tester) async {
      final (diary, item) = await open(tester);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Strength', '2 mg/ml');
      await change(tester, Day(2026, 12, 10));
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '6');
      await fix(tester);
      final history = await changes(diary);
      expect(
        [for (final c in history) (c.changedOn.day, c.type, c.before, c.after)],
        [
          (10, PlanChangeType.other, 'Strength: 1 mg/ml', 'Strength: 2 mg/ml'),
          (10, PlanChangeType.doseChanged, '5 ml, 08:00', '6 ml, 08:00'),
        ],
      );
      expect(
        find.textContaining('10 December 2026, was 5 ml, 08:00, now 6 ml'),
        findsOneWidget,
      );
      final fresh = (await diary.items.byId(item.id))!;
      expect(planItemOn(fresh, history, Day(2026, 12, 9)).amount, '5');
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await changes(diary), hasLength(1));
    });

    testWidgets('по-стар ред за дозата не се пипа', (tester) async {
      final (diary, _) = await open(tester);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '6');
      await change(tester, Day(2026, 12, 5));
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Strength', '2 mg/ml');
      await change(tester, Day(2026, 12, 10));
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '7');
      await fix(tester);
      expect(
        [
          for (final c in await changes(diary))
            if (c.type == PlanChangeType.doseChanged)
              (c.changedOn.day, c.after),
        ],
        [(5, '6 ml, 08:00'), (10, '7 ml, 08:00')],
      );
    });
  });

  testWidgets('С5. концентрацията е и при помощта при пристъп', (tester) async {
    final (diary, item) = await open(tester);
    await diary.items.patch(
      item.id,
      const PlanItemsCompanion(
        role: Value(PlanRole.duringEpisode),
        times: Value([]),
      ),
    );
    final start = at('2026-12-22', '10:00');
    final episodes = diary.container.read(episodesRepositoryProvider);
    final episode = await episodes.add(
      EpisodesCompanion(
        childId: Value(item.childId),
        startedAt: Value(start.utc),
        startedAtOffset: Value(start.offsetMinutes),
        startPrecision: const Value(StartPrecision.seen),
        type: const Value(EpisodeType.plegia),
        endedAt: Value(start.utc.add(const Duration(minutes: 10))),
      ),
    );
    await episodes.aid.add(
      AidGivenTableCompanion(
        childId: Value(item.childId),
        episodeId: Value(episode),
        planItemId: Value(item.id),
        actualAmount: const Value('5 ml'),
        givenAt: Value(start.utc),
        givenAtOffset: Value(start.offsetMinutes),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapOn(find.text('Example'));
    await edit(tester, 'Strength', '2 mg/ml');
    await change(tester, _today, 'No, with the old one');
    await diary.push(EmergencyRoutes.card);
    expect(
      find.text('Example, 5 ml (1 mg/ml), 22 December 2026 at 10:00'),
      findsOneWidget,
    );
    expect(find.text('Strength: 2 mg/ml'), findsOneWidget);
  });

  group('дребните', () {
    testWidgets('името се поправя за всички дни', (tester) async {
      final (diary, item) = await open(tester);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '6');
      await change(tester, Day(2026, 12, 10));
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Name', 'Correct');
      await fix(tester);
      final history = await changes(diary);
      final fresh = (await diary.items.byId(item.id))!;
      final then = planItemOn(fresh, history, Day(2026, 12, 5));
      expect((then.name, then.amount), ('Correct', '5'));
      expect(history, hasLength(1));
    });

    testWidgets('два действащи реда личат и в картата', (tester) async {
      final (diary, item) = await open(tester);
      final twin = await diary.addItem(_example());
      await diary.items.patch(
        twin.id,
        PlanItemsCompanion(continuesId: Value(item.id)),
      );
      await diary.push(EmergencyRoutes.card);
      expect(
        find.textContaining(
          'Example is in the plan twice and both rows apply.',
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('„Махни насрочената промяна“ първо пита', (tester) async {
      final (diary, item) = await open(tester);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await change(tester, Day(2026, 12, 23));
      await tester.tapOn(find.text('Example'));
      await tester.tapOn(find.text('Remove the planned change'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect((await diary.items.byId(item.id))!.amount, '9');
    });

    testWidgets('„Не е спирано“ пита при променена форма', (tester) async {
      final (diary, item) = await open(tester);
      await diary.items.patch(
        item.id,
        PlanItemsCompanion(endedOn: Value(Day(2026, 12, 10))),
      );
      await tester.pumpAndSettle();
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await tester.tapOn(find.text('It was not stopped'));
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect((await diary.items.byId(item.id))!.endedOn, isNotNull);
    });

    testWidgets('екранът за деня чете дозата от отметката', (tester) async {
      final (diary, item) = await open(tester);
      await own(diary).mark(item, _today, _eight, IntakeStatus.given);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await change(tester, _today, 'From 22 December 2026');
      await diary.push(ReportsRoutes.day(_today));
      expect(find.textContaining('5 ml'), findsWidgets);
      expect(find.textContaining('9 ml'), findsNothing);
    });
  });
}
