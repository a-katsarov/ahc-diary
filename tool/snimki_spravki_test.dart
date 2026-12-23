// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/reports/reports_screens_test.dart' show pumpSample;
import '../test/support/pump_app.dart';

// Снимки на справките с измислени записи.
// flutter test --update-goldens tool/snimki_spravki_test.dart

void main() {
  setUpAll(loadAppFonts);
  setUp(() => debugDisableShadows = false);

  for (final (language, theme, scale) in [
    (AppLanguage.bulgarian, ThemeChoice.light, 1.0),
    (AppLanguage.english, ThemeChoice.dark, 1.0),
    (AppLanguage.bulgarian, ThemeChoice.light, 2.0),
  ]) {
    testWidgets('справки ${language.code} ${theme.name} $scale', (
      tester,
    ) async {
      final (diary, sample) = await pumpSample(
        tester,
        openEpisode: true,
        details: true,
        language: language,
        theme: theme,
        textScale: scale,
        size: Size(390, scale > 1 ? 4200 : 2000),
      );
      final suffix = '${language.code}-${theme.name}${scale > 1 ? '-200' : ''}';
      Future<void> shoot(String name) => expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../build/screenshots/spravki-$name-$suffix.png'),
      );
      await diary.go(ReportsRoutes.reports);
      await shoot('kalendar');
      await tester.tap(find.byType(Tab).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.expand_more).first);
      await tester.pumpAndSettle();
      await shoot('liniya');
      await tester.ensureVisible(find.byType(Tab).at(2));
      await tester.tap(find.byType(Tab).at(2));
      await tester.pumpAndSettle();
      await shoot('faktori');
      final index = sample.sources.index;
      final empty = daysBetween(
        index.firstDay,
        Day(2026, 12, 21),
      ).lastWhere((day) => index.category(day) == DayCategory.noData);
      await diary.push(ReportsRoutes.day(empty));
      await shoot('prazen-den');
      await diary.push(ReportsRoutes.day(Day(2026, 12, 18)));
      await shoot('den');
      await diary.push(ReportsRoutes.day(Day(2026, 12, 11)));
      await shoot('den-podrobnosti');
      await diary.push(ReportsRoutes.day(Day(2026, 12, 8)));
      await shoot('den-veriga');
      // Както се вижда пристъп на пациент: без отваряне, с всичко записано.
      await diary.push(
        ReportsRoutes.day(Day(2026, 12, 8), childId: sample.childId),
      );
      await shoot('den-veriga-pacient');
      await diary.push(
        ReportsRoutes.day(Day(2026, 12, 9), childId: sample.childId),
      );
      await shoot('den-pomosht-pacient');
      await diary.go(ReportsRoutes.reports);
      await diary.push(ReportsRoutes.doctorReport);
      tester.view.physicalSize = Size(390, scale > 1 ? 8800 : 4500);
      await tester.pumpAndSettle();
      await shoot('otchet');
      debugDisableShadows = true;
    });
  }

  // Най-тесните телефони: клетката е 48 dp на 360 и колкото се може на 320.
  for (final width in [360.0, 320.0]) {
    testWidgets('календар на ${width.round()} dp', (tester) async {
      final (diary, _) = await pumpSample(
        tester,
        language: AppLanguage.bulgarian,
        size: Size(width, 1500),
      );
      await diary.go(ReportsRoutes.reports);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '../build/screenshots/spravki-kalendar-${width.round()}-bg-light.png',
        ),
      );
      debugDisableShadows = true;
    });
  }
}
