// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/notification_gateway.dart';
import 'package:ahc_diary/data/device/reminder_background.dart';
import 'package:ahc_diary/data/device/reminder_controller.dart';
import 'package:ahc_diary/data/device/reminder_plan.dart';
import 'package:ahc_diary/data/device/reminder_queue.dart';
import 'package:ahc_diary/data/device/reminder_settings.dart';
import 'package:ahc_diary/data/device/screen_guard.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_page.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:ahc_diary/features/daily/daily_page.dart';
import 'package:ahc_diary/features/daily/daily_routes.dart';
import 'package:ahc_diary/features/settings/app_version.dart';
import 'package:ahc_diary/features/settings/dose_hour_page.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:ahc_diary/features/treatment/intakes_page.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/device/device_fakes.dart';
import '../../support/pump_app.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  setUpAll(loadAppFonts);

  late FakeNotifications phone;
  late FakeScreenGuard screen;
  late Directory folder;

  setUp(() {
    phone = FakeNotifications();
    screen = FakeScreenGuard();
    folder = Directory.systemTemp.createTempSync('diary');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  /// Пренареждането чете файлове, затова иска истинско време.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<TestDiary> open(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeChoice theme = ThemeChoice.light,
    List<String> children = const ['Първо', 'Второ'],
    double textScale = 1,
    Size size = const Size(390, 844),
  }) async {
    final diary = await pumpDiary(
      tester,
      language: language,
      theme: theme,
      children: children,
      textScale: textScale,
      size: size,
      dataDirectory: folder,
      overrides: [
        notificationGatewayProvider.overrideWithValue(phone),
        screenGuardProvider.overrideWithValue(screen),
      ],
    );
    await settle(tester);
    return diary;
  }

  Future<String> addDose(TestDiary diary, {String time = '15:00'}) async {
    final child = (await diary.container.read(childrenProvider.future)).first;
    return diary.container
        .read(planItemsRepositoryProvider)
        .add(
          PlanItemsCompanion(
            childId: Value(child.id),
            role: const Value(PlanRole.ongoing),
            category: const Value(PlanCategory.medicine),
            name: const Value('Примерен продукт'),
            times: Value([ClockTime.parse(time)]),
            reminder: const Value(true),
          ),
        );
  }

  Future<void> choose(WidgetTester tester, String group, String option) async {
    final target = find.descendant(
      of: find.byWidgetPredicate(
        (w) => w is SegmentedChoice<bool> && w.label == group,
      ),
      matching: find.text(option),
    );
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('дневното напомняне: час, повторение, изключване', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    ReminderSettings saved() => diary.container.read(reminderSettingsProvider);
    expect(find.text('How was the day?'), findsOneWidget);

    await tester.ensureVisible(find.text('22:00'));
    await tester.tap(find.text('22:00'));
    await settle(tester);
    expect(saved().dailyTime, const ClockTime(22, 0));
    expect(
      phone.of(ReminderKind.daily).first.payload.slot.time,
      const ClockTime(22, 0),
    );

    await choose(
      tester,
      'If the entry is still empty, remind once more after an hour?',
      'No',
    );
    expect(saved().dailyRepeat, isFalse);
    await choose(tester, 'Daily entry reminder', 'Off');
    await settle(tester);
    expect(saved().daily, isFalse);
    expect(phone.of(ReminderKind.daily), isEmpty);
    expect(find.text('How was the day?'), findsNothing);
  });

  testWidgets('лекарствата: списъкът е от плана, името е по избор', (
    tester,
  ) async {
    final diary = await open(tester);
    await addDose(diary);
    await diary.push(SettingsRoutes.settings);
    await settle(tester);
    expect(find.text('Примерен продукт'), findsOneWidget);
    expect(find.text('15:00: time for a dose'), findsOneWidget);
    expect(phone.of(ReminderKind.doses).first.title, '15:00: time for a dose');
    await choose(tester, 'Medicine name in the notification', 'Shown');
    await settle(tester);
    expect(find.text('Примерен продукт.'), findsOneWidget);
    expect(phone.of(ReminderKind.doses).first.body, 'Примерен продукт.');
  });

  testWidgets('промяна в записите пренарежда без отваряне на настройките', (
    tester,
  ) async {
    final diary = await open(tester);
    expect(phone.of(ReminderKind.doses), isEmpty);
    final id = await addDose(diary);
    await settle(tester);
    expect(phone.of(ReminderKind.doses), isNotEmpty);
    final item = (await diary.container
        .read(planItemsRepositoryProvider)
        .byId(id))!;
    await diary.container
        .read(intakesRepositoryProvider)
        .mark(
          item,
          Day(2026, 12, 22),
          const ClockTime(15, 0),
          IntakeStatus.given,
        );
    await settle(tester);
    expect(
      phone.of(ReminderKind.doses).first.payload.slot.day,
      Day(2026, 12, 23),
    );
  });

  testWidgets('отказани известия: екранът го казва и води към телефона', (
    tester,
  ) async {
    phone.deviceAccess = const ReminderAccess(notifications: false);
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    // Без лекарства и записи въпросът не идва сам.
    expect(phone.requests, 0);
    expect(
      find.textContaining('Notifications are not allowed.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Allow notifications'));
    await tester.tap(find.text('Allow notifications'));
    await settle(tester);
    expect((phone.requests, phone.settingsOpened), (1, 0));
    // Вторият път телефонът вече не пита.
    await tester.tap(find.text('Allow notifications'));
    await settle(tester);
    expect(phone.settingsOpened, 1);
  });

  testWidgets('изтрито дете: напомнянията му отпадат', (tester) async {
    final diary = await open(tester);
    await addDose(diary);
    await settle(tester);
    expect(phone.of(ReminderKind.doses), isNotEmpty);
    final container = diary.container;
    final child = (await container.read(childrenProvider.future)).first;
    await container.read(childrenRepositoryProvider).deleteForever(child.id);
    final hook = container.read(reminderCleanupProvider);
    await tester.runAsync(hook.call);
    await tester.runAsync(hook.call);
    expect(phone.of(ReminderKind.doses), isEmpty);
    expect(phone.of(ReminderKind.daily), isNotEmpty);
    await settle(tester);
  });

  testWidgets('въпросът идва сам веднъж, когато има лекарство', (tester) async {
    phone
      ..deviceAccess = const ReminderAccess(notifications: false)
      ..afterRequest = const ReminderAccess();
    final diary = await open(tester);
    expect(phone.requests, 0);
    await addDose(diary);
    await settle(tester);
    expect(phone.requests, 1);
    expect(phone.of(ReminderKind.doses), isNotEmpty);
  });

  testWidgets('докато екран обяснява известията, телефонът не пита сам', (
    tester,
  ) async {
    phone
      ..deviceAccess = const ReminderAccess(notifications: false)
      ..afterRequest = const ReminderAccess();
    final diary = await open(tester);
    final pause = diary.container.read(permissionPauseProvider)..hold();
    await addDose(diary);
    await settle(tester);
    expect(phone.requests, 0);
    // После въпросът пак идва при следващата промяна.
    pause.release();
    await addDose(diary, time: '16:00');
    await settle(tester);
    expect(phone.requests, 1);
  });

  testWidgets('без точни аларми: казва, че може да закъснее', (tester) async {
    phone.deviceAccess = const ReminderAccess(exactAlarms: false);
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    await tester.ensureVisible(find.text('Allow exact alarms'));
    await tester.tap(find.text('Allow exact alarms'));
    await settle(tester);
    expect(phone.exactRequests, 1);
  });

  testWidgets('грешка от телефона се вижда на „Днес“ и в настройките', (
    tester,
  ) async {
    phone.broken = true;
    final diary = await open(tester);
    final today = find.textContaining('Do not rely on them');
    expect(today, findsOneWidget);
    phone.broken = false;
    await addDose(diary);
    await settle(tester);
    expect(today, findsNothing);
    phone.broken = true;
    await addDose(diary, time: '16:00');
    await settle(tester);
    expect(today, findsOneWidget);
    await tester.ensureVisible(find.text('Open'));
    await diary.push(SettingsRoutes.settings);
    expect(find.textContaining('could not be set'), findsOneWidget);
  });

  testWidgets('„Попълни“ отваря непопълненото дете', (tester) async {
    final diary = await open(tester);
    final container = diary.container;
    final [first, second] = await container.read(childrenProvider.future);
    await container
        .read(dayEntriesRepositoryProvider)
        .save(
          first.id,
          Day(2026, 12, 22),
          const DayEntriesCompanion(
            episodeStatus: Value(EpisodeDayStatus.none),
          ),
        );
    await settle(tester);
    final notice = phone.of(ReminderKind.daily).first;
    expect(notice.payload.slot.day, Day(2026, 12, 22));
    phone.tap!(notice.payload.encode(), ReminderButtons.fill);
    await settle(tester);
    expect(find.byType(DailyPage), findsOneWidget);
    expect(container.read(activeChildProvider).value?.id, second.id);
  });

  testWidgets('напомняне за вчерашен прием отваря своя ден и дете', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await addDose(diary, time: '23:50');
    final container = diary.container;
    final [first, second] = await container.read(childrenProvider.future);
    await container.read(settingsProvider.notifier).setActiveChild(second.id);
    final slot = ReminderSlot(
      ReminderKind.doses,
      Day(2026, 12, 21),
      const ClockTime(23, 50),
      [id],
    );
    phone.tap!(ReminderPayload(slot, testNow).encode(), null);
    await settle(tester);
    final page = tester.widget<IntakesPage>(find.byType(IntakesPage));
    expect(page.day, Day(2026, 12, 21));
    expect(container.read(activeChildProvider).value?.id, first.id);
  });

  for (final others in [true, false]) {
    testWidgets('известие на изтрито дете, остава друго: $others', (
      tester,
    ) async {
      final diary = await open(
        tester,
        children: ['Първо', if (others) 'Второ'],
      );
      await addDose(diary);
      await settle(tester);
      phone.showDue(DateTime.utc(2026, 12, 22, 13, 5));
      final notice = phone.onScreen.values.singleWhere(
        (n) => n.payload.slot.kind == ReminderKind.doses,
      );
      final child = await diary.container
          .read(planItemsRepositoryProvider)
          .byId(notice.payload.slot.itemIds.single);
      unawaited(
        diary.container.read(childDeletionProvider).delete(child!.childId),
      );
      // И чистенето на файловете иска истинско време.
      for (var i = 0; i < 4; i++) {
        await settle(tester);
      }
      // Маха се веднага, без друго пренареждане.
      expect(
        phone.onScreen.values.where(
          (n) => n.payload.slot.kind == ReminderKind.doses,
        ),
        isEmpty,
      );
      expect(phone.of(ReminderKind.doses), isEmpty);

      // Докоснато в последния миг.
      phone.tap!(notice.payload.encode(), null);
      await settle(tester);
      expect(find.byType(IntakesPage), findsNothing);
      expect(find.byType(DoseHourPage), findsNothing);
      expect(find.text(others ? 'Episode now' : _en.childAdd), findsOneWidget);
      expect(
        await diary.container.read(intakesRepositoryProvider).allWithDeleted(),
        isEmpty,
      );
    });
  }

  testWidgets('две деца в един час: списък по деца, без „Дадено“ наведнъж', (
    tester,
  ) async {
    final diary = await open(tester);
    final container = diary.container;
    // Сега е 14:20: часът е минал и чака повторението.
    final first = await addDose(diary, time: '14:00');
    final children = await container.read(childrenProvider.future);
    final second = await container
        .read(planItemsRepositoryProvider)
        .add(
          PlanItemsCompanion(
            childId: Value(children.last.id),
            role: const Value(PlanRole.ongoing),
            category: const Value(PlanCategory.medicine),
            name: const Value('Друг продукт'),
            times: const Value([ClockTime(14, 0), ClockTime(18, 0)]),
            reminder: const Value(true),
          ),
        );
    await settle(tester);
    final notice = phone.of(ReminderKind.doses).first;
    expect(notice.payload.slot.itemIds.toSet(), {first, second});
    expect(
      ReminderButtonSet.of(notice.payload).buttons,
      isNot(contains(ReminderButtons.given)),
    );

    phone.tap!(notice.payload.encode(), null);
    await settle(tester);
    expect(find.byType(DoseHourPage), findsOneWidget);
    expect(find.text('Doses at 14:00'), findsOneWidget);
    expect(find.text('Първо'), findsOneWidget);
    expect(find.text('Второ'), findsOneWidget);
    expect(find.text('Примерен продукт'), findsOneWidget);
    expect(find.text('Друг продукт'), findsOneWidget);
    // Другият час на второто дете не е тук.
    expect(find.text('18:00'), findsNothing);
    await tester.ensureVisible(find.text('Given').first);
    await tester.tap(find.text('Given').first);
    await settle(tester);
    final intakes = await container
        .read(intakesRepositoryProvider)
        .allWithDeleted();
    expect(intakes.single.planItemId, first);
  });

  testWidgets('точните аларми: предупреждение преди бутона', (tester) async {
    phone.deviceAccess = const ReminderAccess(exactAlarms: false);
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    expect(find.textContaining('an hour or more'), findsOneWidget);
    final warning = find.textContaining('the phone closes the app');
    expect(
      tester.getTopLeft(warning).dy,
      lessThan(tester.getTopLeft(find.text('Allow exact alarms')).dy),
    );
  });

  testWidgets('на iPhone се казва за смяната на часовата зона', (tester) async {
    final note = find.textContaining('after you change the time zone');
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    expect(note, findsNothing);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await diary.go(SettingsRoutes.about);
    await diary.go(SettingsRoutes.settings);
    expect(note, findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('неприето от телефона за снимките се вижда', (tester) async {
    screen.accepts = false;
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    expect(find.textContaining('did not accept this choice'), findsOneWidget);
    screen.accepts = true;
    await choose(tester, 'Allow screenshots', 'On');
    await settle(tester);
    expect(find.textContaining('did not accept this choice'), findsNothing);
  });

  testWidgets('неясно „Дадено“: казва се и се отварят приемите за деня', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await addDose(diary, time: '08:00');
    final slot = ReminderSlot(
      ReminderKind.doses,
      Day(2026, 12, 21),
      const ClockTime(8, 0),
      [id],
    );
    // Без чакане: предишно пренареждане може още да върви в теста.
    unawaited(
      diary.container
          .read(reminderServiceProvider)
          .handle(ReminderAction(ReminderActionType.given, slot, testNow)),
    );
    await settle(tester);
    unawaited(diary.container.read(reminderStatusProvider.notifier).resumed());
    await settle(tester);
    await settle(tester);
    expect(find.textContaining('after the next dose was due'), findsOneWidget);
    final page = tester.widget<IntakesPage>(find.byType(IntakesPage));
    expect(page.day, Day(2026, 12, 21));
    expect(diary.container.read(reminderStatusProvider).unclear, isNull);
    final intakes = await diary.container
        .read(intakesRepositoryProvider)
        .allWithDeleted();
    expect(intakes, isEmpty);
  });

  testWidgets('фонът чува „готово“ само след истинско пренареждане', (
    tester,
  ) async {
    final prepared = Completer<void>();
    phone.preparing = prepared.future;
    await open(tester);
    Future<bool?> ask() async {
      bool? answer;
      unawaited(
        handOver(patience: const Duration(seconds: 3))
            .then((taken) => answer = taken),
      );
      await settle(tester);
      await settle(tester);
      return answer;
    }

    // Още се отваря: фонът да си свърши работата сам.
    expect(await ask(), isFalse);
    prepared.complete();
    await settle(tester);
    expect(await ask(), isTrue);
  });

  testWidgets('напомняне за архив: изключено, по избор, отваря архива', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    ReminderSettings saved() => diary.container.read(reminderSettingsProvider);
    expect(saved().backupWeeks, 0);
    expect(find.text('A good time for a backup'), findsNothing);

    await choose(tester, 'Backup reminder', 'On');
    await settle(tester);
    expect(saved().backupWeeks, 4);
    final notice = phone.of(ReminderKind.backup).single;
    expect(find.text(notice.title), findsOneWidget);
    await tester.ensureVisible(find.text('2 weeks'));
    await tester.tap(find.text('2 weeks'));
    await settle(tester);
    expect(saved().backupWeeks, 2);
    expect(phone.of(ReminderKind.backup), hasLength(1));

    phone.tap!(notice.payload.encode(), null);
    await settle(tester);
    expect(find.byType(BackupPage), findsOneWidget);
  });

  testWidgets('екранните снимки са забранени, докато не се разрешат', (
    tester,
  ) async {
    final diary = await open(tester);
    expect(screen.calls, isNotEmpty);
    expect(screen.calls, everyElement(isFalse));
    await diary.push(SettingsRoutes.settings);
    await choose(tester, 'Allow screenshots', 'On');
    await settle(tester);
    expect(screen.calls.last, isTrue);
  });

  testWidgets('фактори: скриване, собствен, без повторение', (tester) async {
    final diary = await open(tester, children: ['Първо']);
    final container = diary.container;
    final child = (await container.read(childrenProvider.future)).single;
    await container
        .read(exposuresRepositoryProvider)
        .setFactor(
          child.id,
          Day(2026, 12, 20),
          Factor.water.name,
          present: true,
        );
    Future<List<String>?> saved() async =>
        (await container.read(childrenRepositoryProvider).byId(child.id))!
            .selectedFactors;
    await diary.push(SettingsRoutes.factors(child.id));
    await tester.tap(find.byType(ChoicePill).first);
    await tester.pumpAndSettle();
    expect(await saved(), isNot(contains(Factor.water.name)));

    Future<void> add(String name) async {
      await tester.enterText(find.byType(TextField), name);
      await tester.ensureVisible(find.text('Add'));
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
    }

    await add('  Силен   вятър ');
    await add('силен вятър');
    await add('  ');
    expect((await saved())!.where((c) => c.startsWith(customFactorPrefix)), [
      '$customFactorPrefixСилен вятър',
    ]);

    // Скритият собствен фактор остава видим тук, за да се върне.
    await tester.ensureVisible(find.text('Силен вятър'));
    await tester.tap(find.text('Силен вятър'));
    await tester.pumpAndSettle();
    expect(await saved(), isNot(contains('$customFactorPrefixСилен вятър')));
    expect(find.text('Силен вятър'), findsOneWidget);

    // Старият запис стои.
    final old = await container
        .read(exposuresRepositoryProvider)
        .forChild(child.id);
    expect(old.single.factor, Factor.water.name);
    await diary.go(DailyRoutes.entry());
    await settle(tester);
    expect(find.text('Силен вятър'), findsNothing);
  });

  test('версията е тази от pubspec.yaml', () {
    final version = RegExp(
      r'^version: ([\d.]+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(appVersion, version);
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('екрани ${language.code} ${theme.name} '
            '${(scale * 100).round()} %, 320 dp', (tester) async {
          phone.deviceAccess = const ReminderAccess(
            exactAlarms: false,
            blockedKinds: {ReminderKind.daily},
          );
          final diary = await open(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 640),
          );
          await addDose(diary);
          await settle(tester);
          final child = (await diary.container.read(childrenProvider.future))
              .first;
          for (final route in [
            SettingsRoutes.settings,
            SettingsRoutes.about,
            SettingsRoutes.privacy,
            SettingsRoutes.pin,
            SettingsRoutes.doseHour(Day(2026, 12, 22), const ClockTime(15, 0)),
            SettingsRoutes.factors(child.id),
          ]) {
            await diary.go(route);
            expect(tester.takeException(), isNull, reason: route);
            expectWholeWords(tester, route);
          }
        });
      }
    }
  }

  testWidgets('докосваемото е поне 48 dp и има надпис', (tester) async {
    final semantics = tester.ensureSemantics();
    final diary = await open(tester);
    await addDose(diary);
    await settle(tester);
    final child = (await diary.container.read(childrenProvider.future)).first;
    for (final route in [
      SettingsRoutes.settings,
      SettingsRoutes.about,
      SettingsRoutes.privacy,
      SettingsRoutes.doseHour(Day(2026, 12, 22), const ClockTime(15, 0)),
      SettingsRoutes.pin,
      SettingsRoutes.factors(child.id),
    ]) {
      await diary.go(route);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    semantics.dispose();
  });
}
