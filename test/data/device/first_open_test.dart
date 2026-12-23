// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/device/boot_clock.dart';
import 'package:ahc_diary/data/device/first_open.dart';
import 'package:ahc_diary/data/device/pin_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'device_fakes.dart';

void main() {
  late Directory folder;
  late MemorySecret secret;
  PinStore pins() => PinStore(secret, const QuickHasher(), DateTime.now);

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('first');
    secret = MemorySecret();
    await pins().save('123456');
  });
  tearDown(() async {
    if (folder.existsSync()) await folder.delete(recursive: true);
  });

  test('останал PIN се трие при съвсем нов дневник', () async {
    await forgetOldPin(folder, pins());
    expect(secret.value, isNull);
  });

  test('и когато папката още я няма', () async {
    await folder.delete();
    await forgetOldPin(folder, pins());
    expect(secret.value, isNull);
  });

  test('никога при база, следа от нея или настройки', () async {
    for (final name in [
      'diary.db',
      'diary.db-wal',
      'diary.db-journal',
      'diary.db.old',
      'settings.json',
      'settings.json.bad',
      'settings.json.tmp',
    ]) {
      final file = File('${folder.path}/$name')..createSync();
      await forgetOldPin(folder, pins());
      expect(secret.value, isNotNull, reason: name);
      file.deleteSync();
    }
  });

  test('openSettings: първо забравя PIN кода, после зарежда', () async {
    final store = await openSettings(folder, pins());
    expect(secret.value, isNull);
    await store.set('app.deviceId', 'device');
    await pins().save('123456');
    // Второ отваряне: настройките вече ги има.
    final again = await openSettings(folder, pins());
    expect(again.get<String>('app.deviceId'), 'device');
    expect(secret.value, isNotNull);
  });

  test('main отваря настройките само по този път', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('await openSettings('));
    expect(main, isNot(contains('SettingsStore.load(')));
  });

  test('заключено хранилище не спира отварянето', () async {
    final broken = _BrokenSecret();
    await forgetOldPin(
      folder,
      PinStore(broken, const QuickHasher(), DateTime.now),
    );
  });

  test('часовникът от включването върви само напред', () {
    final first = sinceBoot();
    final second = sinceBoot();
    expect(first, isNotNull);
    expect(second! >= first!, isTrue);
  }, skip: !Platform.isLinux);
}

class _BrokenSecret extends MemorySecret {
  @override
  Future<void> delete() async => throw StateError('Locked');
}
