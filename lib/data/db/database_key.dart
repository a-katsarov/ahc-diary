// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Къде се пази ключът на базата. Отделено е, за да се тества без телефон.
abstract interface class DatabaseKeyStore {
  /// `null` значи, че ключ няма. Неуспешно четене хвърля грешка.
  Future<String?> read();

  Future<void> write(String key);
}

/// Keystore на Android и Keychain на iOS.
class SecureDatabaseKeyStore implements DatabaseKeyStore {
  const SecureDatabaseKeyStore([this._name = 'diary_database_key']);

  /// Видеата имат свой ключ под друго име.
  final String _name;

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      // По подразбиране пакетът трие всичко при грешка, а без ключа
      // записите са загубени завинаги.
      resetOnError: false,
      migrateWithBackup: true,
    ),
    iOptions: IOSOptions(
      // Само на това устройство и без iCloud. Достъпен е след първото
      // отключване, за да работи отбелязване от известие.
      accessibility: KeychainAccessibility.first_unlock_this_device,
      synchronizable: false,
    ),
  );

  @override
  Future<String?> read() => _storage.read(key: _name);

  @override
  Future<void> write(String key) => _storage.write(key: _name, value: key);
}

/// 256 случайни бита от системния генератор, в шестнадесетичен запис.
String generateDatabaseKey() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 32; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}

final _keyPattern = RegExp(r'^[0-9a-f]{64}$');

bool isDatabaseKey(String key) => _keyPattern.hasMatch(key);
