// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/formats.dart';
import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/details_routes.dart';
import 'package:ahc_diary/features/details/observation_text.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_support.dart';
import '../../support/pump_app.dart';
import '../../widgets/widgets_test.dart' show pumpWidgetInApp;
import '../backup/backup_fakes.dart';
import '../details/details_support.dart';

/// Човекът в дневника може да е на всяка възраст.
void main() {
  setUpAll(loadAppFonts);
  final born = Day(1954, 5, 4);

  for (final language in AppLanguage.values) {
    testWidgets('човек на 72 години и 95 кг, от създаването до внасянето: '
        '${language.code}', (tester) async {
      final diary = await pumpDiary(tester, language: language);
      final l10n = lookupAppLocalizations(Locale(language.code));
      final formats = Formats(l10n);
      final age = formats.age(born, today);
      expect(ageInYears(born, today), 72);

      await diary.push(ChildrenRoutes.add);
      // Нито едно поле не предполага възраст.
      for (final field in tester.widgetList<TextField>(
        find.descendant(
          of: find.byType(BirthDateField),
          matching: find.byType(TextField),
        ),
      )) {
        expect(field.controller!.text, isEmpty);
      }
      await tester.enterText(find.byType(TextField).first, 'Примерно');
      await enterBirthDate(tester, born);
      expect(find.text('${formats.fullDate(born)}, $age'), findsOneWidget);
      await diary.tapText(l10n.setupSaveContinue);
      final saved = (await diary.children).single;
      expect(saved.birthDate, born);

      // Поправка само на деня.
      await diary.push(ChildrenRoutes.edit(saved.id));
      expect(find.text('${formats.fullDate(born)}, $age'), findsOneWidget);
      final corrected = Day(1954, 5, 14);
      await enterBirthDate(tester, corrected);
      await diary.tapText(l10n.commonSave);
      expect((await diary.children).single.birthDate, corrected);

      await diary.push(DetailsRoutes.add(saved.id, Detail.weight, day: today));
      await diary.enter(
        '${l10n.enumObservationWeight}, ${l10n.unitOf(ObservationKind.weight)}',
        '95',
      );
      await diary.tapText(l10n.commonSave);
      final weight = (await diary.observations()).single;
      expect((weight.kind, weight.numericValue), (ObservationKind.weight, 95));

      await diary.push(EmergencyRoutes.card);
      expect(find.text('Примерно, $age'), findsOneWidget);
      expect(
        find.text(l10n.emergencyBorn(formats.fullDate(corrected))),
        findsOneWidget,
      );
      expect(find.textContaining('95'), findsWidgets);

      await diary.go(ReportsRoutes.doctorReport);
      expect(
        find.text(l10n.reportsReportHeading('Примерно', age)),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);

      final read = diary.container.read;
      final file = await BackupService(
        db: diary.database,
        settings: read(settingsStoreProvider),
        deviceId: read(settingsProvider).deviceId,
        clock: () => testNow,
        undo: MemoryUndoStore(),
        run: runHere,
        cost: cheapCost,
      ).create(password: testPassword);
      final other = Phone('Друг')..undo = MemoryUndoStore();
      final preview = await other.service.preview(await other.open(file));
      await other.service.apply(preview);
      final brought = (await other.children.own()).single;
      expect(brought.birthDate, corrected);
      expect(
        (await other.observations.forChild(brought.id)).single.numericValue,
        95,
      );
    });

    testWidgets('рождената дата се събира при 320 и 200 %: '
        '${language.code}', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        textScale: 2,
        size: const Size(320, 640),
      );
      final l10n = lookupAppLocalizations(Locale(language.code));
      await diary.push(ChildrenRoutes.add);
      await diary.tapText(l10n.setupSaveContinue);
      expect(find.text(l10n.childBirthDateMissing), findsOneWidget);
      await enterBirthDate(tester, born);
      expect(find.text(l10n.childBirthDateMissing), findsNothing);
      expect(tester.takeException(), isNull);
      expectWholeWords(tester, 'рождена дата');
    });
  }

  test('невъзможните дати се отказват, а 120 години не', () {
    Day? parse(String d, String m, String y) =>
        BirthDateField.parse(d, m, y, today);
    expect(parse('4', '5', '1954'), born);
    expect(parse('04', '05', '1954'), born);
    expect(parse('1', '1', '1906'), Day(1906, 1, 1));
    expect(parse('22', '12', '2026'), today);
    for (final (d, m, y) in [
      ('31', '12', '1905'),
      ('23', '12', '2026'),
      ('31', '2', '2000'),
      ('29', '2', '2001'),
      ('1', '13', '2000'),
      ('0', '1', '2000'),
      ('4', '5', '54'),
      ('4', '5', ''),
    ]) {
      expect(parse(d, m, y), isNull, reason: '$d.$m.$y');
    }
  });

  testWidgets('недописана дата не се губи с „Назад“ без въпрос', (
    tester,
  ) async {
    final diary = await pumpDiary(tester);
    await diary.push(ChildrenRoutes.add);
    await tester.enterText(find.byType(TextField).at(1), '4');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('дата, написана на ръка в прозореца, се приема и без „г.“', (
    tester,
  ) async {
    Day? chosen;
    await pumpWidgetInApp(
      tester,
      Scaffold(
        body: DateField(
          label: 'Дата',
          value: null,
          first: Day(1906, 1, 1),
          last: today,
          onChanged: (day) => chosen = day,
        ),
      ),
      language: 'bg',
    );
    for (final typed in [
      '4.05.1954',
      '04.05.1954 ',
      '4.05.1954 г.',
      '4.5.1954г',
    ]) {
      chosen = null;
      await tester.tap(find.byType(DateField));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), typed);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(chosen, born, reason: typed);
    }
  });
}
