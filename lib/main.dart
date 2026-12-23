// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app/diary_app.dart';
import 'app/l10n.dart';
import 'data/device/crash_log.dart';
import 'data/device/first_open.dart';
import 'data/device/pin_store.dart';
import 'data/providers.dart';
import 'data/settings_store.dart';
import 'features/backup/backup_providers.dart';
import 'features/feedback/startup_error.dart';
import 'features/reports/report/report_output.dart';
import 'features/settings/app_version.dart';
import 'widgets/broken_part.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLicenses();
  SettingsStore? saved;
  final phone = readPhone();
  DeviceFacts facts() => DeviceFacts(
    version: '$appVersion ($appBuild)',
    system: phone.system,
    model: phone.model,
    language:
        ((saved == null
                    ? null
                    : SettingsNotifier.readSaved(saved!)?.language) ??
                AppLanguage.ofPhone())
            .code,
    textPercent: (PlatformDispatcher.instance.textScaleFactor * 100).round(),
  );
  // Преди всичко друго, за да се опише и грешка при самото отваряне.
  Directory? directory;
  CrashLog log;
  try {
    directory = await _dataDirectory();
    log = CrashLog.load(directory, facts: facts, clock: DateTime.now);
  } on Object {
    // Папката се търси пак в openOrExplain и там грешката се показва.
    log = CrashLog.inMemory(facts: facts);
  }
  log
    ..install(
      placeholder: () => BrokenPart(
        text: lookupAppLocalizations(Locale(log.facts.language))
            .feedbackBrokenPart,
        textScale: PlatformDispatcher.instance.textScaleFactor,
        dark: _isDark(saved),
      ),
    )
    ..addExits(await readPhoneExits());
  await openOrExplain(
    log: log,
    open: () async {
      final folder = directory ??= await _dataDirectory();
      final settings = saved = await openSettings(
        folder,
        devicePinStore(DateTime.now),
      );
      // Некриптирани копия, останали от прекъснато споделяне.
      unawaited(cleanExportFiles());
      unawaited(cleanReportFiles());
      return ProviderScope(
        overrides: [
          dataDirectoryProvider.overrideWithValue(folder),
          settingsStoreProvider.overrideWithValue(settings),
          crashLogProvider.overrideWithValue(log),
        ],
        child: const DiaryApp(),
      );
    },
  );
}

/// Темата, избрана в настройките, иначе тази на телефона.
bool _isDark(SettingsStore? store) =>
    switch (store == null ? null : SettingsNotifier.readSaved(store)?.theme) {
      ThemeChoice.dark => true,
      ThemeChoice.light => false,
      _ => PlatformDispatcher.instance.platformBrightness == Brightness.dark,
    };

/// На iOS същата папка се изключва от iCloud в AppDelegate.swift.
Future<Directory> _dataDirectory() async {
  final support = await getApplicationSupportDirectory();
  return Directory(p.join(support.path, 'diary'));
}

/// Лицензите на вграденото, което не идва от pub.dev.
void registerLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final file in ['LICENSE-EXCEPTIONS.md', 'LICENSE']) {
      yield LicenseEntryWithLineBreaks([
        'AHC Diary',
      ], await rootBundle.loadString(file));
    }
    const files = {
      'Raleway': 'raleway_ofl.txt',
      'Source Sans Pro': 'source_sans_ofl.txt',
      'SQLite3 Multiple Ciphers': 'sqlite3mc_mit.txt',
      // Чуждите части в същия файл; вади ги tool/sqlite_notices.py.
      'SQLite3 Multiple Ciphers: other parts': 'sqlite3mc_parts.txt',
    };
    for (final MapEntry(key: name, value: file) in files.entries) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString('assets/licenses/$file'));
    }
    // Идват с Gradle, затова Flutter не ги намира сам.
    yield LicenseEntryWithLineBreaks([
      'Protocol Buffers',
    ], await rootBundle.loadString('assets/licenses/protobuf_bsd3.txt'));
    yield LicenseEntryWithLineBreaks(
      ['desugar_jdk_libs'],
      await rootBundle.loadString(
        'assets/licenses/desugar_jdk_libs_gpl2_classpath.txt',
      ),
    );
    yield LicenseEntryWithLineBreaks(
      [
        'AndroidX',
        'Media3',
        'Gson',
        'Tink',
        'Guava',
        'Kotlin',
        'ReLinker',
        'JSpecify',
        'Error Prone annotations',
        'JSR 305 annotations',
        'JetBrains annotations',
      ],
      await rootBundle.loadString(
        'assets/licenses/android_libraries_apache2.txt',
      ),
    );
  });
}
