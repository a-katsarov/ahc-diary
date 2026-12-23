// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/database.dart';

/// Прости JSON стойности само за този телефон, в шифрованата база. Ключът е
/// `функция.име`; ако е за едно дете, накрая е `.` и неговото `id`.
class LocalValuesStore {
  const LocalValuesStore(this.db);

  final AppDatabase db;

  Future<T?> get<T>(String key) async =>
      _decode<T>(await _row(key).getSingleOrNull());

  Stream<T?> watch<T>(String key) => _row(key).watchSingleOrNull().map(_decode);

  /// Всички с това начало: останалото от ключа и стойността.
  Future<Map<String, Object?>> startingWith(String prefix) async => {
    for (final row in await db.select(db.localValues).get())
      if (row.key.startsWith(prefix))
        row.key.substring(prefix.length): jsonDecode(row.value),
  };

  /// `null` маха стойността.
  Future<void> set(String key, Object? value) async {
    if (value == null) {
      await (db.delete(db.localValues)..where((t) => t.key.equals(key))).go();
      return;
    }
    await db
        .into(db.localValues)
        .insertOnConflictUpdate(
          LocalValuesCompanion.insert(key: key, value: jsonEncode(value)),
        );
  }

  /// Отговорът „Не приема нищо“ от началната настройка. Тук е, защото е за
  /// здравето; `false` е без отговор.
  Stream<bool> watchTakesNothing(String childId) =>
      watch<bool>(_takesNothing(childId)).map((value) => value ?? false);

  Future<bool> takesNothing(String childId) async =>
      await get<bool>(_takesNothing(childId)) ?? false;

  Future<void> setTakesNothing(String childId, {required bool value}) =>
      set(_takesNothing(childId), value ? true : null);

  static String _takesNothing(String childId) => 'setup.takesNothing.$childId';

  SimpleSelectStatement<$LocalValuesTable, LocalValue> _row(String key) =>
      db.select(db.localValues)..where((t) => t.key.equals(key));

  static T? _decode<T>(LocalValue? row) => switch (row) {
    final row? when jsonDecode(row.value) is T => jsonDecode(row.value) as T,
    _ => null,
  };
}
