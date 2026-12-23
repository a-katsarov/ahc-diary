// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/database_error_page.dart';
import 'package:ahc_diary/app/diary_app.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/daily/daily_routes.dart';
import 'package:ahc_diary/features/details/details_routes.dart';
import 'package:ahc_diary/features/doctor/doctor_routes.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/feedback/feedback_routes.dart';
import 'package:ahc_diary/features/more/more_routes.dart';
import 'package:ahc_diary/features/quick_record/quick_record_routes.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:ahc_diary/features/setup/setup_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:ahc_diary/features/video/video_routes.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

/// Всеки екран на приложението. Нов маршрут се добавя и тук.
final _screens = [
  TodayRoutes.today,
  ReportsRoutes.reports,
  TreatmentRoutes.treatment,
  MoreRoutes.more,
  EpisodeRoutes.live,
  EpisodeRoutes.past,
  EpisodeRoutes.details('id'),
  DailyRoutes.entry(),
  DailyRoutes.entry(Day(2026, 12, 1)),
  ReportsRoutes.doctorReport,
  ReportsRoutes.day(Day(2026, 12, 1)),
  TreatmentRoutes.add,
  TreatmentRoutes.edit('id'),
  TreatmentRoutes.intakes(),
  TreatmentRoutes.intakes(Day(2026, 12, 1)),
  EmergencyRoutes.card,
  EmergencyRoutes.edit,
  BackupRoutes.backup,
  BackupRoutes.import,
  QuickRecordRoutes.lockScreen,
  SettingsRoutes.settings,
  FeedbackRoutes.feedback,
  SettingsRoutes.about,
  SettingsRoutes.privacy,
  SettingsRoutes.pin,
  SettingsRoutes.openedArchive,
  SettingsRoutes.doseHour(Day(2026, 12, 22), const ClockTime(8, 0)),
  SettingsRoutes.factors('id'),
  VideoRoutes.record('id'),
  VideoRoutes.play('id'),
  DoctorRoutes.patients,
  DoctorRoutes.import,
  DoctorRoutes.patient('id'),
  DetailsRoutes.details,
  DetailsRoutes.detailsFor('id'),
  DetailsRoutes.settings('id'),
  DetailsRoutes.edit('id'),
  DetailsRoutes.history('id', 'episodes', 'id'),
  DetailsRoutes.dayHistory('id', Day(2026, 12, 1)),
  DetailsRoutes.takePhoto('id', 'id'),
  DetailsRoutes.photo('id'),
  ChildrenRoutes.list,
  ChildrenRoutes.add,
  EmergencyRoutes.contacts,
  SetupRoutes.of('id'),
];

