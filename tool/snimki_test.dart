// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/database_error_page.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/more/more_routes.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support/pump_app.dart';
import '../test/widgets/widgets_test.dart' show Gallery, pumpWidgetInApp;

import 'package:ahc_diary/l10n/app_localizations.dart';

final _bg = lookupAppLocalizations(const Locale('bg'));

// Снимки на екраните с истинските шрифтове, за сравнение с мокъпа.
// Не е в test/, защото рисуването е различно на различни машини.
// Пуска се с: flutter test --update-goldens tool/snimki_test.dart

const _folder = '../build/screenshots';

/// Както в приложението: екранът чете чакащите бързи записи.
Widget _scoped(Widget page) => ProviderScope(child: page);

void main() {
  setUpAll(loadAppFonts);
  // Без това сенките в тест се рисуват като черни рамки.
  setUp(() => debugDisableShadows = false);

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_folder/$name.png'),
  );

  for (final (language, theme) in [
    (AppLanguage.bulgarian, ThemeChoice.light),
    (AppLanguage.english, ThemeChoice.dark),
  ]) {
    testWidgets('екрани ${language.code} ${theme.name}', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        children: language == AppLanguage.bulgarian
            ? ['Пример', 'Проба']
            : ['Example', 'Sample'],
      );
      final screens = {
        'dnes': TodayRoutes.today,
        'spravki': ReportsRoutes.reports,
        'oshte': MoreRoutes.more,
        'nastroyki': SettingsRoutes.settings,
        'deca': ChildrenRoutes.list,
        'novo-dete': ChildrenRoutes.add,
      };
      for (final MapEntry(key: name, value: route) in screens.entries) {
        await diary.go(TodayRoutes.today);
        route.split('/').length > 2 ||
                route == SettingsRoutes.settings ||
                route == ChildrenRoutes.list
            ? await diary.push(route)
            : await diary.go(route);
        await shoot('$name-${language.code}-${theme.name}');
      }
      debugDisableShadows = true;
    });
  }

  testWidgets('без деца и 200 % текст', (tester) async {
    await pumpDiary(tester, language: AppLanguage.bulgarian);
    await shoot('parvo-startirane-bg-light');
    debugDisableShadows = true;
  });

  testWidgets('дете: форма и изтриване', (tester) async {
    final diary = await pumpDiary(
      tester,
      language: AppLanguage.bulgarian,
      children: ['Пример', 'Проба'],
    );
    final all = await diary.container.read(childrenProvider.future);
    await diary.push(ChildrenRoutes.edit(all.first.id));
    await shoot('dete-bg-light');
    await tester.ensureVisible(find.text(_bg.childDelete));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_bg.childDelete));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Откажи'));
    await tester.pumpAndSettle();
    await shoot('dete-iztrivane-bg-light');
    debugDisableShadows = true;
  });

  for (final (theme, scale) in [
    (ThemeChoice.dark, 1.0),
    (ThemeChoice.light, 2.0),
    (ThemeChoice.dark, 2.0),
  ]) {
    testWidgets('първо стартиране и деца ${theme.name} $scale', (tester) async {
      final suffix = '${scale == 2 ? '200-' : ''}bg-${theme.name}';
      await pumpDiary(
        tester,
        language: AppLanguage.bulgarian,
        theme: theme,
        textScale: scale,
      );
      await shoot('parvo-startirane-$suffix');
      final diary = await pumpDiary(
        tester,
        language: AppLanguage.bulgarian,
        theme: theme,
        textScale: scale,
        children: ['Пример', 'Проба'],
      );
      await diary.push(ChildrenRoutes.list);
      await shoot('deca-$suffix');
      debugDisableShadows = true;
    });
  }

  testWidgets('липсващ дневник', (tester) async {
    await pumpWidgetInApp(
      tester,
      _scoped(
        DatabaseErrorPage(
          problem: DatabaseProblem.missing,
          onRetry: () {},
          onStartNew: ({required importArchive}) async => true,
        ),
      ),
      language: 'bg',
    );
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await shoot('lipsvasht-dnevnik-bg-light');
    debugDisableShadows = true;
  });

  testWidgets('днес при 200 %', (tester) async {
    await pumpDiary(
      tester,
      language: AppLanguage.bulgarian,
      textScale: 2,
      children: ['Пример', 'Проба'],
    );
    await shoot('dnes-200-bg-light');
    debugDisableShadows = true;
  });

  testWidgets('неотворена база', (tester) async {
    await pumpWidgetInApp(
      tester,
      _scoped(
        DatabaseErrorPage(problem: DatabaseProblem.keyMissing, onRetry: () {}),
      ),
      language: 'bg',
    );
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await shoot('greshka-baza-bg-light');
    debugDisableShadows = true;
  });

  for (final (language, brightness) in [
    ('bg', Brightness.light),
    ('en', Brightness.dark),
  ]) {
    testWidgets('компоненти $language', (tester) async {
      await pumpWidgetInApp(
        tester,
        const Gallery(),
        language: language,
        brightness: brightness,
        width: 390,
      );
      tester.view.physicalSize = const Size(390, 2150);
      await tester.pumpAndSettle();
      await shoot('komponenti-$language-${brightness.name}');
      debugDisableShadows = true;
    });
  }
}
