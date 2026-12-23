// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:path/path.dart' as p;

import '../db/open_database.dart' show databaseFileName;
import '../settings_store.dart';
import 'pin_store.dart';

/// Няма нито настройки, нито следа от база, и развалена. Вика се преди
/// каквото и да е да е записано в [directory].
bool isFirstOpen(Directory directory) {
  if (!directory.existsSync()) return true;
  return !directory.listSync().any((entry) {
    final name = p.basename(entry.path);
    return name.startsWith(databaseFileName) ||
        name.startsWith(SettingsStore.fileName);
  });
}

/// На iPhone защитеното хранилище остава и след премахване на приложението.
/// Старият PIN не бива да заключи новия, празен дневник. При съществуваща
/// база не се пипа: иначе заключването би се заобикаляло.
Future<void> forgetOldPin(Directory directory, PinStore pins) async {
  if (!isFirstOpen(directory)) return;
  try {
    await pins.remove();
  } on Object {
    // Хранилището не отговаря: екранът за заключване ще го каже.
  }
}

/// Настройките, с първата стъпка при нов дневник. Редът е важен: след
/// зареждането папката вече не изглежда празна.
Future<SettingsStore> openSettings(Directory directory, PinStore pins) async {
  await forgetOldPin(directory, pins);
  return SettingsStore.load(directory);
}
