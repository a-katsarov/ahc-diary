// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:isolate';

import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import 'database.dart';
import 'database_key.dart';

/// Защо базата не се отвори. Всяка причина има свой текст на екрана.
enum DatabaseProblem {
  /// Има файл с данни, но ключът му липсва.
  keyMissing,

  /// Защитеното хранилище върна грешка.
  keyUnavailable,

  /// Файлът не се чете с този ключ или е повреден.
  cannotRead,

  /// Заредена е SQLite без шифроване.
  noEncryption,

  /// Тук е воден дневник, но файлът му го няма.
  missing,

  /// Няма свободно място.
  storageFull,

  /// Телефонът не успя да прочете или запише файла.
  readFailed,
  other,
}

class DatabaseOpenException implements Exception {
  const DatabaseOpenException(this.problem, [this.cause]);

  final DatabaseProblem problem;
  final Object? cause;

  @override
  String toString() => 'DatabaseOpenException(${problem.name}, $cause)';
}

const databaseFileName = 'diary.db';

/// Отваря шифрованата база в [directory].
///
/// Нова база се създава само когато няма и файл, и следи от него, и настройките
/// не помнят дневник ([expectExisting]). При всяка друга пречка се хвърля
/// [DatabaseOpenException], а файлът остава непокътнат.
Future<AppDatabase> openAppDatabase({
  required Directory directory,
  required DatabaseKeyStore keyStore,
  bool expectExisting = false,
}) async {
  try {
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, databaseFileName));
    if (!_hasData(file)) {
      if (expectExisting) {
        throw const DatabaseOpenException(DatabaseProblem.missing);
      }
      return await _whileCreating(directory, () => _open(file, keyStore));
    }
    // Базата е създадена, но таблиците ѝ може още да се правят другаде.
    if (await _version(file, keyStore) == 0) {
      if (expectExisting) {
        throw const DatabaseOpenException(DatabaseProblem.missing);
      }
      return await _whileCreating(directory, () => _open(file, keyStore));
    }
    return await _open(file, keyStore);
  } on DatabaseOpenException {
    rethrow;
  } on Object catch (error) {
    throw DatabaseOpenException(databaseProblemOf(error), error);
  }
}

/// Причината според грешката на SQLite или на файловата система.
DatabaseProblem databaseProblemOf(Object error) => switch (error) {
  DriftRemoteException(:final remoteCause) => databaseProblemOf(remoteCause),
  DatabaseOpenException(:final problem) => problem,
  SqliteException(:final resultCode) => switch (resultCode) {
    SqlError.SQLITE_NOTADB ||
    SqlError.SQLITE_CORRUPT => DatabaseProblem.cannotRead,
    SqlError.SQLITE_FULL => DatabaseProblem.storageFull,
    SqlError.SQLITE_IOERR => DatabaseProblem.readFailed,
    _ => DatabaseProblem.other,
  },
  // 28 е ENOSPC на Android и iOS.
  FileSystemException(osError: OSError(errorCode: 28)) =>
    DatabaseProblem.storageFull,
  _ => DatabaseProblem.other,
};

