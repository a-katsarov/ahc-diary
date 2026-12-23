// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/settings.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory directory;
  setUp(() => directory = Directory.systemTemp.createTempSync('settings_test'));
  tearDown(() async {
    // Записът на номера на устройството може още да върви.
    await pumpEventQueue();
    directory.deleteSync(recursive: true);
  });

  Future<ProviderContainer> start() async {
    final container = ProviderContainer(
      overrides: [
        settingsStoreProvider.overrideWithValue(
          await SettingsStore.load(directory),
        ),
      ],
    );
    addTearDown(() async {
      await container.read(settingsStoreProvider).saved;
      container.dispose();
    });
    return container;
  }

  test('първи старт: езикът и темата на телефона', () async {
    final settings = (await start()).read(settingsProvider);
    expect(settings.language, AppLanguage.english);
    expect(settings.theme, ThemeChoice.system);
    expect(settings.deviceId, hasLength(36));
  });

  test('изборът и номерът на устройството се пазят след рестарт', () async {
    final first = await start();
    final notifier = first.read(settingsProvider.notifier);
    final deviceId = first.read(settingsProvider).deviceId;
    // Без изчакване: записите се нареждат един след друг.
    final writes = [
      notifier.setLanguage(AppLanguage.bulgarian),
      notifier.setTheme(ThemeChoice.dark),
      notifier.setActiveChild('child'),
    ];
    expect(first.read(settingsProvider).language, AppLanguage.bulgarian);
    await Future.wait(writes);
    final second = (await start()).read(settingsProvider);
    expect(second.language, AppLanguage.bulgarian);
    expect(second.theme, ThemeChoice.dark);
    expect(second.activeChildId, 'child');
    expect(second.deviceId, deviceId);
  });

  test('повреден файл не спира приложението и остава като копие', () async {
    final file = File(p.join(directory.path, SettingsStore.fileName))
      ..writeAsStringSync('{не е json');
    final store = await SettingsStore.load(directory);
    expect(store.get<String>('app.language'), isNull);
    final copy = File('${file.path}.bad');
    expect(copy.existsSync(), isTrue);
    expect(file.existsSync(), isFalse);

    // Неуспешен запис не маха следата.
    final blocked = Directory('${file.path}.tmp')..createSync();
    await store.set('app.language', 'bg').catchError((_) {});
    expect(copy.existsSync(), isTrue);

    blocked.deleteSync();
    await store.set('app.language', 'bg');
    expect(file.existsSync(), isTrue);
    expect(copy.existsSync(), isFalse);
  });
}
