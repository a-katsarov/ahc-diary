// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show IconData, Icons;

import '../../support/pump_app.dart';
import 'plan_support.dart';

// Прякото „Пропуснато“ до „Дадено“ и ясното „Няма запис“.

final _today = Day(2026, 12, 22);
const _eight = ClockTime(8, 0);

void main() {
  setUpAll(loadAppFonts);

  Future<TestDiary> open(
    WidgetTester tester, {
    List<ClockTime> times = const [_eight],
    List<String> names = const ['Example'],
  }) async {
    final diary = await pumpDiary(
      tester,
      size: const Size(390, 2000),
      children: ['Първо'],
    );
    for (final name in names) {
      await diary.addItem(
        PlanItemsCompanion(
          name: Value(name),
          amount: const Value('3'),
          unit: const Value(DoseUnit.ml),
          times: Value(times),
          startedOn: Value(Day(2026, 12, 1)),
        ),
      );
    }
    return diary;
  }

  Future<List<Intake>> intakes(TestDiary diary) async => diary.container
      .read(intakesRepositoryProvider)
      .forChild((await diary.child()).id);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder inPill(IconData icon) =>
      find.descendant(of: find.byType(ChoicePill), matching: find.byIcon(icon));

  for (final (place, isToday) in [('Днес', true), ('Приеми по дни', false)]) {
    group('$place:', () {
      Future<void> show(TestDiary diary) => isToday
          ? diary.go(TodayRoutes.today)
          : diary.push(TreatmentRoutes.intakes());

      testWidgets('едно докосване записва „пропуснато“, с „Отмени“', (
        tester,
      ) async {
        final diary = await open(tester);
        await show(diary);
        expect(noRecord, findsOneWidget);
        expect(find.byIcon(Icons.pending_outlined), findsOneWidget);
        await tester.tapOn(find.text('Missed'));
        final saved = (await intakes(diary)).single;
        expect(saved.status, IntakeStatus.missed);
        expect(saved.plannedTime, _eight);
        expect((saved.takenAt, saved.actualAmount), (null, null));
        expect(find.text('Saved: Example, 08:00, missed.'), findsOneWidget);
        expect(noRecord, findsNothing);
        // Без отметката, която стои при „дадено“.
        expect(inPill(Icons.close), findsOneWidget);
        expect(inPill(Icons.check), findsNothing);
        await tap(tester, find.text('Undo'));
        expect(await intakes(diary), isEmpty);
        expect(noRecord, findsOneWidget);
      });

      testWidgets('второ докосване отваря листа и нищо не сменя', (
        tester,
      ) async {
        final diary = await open(tester);
        await show(diary);
        await tester.tapOn(find.text('Missed'));
        await tap(tester, find.text('Missed').first);
        expect(find.text('Remove the mark'), findsOneWidget);
        expect((await intakes(diary)).single.status, IntakeStatus.missed);
        await tester.tapOn(find.text('Remove the mark'));
        expect(await intakes(diary), isEmpty);
        expect(noRecord, findsOneWidget);
      });

      testWidgets('за час, който не е дошъл, първо пита', (tester) async {
        final diary = await open(tester, times: const [ClockTime(20, 0)]);
        await show(diary);
        await tester.tapOn(find.text('Missed'));
        expect(find.text('20:00 has not come yet'), findsOneWidget);
        await tap(tester, find.text('Cancel'));
        expect(await intakes(diary), isEmpty);
        expect(noRecord, findsOneWidget);
        await tester.tapOn(find.text('Missed'));
        await tap(tester, find.text('Mark it'));
        expect((await intakes(diary)).single.status, IntakeStatus.missed);
      });
    });
  }

  testWidgets('„Пропуснато“ върху дадено не го презаписва', (tester) async {
    final diary = await open(tester);
    await diary.push(TreatmentRoutes.intakes());
    await tester.tapOn(find.text('Given'));
    await tester.tapOn(find.text('Missed'));
    // Отворен е листът, а записът е същият.
    expect(find.text('Remove the mark'), findsOneWidget);
    expect((await intakes(diary)).single.status, IntakeStatus.given);
  });

  testWidgets('„Всички дадени“ пази вече пропуснатото', (tester) async {
    final diary = await open(tester, names: ['First', 'Second', 'Third']);
    await diary.push(TreatmentRoutes.intakes());
    expect(find.text('Missed'), findsNWidgets(3));
    await tester.tapOn(find.text('Missed').first);
    await tester.tapOn(find.text('All given'));
    final statuses = [
      for (final intake in await intakes(diary)) intake.status.name,
    ]..sort();
    expect(statuses, ['given', 'given', 'missed']);
  });

  group('междувременно отбелязано не се презаписва:', () {
    for (final (first, second, kept) in [
      ('Given', 'Missed', IntakeStatus.given),
      ('Missed', 'Given', IntakeStatus.missed),
    ]) {
      testWidgets('„$first“ и веднага „$second“', (tester) async {
        final diary = await open(tester);
        await diary.go(TodayRoutes.today);
        await tester.ensureVisible(find.text(first));
        await tester.pumpAndSettle();
        // Без кадър между двете: екранът още показва „Няма запис“.
        await tester.tap(find.text(first));
        await tester.tap(find.text(second));
        await tester.pumpAndSettle();
        expect((await intakes(diary)).single.status, kept);
        expect(find.text('Remove the mark'), findsOneWidget);
        final chosen = tester
            .widgetList<ChoiceTile>(find.byType(ChoiceTile))
            .where((tile) => tile.selected);
        expect(chosen.single.label, first);
      });
    }

    for (final (tapped, other) in [
      ('Missed', IntakeStatus.given),
      ('Given', IntakeStatus.missed),
    ]) {
      testWidgets('„$tapped“ за бъдещ час, докато въпросът е отворен', (
        tester,
      ) async {
        const evening = ClockTime(20, 0);
        final diary = await open(tester, times: const [evening]);
        await diary.go(TodayRoutes.today);
        await tester.tapOn(find.text(tapped));
        expect(find.text('20:00 has not come yet'), findsOneWidget);
        // Отговорът идва от известието.
        final item = (await diary.items.forChild((await diary.child()).id))
            .single;
        await diary.container
            .read(intakesRepositoryProvider)
            .mark(item, _today, evening, other);
        await tester.pumpAndSettle();
        await tap(tester, find.text('Mark it'));
        expect((await intakes(diary)).single.status, other);
        expect(find.text('Remove the mark'), findsOneWidget);
      });
    }

    testWidgets('„Всички дадени“ записва само останалите', (tester) async {
      final diary = await open(tester, names: ['First', 'Second', 'Third']);
      await diary.go(TodayRoutes.today);
      await tester.ensureVisible(find.text('All given'));
      await tester.pumpAndSettle();
      final items = await diary.items.forChild((await diary.child()).id);
      final missed = items.firstWhere((item) => item.name == 'Second');
      await diary.container
          .read(intakesRepositoryProvider)
          .mark(missed, _today, _eight, IntakeStatus.missed);
      await tester.tap(find.text('All given'));
      await tester.pumpAndSettle();
      expect(
        {
          for (final intake in await intakes(diary))
            intake.planItemId: intake.status,
        },
        {
          for (final item in items)
            item.id: item.id == missed.id
                ? IntakeStatus.missed
                : IntakeStatus.given,
        },
      );
      expect(find.textContaining('2 doses, given'), findsOneWidget);
      // „Отмени“ не пипа отбелязаното междувременно.
      await tap(tester, find.text('Undo'));
      expect((await intakes(diary)).single.planItemId, missed.id);
    });
  });

  testWidgets('непопълненото остава непопълнено и в минал ден', (tester) async {
    final diary = await open(tester);
    await diary.push(TreatmentRoutes.intakes(Day(2026, 12, 10)));
    expect(noRecord, findsOneWidget);
    final pills = tester.widgetList<ChoicePill>(find.byType(ChoicePill));
    expect(pills.where((pill) => pill.selected), isEmpty);
    expect(await intakes(diary), isEmpty);
  });

  testWidgets('отбелязаното направо е в „Ден“ и в отчета', (tester) async {
    final diary = await open(tester, times: const [_eight, ClockTime(9, 0)]);
    await diary.go(TodayRoutes.today);
    await tester.tapOn(find.text('Missed').first);
    await diary.push(ReportsRoutes.day(_today));
    expect(
      find.textContaining(
        RegExp('missed', caseSensitive: false),
        findRichText: true,
      ),
      findsWidgets,
    );
    await diary.push(ReportsRoutes.doctorReport);
    expect(find.textContaining('missed 1, no record'), findsOneWidget);
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('бутоните се събират: ${language.code}, ${theme.name}, '
            '$scale', (tester) async {
          final diary = await pumpDiary(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 4000),
            children: ['Първо'],
          );
          for (final name in ['Example', 'Second']) {
            await diary.addItem(
              PlanItemsCompanion(
                name: Value(name),
                times: const Value([_eight, ClockTime(20, 0)]),
              ),
            );
          }
          for (final route in [TodayRoutes.today, TreatmentRoutes.intakes()]) {
            await diary.push(route);
            expect(tester.takeException(), isNull);
            expectWholeWords(tester, route);
            final pills = find.byType(ChoicePill);
            expect(pills, findsAtLeastNWidgets(8));
            for (final pill in pills.evaluate()) {
              expect(pill.size!.height, greaterThanOrEqualTo(48));
              expect(pill.size!.width, greaterThanOrEqualTo(48));
            }
          }
        });
      }
    }
  }
}
