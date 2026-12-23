// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/data/settings.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'filled_diary.dart';
import 'pump_app.dart';
import 'screen_checks.dart';

/// Екраните с истински записи на един език, в двете теми, при 100 и 200 %, на
/// най-тесния телефон. Всеки език е в свой файл, за да минава отделно.
void filledScreens(AppLanguage language) {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting(language.code);
  });

  for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('екраните с записи: ${language.code}, ${theme.name}, '
          '${(scale * 100).round()} %', (tester) async {
        final semantics = tester.ensureSemantics();
        final filled = await pumpFilledDiary(
          tester,
          language: language,
          theme: theme,
          textScale: scale,
          size: const Size(320, 640),
        );
        final problems = <String>[];
        for (final MapEntry(key: name, value: route)
            in filled.screens.entries) {
          await filled.diary.go(TodayRoutes.today);
          if (route != TodayRoutes.today) await filled.diary.push(route);
          for (final problem in await problemsOn(
            tester,
            language: language,
            tall: Size(320, scale > 1 ? 12000 : 6000),
          )) {
            problems.add('$name: $problem');
          }
        }
        semantics.dispose();
        expect(problems.toSet().join('\n'), isEmpty);
      });
    }
  }
}
