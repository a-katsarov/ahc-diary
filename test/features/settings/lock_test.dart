// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/app_lock.dart';
import 'package:ahc_diary/data/device/device_auth.dart';
import 'package:ahc_diary/data/device/pin_store.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/emergency/emergency_page.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/settings/lock_page.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/device/device_fakes.dart';
import '../../support/pump_app.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  setUpAll(loadAppFonts);

  late FakeDeviceAuth phone;
  late MemorySecret secret;
  late DateTime now;

  setUp(() {
    phone = FakeDeviceAuth();
    secret = MemorySecret();
    now = testNow;
  });

  Future<TestDiary> open(
    WidgetTester tester, {
    List<String> children = const ['Първо'],
    Map<String, Object?> settings = const {},
    double textScale = 1,
    Size size = const Size(390, 844),
  }) => pumpDiary(
    tester,
    children: children,
    settings: settings,
    textScale: textScale,
    size: size,
    clock: () => now,
    overrides: [
      deviceAuthProvider.overrideWithValue(phone),
      pinStoreProvider.overrideWithValue(
        PinStore(secret, const QuickHasher(), () => now),
      ),
    ],
  );

  Future<void> usePin() async =>
      PinStore(secret, const QuickHasher(), () => now).save('123456');

  Future<void> enter(WidgetTester tester, String pin) async {
    for (final digit in pin.split('')) {
      await tester.tap(find.text(digit).last);
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  void leave(WidgetTester tester) => [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ].forEach(tester.binding.handleAppLifecycleStateChanged);

  void comeBack(WidgetTester tester) => [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ].forEach(tester.binding.handleAppLifecycleStateChanged);

  testWidgets('при старт пита телефона и отваря след потвърждение', (
    tester,
  ) async {
    phone.answers.add(DeviceAuthResult.passed);
    await open(tester);
    expect(phone.asked, 1);
    expect(find.byType(LockPage), findsNothing);
    expect(find.text('Episode now'), findsOneWidget);
  });

  testWidgets('отказано: нищо от дневника не се вижда, нито за четец', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final diary = await open(tester, children: ['Първо', 'Второ']);
    expect(find.byType(LockPage), findsOneWidget);
    expect(find.text('Първо'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Първо')), findsNothing);
    expect(find.textContaining('AHC'), findsNothing);
    phone.answers.add(DeviceAuthResult.passed);
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(diary.container.read(appLockProvider).isOpen, isTrue);
    expect(find.text('Първо'), findsWidgets);
    semantics.dispose();
  });

  testWidgets('първо отваряне без деца не пита нищо', (tester) async {
    await open(tester, children: []);
    expect(phone.asked, 0);
    expect(find.text(_en.childAdd), findsOneWidget);
  });

  Future<void> addPatient(TestDiary diary) async {
    final stamp = DateTime.utc(2026, 12, 20);
    await diary.container
        .read(childrenRepositoryProvider)
        .writeAsIs(
          ChildrenCompanion.insert(
            id: 'patient',
            createdAt: stamp,
            updatedAt: stamp,
            revision: 1,
            deviceId: 'other',
            name: 'Пациент',
            birthDate: Day(2020, 1, 1),
            avatarColor: 0,
            origin: const Value(ChildOrigin.patient),
          ),
        );
  }

  testWidgets('телефон на лекар само с пациент се заключва', (tester) async {
    final diary = await open(tester, children: []);
    expect(phone.asked, 0);
    // Първото внасяне: дневникът вече не е празен.
    await addPatient(diary);
    await tester.pumpAndSettle();
    expect(find.byType(LockPage), findsNothing);
    leave(tester);
    await tester.pump();
    expect(diary.container.read(appLockProvider).isOpen, isFalse);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(phone.asked, 1);
    expect(find.byType(LockPage), findsOneWidget);
    expect(find.textContaining('Пациент'), findsNothing);
    // И при ново отваряне с вече внесен пациент.
    phone.answers.add(DeviceAuthResult.passed);
    await diary.container.read(appLockProvider.notifier).retry();
    await tester.pumpAndSettle();
    expect(phone.asked, 2);
    expect(diary.container.read(appLockProvider).isOpen, isTrue);
  });

  testWidgets('празен дневник не се заключва и при връщане', (tester) async {
    await open(tester, children: []);
    leave(tester);
    await tester.pump();
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(phone.asked, 0);
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('изключено от настройките: не пита', (tester) async {
    await open(tester, settings: {AppLock.enabledKey: false});
    leave(tester);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(phone.asked, 0);
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('връщане от заден план заключва, а формулярът остава', (
    tester,
  ) async {
    phone.answers.addAll([DeviceAuthResult.passed, DeviceAuthResult.passed]);
    final diary = await open(tester);
    await diary.push(ChildrenRoutes.add);
    await tester.enterText(find.byType(TextField).first, 'Недописано');
    leave(tester);
    await tester.pump();
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(phone.asked, 2);
    expect(find.text('Недописано'), findsOneWidget);
  });

  testWidgets('покрито е още преди връщането', (tester) async {
    phone.answers.add(DeviceAuthResult.passed);
    final diary = await open(tester);
    leave(tester);
    expect(diary.container.read(appLockProvider).phase, LockPhase.checking);
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.byType(LockPage), findsOneWidget);
    expect(find.text('Episode now'), findsNothing);
  });

  testWidgets('прозорецът на телефона за пръст не заключва наново', (
    tester,
  ) async {
    phone
      ..answers.add(DeviceAuthResult.passed)
      ..during = () async {
        leave(tester);
        comeBack(tester);
      };
    await open(tester);
    await tester.pumpAndSettle();
    expect(phone.asked, 1);
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('„Назад“ върху заключения дневник не мести екрана отдолу', (
    tester,
  ) async {
    phone.answers.add(DeviceAuthResult.passed);
    final diary = await open(tester);
    await diary.push(ChildrenRoutes.list);
    leave(tester);
    comeBack(tester);
    await tester.pumpAndSettle();
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(calls, contains('SystemNavigator.pop'));
    phone.answers.add(DeviceAuthResult.passed);
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text(_en.moreChildren), findsOneWidget);
  });

  testWidgets('жестът „назад“ не стига до екрана отдолу', (tester) async {
    phone.answers.add(DeviceAuthResult.passed);
    final diary = await open(tester);
    await diary.push(ChildrenRoutes.list);
    leave(tester);
    comeBack(tester);
    await tester.pumpAndSettle();
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        calls.add(call.method);
        return null;
      });
    Future<void> gesture(String method, [Object? arguments]) =>
        messenger.handlePlatformMessage(
          'flutter/backgesture',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          (_) {},
        );
    await gesture('startBackGesture', {
      'touchOffset': [5.0, 300.0],
      'progress': 0.0,
      'swipeEdge': 0,
    });
    await gesture('commitBackGesture');
    await tester.pumpAndSettle();
    expect(calls, contains('SystemNavigator.pop'));
    phone.answers.add(DeviceAuthResult.passed);
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text(_en.moreChildren), findsOneWidget);
  });

  testWidgets('махнато заключване на телефона се вижда след връщане', (
    tester,
  ) async {
    phone.answers.add(DeviceAuthResult.passed);
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    expect(find.text('Choose a PIN'), findsNothing);
    leave(tester);
    phone.available = false;
    comeBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Choose a PIN'), findsOneWidget);
  });

  testWidgets('забравен PIN: стъпки, без нищо да се трие', (tester) async {
    phone.available = false;
    await usePin();
    final before = secret.value;
    await open(tester);
    expect(find.textContaining('do not uninstall'), findsNothing);
    await tester.ensureVisible(find.text('I forgot the PIN'));
    await tester.tap(find.text('I forgot the PIN'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nothing is deleted'), findsOneWidget);
    expect(find.textContaining('outside this phone'), findsOneWidget);
    expect(find.textContaining('do not uninstall'), findsOneWidget);
    expect(secret.value, before);
    expect(find.byType(LockPage), findsOneWidget);
  });

  testWidgets('заключеният екран: поне 48 dp и надписи', (tester) async {
    final semantics = tester.ensureSemantics();
    final diary = await open(tester, settings: {AppLock.emergencyKey: true});
    Future<void> check() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    await check();
    await usePin();
    await diary.container.read(appLockProvider.notifier).retry();
    await tester.pumpAndSettle();
    expect(find.text('Enter your PIN.'), findsOneWidget);
    await check();
    semantics.dispose();
  });

  testWidgets('телефон без заключване и без PIN: отворено', (tester) async {
    phone.available = false;
    await open(tester);
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('хранилището не отговаря: заключено, с нов опит', (tester) async {
    secret.broken = true;
    await open(tester);
    expect(find.textContaining('not deleted'), findsOneWidget);
    secret.broken = false;
    phone.answers.add(DeviceAuthResult.passed);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('PIN: грешен, пауза и верен', (tester) async {
    phone.available = false;
    await usePin();
    await open(tester);
    expect(find.text('Enter your PIN.'), findsOneWidget);
    await enter(tester, '000000');
    expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await enter(tester, '000000');
    }
    expect(find.textContaining('Nothing is deleted'), findsOneWidget);
    // Докато трае паузата, цифрите не работят.
    await enter(tester, '123456');
    expect(find.byType(LockPage), findsOneWidget);
    now = now.add(const Duration(seconds: 40));
    await tester.pump(const Duration(seconds: 40));
    await enter(tester, '123456');
    expect(find.byType(LockPage), findsNothing);
  });

  testWidgets('PIN важи и ако телефонът после получи заключване', (
    tester,
  ) async {
    await usePin();
    await open(tester);
    expect(phone.asked, 0);
    expect(find.text('Enter your PIN.'), findsOneWidget);
  });

  testWidgets('спешната карта без отключване е само по избор', (tester) async {
    final diary = await open(tester);
    expect(find.text('Emergency card'), findsNothing);
    await diary.container
        .read(lockSettingsProvider.notifier)
        .setEmergency(true);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emergency card'));
    await tester.pumpAndSettle();
    expect(find.byType(EmergencyPage), findsOneWidget);
    expect(find.textContaining('Първо'), findsWidgets);
    // Оттук не се стига до другите екрани.
    expect(find.byType(SecondaryButton), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(EmergencyPage), findsNothing);
    expect(find.byType(LockPage), findsOneWidget);
    // И с бутона горе.
    await tester.tap(find.text('Emergency card'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(diary.container.read(appLockProvider).emergency, isFalse);
    expect(find.byType(LockPage), findsOneWidget);
  });

  testWidgets('избор на PIN: предупреждение, разлика, запис', (tester) async {
    phone.available = false;
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    await tester.ensureVisible(find.text('Choose a PIN'));
    await tester.tap(find.text('Choose a PIN'));
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be recovered'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await enter(tester, '123456');
    await enter(tester, '123457');
    expect(find.textContaining('different'), findsOneWidget);
    expect(secret.value, isNull);
    await enter(tester, '123456');
    await enter(tester, '123456');
    expect(secret.value, isNotNull);
    expect(find.text('Change the PIN'), findsOneWidget);

    // Махането иска сегашния PIN.
    await tester.ensureVisible(find.text('Remove the PIN'));
    await tester.tap(find.text('Remove the PIN'));
    await tester.pumpAndSettle();
    await enter(tester, '000000');
    expect(secret.value, isNotNull);
    await enter(tester, '123456');
    expect(secret.value, isNull);
  });

  testWidgets('бележката за печата е само при заключване', (tester) async {
    phone.answers.add(DeviceAuthResult.passed);
    final diary = await open(tester);
    final child = (await diary.container.read(childrenProvider.future)).first;
    await diary.container
        .read(episodesRepositoryProvider)
        .add(
          EpisodesCompanion(
            childId: Value(child.id),
            startedAt: Value(testNow),
            startedAtOffset: const Value(120),
            startPrecision: const Value(StartPrecision.seen),
            type: const Value(EpisodeType.plegia),
          ),
        );
    await diary.push(ReportsRoutes.doctorReport);
    final note = find.textContaining('Close the print preview');
    expect(find.text('Print or save as PDF'), findsOneWidget);
    expect(note, findsOneWidget);
    await diary.container.read(lockSettingsProvider.notifier).setEnabled(false);
    await tester.pumpAndSettle();
    expect(note, findsNothing);
  });

  testWidgets('изключването иска потвърждение от телефона', (tester) async {
    phone.answers.add(DeviceAuthResult.passed);
    final diary = await open(tester);
    await diary.push(SettingsRoutes.settings);
    final off = find.descendant(
      of: find.byWidgetPredicate(
        (w) =>
            w is SegmentedChoice<bool> &&
            w.label == 'Fingerprint or face unlock',
      ),
      matching: find.text('Off'),
    );
    Future<void> turnOff() async {
      await tester.ensureVisible(off);
      await tester.tap(off);
      await tester.pumpAndSettle();
    }

    final store = diary.container.read(settingsStoreProvider);
    await turnOff();
    expect(store.get<bool>(AppLock.enabledKey), isNull);
    phone.answers.add(DeviceAuthResult.passed);
    await turnOff();
    expect(store.get<bool>(AppLock.enabledKey), isFalse);
  });

  for (final withPin in [false, true]) {
    testWidgets('спешната карта без отключване иска потвърждение, '
        'PIN: $withPin', (tester) async {
      if (withPin) {
        phone.available = false;
        await usePin();
      } else {
        phone.answers.add(DeviceAuthResult.passed);
      }
      final diary = await open(tester);
      if (withPin) await enter(tester, '123456');
      await diary.push(SettingsRoutes.settings);
      final store = diary.container.read(settingsStoreProvider);
      Future<void> choose(String answer) async {
        final option = find.descendant(
          of: find.byWidgetPredicate(
            (w) =>
                w is SegmentedChoice<bool> &&
                w.label == 'Open the emergency card without unlocking?',
          ),
          matching: find.text(answer),
        );
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.pumpAndSettle();
      }

      // Отказ: остава изключено.
      await choose('Yes');
      if (withPin) {
        await enter(tester, '000000');
        await tester.tap(find.byTooltip('Back').last);
        await tester.pumpAndSettle();
      }
      expect(store.get<bool>(AppLock.emergencyKey), isNot(isTrue));

      if (!withPin) phone.answers.add(DeviceAuthResult.passed);
      await choose('Yes');
      if (withPin) await enter(tester, '123456');
      expect(store.get<bool>(AppLock.emergencyKey), isTrue);

      // Изключването не пита.
      final asked = phone.asked;
      await choose('No');
      expect(phone.asked, asked);
      expect(store.get<bool>(AppLock.emergencyKey), isFalse);
    });
  }

  testWidgets('заключеният екран при 200 % и 320 dp', (tester) async {
    phone.available = false;
    await usePin();
    final diary = await open(
      tester,
      textScale: 2,
      size: const Size(320, 640),
      settings: {AppLock.emergencyKey: true},
    );
    expect(tester.takeException(), isNull);
    expectWholeWords(tester, 'PIN');
    await tester.ensureVisible(find.text('I forgot the PIN'));
    await tester.tap(find.text('I forgot the PIN'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expectWholeWords(tester, 'забравен PIN');
    secret.value = null;
    phone.available = true;
    await diary.container.read(appLockProvider.notifier).retry();
    await tester.pumpAndSettle();
    expect(find.text('Unlock'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expectWholeWords(tester, 'телефон');
  });
}
