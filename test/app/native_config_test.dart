// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('Android: системният архив е изключен по трите начина', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('@xml/data_extraction_rules'));
    expect(manifest, contains('@xml/full_backup_content'));
    const domains = [
      'root',
      'file',
      'database',
      'sharedpref',
      'external',
      'device_root',
      'device_file',
      'device_database',
      'device_sharedpref',
    ];
    final rules = _read(
      'android/app/src/main/res/xml/data_extraction_rules.xml',
    );
    for (final section in [
      'cloud-backup',
      'device-transfer',
      'cross-platform-transfer',
    ]) {
      final body = RegExp(
        '<$section[^>]*>(.*?)</$section>',
        dotAll: true,
      ).firstMatch(rules)![1]!;
      expect(body, isNot(contains('<include')));
      for (final domain in domains) {
        expect(body, contains('<exclude domain="$domain" path="." />'));
      }
    }
  });

  test('Android: крайната версия маха INTERNET, main не го иска', () {
    expect(
      _read('android/app/src/release/AndroidManifest.xml'),
      contains(
        'android:name="android.permission.INTERNET" tools:node="remove"',
      ),
    );
    // За напомнянията: след рестарт и, по желание, навреме. За видеото:
    // камера и микрофон.
    expect(
      RegExp(r'uses-permission android:name="android\.permission\.(\w+)"')
          .allMatches(_read('android/app/src/main/AndroidManifest.xml'))
          .map((m) => m[1])
          .toSet(),
      {
        'RECEIVE_BOOT_COMPLETED',
        'SCHEDULE_EXACT_ALARM',
        'CAMERA',
        'RECORD_AUDIO',
      },
    );
  });

  test('WAKE_LOCK, който идва с плейъра, е махнат', () {
    expect(
      _read('android/app/src/main/AndroidManifest.xml'),
      contains(
        'tools:node="remove" android:name="android.permission.WAKE_LOCK"',
      ),
    );
  });

  test('екранът не гасне и iOS дава време за записа на видео', () {
    final kotlin = _read(
      'android/app/src/main/kotlin/org/ahcbg/diary/VideoPlugin.kt',
    );
    expect(kotlin, contains('addFlags(LayoutParams.FLAG_KEEP_SCREEN_ON)'));
    expect(kotlin, contains('clearFlags(LayoutParams.FLAG_KEEP_SCREEN_ON)'));
    expect(
      _read('android/app/src/main/kotlin/org/ahcbg/diary/MainActivity.kt'),
      contains('add(VideoPlugin())'),
    );
    final swift = _read('ios/Runner/VideoPlugin.swift');
    expect(swift, contains('isIdleTimerDisabled'));
    expect(swift, contains('beginBackgroundTask'));
    expect(
      _read('ios/Runner/AppDelegate.swift'),
      contains('VideoPlugin.register'),
    );
    expect(
      'VideoPlugin.swift in Sources'.allMatches(
        _read('ios/Runner.xcodeproj/project.pbxproj'),
      ),
      hasLength(2),
    );
  });

  test('камерата не е задължителна и пита на езика на телефона', () {
    final manifest = _read('android/app/src/main/AndroidManifest.xml');
    for (final feature in ['camera', 'camera.autofocus', 'microphone']) {
      expect(
        manifest,
        contains(
          'android:name="android.hardware.$feature" android:required="false"',
        ),
      );
    }
    for (final file in [
      'Info.plist',
      'en.lproj/InfoPlist.strings',
      'bg.lproj/InfoPlist.strings',
    ]) {
      final text = _read('ios/Runner/$file');
      expect(text, contains('NSCameraUsageDescription'), reason: file);
      expect(text, contains('NSMicrophoneUsageDescription'), reason: file);
    }
  });

  test('Android: в сглобката влиза само камерата без готови библиотеки', () {
    final plugins = _read('.flutter-plugins-dependencies');
    final android = plugins.substring(
      plugins.indexOf('"android":'),
      plugins.indexOf('"macos":'),
    );
    expect(android, contains('"name":"camera_android"'));
    expect(android, isNot(contains('"name":"camera_android_camerax"')));
  });

  test('името под иконата и идентификаторът е един и същ', () {
    expect(
      _read('android/app/src/main/res/values/strings.xml'),
      contains('<string name="app_name">AHC Diary</string>'),
    );
    expect(
      _read('android/app/src/main/res/values-bg/strings.xml'),
      contains('<string name="app_name">AHC дневник</string>'),
    );
    expect(
      _read('android/app/build.gradle.kts'),
      contains('applicationId = "org.ahcbg.diary"'),
    );
    final project = _read('ios/Runner.xcodeproj/project.pbxproj');
    final ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([\w.]+);')
        .allMatches(project)
        .map((m) => m[1])
        .toSet();
    expect(ids, {
      'org.ahcbg.diary',
      'org.ahcbg.diary.QuickRecordWidget',
      'org.ahcbg.diary.RunnerTests',
    });
  });

  test('iOS: изключената от архива папка е тази, в която е базата', () {
    expect(_read('lib/main.dart'), contains("p.join(support.path, 'diary')"));
    final delegate = _read('ios/Runner/AppDelegate.swift');
    expect(delegate, contains('appendingPathComponent("diary"'));
    expect(delegate, contains('isExcludedFromBackup = true'));
  });
}