void main() {
  setUpAll(loadAppFonts);

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('всички екрани: ${language.code}, ${theme.name}, '
            '${(scale * 100).round()} % текст, тесен телефон', (tester) async {
          final diary = await pumpDiary(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(360, 640),
            children: ['Първо дете', 'Второ'],
          );
          for (final screen in _screens) {
            await diary.go(screen);
            // Препълване се хвърля като грешка при рисуване.
            expect(tester.takeException(), isNull, reason: screen);
            expect(find.byType(Scaffold), findsWidgets, reason: screen);
            expectWholeWords(tester, screen);
          }
        });
      }
    }
  }

  testWidgets('без деца: и празните екрани се строят при 200 %', (
    tester,
  ) async {
    final diary = await pumpDiary(
      tester,
      language: AppLanguage.bulgarian,
      textScale: 2,
      size: const Size(360, 640),
    );
    for (final screen in _screens) {
      await diary.go(screen);
      expect(tester.takeException(), isNull, reason: screen);
    }
  });

  testWidgets('докосваемото е поне 48 dp и има надпис', (tester) async {
    final semantics = tester.ensureSemantics();
    final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
    for (final screen in _screens) {
      await diary.go(screen);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    semantics.dispose();
  });

  testWidgets('от празно: добавяне на дете, после промяна', (tester) async {
    final diary = await pumpDiary(tester);
    expect(find.text(_en.childWelcomeAdd), findsOneWidget);
    await tester.tap(find.text(_en.childAdd));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(_en.setupSaveContinue));
    await tester.tap(find.text(_en.setupSaveContinue));
    await tester.pumpAndSettle();
    expect(find.text('Enter the name.'), findsOneWidget);
    expect(
      find.text('Enter the day, month and year of birth.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).first, '  Примерно  ');
    await enterBirthDate(tester, Day(2020, 5, 4));
    await tester.ensureVisible(find.text(_en.setupSaveContinue));
    await tester.tap(find.text(_en.setupSaveContinue));
    await tester.pumpAndSettle();

    expect(find.text('Episode now'), findsOneWidget);
    final saved = (await diary.container.read(childrenProvider.future)).single;
    expect(saved.name, 'Примерно');
    expect(diary.container.read(settingsProvider).activeChildId, saved.id);

    await diary.push(ChildrenRoutes.edit(saved.id));
    await tester.enterText(find.byType(TextField).first, 'Друго');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final changed = (await diary.container.read(childrenProvider.future))
        .single;
    expect(changed.name, 'Друго');
    expect(changed.birthDate, saved.birthDate);
    expect(changed.revision, 2);
  });

  testWidgets('незапазеното дете не се губи без въпрос', (tester) async {
    final diary = await pumpDiary(tester);
    await diary.push(ChildrenRoutes.add);
    await tester.enterText(find.byType(TextField).first, 'Име');
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text(_en.childAddTitle), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text(_en.childAddTitle), findsNothing);
  });

  testWidgets('изборът на дете сменя заглавията', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
    await tester.tap(find.text('Второ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(find.text('Reports: Второ'), findsOneWidget);
    expect(diary.container.read(activeChildProvider).value?.name, 'Второ');
  });

  testWidgets('езикът и темата се сменят от настройките', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('bg')];
    final diary = await pumpDiary(tester);
    await diary.push(SettingsRoutes.settings);
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(find.text('Български'));
    await tester.pumpAndSettle();
    expect(find.text('Настройки'), findsOneWidget);
    await tester.tap(find.text('Тъмен'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Настройки'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('неотворена база: екран с причина и нов опит', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    var attempts = 0;
    final database = memoryDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsStoreProvider.overrideWithValue(
            SettingsStore.inMemory({'app.language': 'bg'}),
          ),
          databaseOpeningProvider.overrideWith((ref) {
            attempts++;
            if (attempts > 1) return database;
            throw const DatabaseOpenException(DatabaseProblem.keyMissing);
          }),
        ],
        child: const DiaryApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DatabaseErrorPage), findsOneWidget);
    expect(find.text('Дневникът не можа да се отвори'), findsOneWidget);
    expect(find.textContaining('Ключът'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Обратната връзка работи без база и не обещава, че записите са здрави.
    await tester.ensureVisible(find.text('Пишете ни за проблема'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Пишете ни за проблема'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Обратна връзка'), findsOneWidget);
    expect(find.textContaining('Вече записаното не е изтрито'), findsNothing);
    expect(attempts, 1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(DatabaseErrorPage), findsOneWidget);
    await tester.ensureVisible(find.text('Опитай пак'));
    await tester.tap(find.text('Опитай пак'));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.byType(DatabaseErrorPage), findsNothing);
  });

  for (final language in AppLanguage.values) {
    testWidgets('липсващ дневник: архив или изрично нов, ${language.code}', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(Locale(language.code));
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(360, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearAllTestValues();
      });
      for (final import in [false, true]) {
        final database = memoryDatabase();
        addTearDown(database.close);
        final container = ProviderContainer(
          overrides: [
            settingsStoreProvider.overrideWithValue(
              SettingsStore.inMemory({
                'app.language': language.code,
                'app.activeChildId': 'old-child',
              }),
            ),
            dataDirectoryProvider.overrideWithValue(
              Directory('/no-such-test-folder'),
            ),
            databaseOpeningProvider.overrideWith((ref) {
              if (ref.read(settingsProvider).activeChildId == null) {
                return database;
              }
              throw const DatabaseOpenException(DatabaseProblem.missing);
            }),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            key: UniqueKey(),
            container: container,
            child: const DiaryApp(),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> tapText(String text) async {
          await tester.ensureVisible(find.text(text).last);
          await tester.pumpAndSettle();
          await tester.tap(find.text(text).last);
          await tester.pumpAndSettle();
        }

        expect(find.text(l10n.databaseMissingTitle), findsOneWidget);
        // Не се твърди, че файлът е още тук.
        expect(find.text(l10n.databaseErrorKept), findsNothing);
        expect(tester.takeException(), isNull);
        expectWholeWords(tester, 'липсващ дневник');
        if (import) {
          await tapText(l10n.databaseMissingImport);
          expect(find.text(l10n.backupImportTitle), findsOneWidget);
        } else {
          await tapText(l10n.databaseMissingNew);
          await tapText(l10n.commonCancel);
          expect(find.text(l10n.databaseMissingTitle), findsOneWidget);
          await tapText(l10n.databaseMissingNew);
          await tapText(l10n.databaseMissingNew);
          expect(find.text(l10n.childWelcomeTitle), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
}
