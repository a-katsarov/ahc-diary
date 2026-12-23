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
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'plan_support.dart';

// Третият преглед (Б1–Б6): даденото е от отметката, а не от плана.

final _today = Day(2026, 12, 22);
const _eight = ClockTime(8, 0);
const _nine = ClockTime(9, 0);
const _evening = ClockTime(20, 0);

PlanItemsCompanion _example({
  List<ClockTime> times = const [_eight, _evening],
  Map<ClockTime, String>? amounts,
}) => PlanItemsCompanion(
  name: const Value('Example'),
  amount: Value(amounts == null ? '5' : null),
  amountsByTime: Value(amounts),
  unit: const Value(DoseUnit.ml),
  concentration: const Value('1 mg/ml'),
  times: Value(times),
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

  Future<(TestDiary, PlanItem)> open(
    WidgetTester tester, {
    List<ClockTime> times = const [_eight, _evening],
    Map<ClockTime, String>? amounts,
    List<(int, ClockTime)> marked = const [(22, _eight)],
  }) async {
    final diary = await pumpDiary(
      tester,
      size: const Size(390, 3000),
      children: ['Първо'],
    );
    final item = await diary.addItem(_example(times: times, amounts: amounts));
    for (final (day, time) in marked) {
      await diary.container
          .read(intakesRepositoryProvider)
          .mark(item, Day(2026, 12, day), time, IntakeStatus.given);
    }
    await diary.go(TreatmentRoutes.treatment);
    return (diary, item);
  }

  Future<void> edit(WidgetTester tester, String label, String text) async {
    await tester.enterText(fieldOf(label), text);
    await tester.pumpAndSettle();
  }

  /// Истинска промяна от [day]; [answer] е изборът, ако се пита от кога.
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

  group('Б1. даденото не се смята наново', () {
    testWidgets('нова доза от днес при дадена сутрешна', (tester) async {
      final (diary, _) = await open(tester);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await change(tester, _today, 'From 22 December 2026');
      await diary.push(TreatmentRoutes.intakes());
      // Сутрешната е с дадената доза, вечерната с новата.
      expect(find.textContaining('5 ml, dose 1 of 2'), findsOneWidget);
      expect(find.textContaining('9 ml, dose 2 of 2'), findsOneWidget);
      await diary.go(TreatmentRoutes.treatment);
      await diary.push(EmergencyRoutes.card);
      expect(
        find.textContaining('Example: given 5 ml (1 mg/ml); planned time'),
        findsOneWidget,
      );
    });

    testWidgets('смяна на статуса пази първоначалната доза', (tester) async {
      final (diary, item) = await open(tester);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await change(tester, _today, 'From 22 December 2026');
      await diary.push(TreatmentRoutes.intakes());
      await tester.tapOn(find.text('Example').first);
      await tester.tapOn(find.text('Vomited'));
      await tester.tapOn(find.text('Save'));
      final mark = (await intakes(diary)).single;
      expect((mark.status, mark.dose.amount), (IntakeStatus.vomited, '5'));
      expect((await diary.items.byId(item.id))!.amount, '9');
    });

    testWidgets('старата отметка без доза я получава при промяната', (
      tester,
    ) async {
      final (diary, item) = await open(tester, marked: const []);
      await diary.container
          .read(intakesRepositoryProvider)
          .add(
            IntakesCompanion(
              childId: Value(item.childId),
              planItemId: Value(item.id),
              day: Value(_today),
              plannedTime: const Value(_eight),
              status: const Value(IntakeStatus.given),
            ),
          );
      expect((await intakes(diary)).single.dose.isEmpty, isTrue);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await change(tester, _today, 'From 22 December 2026');
      expect((await intakes(diary)).single.dose.amount, '5');
    });
  });

  group('Правило 2. промяна от днес при отбелязан прием', () {
    testWidgets('смяна само на концентрация: по подразбиране от утре', (
      tester,
    ) async {
      final (diary, _) = await open(tester);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Strength', '2 mg/ml');
      await change(tester, _today, 'From 23 December 2026');
      expect((await changes(diary)).single.changedOn, Day(2026, 12, 23));
      expect((await intakes(diary)).single.dose.concentration, '1 mg/ml');
    });

    testWidgets('размяна с различни количества: пита и даденото остава', (
      tester,
    ) async {
      final (diary, _) = await open(
        tester,
        amounts: {_eight: '1', _evening: '2'},
      );
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount 1', '2');
      await edit(tester, 'Amount 2', '1');
      await change(tester, _today, 'From 22 December 2026');
      final mark = (await intakes(diary)).single;
      expect((mark.plannedTime, mark.dose.amount), (_eight, '1'));
      await diary.push(TreatmentRoutes.intakes());
      expect(find.textContaining('1 ml, dose 1 of 2'), findsOneWidget);
      expect(find.textContaining('1 ml, dose 2 of 2'), findsOneWidget);
    });

    testWidgets('без отбелязан прием не се пита', (tester) async {
      final (diary, _) = await open(tester, marked: const []);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await change(tester, _today);
      expect((await changes(diary)).single.changedOn, _today);
    });
  });

  group('Правило 3. поправката стига до последната промяна', () {
    testWidgets('поправка на мярката след смяна на дозата', (tester) async {
      final (diary, item) = await open(tester, marked: const []);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '9');
      await change(tester, Day(2026, 12, 10));
      await tester.tapOn(find.text('Example'));
      await tester.choose('unit', 'mg');
      await tester.tapOn(find.text('I am fixing a typing mistake'));
      expect(
        find.textContaining('The correction applies from 10 December 2026'),
        findsOneWidget,
      );
      await tester.tapOn(find.text('Save'));
      final fresh = (await diary.items.byId(item.id))!;
      final history = await changes(diary);
      final then = planItemOn(fresh, history, Day(2026, 12, 9));
      // Преди промяната остава 5 ml, а не „5 mg“.
      expect((then.amount, then.unit), ('5', DoseUnit.ml));
      final now = planItemOn(fresh, history, _today);
      expect((now.amount, now.unit), ('9', DoseUnit.mg));
    });

    testWidgets('поправка на час при различни количества и стара промяна', (
      tester,
    ) async {
      final (diary, item) = await open(
        tester,
        amounts: {_eight: '1', _evening: '2'},
        marked: const [(5, _eight), (15, _eight)],
      );
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount 2', '3');
      await change(tester, Day(2026, 12, 10));
      await tester.tapOn(find.text('Example'));
      await tester.setTime('Dose 1, time', _nine);
      await fix(tester);
      final fresh = (await diary.items.byId(item.id))!;
      final history = await changes(diary);
      expect(planItemOn(fresh, history, Day(2026, 12, 9)).amountsByTime, {
        _eight: '1',
        _evening: '2',
      });
      expect(fresh.amountsByTime, {_nine: '1', _evening: '3'});
      expect(
        {for (final i in await intakes(diary)) (i.day.day, i.plannedTime)},
        {(5, _eight), (15, _nine)},
      );
      for (final day in [5, 15]) {
        await diary.go(TreatmentRoutes.treatment);
        await diary.push(TreatmentRoutes.intakes(Day(2026, 12, day)));
        expect(find.textContaining('null'), findsNothing);
        expect(find.textContaining('1 ml, dose 1 of 2'), findsOneWidget);
      }
    });

    for (final (answer, amount) in [
      ('Correct those too', '6'),
      ('Leave them as recorded', '5'),
    ]) {
      testWidgets('отметки със сгрешената доза: $answer', (tester) async {
        final (diary, item) = await open(
          tester,
          marked: const [(20, _eight), (21, _eight), (22, _eight)],
        );
        // Единият прием е с изрично друга доза по друг режим.
        await tester.tapOn(find.text('Example'));
        await edit(tester, 'Amount per dose', '6');
        await fix(tester);
        expect(
          find.text('3 doses are marked with the old amount'),
          findsOneWidget,
        );
        await tester.tap(find.text(answer));
        await tester.pumpAndSettle();
        expect((await diary.items.byId(item.id))!.amount, '6');
        expect({for (final i in await intakes(diary)) i.dose.amount}, {amount});
        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        expect({for (final i in await intakes(diary)) i.dose.amount}, {'5'});
      });
    }

    testWidgets('поправка на самото начало го казва', (tester) async {
      await open(tester, marked: const []);
      await tester.tapOn(find.text('Example'));
      await edit(tester, 'Amount per dose', '6');
      await tester.tapOn(find.text('I am fixing a typing mistake'));
      expect(
        find.text('The correction applies from the start.'),
        findsOneWidget,
      );
    });
  });

  group('Б5. и Б6. спешната карта', () {
    testWidgets('по-късно, „не знам“ и спорен прием', (tester) async {
      final (diary, item) = await open(tester, marked: const []);
      final own = diary.container.read(intakesRepositoryProvider);
      final other = IntakesRepository(
        diary.database,
        RecordStamp(
          deviceId: 'other-phone',
          author: 'Татко',
          clock: () => testNow,
        ),
      );
      await own.mark(item, Day(2026, 12, 21), _evening, IntakeStatus.later);
      await own.mark(item, _today, _eight, IntakeStatus.missed);
      await other.mark(item, _today, _eight, IntakeStatus.given);
      final second = await diary.addItem(
        _example(times: const [_nine]).copyWith(name: const Value('Second')),
      );
      await own.mark(second, _today, _nine, IntakeStatus.unknown);
      await diary.push(EmergencyRoutes.card);
      expect(find.text('Marked doses in the last 24 hours'), findsOneWidget);
      expect(
        find.text(
          'Example: given later, the time was not recorded; 5 ml (1 mg/ml); '
          'planned for 21 December 2026 at 20:00',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Second: not certain whether it was given; planned for '
          '22 December 2026 at 09:00',
        ),
        findsOneWidget,
      );
      final disputed = find.textContaining('two people marked it differently');
      expect(disputed, findsOneWidget);
      final text = (tester.widget(disputed) as dynamic).data as String;
      expect(text, contains('missed'));
      expect(text, contains('given 5 ml (1 mg/ml) (Татко)'));
      // Същото и на български.
      await tester.tapOn(find.text('Български'));
      expect(
        find.textContaining('дадено по-късно, часът не е записан'),
        findsOneWidget,
      );
      expect(find.textContaining('не е сигурно дали е дадено'), findsOneWidget);
      expect(
        find.textContaining('двама са отбелязали различно'),
        findsOneWidget,
      );
    });

    testWidgets('реалният час се показва, когато го има', (tester) async {
      final (diary, item) = await open(tester, marked: const []);
      await diary.container
          .read(intakesRepositoryProvider)
          .mark(
            item,
            _today,
            _eight,
            IntakeStatus.given,
            takenAt: at('2026-12-22', '08:40'),
          );
      await diary.push(EmergencyRoutes.card);
      expect(
        find.text('Example: given 5 ml (1 mg/ml); 22 December 2026 at 08:40'),
        findsOneWidget,
      );
    });

    testWidgets('концентрацията тогава не е записана', (tester) async {
      final (diary, item) = await open(tester, marked: const []);
      await diary.container
          .read(planChangesRepositoryProvider)
          .add(
            PlanChangesCompanion(
              childId: Value(item.childId),
              planItemId: Value(item.id),
              changedOn: Value(Day(2026, 12, 23)),
              type: const Value(PlanChangeType.doseChanged),
              before: const Value('3 ml, 08:00'),
              after: const Value('5 ml, 08:00, 20:00'),
            ),
          );
      await diary.push(EmergencyRoutes.card);
      expect(find.text('3 ml, 08:00'), findsOneWidget);
      expect(find.text('Strength: 1 mg/ml'), findsNothing);
      expect(
        find.text('strength at that time was not recorded'),
        findsOneWidget,
      );
    });
  });

  testWidgets('запис до чужда отметка: и двете остават', (tester) async {
    final (diary, item) = await open(tester, marked: const []);
    await IntakesRepository(
      diary.database,
      RecordStamp(
        deviceId: 'other-phone',
        author: 'Татко',
        clock: () => testNow.subtract(const Duration(hours: 1)),
      ),
    ).mark(item, _today, _eight, IntakeStatus.given);
    await diary.push(TreatmentRoutes.intakes());
    await tester.tapOn(find.text('Example').first);
    await tester.tapOn(find.text('Missed').last);
    await tester.tapOn(find.text('Save'));
    final marks = await intakes(diary);
    expect(
      {for (final mark in marks) (mark.author, mark.status)},
      {('Татко', IntakeStatus.given), (null, IntakeStatus.missed)},
    );
    expect(find.textContaining('marked by two people'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await intakes(diary)).single.author, 'Татко');
  });

  testWidgets('двама започнали отново поотделно и слети: спира се единият', (
    tester,
  ) async {
    final (diary, item) = await open(tester, marked: const []);
    await diary.items.patch(
      item.id,
      PlanItemsCompanion(endedOn: Value(Day(2026, 12, 10))),
    );
    final twins = [
      for (final (day, amount) in [(18, '5'), (19, '6')])
        await diary.addItem(
          _example().copyWith(
            amount: Value(amount),
            startedOn: Value(Day(2026, 12, day)),
          ),
        ),
    ];
    for (final twin in twins) {
      await diary.items.patch(
        twin.id,
        PlanItemsCompanion(continuesId: Value(item.id)),
      );
    }
    await tester.pumpAndSettle();
    expect(find.textContaining('is in the plan twice'), findsOneWidget);
    await tester.tapOn(
      find.text('Stop: 6 ml, 08:00, 20:00, from 19 December 2026'),
    );
    expect((await diary.items.byId(twins.last.id))!.endedOn, _today);
    expect((await diary.items.byId(twins.first.id))!.endedOn, isNull);
    expect(find.textContaining('is in the plan twice'), findsNothing);
  });

  testWidgets('„Не е спирано“ връща отпадналата насрочена промяна', (
    tester,
  ) async {
    final (diary, item) = await open(tester, marked: const []);
    await tester.tapOn(find.text('Example'));
    await edit(tester, 'Strength', '2 mg/ml');
    await change(tester, Day(2026, 12, 23));
    await tester.tapOn(find.text('Example'));
    await tester.setDate('First day without it', _today);
    await tester.tapOn(find.text('Stopped from this date'));
    expect((await diary.items.byId(item.id))!.concentration, '1 mg/ml');
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('It was not stopped'));
    final back = (await diary.items.byId(item.id))!;
    expect((back.concentration, back.endedOn), ('2 mg/ml', null));
    final history = await changes(diary);
    expect(history.single.changedOn, Day(2026, 12, 23));
    expect(planItemOn(back, history, _today).concentration, '1 mg/ml');
  });

  testWidgets('насрочената промяна може да се махне', (tester) async {
    final (diary, item) = await open(tester, marked: const []);
    await tester.tapOn(find.text('Example'));
    await edit(tester, 'Amount per dose', '9');
    await change(tester, Day(2026, 12, 23));
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('Remove the planned change'));
    await tester.tap(find.text('Remove the planned change').last);
    await tester.pumpAndSettle();
    expect((await diary.items.byId(item.id))!.amount, '5');
    expect(await changes(diary), isEmpty);
  });

  testWidgets('започнатият отново не може да е преди края на стария', (
    tester,
  ) async {
    final (diary, item) = await open(tester, marked: const []);
    await diary.items.patch(
      item.id,
      PlanItemsCompanion(endedOn: Value(Day(2026, 12, 10))),
    );
    final next = await diary.addItem(
      _example().copyWith(startedOn: Value(Day(2026, 12, 15))),
    );
    await diary.items.patch(
      next.id,
      PlanItemsCompanion(continuesId: Value(item.id)),
    );
    await diary.push(TreatmentRoutes.edit(next.id));
    final field = tester.widget<DateField>(
      find.byWidgetPredicate((w) => w is DateField && w.label == 'Started on'),
    );
    expect(field.first, Day(2026, 12, 10));
  });

  testWidgets('без начална дата се казва откъде се брои', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(
      _example().copyWith(startedOn: const Value(null)),
    );
    await diary.container
        .read(intakesRepositoryProvider)
        .mark(item, Day(2026, 12, 5), _eight, IntakeStatus.given);
    await diary.go(TreatmentRoutes.treatment);
    expect(
      find.textContaining(RegExp('counted from.*5 December 2026')),
      findsOneWidget,
    );
  });
}
