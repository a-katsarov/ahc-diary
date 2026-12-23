// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/notification_gateway.dart';
import 'package:ahc_diary/data/device/reminder_controller.dart';
import 'package:ahc_diary/data/device/reminder_settings.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/local_values.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/details_settings_page.dart';
import 'package:ahc_diary/features/episode/episode_live_page.dart';
import 'package:ahc_diary/features/episode/tap_guard.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:ahc_diary/features/setup/setup_card.dart';
import 'package:ahc_diary/features/setup/setup_page.dart';
import 'package:ahc_diary/features/setup/setup_routes.dart';
import 'package:ahc_diary/features/setup/setup_state.dart';
import 'package:ahc_diary/features/setup/setup_steps.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/plan_item_page.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/device/device_fakes.dart';
import '../../support/pump_app.dart';
import '../../support/screen_checks.dart';

final _en = lookupAppLocalizations(const Locale('en'));

/// С нея проверката на екраните пише и снимки, извън хранилището.
final _pictures = Platform.environment['SETUP_PICTURES'];

void main() {
  setUpAll(loadAppFonts);

  late FakeNotifications phone;
  late Directory folder;
  setUp(() {
    phone = FakeNotifications(
      deviceAccess: const ReminderAccess(notifications: false),
    )..afterRequest = const ReminderAccess();
    folder = Directory.systemTemp.createTempSync('setup');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<TestDiary> open(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeChoice theme = ThemeChoice.light,
    double textScale = 1,
    Size size = const Size(390, 844),
    List<String> children = const [],
    Map<String, Object?> settings = const {},
    AppDatabase? existing,
    bool notices = false,
    List<Override> overrides = const [],
  }) => pumpDiary(
    tester,
    language: language,
    theme: theme,
    textScale: textScale,
    size: size,
    children: children,
    settings: settings,
    existing: existing,
    dataDirectory: folder,
    // Пренареждането чете файлове: само където е нужно, със settle накрая.
    overrides: [
      if (notices) notificationGatewayProvider.overrideWithValue(phone),
      ...overrides,
    ],
  );

  Future<void> tap(WidgetTester tester, String text) async {
    // Бутоните на нова стъпка чакат, за да не ги хване двойно докосване.
    await tester.pump(tapGuardTime);
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Известията се пренареждат с файлове: иска се истинско време.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<String> addFirst(WidgetTester tester, TestDiary diary) async {
    await tap(tester, _en.childAdd);
    expect(find.text(_en.setupStep(1, 7)), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Име');
    await enterBirthDate(tester, Day(1990, 5, 4));
    await tap(tester, _en.setupSaveContinue);
    return (await diary.container.read(childrenProvider.future)).single.id;
  }

  Future<String> addItem(
    TestDiary diary,
    String childId, {
    PlanRole role = PlanRole.ongoing,
  }) async {
    final id = await diary.container
        .read(planItemsRepositoryProvider)
        .add(
          PlanItemsCompanion(
            childId: Value(childId),
            role: Value(role),
            category: const Value(PlanCategory.medicine),
            name: const Value('Продукт А'),
            amount: const Value('2'),
            unit: const Value(DoseUnit.ml),
            times: Value([if (role == PlanRole.ongoing) const ClockTime(8, 0)]),
            reminder: Value(role == PlanRole.ongoing),
          ),
        );
    await diary.tester.pumpAndSettle();
    return id;
  }

  Future<bool?> takesNothing(TestDiary diary, String childId) => diary.container
      .read(localValuesProvider)
      .get<bool>('setup.takesNothing.$childId');

  SetupProgress? progress(TestDiary diary, String childId) =>
      diary.container.read(setupProvider)[childId];

  void expectStep(SetupStep step, int number, int total) {
    expect(find.text(_en.setupStep(number, total)), findsOneWidget);
    expect(find.text(_en.setupStepTitle(step)), findsWidgets);
  }

  testWidgets('първи профил: всичко може да се пропусне', (tester) async {
    final diary = await open(tester);
    final id = await addFirst(tester, diary);
    expect(find.byType(SetupPage), findsOneWidget);
    for (final (index, step) in setupSteps(
      whole: true,
      reminders: false,
    ).indexed) {
      expectStep(step, index + 2, 7);
      expect(find.text(_en.todayEpisodeNow), findsOneWidget);
      await tap(
        tester,
        step == SetupStep.treatment
            ? _en.setupAnswerLater
            : find.text(_en.setupSkip).evaluate().isEmpty
            ? _en.setupNext
            : _en.setupSkip,
      );
    }
    expect(find.byType(SetupSummary), findsOneWidget);
    expect(find.textContaining(_en.setupNotSet), findsWidgets);
    // Пропуснатото не е „няма“ и нищо не е включено.
    final child = (await diary.container.read(childrenProvider.future)).single;
    expect(child.enabledDetails, isEmpty);
    expect(child.contactList, isEmpty);
    expect(
      await diary.database.select(diary.database.planItems).get(),
      isEmpty,
    );
    expect(await takesNothing(diary, id), isNull);

    await tap(tester, _en.setupToToday);
    expect(find.byType(SetupPage), findsNothing);
    expect(find.text(_en.todayEpisodeNow), findsOneWidget);
    expect(find.byType(SetupCard), findsOneWidget);
    expect(find.text(_en.setupFinishTitle), findsNothing);
    expect(progress(diary, id), isNull);
  });

  testWidgets('„Не приема нищо“ и „По-късно“ са различни', (tester) async {
    final diary = await open(tester);
    final id = await addFirst(tester, diary);
    await tap(tester, _en.setupTakesNothing);
    expectStep(SetupStep.episode, 3, 7);
    expect(await takesNothing(diary, id), isTrue);
    // В незашифрованите настройки отговорът го няма.
    expect(
      '${diary.container.read(settingsStoreProvider).get<Object>('setup.children')}',
      isNot(contains('othing')),
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expectStep(SetupStep.treatment, 2, 7);
    expect(find.text(_en.setupTakesNothingMarked), findsOneWidget);
    // Отворена и отказана форма не е отговор.
    await tap(tester, _en.setupAdd);
    expect(find.byType(PlanItemPage), findsOneWidget);
    expect(await takesNothing(diary, id), isTrue);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(_en.setupTakesNothingMarked), findsOneWidget);
    // Сбъркан отговор се маха и без лечение.
    await tap(tester, _en.setupAnswerLater);
    expectStep(SetupStep.episode, 3, 7);
    expect(await takesNothing(diary, id), isNull);
  });

  testWidgets('незаписан отговор се казва и стъпката остава', (tester) async {
    final diary = await open(
      tester,
      overrides: [
        localValuesProvider.overrideWith(
          (ref) => _BrokenValues(ref.watch(databaseProvider)),
        ),
      ],
    );
    await addFirst(tester, diary);
    await tap(tester, _en.setupTakesNothing);
    expect(find.text(_en.commonSaveError), findsOneWidget);
    expectStep(SetupStep.treatment, 2, 7);
  });

  testWidgets('бавен запис не маха стъпките за телефона', (tester) async {
    final diary = await open(
      tester,
      overrides: [settingsProvider.overrideWith(_SlowSettings.new)],
    );
    await tap(tester, _en.childAdd);
    await tester.enterText(find.byType(TextField).first, 'Име');
    await enterBirthDate(tester, Day(1990, 5, 4));
    await tester.ensureVisible(find.text(_en.setupSaveContinue));
    await tester.tap(find.text(_en.setupSaveContinue));
    // Профилът вече е в списъка, а изборът му още се записва.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    expectStep(SetupStep.treatment, 2, 7);
    expect(diary.container.read(setupProvider).values.single.whole, isTrue);
  });

  testWidgets('двойно докосване не прескача стъпка', (tester) async {
    final diary = await open(tester);
    await addFirst(tester, diary);
    await tap(tester, _en.setupAnswerLater);
    expectStep(SetupStep.episode, 3, 7);
    // Второто докосване заварва вече следващата стъпка.
    await tester.ensureVisible(find.text(_en.setupSkip));
    await tester.tap(find.text(_en.setupSkip), warnIfMissed: false);
    await tester.pumpAndSettle();
    expectStep(SetupStep.episode, 3, 7);
    // „Пристъп сега“ не чака.
    await tester.tap(find.text(_en.todayEpisodeNow));
    await tester.pumpAndSettle();
    expect(find.byType(EpisodeLivePage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('картата не назовава отпаднала стъпка', (tester) async {
    final diary = await open(tester, children: ['Едно']);
    final id = (await diary.container.read(childrenProvider.future)).single.id;
    await diary.container
        .read(setupProvider.notifier)
        .save(SetupProgress(childId: id, step: SetupStep.reminders));
    await tester.pumpAndSettle();
    expect(find.text(_en.setupFinishBody(_en.setupEpisode)), findsOneWidget);
    await addItem(diary, id);
    expect(find.text(_en.setupFinishBody(_en.setupReminders)), findsOneWidget);
  });

  testWidgets('след обяснението телефонът пита само от бутона', (tester) async {
    phone.afterRequest = null;
    final diary = await open(tester, notices: true);
    final id = await addFirst(tester, diary);
    await addItem(diary, id);
    await settle(tester);
    await tap(tester, _en.setupNext);
    expect(find.text(_en.setupAccessHow), findsOneWidget);
    await tap(tester, _en.setupSkip);
    await tap(tester, _en.setupLater);
    await addItem(diary, id);
    await settle(tester);
    expect(phone.requests, 0);
    // В „Днес“ личи, че напомнянията няма да дойдат.
    expect(find.textContaining(_en.settingsAccessOff), findsOneWidget);
    await diary.push(SettingsRoutes.settings);
    expect(find.textContaining(_en.settingsAccessOff), findsOneWidget);
    // Първият бутон отваря въпроса, а не настройките на телефона.
    await tap(tester, _en.settingsAccessAllow);
    await settle(tester);
    expect((phone.requests, phone.settingsOpened), (1, 0));
    await tap(tester, _en.settingsAccessAllow);
    await settle(tester);
    expect((phone.requests, phone.settingsOpened), (2, 1));
  });

  test('стар екран не маха паузата на новия', () {
    final pause = PermissionPause()
      ..hold()
      ..hold()
      ..release();
    expect(pause.active, isTrue);
    pause.release();
    expect(pause.active, isFalse);
  });

  testWidgets('формата идва с избрано кога се дава и се връща в стъпката', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await addFirst(tester, diary);
    PlanRole? chosen() => tester
        .widget<SegmentedChoice<PlanRole>>(
          find.byType(SegmentedChoice<PlanRole>),
        )
        .selected;
    await tap(tester, _en.setupAdd);
    expect(chosen(), PlanRole.ongoing);
    // Нищо не е въведено: излиза се без въпрос.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expectStep(SetupStep.treatment, 2, 7);
    await tap(tester, _en.setupAnswerLater);
    await tap(tester, _en.setupAdd);
    expect(chosen(), PlanRole.duringEpisode);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expectStep(SetupStep.episode, 3, 7);

    await tap(tester, _en.setupPhonesEdit);
    await tester.enterText(find.byType(TextField).at(0), 'Близък');
    await tester.enterText(find.byType(TextField).at(1), '0000 000 000');
    await tap(tester, _en.commonSave);
    expect(find.text('Близък'), findsOneWidget);
    await addItem(diary, id, role: PlanRole.duringEpisode);
    expect(find.text('Продукт А'), findsOneWidget);
    expect(find.text(_en.setupSkip), findsNothing);
    await tap(tester, _en.setupNext);
    expectStep(SetupStep.details, 4, 7);
  });

  testWidgets('напомняния: стъпката е само при час, а въпросът е от нея', (
    tester,
  ) async {
    final diary = await open(tester, notices: true);
    final id = await addFirst(tester, diary);
    final item = await addItem(diary, id);
    await settle(tester);
    expectStep(SetupStep.treatment, 2, 8);
    expect(phone.requests, 0, reason: 'преди обяснението');
    await tap(tester, _en.setupNext);
    expectStep(SetupStep.reminders, 3, 8);
    expect(find.text(_en.setupAccessHow), findsOneWidget);
    expect(find.text(_en.setupSkip), findsOneWidget);
    await settle(tester);
    expect(phone.requests, 0);
    await tap(tester, _en.settingsAccessAllow);
    await settle(tester);
    expect(phone.requests, 1);
    expect(find.text(_en.setupAccessHow), findsNothing);
    expect(find.text(_en.setupNext), findsOneWidget);

    // Лекарството отпада, докато човекът е на стъпката.
    await diary.container.read(planItemsRepositoryProvider).remove(item);
    await tester.pumpAndSettle();
    expectStep(SetupStep.episode, 3, 7);
    await settle(tester);
  });

  testWidgets('дневният час се записва и се вижда накрая', (tester) async {
    phone.deviceAccess = const ReminderAccess();
    final diary = await open(tester, notices: true);
    final id = await addFirst(tester, diary);
    await settle(tester);
    await diary.container
        .read(setupProvider.notifier)
        .save(SetupProgress(childId: id, step: SetupStep.daily));
    await tester.pumpAndSettle();
    await tap(tester, '19:00');
    expect(
      diary.container.read(reminderSettingsProvider).dailyTime,
      const ClockTime(19, 0),
    );
    await tap(tester, _en.setupNext);
    // „Напред“ значи добавен, „Пропусни“ не.
    expect(find.text(_en.setupSkip), findsOneWidget);
    await tap(tester, _en.setupNext);
    await tap(tester, _en.setupSkip);
    expect(find.textContaining(_en.setupDailyAt('19:00')), findsOneWidget);
    expect(find.textContaining(_en.setupQuickCheck), findsOneWidget);
    await settle(tester);
  });

  testWidgets('групите: цялата, част и без случайно изключване', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await addFirst(tester, diary);
    await diary.container
        .read(setupProvider.notifier)
        .save(SetupProgress(childId: id, step: SetupStep.details));
    await tester.pumpAndSettle();
    Future<List<String>> on() async =>
        (await diary.container.read(childrenProvider.future))
            .single
            .enabledDetails;
    await tap(tester, _en.setupGroupWellbeing);
    expect(await on(), ['fatigue', 'pain', 'falls']);
    await tap(tester, _en.setupGroupWellbeing);
    expect(await on(), isEmpty);

    await setDetails(diary.container.read(childrenRepositoryProvider), id, [
      Detail.fatigue,
      Detail.pain,
    ], on: true);
    await tester.pumpAndSettle();
    expect(find.text(_en.setupDetailsCount(2, 3)), findsOneWidget);
    await tap(tester, _en.setupGroupWellbeing);
    expect(find.byType(DetailsSettingsPage), findsOneWidget);
    expect(await on(), ['fatigue', 'pain']);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expectStep(SetupStep.details, 4, 7);
  });

  test('всяко поле е в една група, освен тези към лечението', () {
    final grouped = [
      for (final group in SetupDetailGroup.values) ...group.details,
    ];
    expect(grouped.toSet(), hasLength(grouped.length));
    expect(Detail.values.toSet().difference(grouped.toSet()), {
      Detail.photo,
      ...Detail.values.where((d) => d.group == DetailGroup.treatment),
    });
  });

  testWidgets('спиране по средата: продължава от същата стъпка', (
    tester,
  ) async {
    AppDatabase fromFile() => AppDatabase(
      DatabaseConnection(
        NativeDatabase(File('${folder.path}/diary.db')),
        closeStreamsSynchronously: true,
      ),
    );
    final first = fromFile();
    var diary = await open(tester, existing: first);
    final id = await addFirst(tester, diary);
    await tap(tester, _en.setupAnswerLater);
    await tap(tester, _en.setupSkip);
    expectStep(SetupStep.details, 4, 7);
    final store = diary.container.read(settingsStoreProvider);
    final saved = {
      for (final key in ['setup.children', 'app.activeChildId'])
        key: store.get<Object>(key),
    };

    await tester.pumpWidget(const SizedBox());
    diary.container.dispose();
    await first.close();
    diary = await open(tester, existing: fromFile(), settings: saved);
    // Не се отваря само: пристъпът не чака настройка.
    expect(find.byType(SetupPage), findsNothing);
    expect(find.text(_en.setupFinishBody(_en.setupDetails)), findsOneWidget);
    await tap(tester, _en.setupResume);
    expectStep(SetupStep.details, 4, 7);
    await tap(tester, _en.setupLater);
    expect(find.byType(SetupPage), findsNothing);

    // Махната карта не се връща, а редът в „Още“ остава.
    await tap(tester, _en.setupHide);
    expect(find.text(_en.setupFinishTitle), findsNothing);
    expect(progress(diary, id)!.hidden, isTrue);
    await tap(tester, 'More');
    await tap(tester, _en.setupFinishTitle);
    expectStep(SetupStep.details, 4, 7);
  });

  testWidgets('„Назад“ от първата стъпка отваря профила', (tester) async {
    final diary = await open(tester);
    await addFirst(tester, diary);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(_en.childEditTitle), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Друго');
    await tap(tester, _en.commonSave);
    expectStep(SetupStep.treatment, 2, 7);
    final child = (await diary.container.read(childrenProvider.future)).single;
    expect(child.name, 'Друго');
  });

  testWidgets('„Пристъп сега“ записва веднага и връща в стъпката', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await addFirst(tester, diary);
    await tap(tester, _en.setupAnswerLater);
    await tap(tester, _en.todayEpisodeNow);
    expect(find.byType(EpisodeLivePage), findsOneWidget);
    final episode =
        (await diary.database.select(diary.database.episodes).get()).single;
    expect(episode.childId, id);
    await diary.go(TodayRoutes.today);
    await diary.push(SetupRoutes.of(id));
    expectStep(SetupStep.episode, 3, 7);
    // Второ докосване отваря същия, не нов.
    await tap(tester, _en.todayEpisodeRunning);
    expect(
      await diary.database.select(diary.database.episodes).get(),
      hasLength(1),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('съществуващ дневник и втори профил не минават насила', (
    tester,
  ) async {
    final diary = await open(tester, children: ['Едно']);
    expect(find.text(_en.setupFinishTitle), findsNothing);
    Future<void> add(String name, String button) async {
      await diary.push(ChildrenRoutes.add);
      expect(find.textContaining('Step 1'), findsNothing);
      await tester.enterText(find.byType(TextField).first, name);
      await enterBirthDate(tester, Day(2020, 5, 4));
      await tap(tester, button);
    }

    await add('Две', _en.commonSave);
    expect(find.text(_en.childAdded), findsOneWidget);
    expect(find.byType(SetupPage), findsNothing);
    expect(diary.container.read(setupProvider), isEmpty);

    await add('Три', _en.setupSaveStart);
    // Само за профила: стъпките за телефона отпадат.
    expectStep(SetupStep.treatment, 2, 4);
    await tap(tester, _en.setupLater);

    final all = await diary.container.read(childrenProvider.future);
    final second = all.singleWhere((child) => child.name == 'Две').id;
    await diary.push(ChildrenRoutes.edit(second));
    await tap(tester, _en.setupStart);
    expectStep(SetupStep.treatment, 2, 4);
    expect(diary.container.read(settingsProvider).activeChildId, second);
  });

  testWidgets('изтрит профил не оставя следа и затваря настройката', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await addFirst(tester, diary);
    await tap(tester, _en.setupTakesNothing);
    unawaited(diary.container.read(childDeletionProvider).delete(id));
    await settle(tester);
    // Чистене, което не отговаря, се изоставя след няколко секунди.
    await tester.pump(cleanupLimit);
    await settle(tester);
    expect(find.byType(SetupPage), findsNothing);
    expect(find.text(_en.childWelcomeAdd), findsOneWidget);
    expect(diary.container.read(setupProvider), isEmpty);
    expect(
      await diary.container.read(localValuesProvider).startingWith('setup.'),
      isEmpty,
    );
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final (scale, width) in [(1.0, 390.0), (2.0, 320.0)]) {
        final name = '${language.code}-${theme.name}-${(scale * 100).round()}';
        testWidgets('екрани $name', (tester) async {
          debugDisableShadows = _pictures == null;
          addTearDown(() => debugDisableShadows = true);
          final semantics = tester.ensureSemantics();
          final diary = await open(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: Size(width, 700),
            notices: true,
          );
          final problems = <String>[];
          Future<void> check(String screen) async {
            problems.addAll([
              for (final problem in await problemsOn(
                tester,
                language: language,
                tall: Size(width, 6000),
              ))
                '$screen: $problem',
            ]);
            if (_pictures case final folder?) {
              await _picture(tester, '$folder/$name-$screen.png', width);
            }
          }

          await check('00-nachalo');
          await diary.push(ChildrenRoutes.add);
          await check('01-profil');
          final bg = language == AppLanguage.bulgarian;
          final repository = diary.container.read(childrenRepositoryProvider);
          final id = await repository.add(
            ChildrenCompanion(
              name: Value(bg ? 'Примерен' : 'Sample'),
              birthDate: Value(Day(1990, 5, 4)),
              avatarColor: const Value(0),
            ),
          );
          final setup = diary.container.read(setupProvider.notifier);
          await setup.start(id, whole: true);
          await diary.go(TodayRoutes.today);
          await check('02-dnes');
          await diary.push(SetupRoutes.of(id));
          await check('03-lechenie');
          await setTakesNothingFor(diary, id);
          await check('04-nishto');
          final product = bg ? 'Продукт А' : 'Product A';
          for (final role in [PlanRole.ongoing, PlanRole.duringEpisode]) {
            final item = await addItem(diary, id, role: role);
            await diary.container
                .read(planItemsRepositoryProvider)
                .patch(item, PlanItemsCompanion(name: Value(product)));
          }
          await repository.patch(
            id,
            ChildrenCompanion(
              contactList: Value([
                EmergencyContact(
                  name: bg ? 'Близък' : 'Relative',
                  phone: '0000 000 000',
                ),
              ]),
              enabledDetails: const Value(['symptom', 'skill', 'fatigue']),
            ),
          );
          await tester.pumpAndSettle();
          await check('05-popalneno');
          for (final (index, step) in SetupStep.values.skip(1).indexed) {
            await setup.save(SetupProgress(childId: id, step: step));
            await tester.pumpAndSettle();
            await check('0${index + 6}-${step.name}'.replaceFirst('010', '10'));
          }
          await settle(tester);
          expect(problems, isEmpty);
          semantics.dispose();
          await tester.pumpWidget(const SizedBox());
        });
      }
    }
  }
}

class _BrokenValues extends LocalValuesStore {
  const _BrokenValues(super.db);

  @override
  Future<void> set(String key, Object? value) => throw StateError('пълен диск');
}

/// Записът на настройките се бави, както при натоварен телефон.
class _SlowSettings extends SettingsNotifier {
  @override
  Future<void> setActiveChild(String? childId) async {
    await super.setActiveChild(childId);
    await Future<void>.delayed(const Duration(seconds: 1));
  }
}

Future<void> setTakesNothingFor(TestDiary diary, String id) async {
  await diary.container
      .read(localValuesProvider)
      .set('setup.takesNothing.$id', true);
  await diary.tester.pumpAndSettle();
}

Future<void> _picture(WidgetTester tester, String path, double width) async {
  final before = tester.view.physicalSize;
  tester.view.physicalSize = Size(width, 1500);
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  tester.view.physicalSize = before;
  await tester.pumpAndSettle();
}
