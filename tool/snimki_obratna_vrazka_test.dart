// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/theme/app_theme.dart';
import 'package:ahc_diary/data/device/crash_log.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/feedback/startup_error.dart';
import 'package:ahc_diary/widgets/broken_part.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support/pump_app.dart';

// Екранът „Обратна връзка“ и картата на „Днес“ след срив.
// Пуска се с: flutter test --update-goldens tool/snimki_obratna_vrazka_test.dart

void main() {
  setUpAll(loadAppFonts);
  setUp(() => debugDisableShadows = false);

  for (final (name, language, theme, scale, size) in [
    (
      'bg-light',
      AppLanguage.bulgarian,
      ThemeChoice.light,
      1.0,
      const Size(390, 1400),
    ),
    (
      'en-dark',
      AppLanguage.english,
      ThemeChoice.dark,
      1.0,
      const Size(390, 1400),
    ),
    (
      '200-bg-light',
      AppLanguage.bulgarian,
      ThemeChoice.light,
      2.0,
      const Size(320, 3600),
    ),
  ]) {
    testWidgets(name, (tester) async {
      final bg = language == AppLanguage.bulgarian;
      final facts = DeviceFacts(
        version: '0.1.0 (1)',
        system: 'Android 16',
        model: 'Pixel 8',
        language: language.code,
        textPercent: (scale * 100).round(),
      );
      await pumpDiary(
        tester,
        language: language,
        theme: theme,
        textScale: scale,
        size: size,
        children: [bg ? 'Пример' : 'Example'],
        overrides: [
          crashLogProvider.overrideWithValue(
            CrashLog.inMemory(
              facts: () => facts,
              reports: [
                CrashReport(
                  day: Day(2026, 12, 22),
                  type: 'StateError',
                  frames: const [
                    '#0 ReportPage.build (report_page.dart:84)',
                    '#1 StatelessElement.build (package:flutter/framework.dart:5781)',
                  ],
                  facts: facts,
                  stage: CrashStage.stopped,
                  earlier: true,
                ),
              ],
            ),
          ),
        ],
      );
      Future<void> shoot(String screen) => expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../build/screenshots/$screen-$name.png'),
      );
      await shoot('dnes-sled-sriv');
      await tester.tap(find.text(bg ? 'Прегледай' : 'Review'));
      await tester.pumpAndSettle();
      await shoot('obratna-vrazka');
      debugDisableShadows = true;
    });
  }

  for (final (name, language, brightness, scale, size) in [
    ('bg-light', 'bg', Brightness.light, 1.0, const Size(390, 844)),
    ('en-dark', 'en', Brightness.dark, 1.0, const Size(390, 844)),
    ('200-bg-light', 'bg', Brightness.light, 2.0, const Size(320, 1500)),
  ]) {
    void phone(WidgetTester tester) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      tester.platformDispatcher
        ..textScaleFactorTestValue = scale
        ..localesTestValue = [Locale(language)]
        ..platformBrightnessTestValue = brightness;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearAllTestValues();
      });
    }

    testWidgets('неуспешно отваряне $name', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        StartupErrorApp(log: CrashLog.inMemory(), onRetry: () {}),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '../build/screenshots/neuspeshno-otvaryane-$name.png',
        ),
      );
      debugDisableShadows = true;
    });

    testWidgets('непоказана част $name', (tester) async {
      phone(tester);
      final part = BrokenPart(
        text: lookupAppLocalizations(Locale(language)).feedbackBrokenPart,
        textScale: scale,
        dark: brightness == Brightness.dark,
      );
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(brightness),
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) =>
                AppPage(title: context.l10n.navReports, children: [part]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../build/screenshots/nepokazana-chast-$name.png'),
      );
      debugDisableShadows = true;
    });

    testWidgets('след непоказан екран $name', (tester) async {
      await pumpDiary(
        tester,
        language: language == 'bg'
            ? AppLanguage.bulgarian
            : AppLanguage.english,
        theme: brightness == Brightness.dark
            ? ThemeChoice.dark
            : ThemeChoice.light,
        textScale: scale,
        size: size,
        children: [language == 'bg' ? 'Пример' : 'Example'],
        overrides: [
          crashLogProvider.overrideWithValue(
            CrashLog.inMemory(
              reports: [
                CrashReport(
                  day: Day(2026, 12, 21),
                  type: 'StateError',
                  frames: const [],
                  facts: DeviceFacts(
                    version: '0.1.0 (1)',
                    language: language,
                    textPercent: 100,
                  ),
                  stage: CrashStage.continued,
                  brokeScreen: true,
                  earlier: true,
                ),
              ],
            ),
          ),
        ],
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '../build/screenshots/dnes-nepokazan-ekran-$name.png',
        ),
      );
      debugDisableShadows = true;
    });
  }
}
