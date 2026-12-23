// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/app_lock.dart';
import 'package:ahc_diary/data/device/device_auth.dart';
import 'package:ahc_diary/data/device/notification_gateway.dart';
import 'package:ahc_diary/data/device/opened_archive.dart';
import 'package:ahc_diary/data/device/pin_store.dart';
import 'package:ahc_diary/data/device/reminder_controller.dart';
import 'package:ahc_diary/data/device/reminder_plan.dart';
import 'package:ahc_diary/data/device/reminder_queue.dart';
import 'package:ahc_diary/data/device/reminder_settings.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/data/device/device_fakes.dart';
import '../test/features/episode/support.dart';
import '../test/support/pump_app.dart';

// Снимки на настройките и заключването, за сравнение с мокъпа.
// Пуска се с: flutter test --update-goldens tool/snimki_nastroyki_test.dart

void main() {
  setUpAll(loadAppFonts);
  // Без това сенките в тест се рисуват като черни рамки.
  setUp(() => debugDisableShadows = false);

  for (final (language, theme, scale) in [
    (AppLanguage.bulgarian, ThemeChoice.light, 1.0),
    (AppLanguage.english, ThemeChoice.dark, 1.0),
    (AppLanguage.bulgarian, ThemeChoice.light, 2.0),
  ]) {
    final large = scale > 1;
    final suffix = large
        ? '200-${language.code}-${theme.name}'
        : '${language.code}-${theme.name}';
    testWidgets('настройки $suffix', (tester) async {
      final bulgarian = language == AppLanguage.bulgarian;
      final folder = Directory.systemTemp.createTempSync('diary');
      addTearDown(() => folder.deleteSync(recursive: true));
      final secret = MemorySecret();
      final pins = PinStore(secret, const QuickHasher(), () => testNow);
      final phone = FakeArrivals();
      final width = large ? 320.0 : 390.0;
      Future<void> shoot(String name, double height) async {
        tester.view.physicalSize = Size(width, height);
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../build/screenshots/nastroyki-$name-$suffix.png'),
        );
      }

      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        textScale: scale,
        size: Size(width, 844),
        dataDirectory: folder,
        children: [
          bulgarian ? 'Пример' : 'Example',
          bulgarian ? 'Второ' : 'Second',
        ],
        settings: {
          AppLock.emergencyKey: true,
          ReminderSettings.doseNamesKey: !bulgarian,
          ReminderSettings.backupWeeksKey: 4,
        },
        overrides: [
          notificationGatewayProvider.overrideWithValue(
            FakeNotifications(
              deviceAccess: ReminderAccess(
                exactAlarms: bulgarian,
                blockedKinds: {if (large) ReminderKind.daily},
              ),
            ),
          ),
          deviceAuthProvider.overrideWithValue(
            FakeDeviceAuth(answers: [DeviceAuthResult.passed]),
          ),
          pinStoreProvider.overrideWithValue(pins),
          archiveArrivalsProvider.overrideWithValue(phone),
        ],
      );
      final [child, second] = await diary.container.read(
        childrenProvider.future,
      );
      final items = diary.container.read(planItemsRepositoryProvider);
      var productId = '';
      for (final (childId, name, times) in [
        (second.id, bulgarian ? 'Друг продукт' : 'Other product', [8]),
        (child.id, bulgarian ? 'Примерна добавка' : 'Sample supplement', [8]),
        (
          child.id,
          bulgarian ? 'Примерен продукт' : 'Sample product',
          [8, 14, 20],
        ),
      ]) {
        productId = await items.add(
          PlanItemsCompanion(
            childId: Value(childId),
            role: const Value(PlanRole.ongoing),
            category: const Value(PlanCategory.medicine),
            name: Value(name),
            times: Value([for (final hour in times) ClockTime(hour, 0)]),
            reminder: const Value(true),
          ),
        );
      }
      await diary.container
          .read(childrenRepositoryProvider)
          .patch(
            child.id,
            ChildrenCompanion(
              selectedFactors: Value([
                Factor.water.name,
                Factor.tiredness.name,
                '$customFactorPrefix${bulgarian ? 'Вятър' : 'Wind'}',
              ]),
            ),
          );
      Future<void> settle() async {
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 500));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 60)),
          );
        }
        await tester.pumpAndSettle();
      }

      await settle();
      for (final (name, route, height, largeHeight) in [
        ('vsichko', SettingsRoutes.settings, 3700.0, 8000.0),
        ('faktori', SettingsRoutes.factors(child.id), 844.0, 1900.0),
        ('za-prilozhenieto', SettingsRoutes.about, 1500.0, 3600.0),
        ('poveritelnost', SettingsRoutes.privacy, 2300.0, 6000.0),
        ('izbor-pin', SettingsRoutes.pin, 844.0, 1600.0),
        (
          'chas-deca',
          SettingsRoutes.doseHour(Day(2026, 12, 22), const ClockTime(8, 0)),
          1000.0,
          1900.0,
        ),
      ]) {
        await diary.go(SettingsRoutes.settings);
        await diary.push(route);
        await shoot(name, large ? largeHeight : height);
      }
      // Архив от писмо по време на пристъп и късно „Дадено“.
      await diary.go(TodayRoutes.today);
      await diary.addEpisode(('2026-12-22', '14:00'), null);
      phone.arrive(
        ArrivedArchive.file(File('${folder.path}/x'), 'diary-2026-12-21.diary'),
      );
      unawaited(
        diary.container
            .read(reminderServiceProvider)
            .handle(
              ReminderAction(
                ReminderActionType.given,
                ReminderSlot(
                  ReminderKind.doses,
                  Day(2026, 12, 21),
                  const ClockTime(8, 0),
                  [productId],
                ),
                testNow,
              ),
            ),
      );
      await settle();
      unawaited(
        diary.container.read(reminderStatusProvider.notifier).resumed(),
      );
      await settle();
      await shoot('chaka-arhiv', large ? 2600 : 1500);
      final lock = diary.container.read(appLockProvider.notifier)
        ..hidden()
        ..resumed();
      await tester.pumpAndSettle();
      await shoot('zaklyucheno', 844);
      await pins.save('123456');
      await lock.retry();
      await shoot('zaklyucheno-pin', large ? 1100 : 844);
      final forgotten = bulgarian ? 'Забравих PIN кода' : 'I forgot the PIN';
      await tester.tap(find.text(forgotten));
      await shoot('zabraven-pin', large ? 2900 : 1300);
      debugDisableShadows = true;
    });
  }
}
