// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/daily/daily_routes.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/episode/episode_fields.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/episode/support.dart';
import '../test/features/today/today_test.dart' show fillDay;
import '../test/support/pump_app.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _bg = lookupAppLocalizations(const Locale('bg'));

// Снимки на екраните за записване, за сравнение с мокъпа.
// Пуска се с: flutter test --update-goldens tool/snimki_zapisvane_test.dart

const _folder = '../build/screenshots';

void main() {
  setUpAll(loadAppFonts);
  setUp(() => debugDisableShadows = false);

  Future<void> shoot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('$_folder/zapisvane-$name.png'),
  );

  for (final (language, theme, size, scale) in [
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(390, 844), 1.0),
    (AppLanguage.english, ThemeChoice.dark, const Size(390, 844), 1.0),
    // Дългите снимки показват целия екран наведнъж.
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(390, 3300), 1.0),
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(320, 640), 2.0),
  ]) {
    final name = [
      language.code,
      theme.name,
      if (size.height > 1000) 'cyal',
      if (scale > 1) '200',
    ].join('-');
    testWidgets('екрани $name', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        size: size,
        textScale: scale,
        children: ['Пример', 'Проба'],
      );
      await shoot('dnes-prazno-$name');
      final (done, open) = await fillDay(diary);
      for (final MapEntry(key: screen, value: route) in {
        'dnes': TodayRoutes.today,
        'sega': EpisodeRoutes.liveOf(open),
        'vaprosi': EpisodeRoutes.questions(done),
        'podrobnosti': EpisodeRoutes.details(done),
        'zabraven': EpisodeRoutes.details(open),
        'minal': EpisodeRoutes.past,
        'dneven': DailyRoutes.entry(),
      }.entries) {
        await diary.go(TodayRoutes.today);
        if (route != TodayRoutes.today) await diary.push(route);
        await shoot('$screen-$name');
      }
      debugDisableShadows = true;
    });
  }

  for (final (language, plan, pain, move) in [
    (
      AppLanguage.bulgarian,
      'Измислен план от лекаря.',
      'Боли',
      _bg.episodeMove,
    ),
    (
      AppLanguage.english,
      'A made-up plan from the doctor.',
      'In pain',
      _en.episodeMove,
    ),
  ]) {
    testWidgets('въпросите в пристъпа ${language.code}', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        children: ['Пример', 'Проба'],
      );
      await diary.container
          .read(childrenRepositoryProvider)
          .patch(diary.childId, ChildrenCompanion(doctorPlan: Value(plan)));
      final id = await diary.addEpisode(
        ('2026-12-22', '14:00'),
        null,
        type: EpisodeType.seizure,
      );
      await diary.push(EpisodeRoutes.liveOf(id));
      await shoot('plan-ot-lekarya-${language.code}');
      final tile = find.widgetWithText(ChoiceTile, pain);
      await diary.tap(tile);
      await diary.tap(tile);
      await shoot('mina-li-${language.code}');
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await diary.tapText(move);
      await shoot('mestene-${language.code}');
      debugDisableShadows = true;
    });
  }

  // Всички полета по желание, включени и отчасти попълнени.
  for (final (language, theme, size, scale) in [
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(390, 4200), 1.0),
    (AppLanguage.english, ThemeChoice.dark, const Size(390, 4200), 1.0),
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(320, 7600), 2.0),
  ]) {
    final name = '${language.code}-${theme.name}${scale > 1 ? '-200' : ''}';
    testWidgets('полета по желание $name', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        size: size,
        textScale: scale,
        children: ['Пример'],
      );
      await diary.container
          .read(childrenRepositoryProvider)
          .patch(
            diary.childId,
            ChildrenCompanion(
              enabledDetails: Value([for (final d in Detail.values) d.name]),
            ),
          );
      await diary.addEpisode(('2026-12-21', '20:00'), ('2026-12-21', '21:00'));
      final done = await diary.addEpisode(
        ('2026-12-22', '07:00'),
        ('2026-12-22', '08:00'),
        type: EpisodeType.other,
      );
      await diary.container
          .read(dayEntriesRepositoryProvider)
          .save(
            diary.childId,
            Day(2026, 12, 18),
            const DayEntriesCompanion(
              episodeStatus: Value(EpisodeDayStatus.none),
            ),
          );
      await diary.go(TodayRoutes.today);
      await shoot('dopalnitelni-nepopalneni-$name');
      final live = await diary.addEpisode(
        ('2026-12-22', '14:00'),
        null,
        type: EpisodeType.other,
      );
      final episodes = diary.container.read(episodesRepositoryProvider);
      for (final id in [done, live]) {
        await episodes.patch(
          id,
          const EpisodesCompanion(
            ownType: Value('отнесеност'),
            approximateCount: Value(8),
            severity: Value(Severity.severe),
            place: Value(Place.away),
          ),
        );
      }
      await diary.actions.startSign(live, EpisodeEventType.colourChange);
      await diary.actions.setResponds(live, Answer.no);
      await tester.pumpAndSettle();
      for (final MapEntry(key: screen, value: route) in {
        'dnes': TodayRoutes.today,
        'sega': EpisodeRoutes.liveOf(live),
        'podrobnosti': EpisodeRoutes.details(done),
        'dneven': DailyRoutes.entry(),
      }.entries) {
        await diary.go(TodayRoutes.today);
        if (route != TodayRoutes.today) await diary.push(route);
        await shoot('dopalnitelni-$screen-$name');
      }
      debugDisableShadows = true;
    });
  }

  // Степента, докато пристъпът тече.
  for (final (language, theme, size, scale) in [
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(390, 844), 1.0),
    (AppLanguage.english, ThemeChoice.dark, const Size(390, 844), 1.0),
    (AppLanguage.bulgarian, ThemeChoice.dark, const Size(390, 1900), 1.0),
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(320, 3600), 2.0),
  ]) {
    final name = [
      language.code,
      theme.name,
      if (size.height > 1000) 'cyal',
      if (scale > 1) '200',
    ].join('-');
    testWidgets('степен $name', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        size: size,
        textScale: scale,
        children: ['Пример'],
      );
      final id = await diary.addEpisode(
        ('2026-12-22', '14:00'),
        null,
        type: EpisodeType.dystonia,
      );
      await diary.actions.chooseSeverity(id, Severity.severe);
      await diary.push(EpisodeRoutes.liveOf(id));
      if (size.height < 1000) {
        await tester.ensureVisible(find.byType(SeverityNow));
        await tester.pumpAndSettle();
      }
      await shoot('stepen-$name');
      debugDisableShadows = true;
    });
  }
}