/// Първото създаване е по едно: известие и приложение, пуснати заедно, иначе
/// биха направили два ключа за един файл. Ключалката е от SQLite, защото важи
/// и между процеси, и в един процес, и пада сама при срив.
Future<T> _whileCreating<T>(
  Directory directory,
  Future<T> Function() work,
) async {
  final lock = sqlite3.open(p.join(directory.path, 'diary.lock'));
  try {
    final waiting = Stopwatch()..start();
    while (true) {
      try {
        lock.execute('BEGIN EXCLUSIVE');
        break;
      } on SqliteException catch (error) {
        if (error.resultCode != SqlError.SQLITE_BUSY ||
            waiting.elapsed > const Duration(seconds: 15)) {
          rethrow;
        }
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
    return await work();
  } finally {
    lock.close();
  }
}

Future<int> _version(File file, DatabaseKeyStore keyStore) async =>
    _verify(file, await _keyFor(keyStore, databaseExists: true), exists: true);

Future<AppDatabase> _open(File file, DatabaseKeyStore keyStore) async {
  // Докато се е чакало, друг може вече да е създал базата.
  final exists = _hasData(file);
  final key = await _keyFor(keyStore, databaseExists: exists);
  _verify(file, key, exists: exists);
  final database = AppDatabase(
    NativeDatabase.createInBackground(
      file,
      setup: (raw) => unlockDatabase(raw, key),
      isolateSetup: silenceDatabaseIsolate,
    ),
  );
  try {
    // Тук се създават таблиците или се изпълняват миграциите.
    await database.customSelect('SELECT 1').get();
  } on Object {
    await database.close();
    rethrow;
  }
  return database;
}

/// Необработена грешка в отделния isolate се печата от системата, без да мине
/// през `PlatformDispatcher.onError`, а текстът ѝ може да носи записи. Грешка
/// от заявка пак стига до приложението: drift я връща като отговор.
void silenceDatabaseIsolate({bool quiet = kReleaseMode}) {
  if (!quiet) return;
  final listener = RawReceivePort((_) {})..keepIsolateAlive = false;
  Isolate.current.addErrorListener(listener.sendPort);
}

/// Подава ключа и проверява, че шифроването е налично, и в release.
void unlockDatabase(Database raw, String key) {
  if (!isDatabaseKey(key)) {
    throw const DatabaseOpenException(DatabaseProblem.keyMissing);
  }
  // Обикновената SQLite не познава тази настройка и не връща ред.
  final cipher = raw.select('PRAGMA cipher');
  if (cipher.isEmpty || '${cipher.first.values.first}'.isEmpty) {
    throw const DatabaseOpenException(DatabaseProblem.noEncryption);
  }
  raw.execute("PRAGMA cipher = 'chacha20'");
  raw.execute("PRAGMA key = 'raw:$key'");
  // Бутон в известие може да пише едновременно с отвореното приложение.
  raw.execute('PRAGMA busy_timeout = 5000');
  raw.execute('PRAGMA journal_mode = WAL');
  raw.execute('PRAGMA synchronous = FULL');
}

/// Празен файл остава, ако приложението е спряно точно при създаването му.
///
/// Празен основен файл с непразен журнал не се отваря: SQLite би изтрила
/// журнала, а в него може да са последните записи.
bool _hasData(File file) {
  bool notEmpty(File f) => f.existsSync() && f.lengthSync() > 0;
  if (notEmpty(file)) return true;
  if (notEmpty(File('${file.path}-wal')) ||
      notEmpty(File('${file.path}-journal'))) {
    throw const DatabaseOpenException(DatabaseProblem.cannotRead);
  }
  return false;
}

Future<String> _keyFor(
  DatabaseKeyStore keyStore, {
  required bool databaseExists,
}) async {
  final String? saved;
  try {
    saved = await keyStore.read();
  } on Object catch (error) {
    throw DatabaseOpenException(DatabaseProblem.keyUnavailable, error);
  }
  if (saved != null && isDatabaseKey(saved)) return saved;
  if (databaseExists) {
    throw const DatabaseOpenException(DatabaseProblem.keyMissing);
  }
  final created = generateDatabaseKey();
  final String? stored;
  try {
    await keyStore.write(created);
    stored = await keyStore.read();
  } on Object catch (error) {
    throw DatabaseOpenException(DatabaseProblem.keyUnavailable, error);
  }
  // База се създава само с ключ, за който е сигурно, че е запазен.
  if (stored != created) {
    throw const DatabaseOpenException(DatabaseProblem.keyUnavailable);
  }
  return created;
}

/// Пробно отваряне преди drift, за да се различи грешен ключ от друга грешка.
/// Връща версията на таблиците; 0 значи, че още ги няма.
int _verify(File file, String key, {required bool exists}) {
  Database? raw;
  try {
    raw = sqlite3.open(
      file.path,
      mode: exists ? OpenMode.readWrite : OpenMode.readWriteCreate,
    );
    unlockDatabase(raw, key);
    raw.select('SELECT count(*) FROM sqlite_master');
    return raw.userVersion;
  } on SqliteException catch (error) {
    throw DatabaseOpenException(databaseProblemOf(error), error);
  } finally {
    raw?.close();
  }
}
