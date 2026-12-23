// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Имената, които кодът на телефона и Dart делят, и не се проверяват от
// компилатора.

String _read(String path) => File(path).readAsStringSync();
const _android = 'android/app/src/main';

void main() {
  test('ReminderReceiver вика съществуваща функция и канал', () {
    final kotlin = _read('$_android/kotlin/org/ahcbg/diary/ReminderWork.kt');
    final library = RegExp('"package:ahc_diary/(.+)"').firstMatch(kotlin)![1]!;
    final dart = _read('lib/$library');
    expect(kotlin, contains('"replanReminders"'));
    expect(
      dart,
      contains("@pragma('vm:entry-point')\nFuture<void> replanReminders("),
    );
    expect(kotlin, contains('"org.ahcbg.diary/reminders"'));
    expect(dart, contains("MethodChannel('org.ahcbg.diary/reminders')"));
    expect(kotlin, contains('"done"'));
    expect(dart, contains("'done'"));
  });

  test('Android: рестарт, обновяване, часова зона и точни аларми', () {
    final manifest = _read('$_android/AndroidManifest.xml');
    final receiver = RegExp(
      r'android:name="\.ReminderReceiver".*?</receiver>',
      dotAll: true,
    ).firstMatch(manifest)![0]!;
    for (final action in [
      'BOOT_COMPLETED',
      'MY_PACKAGE_REPLACED',
      'TIMEZONE_CHANGED',
      'TIME_SET',
      'LOCALE_CHANGED',
      'SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED',
    ]) {
      expect(receiver, contains(action));
    }
    expect(manifest, contains('.ScheduledNotificationReceiver"'));
    expect(manifest, contains('.ActionBroadcastReceiver"'));
  });

  test('иконата за известията я има и не отпада от крайната версия', () {
    final gateway = _read('lib/data/device/notification_gateway.dart');
    expect(gateway, contains("icon: 'ic_notification'"));
    expect(
      File('$_android/res/drawable/ic_notification.xml').existsSync(),
      isTrue,
    );
    expect(_read('$_android/res/raw/keep.xml'), contains('ic_notification'));
  });

  test('съдържанието е покрито в превключвателя на двете системи', () {
    final activity = _read('$_android/kotlin/org/ahcbg/diary/MainActivity.kt');
    expect(activity, contains('FlutterFragmentActivity()'));
    expect(activity, contains('FLAG_SECURE'));
    expect(activity, contains('setRecentsScreenshotEnabled(false)'));
    expect(
      _read('ios/Runner/SceneDelegate.swift'),
      contains('sceneWillResignActive'),
    );
  });

  test('iOS: въпросът за лице и пакетите за бутоните', () {
    expect(
      _read('ios/Runner/Info.plist'),
      contains('NSFaceIDUsageDescription'),
    );
    for (final language in ['en', 'bg']) {
      expect(
        _read('ios/Runner/$language.lproj/InfoPlist.strings'),
        contains('NSFaceIDUsageDescription'),
      );
    }
    expect(
      _read('ios/Runner/AppDelegate.swift'),
      contains('setPluginRegistrantCallback'),
    );
  });
}
