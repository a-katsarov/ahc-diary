// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/app/diary_app.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/episode/support.dart';
import '../test/support/filled_diary.dart';
import '../test/support/pump_app.dart';

// Екраните, които останалите снимки показват само в светла тема.
// Пуска се с: flutter test --update-goldens tool/snimki_tamni_test.dart

void main() {
  setUpAll(loadAppFonts);
  setUp(() => debugDisableShadows = false);

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('../build/screenshots/$name-bg-dark.png'),
  );

  testWidgets('база: неотворена и липсваща', (tester) async {
    for (final (name, problem, child) in [
      ('greshka-baza', DatabaseProblem.keyMissing, null),
      ('lipsvasht-dnevnik', DatabaseProblem.missing, 'old-child'),
    ]) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            settingsStoreProvider.overrideWithValue(
              SettingsStore.inMemory({
                'app.language': 'bg',
                'app.theme': 'dark',
                'app.activeChildId': ?child,
              }),
            ),
            dataDirectoryProvider.overrideWithValue(
              Directory('/no-such-test-folder'),
            ),
            databaseOpeningProvider.overrideWith(
              (ref) => throw DatabaseOpenException(problem),
            ),
          ],
          child: const DiaryApp(),
        ),
      );
      await tester.pumpAndSettle();
      await shoot(name);
    }
    debugDisableShadows = true;
  });

  testWidgets('дете, снимка на опаковка и подробности', (tester) async {
    final filled = await pumpFilledDiary(
      tester,
      language: AppLanguage.bulgarian,
      theme: ThemeChoice.dark,
      textScale: 1,
      size: const Size(390, 844),
    );
    final diary = filled.diary;
    for (final (file, screen) in [
      ('podrobnosti-pacient', 'подробности на пациент'),
      ('podrobnosti-istoriya-pristap', 'история на пристъп'),
      ('podrobnosti-snimka', 'снимка на опаковка'),
    ]) {
      await diary.push(filled.screens[screen]!);
      final image = find.byType(Image);
      if (image.evaluate().isNotEmpty) {
        // Разчитането на снимката е извън времето на теста.
        await tester.runAsync(
          () => precacheImage(
            tester.widget<Image>(image).image,
            tester.element(image),
          ),
        );
        await tester.pumpAndSettle();
      }
      await shoot(file);
    }
    final child = (await diary.container.read(childrenProvider.future)).first;
    await diary.push(ChildrenRoutes.edit(child.id));
    await shoot('dete');
    await diary.tapText('Изтрий детето');
    await tester.ensureVisible(find.text('Откажи'));
    await tester.pumpAndSettle();
    await shoot('dete-iztrivane');
    debugDisableShadows = true;
  });

  testWidgets('въпросите в пристъпа', (tester) async {
    final diary = await pumpDiary(
      tester,
      language: AppLanguage.bulgarian,
      theme: ThemeChoice.dark,
      children: ['Пример', 'Проба'],
    );
    await diary.container
        .read(childrenRepositoryProvider)
        .patch(
          diary.childId,
          const ChildrenCompanion(
            doctorPlan: Value('Измислен план от лекаря.'),
          ),
        );
    final id = await diary.addEpisode(
      ('2026-12-22', '14:00'),
      null,
      type: EpisodeType.seizure,
    );
    await diary.push(EpisodeRoutes.liveOf(id));
    await shoot('zapisvane-plan-ot-lekarya');
    final tile = find.widgetWithText(ChoiceTile, 'Боли');
    await diary.tap(tile);
    await diary.tap(tile);
    await shoot('zapisvane-mina-li');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await diary.tapText('Премести при друго дете');
    await shoot('zapisvane-mestene');
    debugDisableShadows = true;
  });
}
