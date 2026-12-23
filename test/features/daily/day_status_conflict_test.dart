// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/theme/app_theme.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/days_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final language in AppLanguage.values) {
    testWidgets('различни отговори: кой какво и избор, ${language.code}', (
      tester,
    ) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        children: ['Едно'],
      );
      final l10n = lookupAppLocalizations(Locale(language.code));
      final day = Day(2026, 12, 22);
      final child = (await diary.container.read(childrenProvider.future))
          .single;
      final mine = diary.container.read(dayEntriesRepositoryProvider);
      Future<void> save(DayEntriesRepository who, EpisodeDayStatus status) =>
          who.save(
            child.id,
            day,
            DayEntriesCompanion(episodeStatus: Value(status)),
          );
      final other = DayEntriesRepository(
        diary.database,
        RecordStamp(
          deviceId: 'other-phone',
          author: 'Татко',
          clock: () => testNow,
        ),
      );
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.view.physicalSize = const Size(320, 1400);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: diary.container,
          child: MaterialApp(
            theme: buildAppTheme(Brightness.light),
            locale: Locale(language.code),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: SingleChildScrollView(
                child: DayStatusConflict(childId: child.id, day: day),
              ),
            ),
          ),
        ),
      );
      await save(mine, EpisodeDayStatus.none);
      await tester.pumpAndSettle();
      expect(find.text(l10n.dayStatusDiffers), findsNothing);

      await save(other, EpisodeDayStatus.mayHaveMissed);
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.dayStatusWho(l10n.dayStatusYou, l10n.dailyStatusNone)),
        findsOneWidget,
      );
      expect(
        find.text(l10n.dayStatusWho('Татко', l10n.dailyStatusMissed)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      expectWholeWords(tester, language.code);

      await tester.tap(find.text(l10n.dayStatusKeep(l10n.dailyStatusNone)));
      await tester.pumpAndSettle();
      expect(
        find.text(l10n.dayStatusDecided(l10n.dailyStatusNone)),
        findsOneWidget,
      );
      expect(
        entryFor(await mine.forChild(child.id), day)!.episodeStatus,
        EpisodeDayStatus.none,
      );
      // Изборът може да се смени.
      await tester.tap(find.text(l10n.dayStatusKeep(l10n.dailyStatusMissed)));
      await tester.pumpAndSettle();
      expect(
        entryFor(await mine.forChild(child.id), day)!.episodeStatus,
        EpisodeDayStatus.mayHaveMissed,
      );
    });
  }
}
