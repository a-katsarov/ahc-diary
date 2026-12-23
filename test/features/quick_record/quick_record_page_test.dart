// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/diary_app.dart';
import 'package:ahc_diary/app/router.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/device/quick_record_device.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/rules/episode_end.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_actions.dart';
import 'package:ahc_diary/features/quick_record/quick_record_controller.dart';
import 'package:ahc_diary/features/quick_record/quick_record_routes.dart';
import 'package:ahc_diary/features/quick_record/quick_record_transfer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../../support/sofia_zone.dart';
import 'support.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _bg = lookupAppLocalizations(const Locale('bg'));

String _location(TestDiary diary) => diary.container
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

void main() {
  setUpAll(loadAppFonts);
  final tapped = testNow.subtract(const Duration(minutes: 2));

  Future<(TestDiary, FakeQuickRecordDevice)> pump(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeChoice theme = ThemeChoice.light,
    double textScale = 1,
    Size size = const Size(390, 844),
    List<String> children = const ['Първо', 'Второ'],
    void Function(FakeQuickRecordDevice device)? before,
  }) async {
    final device = fakeDevice();
    before?.call(device);
    final diary = await pumpDiary(
      tester,
      language: language,
      theme: theme,
      textScale: textScale,
      size: size,
      children: children,
      overrides: [quickRecordDeviceProvider.overrideWithValue(device)],
    );
    return (diary, device);
  }

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    for (final language in AppLanguage.values) {
      for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('екранът: ${platform.name}, ${language.code}, '
              '${theme.name}, ${scale.round()}x, ширина 320', (tester) async {
            final (diary, device) = await pump(
              tester,
              language: language,
              theme: theme,
              textScale: scale,
              size: const Size(320, 640),
              before: (device) => device.tap('няма-такова-дете', tapped),
            );
            await diary.go(QuickRecordRoutes.lockScreen);
            expect(tester.takeException(), isNull);
            expectWholeWords(tester, 'горе');
            final list = find.byType(Scrollable).first;
            for (var i = 0; i < 12; i++) {
              await tester.drag(list, const Offset(0, -400));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              expectWholeWords(tester, 'надолу $i');
            }
          }, variant: TargetPlatformVariant.only(platform));
        }
      }
    }
  }

  testWidgets('при плочката пише за часа след принудително спиране', (
    tester,
  ) async {
    final (diary, _) = await pump(tester, language: AppLanguage.bulgarian);
    await diary.go(QuickRecordRoutes.lockScreen);
    expect(
      find.textContaining('до половин минута по-късен', skipOffstage: false),
      findsOneWidget,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('казва как да се види дали е записано, ${platform.name}', (
      tester,
    ) async {
      final (diary, _) = await pump(tester, language: AppLanguage.bulgarian);
      await diary.go(QuickRecordRoutes.lockScreen);
      expect(
        find.textContaining(
          '„Записано“ с часа на този пристъп',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      expect(find.textContaining('дете', skipOffstage: false), findsNothing);
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('„Още“ води до екрана; бутоните добавят', (tester) async {
    final (diary, device) = await pump(tester);
    await diary.go('/more');
    await tester.ensureVisible(find.text('Lock screen'));
    await tester.tap(find.text('Lock screen'));
    await tester.pumpAndSettle();
    expect(_location(diary), QuickRecordRoutes.lockScreen);
    for (final label in ['Add the button', 'Add the widget']) {
      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
    }
    await tester.pumpAndSettle();
    expect((device.tiles, device.widgets), (1, 1));
  });

  testWidgets('ключът за имената е изключен и го няма при едно дете', (
    tester,
  ) async {
    final (diary, _) = await pump(tester);
    await diary.go(QuickRecordRoutes.lockScreen);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    expect(find.text(_en.quickRecordChildNumber(1)), findsOneWidget);
    await tester.ensureVisible(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text(_en.quickRecordChildNumber(1)), findsNothing);
    expect(find.text('Първо'), findsOneWidget);
    expect(diary.container.read(quickRecordProvider).showNames, isTrue);
  });

  testWidgets('при едно дете няма нито ключ, нито надпис', (tester) async {
    final (diary, _) = await pump(tester, children: ['Първо']);
    await diary.go(QuickRecordRoutes.lockScreen);
    expect(find.byType(Switch), findsNothing);
    expect(find.text(_en.quickRecordChildNumber(1)), findsNothing);
  });

  testWidgets('докосване без дете: екранът пита и записва при избраното', (
    tester,
  ) async {
    final (diary, _) = await pump(
      tester,
      before: (device) => device.tap('няма-такова-дете', tapped),
    );
    expect(_location(diary), QuickRecordRoutes.lockScreen);
    expect(find.text('Whose episode is this?'), findsOneWidget);
    await tester.tap(find.text('Add to Второ'));
    await tester.pumpAndSettle();
    expect(find.text('Whose episode is this?'), findsNothing);
    final children = await diary.container.read(childrenProvider.future);
    final saved = await diary.container
        .read(episodesRepositoryProvider)
        .forChild(children.last.id);
    expect(saved.single.startedAt, tapped);
  });

  testWidgets('„Дневен запис“ и текущият пристъп отварят своя екран', (
    tester,
  ) async {
    final (diary, device) = await pump(
      tester,
      before: (device) => device.target = 'daily',
    );
    expect(_location(diary), '/daily');

    final children = await diary.container.read(childrenProvider.future);
    final id = device.tap(children.last.id, tapped);
    device.target = 'episode:${children.last.id}';
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(_location(diary), '/episode/live/$id');
  });

  testWidgets('докосване, докато приложението работи', (tester) async {
    final (diary, device) = await pump(tester, children: ['Първо']);
    final child = (await diary.container.read(childrenProvider.future)).single;
    device.tap(child.id, tapped);
    device.listener!();
    await tester.pumpAndSettle();
    expect(find.text('Episode now'), findsNothing);
    expect(device.files, isEmpty);
  });

  testWidgets('промяна в приложението стига сама до widget-а', (tester) async {
    final (diary, device) = await pump(tester, children: ['Първо']);
    final child = (await diary.container.read(childrenProvider.future)).single;
    expect(device.state['open'], isEmpty);
    await tester.tap(find.text('Episode now'));
    await tester.pumpAndSettle();
    expect((device.state['open']! as Map).keys, [child.id]);
    await diary.container
        .read(settingsProvider.notifier)
        .setLanguage(AppLanguage.bulgarian);
    await tester.pumpAndSettle();
    expect(device.state['language'], 'bg');
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('въпросите: ${language.code}, ${theme.name}, '
            '${scale.round()}x, ширина 320', (tester) async {
          final (diary, device) = await pump(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 640),
          );
          await askEverything(diary, device);
          expect(
            diary.container
                .read(quickRecordProvider)
                .waiting
                .map((q) => q.kind)
                .toSet(),
            QuickQuestionKind.values.toSet(),
          );
          await diary.go(QuickRecordRoutes.lockScreen);
          final list = find.byType(Scrollable).first;
          for (var i = 0; i < 24; i++) {
            expect(tester.takeException(), isNull);
            expectWholeWords(tester, 'въпроси $i');
            await tester.drag(list, const Offset(0, -350));
            await tester.pumpAndSettle();
          }
        });
      }
    }
  }

  testWidgets('отменен запис: пита и го връща', (tester) async {
    final (diary, device) = await pump(
      tester,
      language: AppLanguage.bulgarian,
      children: ['Първо'],
    );
    final child = (await diary.container.read(childrenProvider.future)).single;
    device.cancel(device.tap(child.id, tapped));
    device.listener!();
    await tester.pumpAndSettle();
    expect(
      find.text('Отменен бърз запис от 14:18. Да се върне ли?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Върни го'));
    await tester.pumpAndSettle();
    final saved = await diary.container
        .read(episodesRepositoryProvider)
        .forChild(child.id);
    expect(saved.single.startedAt, tapped);
  });

  testWidgets('отдавна течащ: „Нов е, старият е свършил“', (tester) async {
    final (diary, device) = await pump(tester, children: ['Първо']);
    final child = (await diary.container.read(childrenProvider.future)).single;
    await diary.container
        .read(episodeActionsProvider)
        .start(
          child.id,
          Moment(testNow.subtract(const Duration(hours: 4)), 120),
        );
    device.tap(child.id, tapped);
    device.listener!();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Answer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Answer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('10:20 is still open'), findsOneWidget);
    await tester.tap(find.text('New, the old one has ended'));
    await tester.pumpAndSettle();
    final [now, old] = await diary.container
        .read(episodesRepositoryProvider)
        .forChild(child.id);
    expect((now.startedAt, now.isOpen), (tapped, true));
    expect(old.isEndUnknown, isTrue);
  });

  testWidgets('сгрешен часовник: избира се час, но не бъдещ', (tester) async {
    final (diary, device) = await pump(
      tester,
      language: AppLanguage.bulgarian,
      textScale: 2,
      size: const Size(320, 640),
      children: ['Първо'],
    );
    final child = (await diary.container.read(childrenProvider.future)).single;
    device.tap(child.id, testNow.add(const Duration(days: 1)));
    device.listener!();
    await tester.pumpAndSettle();
    expect(find.textContaining('Започна в'), findsNothing);
    await tester.ensureVisible(find.text('Избери час'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Избери час'));
    await tester.pumpAndSettle();
    expect(find.text('Кога започна?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expectWholeWords(tester, 'избор на час');
    await tester.tap(find.text('Запази'));
    await tester.pumpAndSettle();
    final saved = await diary.container
        .read(episodesRepositoryProvider)
        .forChild(child.id);
    expect(saved.single.startedAt, testNow);
  });

  testWidgets('списъкът казва кое е „Дете 2“ и сменя бутона', (tester) async {
    final (diary, device) = await pump(tester, language: AppLanguage.bulgarian);
    await diary.go(QuickRecordRoutes.lockScreen);
    expect(
      find.text(
        _bg.quickRecordButtonChildItem(_bg.quickRecordChildNumber(1), 'Първо'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(
      find.text(
        _bg.quickRecordButtonChildItem(_bg.quickRecordChildNumber(2), 'Второ'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(
        _bg.quickRecordButtonChildItem(_bg.quickRecordChildNumber(2), 'Второ'),
      ),
    );
    await tester.pumpAndSettle();
    final children = await diary.container.read(childrenProvider.future);
    expect(device.state['buttonChild'], children.last.id);
    expect(diary.container.read(activeChildProvider).value, children.first);
  });

  testWidgets('бутон без избрано дете води до списъка', (tester) async {
    final (diary, _) = await pump(tester, before: (d) => d.target = 'setup');
    expect(_location(diary), QuickRecordRoutes.lockScreen);
  });

  testWidgets('въпрос, затворен с „Назад“, чака в „Днес“', (tester) async {
    final (diary, device) = await pump(
      tester,
      language: AppLanguage.bulgarian,
      before: (device) => device.tap('няма-такова-дете', tapped),
    );
    expect(_location(diary), QuickRecordRoutes.lockScreen);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_location(diary), '/today');
    expect(find.text('1 бърз запис чака отговор'), findsOneWidget);
    expect(find.text('Докоснахте в 14:18.'), findsOneWidget);
    // Връщането в приложението не го отваря пак само.
    device.listener!();
    await tester.pumpAndSettle();
    expect(_location(diary), '/today');
    await tester.ensureVisible(find.text('Отговори'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отговори'));
    await tester.pumpAndSettle();
    expect(find.text(_bg.quickRecordWaitingTitle), findsOneWidget);
    await tester.tap(find.text('Добави към Второ'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('чака отговор'), findsNothing);
  });

  testWidgets('„Добре дошли“: въпросът чака и без нито едно дете', (
    tester,
  ) async {
    final (diary, _) = await pump(
      tester,
      children: const [],
      before: (device) => device.tap('няма-такова-дете', tapped),
    );
    await diary.go('/today');
    expect(find.text('Welcome'), findsOneWidget);
    await tester.ensureVisible(find.text('Answer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Answer'));
    await tester.pumpAndSettle();
    expect(_location(diary), QuickRecordRoutes.lockScreen);
    expect(find.text('Whose episode is this?'), findsOneWidget);
  });

  testWidgets('при текущ пристъп въпросът не застава пред него', (
    tester,
  ) async {
    final (diary, device) = await pump(tester, children: ['Първо']);
    final child = (await diary.container.read(childrenProvider.future)).single;
    final open = await diary.container
        .read(episodeActionsProvider)
        .start(
          child.id,
          Moment(testNow.subtract(const Duration(hours: 4)), 120),
        );
    await diary.go('/today');
    await diary.push('/episode/live/$open');
    device.tap(child.id, tapped);
    device.listener!();
    await tester.pumpAndSettle();
    expect(diary.container.read(quickRecordProvider).waiting, hasLength(1));
    expect(_location(diary), '/episode/live/$open');
    await diary.go('/today');
    expect(find.text('1 quick entry is waiting for an answer'), findsOneWidget);
  });

  testWidgets('невлязъл запис се вижда в „Днес“', (tester) async {
    final (diary, device) = await pump(
      tester,
      language: AppLanguage.bulgarian,
      children: ['Първо'],
    );
    final child = (await diary.container.read(childrenProvider.future)).single;
    await diary.database.customStatement(
      'CREATE TRIGGER stop BEFORE INSERT ON episodes '
      "BEGIN SELECT RAISE(ABORT, 'stop'); END",
    );
    device.tap(child.id, tapped);
    device.listener!();
    await tester.pumpAndSettle();
    expect(find.text('1 бърз запис от 14:18 чака'), findsOneWidget);
    await diary.database.customStatement('DROP TRIGGER stop');
    await tester.ensureVisible(find.text('Опитай пак'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Опитай пак'));
    await tester.pumpAndSettle();
    expect(find.textContaining('бърз запис от'), findsNothing);
    expect(find.text('Тече пристъп'), findsOneWidget);
  });

  testWidgets('неотворена база: чакащото се вижда и остава и в нов дневник', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.view.reset();
      tester.platformDispatcher.clearAllTestValues();
    });
    final device = fakeDevice()
      ..tap('дете', tapped)
      ..tap('дете', testNow, tail: 2);
    final database = memoryDatabase();
    addTearDown(database.close);
    DatabaseProblem? problem = DatabaseProblem.keyMissing;
    final container = ProviderContainer(
      overrides: [
        settingsStoreProvider.overrideWithValue(
          SettingsStore.inMemory({'app.language': 'bg'}),
        ),
        clockProvider.overrideWithValue(() => testNow),
        dayZoneProvider.overrideWithValue(const SofiaZone()),
        quickRecordDeviceProvider.overrideWithValue(device),
        databaseOpeningProvider.overrideWith(
          (ref) => switch (problem) {
            final problem? => throw DatabaseOpenException(problem),
            null => database,
          },
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const DiaryApp()),
    );
    await tester.pumpAndSettle();
    final waiting = find.text('2 бързи записа чакат, първият е от 14:18');
    expect(waiting, findsOneWidget);
    expect(tester.takeException(), isNull);
    expectWholeWords(tester, 'грешка');

    // „Дневникът не е намерен“, после празен дневник на негово място.
    problem = DatabaseProblem.missing;
    container.invalidate(databaseOpeningProvider);
    await tester.pumpAndSettle();
    expect(waiting, findsOneWidget);
    problem = null;
    container.invalidate(databaseOpeningProvider);
    await tester.pumpAndSettle();
    expect(device.files, hasLength(2));
    expect(find.text(_bg.quickRecordWaitingTitle), findsWidgets);
  });

  testWidgets('без код на телефона: екранът го казва', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.go(QuickRecordRoutes.lockScreen);
    expect(find.textContaining('not available'), findsOneWidget);
  });
}
