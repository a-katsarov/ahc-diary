// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/details_routes.dart';
import 'package:ahc_diary/features/details/observation_text.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import 'details_support.dart';

void main() {
  setUpAll(loadAppFonts);

  test('числото се чете с точка и запетая, без норми и без догадки', () {
    double? read(String text, ObservationKind kind) =>
        parseMeasure(text, kind.measure!);
    expect(read('36,5', ObservationKind.temperature), 36.5);
    expect(read(' 36.55 ', ObservationKind.temperature), 36.55);
    expect(read('365', ObservationKind.temperature), isNull);
    expect(read('36,', ObservationKind.temperature), isNull);
    expect(read('-37', ObservationKind.temperature), isNull);
    expect(read('100', ObservationKind.oxygenSaturation), 100);
    expect(read('101', ObservationKind.oxygenSaturation), isNull);
    expect(read('0', ObservationKind.oxygenSaturation), isNull);
    expect(read('1,20', ObservationKind.pulse), isNull);
    expect(read('1,250', ObservationKind.weight), 1.25);
    expect(read('1,2505', ObservationKind.weight), isNull);
    expect(read('12.500,5', ObservationKind.weight), isNull);
  });

  group('настройката', () {
    testWidgets('всичко е изключено и се включва само за това дете', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
      await diary.push(DetailsRoutes.details);
      expect(find.text(diary.l10n.detailsNoneTitle), findsOneWidget);
      await diary.tapText(diary.l10n.detailsChoose);
      final switches = tester.widgetList<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(switches, hasLength(Detail.values.length));
      expect(switches.every((tile) => !tile.value), isTrue);

      // Две бързи докосвания: и двете остават.
      await tester.ensureVisible(
        find.text(diary.l10n.enumObservationTemperature),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(diary.l10n.enumObservationPulse));
      await tester.tap(find.text(diary.l10n.enumObservationTemperature));
      await tester.pumpAndSettle();
      await diary.tapText(diary.l10n.enumObservationWeight);
      final children = await diary.children;
      expect(children[0].enabledDetails, ['temperature', 'pulse', 'weight']);
      expect(children[1].enabledDetails, isEmpty);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(diary.l10n.enumObservationWeight), findsOneWidget);
      await diary.tapText('Второ');
      expect(find.text(diary.l10n.enumObservationWeight), findsNothing);
      expect(find.text(diary.l10n.detailsNoneTitle), findsOneWidget);
    });

    testWidgets('непознат код остава, а неуспешен запис се казва', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final id = await diary.childId();
      await diary.container
          .read(childrenRepositoryProvider)
          .patch(
            id,
            const ChildrenCompanion(
              enabledDetails: Value(['future', 'temperature']),
            ),
          );
      await diary.push(DetailsRoutes.settings(id));
      await diary.tapText(diary.l10n.enumObservationTemperature);
      expect((await diary.children).single.enabledDetails, ['future']);
      await diary.refuse('children');
      await diary.tapText(diary.l10n.enumObservationTemperature);
      expect(find.text(diary.l10n.commonSaveError), findsOneWidget);
      expect((await diary.children).single.enabledDetails, ['future']);
    });
  });

  group('записването', () {
    testWidgets('измерване: нищо не е избрано, грешното число се връща', (
      tester,
    ) async {
      final diary = await pumpDiary(
        tester,
        language: AppLanguage.bulgarian,
        children: ['Първо', 'Второ'],
      );
      final l10n = diary.l10n;
      await diary.turnOn([Detail.temperature]);
      await diary.push(DetailsRoutes.details);
      await diary.tapText(l10n.enumObservationTemperature);
      await diary.tapText(l10n.commonSave);
      expect(find.text(l10n.detailsDayMissing), findsOneWidget);
      expect(await diary.observations(), isEmpty);

      await diary.enter('Температура, °C', '378');
      await diary.tapText(l10n.detailsNow);
      await diary.tapText(l10n.commonSave);
      expect(find.textContaining('от 25 до 45'), findsWidgets);
      expect(await diary.observations(), isEmpty);

      await diary.enter('Температура, °C', '37,8');
      await diary.tapText(l10n.commonSave);
      final saved = (await diary.observations()).single;
      expect(saved.numericValue, 37.8);
      expect(saved.day, today);
      expect(saved.time, const ClockTime(14, 20));
      expect(await diary.observations(1), isEmpty);
      expect(find.text('Температура: 37,8\u00A0°C'), findsOneWidget);

      await diary.tapText(l10n.commonUndo);
      expect(await diary.observations(), isEmpty);
    });

    testWidgets('страничен ефект: край, сила и продукт по желание', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
      final l10n = diary.l10n;
      final product = await diary.product('Примерен продукт');
      await diary.product('Чужд продукт', index: 1);
      await diary.push(
        DetailsRoutes.add(await diary.childId(), Detail.symptom),
      );
      expect(find.text('Чужд продукт'), findsNothing);
      await diary.enter(l10n.detailsSymptomWhat, 'Rash');
      await diary.tapText(l10n.detailsYesterday);
      await diary.tapText(l10n.enumGradeModerate);
      await diary.tapText('Примерен продукт');
      await diary.tapText(l10n.commonSave);
      final saved = (await diary.observations()).single;
      expect(saved.kind, ObservationKind.symptom);
      expect(saved.day, today.addDays(-1));
      expect(saved.time, isNull);
      expect(saved.endedOn, isNull);
      expect(saved.grade, StateGrade.moderate);
      expect(saved.planItemId, product);

      await diary.push(DetailsRoutes.details);
      expect(
        find.textContaining('Since 21 December 2026, no end recorded'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Recorded with: Примерен продукт'),
        findsOneWidget,
      );
      // Второ докосване маха избора.
      await diary.tapText('Rash');
      await diary.tapText('Примерен продукт');
      await diary.tapText(l10n.enumGradeModerate);
      await diary.tapText(l10n.commonSave);
      final changed = (await diary.observations()).single;
      expect(changed.planItemId, isNull);
      expect(changed.grade, isNull);
      await diary.tapText(l10n.commonUndo);
      expect((await diary.observations()).single.planItemId, product);
    });

    testWidgets('краят не може да е преди началото', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final id = await diary.observe(
        ObservationKind.symptom,
        day: today.addDays(-5),
        until: today.addDays(-3),
        text: 'Rash',
      );
      await diary.push(DetailsRoutes.edit(id));
      await diary.tapText(diary.l10n.detailsYesterday);
      expect(find.text(diary.l10n.detailsEndBeforeStart), findsOneWidget);
      await diary.tapText(diary.l10n.commonSave);
      expect((await diary.observations()).single.day, today.addDays(-5));
    });

    testWidgets('час, който още не е дошъл, не се записва', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final id = await diary.observe(
        ObservationKind.pulse,
        day: today.addDays(-1),
        time: const ClockTime(20, 0),
        value: 100,
      );
      await diary.push(DetailsRoutes.edit(id));
      await diary.tapText(diary.l10n.detailsToday);
      await diary.tapText(diary.l10n.commonSave);
      expect(find.text(diary.l10n.detailsTimeAhead), findsWidgets);
      expect((await diary.observations()).single.day, today.addDays(-1));
    });

    testWidgets('полунощ, докато формата е отворена: „Сега“ е новият ден', (
      tester,
    ) async {
      // 23:58 и после 00:03 софийско време.
      var now = DateTime.utc(2026, 12, 22, 21, 58);
      final diary = await pumpDiary(
        tester,
        children: ['Първо'],
        clock: () => now,
      );
      await diary.push(DetailsRoutes.add(await diary.childId(), Detail.pulse));
      await diary.enter('Pulse, beats per minute', '104');
      now = DateTime.utc(2026, 12, 22, 22, 3);
      await tester.pump(const Duration(minutes: 5));
      await tester.pumpAndSettle();
      await diary.tapText(diary.l10n.detailsNow);
      await diary.tapText(diary.l10n.commonSave);
      final saved = (await diary.observations()).single;
      expect(saved.day, today.addDays(1));
      expect(saved.time, const ClockTime(0, 3));
    });

    testWidgets('записано в друга часова зона се поправя, без да се спори', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final id = await diary.observe(
        ObservationKind.temperature,
        day: today.addDays(1),
        time: const ClockTime(1, 30),
        value: 36.5,
      );
      await diary.push(DetailsRoutes.edit(id));
      await diary.enter('Temperature, °C', '36.75');
      await diary.tapText(l10n.commonSave);
      final saved = (await diary.observations()).single;
      expect(saved.numericValue, 36.75);
      expect(saved.day, today.addDays(1));
      await diary.push(DetailsRoutes.details);
      expect(find.text('Temperature: 36.75\u00A0°C'), findsOneWidget);
    });

    testWidgets('нова дата в бъдещето не се записва', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      await diary.push(
        DetailsRoutes.add(
          await diary.childId(),
          Detail.weight,
          day: today.addDays(1),
        ),
      );
      await diary.enter('Weight, kg', '18,4');
      await diary.tapText(diary.l10n.commonSave);
      expect(find.text(diary.l10n.detailsDayAhead), findsWidgets);
      expect(await diary.observations(), isEmpty);
    });

    testWidgets('умение и изследване искат избран вид', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final child = await diary.childId();
      await diary.push(DetailsRoutes.add(child, Detail.skill, day: today));
      await diary.enter(l10n.detailsSkillWhat, 'Stairs');
      await diary.tapText(l10n.commonSave);
      expect(find.text(l10n.detailsKindMissing), findsWidgets);
      await diary.tapText(l10n.enumObservationSkillLost);
      await diary.tapText(l10n.commonSave);
      await diary.push(DetailsRoutes.add(child, Detail.test, day: today));
      await diary.tapText(l10n.enumObservationEeg);
      await diary.tapText(l10n.commonSave);
      expect([
        for (final item in await diary.observations()) item.kind,
      ], unorderedEquals([ObservationKind.skillLost, ObservationKind.eeg]));
    });

    testWidgets('процедура: „не е отговорено“ не е „без усложнения“', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final child = await diary.childId();
      await diary.push(DetailsRoutes.add(child, Detail.procedure, day: today));
      await diary.enter(l10n.detailsProcedureWhat, 'Scan');
      await diary.tapText(l10n.commonSave);
      final saved = (await diary.observations()).single;
      expect(saved.anaesthesia, isNull);
      expect(saved.hadComplications, isNull);

      await diary.push(DetailsRoutes.edit(saved.id));
      await diary.tap(find.text(l10n.commonYes).first);
      await diary.tap(find.text(l10n.commonYes).last);
      await diary.enter(l10n.detailsComplicationsWhat, 'Slow waking');
      await diary.tapText(l10n.commonSave);
      final changed = (await diary.observations()).single;
      expect(changed.anaesthesia, Answer.yes);
      expect(changed.hadComplications, Answer.yes);
      expect(changed.complications, 'Slow waking');
    });

    testWidgets('друг вид не носи скрити упойка и усложнения', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final id = await diary.observe(ObservationKind.visit, text: 'Check-up');
      await diary.container
          .read(observationsRepositoryProvider)
          .patch(
            id,
            const ObservationsCompanion(
              anaesthesia: Value(Answer.yes),
              hadComplications: Value(Answer.yes),
              complications: Value('Slow waking'),
            ),
          );
      await diary.push(DetailsRoutes.edit(id));
      await tester.enterText(find.text('Check-up').last, 'Visit');
      await diary.tapText(diary.l10n.commonSave);
      final saved = (await diary.observations()).single;
      expect(saved.description, 'Visit');
      expect(saved.anaesthesia, isNull);
      expect(saved.hadComplications, isNull);
      expect(saved.complications, isNull);
    });

    testWidgets('изтриване с „Отмени“', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final id = await diary.observe(ObservationKind.visit, text: 'Check-up');
      await diary.push(DetailsRoutes.details);
      await diary.tap(find.textContaining('Check-up'));
      await diary.tapText(diary.l10n.commonDelete);
      expect(await diary.observations(), isEmpty);
      expect(find.text(diary.l10n.detailsNothingRecorded), findsOneWidget);
      await diary.tapText(diary.l10n.commonUndo);
      expect((await diary.observations()).single.id, id);
    });

    testWidgets('неуспешен запис: казва се и написаното остава', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      await diary.push(
        DetailsRoutes.add(await diary.childId(), Detail.visit, day: today),
      );
      await diary.enter(l10n.detailsVisitWhat, 'Neurologist');
      await diary.refuse('observations');
      await diary.tapText(l10n.commonSave);
      expect(find.text(l10n.commonSaveError), findsOneWidget);
      expect(find.text('Neurologist'), findsOneWidget);
      expect(await diary.observations(), isEmpty);
      // Незаписаното не се губи и при „Назад“.
      await tester.tap(find.byTooltip(l10n.commonBack));
      await tester.pumpAndSettle();
      expect(find.text(l10n.childDiscardTitle), findsOneWidget);
    });
  });

  group('списъкът', () {
    testWidgets('скритото поле не крие записаното; филтърът е по вид', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
      final l10n = diary.l10n;
      await diary.observe(ObservationKind.pulse, value: 104);
      await diary.observe(ObservationKind.symptom, text: 'Rash');
      await diary.observe(ObservationKind.symptom, text: 'Other', index: 1);
      await diary.push(DetailsRoutes.details);
      expect(find.text('Rash'), findsOneWidget);
      expect(find.text('Other'), findsNothing);
      await diary.tapText(l10n.enumObservationPulse);
      expect(find.text('Rash'), findsNothing);
      expect(find.textContaining('104'), findsOneWidget);
      await diary.tapText('Второ');
      expect(find.text('Other'), findsOneWidget);
      expect(find.textContaining('104'), findsNothing);
    });

    testWidgets('пациентът е само за четене', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final patient = await diary.patient();
      await diary.push(DetailsRoutes.detailsFor(patient.child));
      expect(find.text('Обрив'), findsOneWidget);
      expect(find.text(l10n.detailsAdd), findsNothing);
      expect(find.text(l10n.detailsChoose), findsNothing);
      await diary.tapText('Обрив');
      expect(find.text(l10n.commonSave), findsNothing);
      expect(find.text(l10n.commonDelete), findsNothing);
      expect(find.byType(TextField), findsNothing);
      await diary.go(DetailsRoutes.add(patient.child, Detail.pulse));
      expect(find.text(l10n.commonSave), findsNothing);
      await diary.go(DetailsRoutes.settings(patient.child));
      expect(find.byType(SwitchListTile), findsNothing);
    });
  });
}
