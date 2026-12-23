// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/theme/app_theme.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/intakes_card.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import 'plan_support.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('екраните се събират: ${language.code}, ${theme.name}, '
            '${(scale * 100).round()} %, 320', (tester) async {
          final bulgarian = language == AppLanguage.bulgarian;
          final diary = await pumpDiary(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 640),
            children: ['Първо'],
          );
          await diary.seedPlan(bulgarian: bulgarian);
          final all = await diary.items.forChild((await diary.child()).id);
          for (final route in [
            TreatmentRoutes.treatment,
            TreatmentRoutes.add,
            TreatmentRoutes.intakes(),
            TreatmentRoutes.intakes(Day(2026, 12, 5)),
            for (final item in all) TreatmentRoutes.edit(item.id),
          ]) {
            await diary.go(route);
            expect(tester.takeException(), isNull, reason: route);
            expectWholeWords(tester, route);
          }
          // Формата за всяка категория.
          for (final (role, count) in [(0, 5), (1, 3)]) {
            for (var i = 0; i < count; i++) {
              await diary.go(TreatmentRoutes.treatment);
              await diary.go(TreatmentRoutes.add);
              await tester.tapOn(
                find.text(
                  role == 0
                      ? (bulgarian ? 'Постоянно' : 'Ongoing')
                      : (bulgarian ? 'При пристъп' : 'During an episode'),
                ),
              );
              await tester.tapOn(find.byType(ChoiceTile).at(i));
              expect(tester.takeException(), isNull);
              expectWholeWords(tester, 'форма $role-$i');
            }
          }
          await diary.go(TreatmentRoutes.intakes());
          await tester.tapOn(
            find.text(bulgarian ? 'Примерно масло' : 'Example oil'),
          );
          await tester.tapOn(find.text(bulgarian ? 'Частично' : 'Partly').last);
          expect(tester.takeException(), isNull);
          expectWholeWords(tester, 'лист за прием');
        });
      }
    }
  }

  testWidgets('докосваемото е поне 48 dp и има надпис', (tester) async {
    final semantics = tester.ensureSemantics();
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.seedPlan(bulgarian: false);
    final all = await diary.items.forChild((await diary.child()).id);
    for (final route in [
      TreatmentRoutes.treatment,
      TreatmentRoutes.intakes(),
      TreatmentRoutes.edit(all.first.id),
    ]) {
      await diary.go(route);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    semantics.dispose();
  });

  testWidgets('новото е напълно празно и иска попълване', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Add treatment'));
    expect(find.byType(TextField), findsNothing);
    await tester.tapOn(find.text('Ongoing').last);
    await tester.tapOn(find.text('Medicine'));
    for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(field.controller!.text, isEmpty);
      expect(field.decoration!.hintText, isNull);
    }
    // Мярката и начинът на даване също не са избрани.
    expect(find.text('not entered'), findsNWidgets(2));
    for (final choice in tester.widgetList<ChoicePill>(
      find.byType(ChoicePill),
    )) {
      expect(choice.selected, isFalse);
    }

    await tester.tapOn(find.text('Save'));
    expect(find.text('Enter the name.'), findsWidgets);
    expect(find.text('Enter the amount.'), findsOneWidget);
    expect(find.text('Choose the unit.'), findsOneWidget);
    expect(await diary.items.forChild((await diary.child()).id), isEmpty);
  });

  testWidgets('добавяне с запетая и собствена мярка', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Add treatment'));
    await tester.tapOn(find.text('Ongoing').last);
    await tester.tapOn(find.text('Supplement'));
    await tester.enterText(fieldOf('Name'), 'Example');
    await tester.enterText(fieldOf('Amount each time'), '2,5x');
    await tester.choose('unit', 'another unit');
    await tester.tapOn(find.text('Save'));
    expect(find.textContaining('Enter a number.'), findsWidgets);
    await tester.enterText(fieldOf('Amount each time'), '2,5');
    await tester.enterText(fieldOf('The unit in your own words'), 'spoons');
    await tester.tapOn(find.text('Save'));
    expect(find.text('Choose how many times a day.'), findsWidgets);
    await tester.tapOn(find.text('1'));
    await tester.tapOn(find.text('Every day'));
    await tester.tapOn(find.text('Save'));
    expect(find.text('Enter a time for each dose.'), findsWidgets);
    await tester.tapOn(find.text('Time'));
    await tester.tapOn(find.text('OK'));
    expect(find.text('12:00'), findsOneWidget);
    await tester.tapOn(find.text('Save'));

    final item = (await diary.items.forChild((await diary.child()).id)).single;
    expect(item.amount, '2,5 spoons');
    expect(item.unit, isNull);
    expect('${item.times}', '[12:00]');
    expect(item.reminder, isTrue);
    expect(item.startedOn, isNull);
    expect(find.text('2.5 spoons'), findsOneWidget);
  });

  testWidgets('промяна пита какво е; истинската влиза в историята', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(
      PlanItemsCompanion(
        name: const Value('Example'),
        amount: const Value('3'),
        unit: const Value(DoseUnit.ml),
        startedOn: Value(Day(2026, 12, 1)),
      ),
    );
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    expect(find.text('What happened?'), findsNothing);
    await tester.enterText(fieldOf('Amount per dose'), '4');
    await tester.pumpAndSettle();
    await tester.tapOn(find.text('Save'));
    expect(find.textContaining('Choose whether'), findsOneWidget);
    await tester.tapOn(find.text('The treatment changed'));
    await tester.tapOn(find.text('Save'));
    expect(find.text('Choose the date.'), findsWidgets);
    await tester.tapOn(find.text('Change applies from'));
    await tester.tapOn(find.text('OK'));
    await tester.tapOn(find.text('Save'));

    expect((await diary.items.byId(item.id))!.amount, '4');
    expect(find.text('Example: new dose'), findsOneWidget);
    expect(find.text('22 December 2026, was 3 ml, now 4 ml'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await diary.items.byId(item.id))!.amount, '3');
    expect(find.text('Example: new dose'), findsNothing);
  });

  testWidgets('изтриване на добавеното по грешка затваря екрана', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.addItem(const PlanItemsCompanion(name: Value('Example')));
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('Added by mistake, delete'));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Treatment: Първо'), findsOneWidget);
    expect(find.text('Example'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Example'), findsOneWidget);
  });

  testWidgets('спиране от екрана', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(
      const PlanItemsCompanion(name: Value('Example')),
    );
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('Stopped from this date'));
    expect((await diary.items.byId(item.id))!.endedOn, isNull);
    await tester.tapOn(find.text('First day without it'));
    await tester.tapOn(find.text('OK'));
    await tester.tapOn(find.text('Stopped from this date'));
    expect((await diary.items.byId(item.id))!.endedOn, Day(2026, 12, 22));
    expect(find.text('stopped from 22 December 2026'), findsOneWidget);
  });

  testWidgets('прием: дадено, отмяна, друг статус, махане', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final childId = (await diary.child()).id;
    await diary.addItem(
      const PlanItemsCompanion(
        name: Value('Example'),
        amount: Value('3'),
        unit: Value(DoseUnit.ml),
        times: Value([ClockTime(8, 0), ClockTime(20, 0)]),
      ),
    );
    final repository = diary.container.read(intakesRepositoryProvider);
    await diary.push(TreatmentRoutes.intakes());
    expect(noRecord, findsNWidgets(2));
    // Само един прием е минал до 14:20, затова няма „всичко“.
    expect(find.textContaining('Everything'), findsNothing);

    await tester.tapOn(find.text('Given').first);
    var saved = (await repository.forChild(childId)).single;
    expect(saved.status, IntakeStatus.given);
    expect(saved.plannedTime, const ClockTime(8, 0));
    expect(saved.takenAt, isNull);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await repository.forChild(childId), isEmpty);
    expect(noRecord, findsNWidgets(2));

    await tester.tapOn(find.text('Example').first);
    await tester.tapOn(find.text('Vomited'));
    await tester.tapOn(find.text('Actual time, optional'));
    await tester.tapOn(find.text('OK'));
    await tester.enterText(fieldOf('Amount actually given, optional'), '2 ml');
    await tester.tapOn(find.text('Save'));
    saved = (await repository.forChild(childId)).single;
    expect(saved.status, IntakeStatus.vomited);
    expect(saved.takenAt, DateTime.utc(2026, 12, 22, 6));
    expect(saved.actualAmount, '2 ml');
    expect(find.textContaining('at 08:00, 2 ml'), findsOneWidget);

    await tester.tapOn(find.text('Vomited'));
    await tester.tapOn(find.text('Remove the mark'));
    expect(await repository.forChild(childId), isEmpty);
    // Второ докосване на „Дадено“ отваря листа, а не маха отметката.
    await tester.tapOn(find.text('Given').first);
    await tester.tap(find.text('Given').first);
    await tester.pumpAndSettle();
    expect(await repository.forChild(childId), hasLength(1));
    await tester.tapOn(find.text('Remove the mark'));
    expect(await repository.forChild(childId), isEmpty);
    expect(noRecord, findsNWidgets(2));
  });

  testWidgets('минал ден: всичко е дадено', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final childId = (await diary.child()).id;
    await diary.addItem(
      const PlanItemsCompanion(
        name: Value('Example'),
        times: Value([ClockTime(8, 0), ClockTime(20, 0)]),
      ),
    );
    await diary.push(TreatmentRoutes.intakes());
    await tester.tapOn(find.text('Previous day'));
    await tester.tapOn(find.text('Everything was given'));
    final saved = await diary.container
        .read(intakesRepositoryProvider)
        .forChild(childId);
    expect(saved, hasLength(2));
    expect({for (final intake in saved) intake.day}, {Day(2026, 12, 21)});
  });

  testWidgets('кратък вид за „Днес“ и празен план', (tester) async {
    final diary = await pumpDiary(
      tester,
      size: const Size(320, 1600),
      textScale: 2,
      children: ['Първо'],
    );
    final childId = (await diary.child()).id;
    final day = Day(2026, 12, 22);
    Future<void> show() async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: diary.container,
          child: MaterialApp(
            theme: buildAppTheme(Brightness.light),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: IntakesCard(
                  childId: childId,
                  day: day,
                  hideWhenEmpty: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show();
    expect(find.byType(AppCard), findsNothing);
    await diary.addItem(
      const PlanItemsCompanion(
        name: Value('Example'),
        times: Value([ClockTime(8, 0), ClockTime(9, 0)]),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Medicines and supplements today'), findsOneWidget);
    expect(find.text('Given'), findsNWidgets(2));
    expect(find.text('Other'), findsNothing);
    expect(find.text('Everything was given'), findsNothing);
    expect(tester.takeException(), isNull);
    expectWholeWords(tester, 'кратък вид');
    await tester.tapOn(find.text('Given').first);
    final saved = await diary.container
        .read(intakesRepositoryProvider)
        .forChild(childId);
    expect(saved.single.plannedTime, const ClockTime(8, 0));
  });

  /// Попълва формата за три приема с различни количества в избрани дни.
  Future<void> addThreeDoses(WidgetTester tester, List<String> days) async {
    await tester.tapOn(find.text('Add treatment'));
    await tester.tapOn(find.text('Ongoing').last);
    await tester.tapOn(find.text('Medicine'));
    await tester.enterText(fieldOf('Name'), 'Example');
    await tester.choose('unit', 'ml');
    await tester.tapOn(find.text('3'));
    await tester.tapOn(find.text('No, it differs'));
    for (final (index, (time, amount)) in [
      (const ClockTime(20, 0), '3,5'),
      (const ClockTime(8, 0), '1'),
      (const ClockTime(8, 0), '2'),
    ].indexed) {
      final label = 'Dose ${index + 1}, time';
      tester
          .widget<TimeField>(
            find.byWidgetPredicate((w) => w is TimeField && w.label == label),
          )
          .onChanged(time);
      await tester.pumpAndSettle();
      await tester.enterText(fieldOf('Amount ${index + 1}'), amount);
    }
    await tester.tapOn(find.text('On chosen days'));
    await tester.tapOn(find.text('Save'));
    expect(find.text('Two doses have the same time.'), findsWidgets);
    tester
        .widget<TimeField>(
          find.byWidgetPredicate(
            (w) => w is TimeField && w.label == 'Dose 3, time',
          ),
        )
        .onChanged(const ClockTime(14, 0));
    await tester.pumpAndSettle();
    await tester.tapOn(find.text('Save'));
    expect(find.text('Choose at least one day.'), findsWidgets);
    for (final day in days) {
      await tester.tapOn(find.text(day));
    }
    await tester.tapOn(find.text('Save'));
  }

  // „Сега“ е вторник, 22.12.2026.
  for (final (days, weekdays, due) in [
    (['Tue', 'Fri'], {2, 5}, true),
    (['Mon', 'Thu'], {1, 4}, false),
  ]) {
    testWidgets('запис, база и „Днес“: три количества, '
        '${due ? 'избран' : 'неизбран'} ден', (tester) async {
      final diary = await pumpDiary(
        tester,
        size: const Size(390, 2400),
        children: ['Първо'],
      );
      await diary.go(TreatmentRoutes.treatment);
      await addThreeDoses(tester, days);

      final childId = (await diary.child()).id;
      final item = (await diary.items.forChild(childId)).single;
      expect(joinTimes(item.times), '08:00, 14:00, 20:00');
      expect(item.amountsByTime, {
        const ClockTime(8, 0): '1',
        const ClockTime(14, 0): '2',
        const ClockTime(20, 0): '3,5',
      });
      expect(item.unit, DoseUnit.ml);
      expect(item.weekdays, weekdays);
      // Списъкът с плана.
      expect(find.text('1 + 2 + 3.5 ml'), findsOneWidget);
      expect(
        find.textContaining('08:00, 14:00, 20:00, ${days.join(' ')}'),
        findsOneWidget,
      );
      // Спешната карта: всяко количество до часа си.
      await diary.push(EmergencyRoutes.card);
      expect(
        find.text('08:00 1 ml, 14:00 2 ml, 20:00 3.5 ml, ${days.join(' ')}'),
        findsOneWidget,
      );

      await diary.go(TodayRoutes.today);
      if (!due) {
        expect(find.byType(IntakesCard), findsOneWidget);
        expect(find.text('Medicines and supplements today'), findsNothing);
        expect(noRecord, findsNothing);
        // Понеделник, 21.12, е избран ден.
        await diary.push(TreatmentRoutes.intakes(Day(2026, 12, 21)));
        expect(noRecord, findsNWidgets(3));
        return;
      }
      expect(noRecord, findsNWidgets(3));
      expect(find.textContaining('1 ml, dose 1 of 3'), findsOneWidget);
      expect(find.textContaining('2 ml, dose 2 of 3'), findsOneWidget);
      expect(find.textContaining('3.5 ml, dose 3 of 3'), findsOneWidget);
      await tester.tapOn(find.text('Given').at(1));
      final saved = await diary.container
          .read(intakesRepositoryProvider)
          .forChild(childId);
      expect(saved.single.plannedTime, const ClockTime(14, 0));
      expect(noRecord, findsNWidgets(2));
      // Понеделник не е избран.
      await diary.push(TreatmentRoutes.intakes(Day(2026, 12, 21)));
      expect(noRecord, findsNothing);
      expect(
        find.text('There is nothing in the plan for this day.'),
        findsOneWidget,
      );
    });
  }

  testWidgets('смяна на дните е промяна, а миналите дни помнят старите', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(
      const PlanItemsCompanion(
        name: Value('Example'),
        amount: Value('3'),
        unit: Value(DoseUnit.ml),
        times: Value([ClockTime(8, 0)]),
        weekdays: Value({1}),
      ),
    );
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('Mon'));
    await tester.tapOn(find.text('Tue'));
    await tester.tapOn(find.text('The treatment changed'));
    await tester.tapOn(find.text('Change applies from'));
    await tester.tapOn(find.text('OK'));
    await tester.tapOn(find.text('Save'));
    expect((await diary.items.byId(item.id))!.weekdays, {2});
    final change =
        (await diary.container
                .read(planChangesRepositoryProvider)
                .forChild(item.childId))
            .single;
    expect(change.type, PlanChangeType.daysChanged);
    expect(change.before, '3 ml, 08:00, Mon');
    expect(change.after, '3 ml, 08:00, Tue');
    for (final (day, count) in [(22, 1), (21, 1), (15, 0), (14, 1)]) {
      await diary.go(TreatmentRoutes.treatment);
      await diary.push(TreatmentRoutes.intakes(Day(2026, 12, day)));
      expect(noRecord, findsNWidgets(count), reason: '$day.12');
    }
  });

  testWidgets('„Всички дадени“ пипа само неотбелязаните за часа', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final childId = (await diary.child()).id;
    PlanItemsCompanion at8(String name) => PlanItemsCompanion(
      name: Value(name),
      times: const Value([ClockTime(8, 0), ClockTime(20, 0)]),
    );
    final first = await diary.addItem(at8('First'));
    await diary.addItem(at8('Second'));
    final repository = diary.container.read(intakesRepositoryProvider);
    await repository.mark(
      first,
      Day(2026, 12, 22),
      const ClockTime(8, 0),
      IntakeStatus.missed,
    );
    await diary.push(TreatmentRoutes.intakes());
    await tester.tapOn(find.text('All given').first);
    final saved = await repository.forChild(childId);
    expect(
      {for (final intake in saved) (intake.plannedTime!.hour, intake.status)},
      {(8, IntakeStatus.missed), (8, IntakeStatus.given)},
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await repository.forChild(childId)).single.planItemId, first.id);
  });
}
