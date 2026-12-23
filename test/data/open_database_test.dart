// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

class FakeKeyStore implements DatabaseKeyStore {
  FakeKeyStore([this.key]);

  String? key;
  Object? failure;
  bool dropsWrites = false;
  Duration delay = Duration.zero;
  int writes = 0;

  @override
  Future<String?> read() async {
    if (failure case final failure?) throw failure;
    final saved = key;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return saved;
  }

  @override
  Future<void> write(String key) async {
    writes++;
    if (!dropsWrites) this.key = key;
  }
}

void main() {
  late Directory directory;
  late FakeKeyStore keys;
  const secret = 'Измислено-Име-За-Проверка';

  File file() => File(p.join(directory.path, databaseFileName));
  Future<AppDatabase> open() =>
      openAppDatabase(directory: directory, keyStore: keys);
  Matcher failsWith(DatabaseProblem problem) => throwsA(
    isA<DatabaseOpenException>().having((e) => e.problem, 'problem', problem),
  );

  /// Създава база с едно измислено дете и я затваря.
  Future<List<int>> createDiary() async {
    final database = await open();
    await ChildrenRepository(database, RecordStamp(deviceId: 'device')).add(
      ChildrenCompanion.insert(
        id: '',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        revision: 0,
        deviceId: '',
        name: secret,
        birthDate: Day(2020, 1, 1),
        avatarColor: 0,
      ),
    );
    await database.close();
    return file().readAsBytesSync();
  }

  setUp(() {
    directory = Directory.systemTemp.createTempSync('diary_test');
    keys = FakeKeyStore();
  });
  tearDown(() => directory.deleteSync(recursive: true));

  test('заредена е SQLite с шифроване', () {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.close);
    expect(raw.select('PRAGMA cipher').single.values.single, isNotEmpty);
    expect(
      raw.select('SELECT sqlite3mc_version()').single.values.single,
      contains('Multiple Ciphers'),
    );
  });

  test('файлът не съдържа четим текст и познатото начало на SQLite', () async {
    final bytes = await createDiary();
    expect(bytes.length, greaterThan(4096));
    expect(latin1.decode(bytes.sublist(0, 15)), isNot('SQLite format 3'));
    // latin1, за да се търсят самите байтове.
    final content = latin1.decode(bytes);
    expect(content, isNot(contains(latin1.decode(utf8.encode(secret)))));
    expect(content, isNot(contains('CREATE TABLE')));
  });

  test(
    'докато базата е отворена, и дневникът на записите е шифрован',
    () async {
      final database = await open();
      addTearDown(database.close);
      await ChildrenRepository(database, RecordStamp(deviceId: 'device')).add(
        ChildrenCompanion(
          name: const Value(secret),
          birthDate: Value(Day(2020, 1, 1)),
          avatarColor: const Value(0),
        ),
      );
      final wal = File('${file().path}-wal');
      expect(wal.lengthSync(), greaterThan(0));
      expect(
        latin1.decode(wal.readAsBytesSync()),
        isNot(contains(latin1.decode(utf8.encode(secret)))),
      );
    },
  );

  test('без ключ и с грешен ключ файлът не се чете', () async {
    await createDiary();
    Object? tryRead(void Function(Database) unlock) {
      final raw = sqlite3.open(file().path, mode: OpenMode.readOnly);
      try {
        unlock(raw);
        return raw.select('SELECT name FROM children').single['name'];
      } finally {
        raw.close();
      }
    }

    final notReadable = throwsA(
      isA<SqliteException>().having(
        (e) => e.resultCode,
        'код',
        SqlError.SQLITE_NOTADB,
      ),
    );
    expect(() => tryRead((_) {}), notReadable);
    expect(
      () => tryRead((raw) => unlockDatabase(raw, generateDatabaseKey())),
      notReadable,
    );
    expect(tryRead((raw) => unlockDatabase(raw, keys.key!)), secret);
    // Ключът е суров, а не парола: смяната на kdf_iter не му влияе.
    expect(
      tryRead(
        (raw) => raw
          ..execute("PRAGMA cipher = 'chacha20'")
          ..execute('PRAGMA kdf_iter = 1')
          ..execute("PRAGMA key = 'raw:${keys.key}'"),
      ),
      secret,
    );
  });

  test('втори старт отваря същите записи със същия ключ', () async {
    await createDiary();
    final database = await open();
    addTearDown(database.close);
    final children = await database.select(database.children).get();
    expect(children.single.name, secret);
    expect(keys.writes, 1);
  });

  test('ключът е 256 бита и всеки път различен', () {
    final made = {for (var i = 0; i < 50; i++) generateDatabaseKey()};
    expect(made, hasLength(50));
    expect(made.every(isDatabaseKey), isTrue);
  });

  group('никога тихо изтриване или нова база', () {
    test('липсващ ключ при съществуващ файл', () async {
      final before = await createDiary();
      keys.key = null;
      await expectLater(open(), failsWith(DatabaseProblem.keyMissing));
      expect(file().readAsBytesSync(), before);
      expect(keys.writes, 1, reason: 'не се създава нов ключ');
    });

    test('повреден ключ при съществуващ файл', () async {
      final before = await createDiary();
      keys.key = 'не е ключ';
      await expectLater(open(), failsWith(DatabaseProblem.keyMissing));
      expect(file().readAsBytesSync(), before);
      expect(keys.key, 'не е ключ');
    });

    test('друг ключ', () async {
      final before = await createDiary();
      keys.key = generateDatabaseKey();
      await expectLater(open(), failsWith(DatabaseProblem.cannotRead));
      expect(file().readAsBytesSync(), before);
    });

    test('повреден файл', () async {
      await createDiary();
      final broken = List.filled(8192, 7);
      file().writeAsBytesSync(broken);
      await expectLater(open(), failsWith(DatabaseProblem.cannotRead));
      expect(file().readAsBytesSync(), broken);
    });

    test('хранилището за ключа връща грешка', () async {
      final before = await createDiary();
      keys.failure = StateError('locked');
      await expectLater(open(), failsWith(DatabaseProblem.keyUnavailable));
      expect(file().readAsBytesSync(), before);
      // След отключване на телефона всичко е на мястото си.
      keys.failure = null;
      await (await open()).close();
    });

    test('останал е само дневникът на записите', () async {
      for (final suffix in ['-wal', '-journal']) {
        for (final empty in [false, true]) {
          final journal = File('${file().path}$suffix')
            ..writeAsBytesSync([1, 2, 3]);
          if (empty) file().writeAsBytesSync(const []);
          // И с наличен ключ нищо не се отваря и не се пипа.
          keys.key = generateDatabaseKey();
          await expectLater(open(), failsWith(DatabaseProblem.cannotRead));
          expect(journal.readAsBytesSync(), [1, 2, 3]);
          expect(file().existsSync(), empty);
          if (empty) expect(file().lengthSync(), 0);
          journal.deleteSync();
          if (empty) file().deleteSync();
        }
      }
      expect(keys.writes, 0);
    });

    test('липсващ файл, когато тук вече е воден дневник', () async {
      await createDiary();
      file().deleteSync();
      for (final suffix in ['-wal', '-shm']) {
        final extra = File('${file().path}$suffix');
        if (extra.existsSync()) extra.deleteSync();
      }
      await expectLater(
        openAppDatabase(
          directory: directory,
          keyStore: keys,
          expectExisting: true,
        ),
        failsWith(DatabaseProblem.missing),
      );
      expect(file().existsSync(), isFalse);
      // След изричния избор на родителя се създава празна база.
      final fresh = await open();
      expect(await fresh.select(fresh.children).get(), isEmpty);
      await fresh.close();
    });

    test('ключ, който не се запази, спира създаването', () async {
      keys.dropsWrites = true;
      await expectLater(open(), failsWith(DatabaseProblem.keyUnavailable));
      expect(file().existsSync(), isFalse);
    });
  });

  test('две едновременни първи отваряния: един ключ и една база', () async {
    // Бавно хранилище, за да се застъпят наистина.
    keys.delay = const Duration(milliseconds: 60);
    final both = await Future.wait([open(), open(), open()]);
    expect(keys.writes, 1);
    for (final (index, database) in both.indexed) {
      await database.customStatement('PRAGMA busy_timeout = 5000');
      await ChildrenRepository(database, RecordStamp(deviceId: 'd$index')).add(
        ChildrenCompanion(
          name: Value('Дете $index'),
          birthDate: Value(Day(2020, 1, 1)),
          avatarColor: Value(index),
        ),
      );
    }
    expect(await both.first.select(both.first.children).get(), hasLength(3));
    for (final database in both) {
      await database.close();
    }
  });

  test('пълен диск и грешка при четене имат своя причина', () {
    final raw = sqlite3.openInMemory();
    addTearDown(raw.close);
    raw
      ..execute('CREATE TABLE t (x)')
      ..execute('PRAGMA max_page_count = 2');
    Object? full;
    try {
      raw.execute('INSERT INTO t VALUES (zeroblob(100000))');
    } on SqliteException catch (error) {
      full = error;
    }
    expect(databaseProblemOf(full!), DatabaseProblem.storageFull);
    expect(
      databaseProblemOf(
        const FileSystemException('', '', OSError('No space left', 28)),
      ),
      DatabaseProblem.storageFull,
    );
    expect(
      databaseProblemOf(const FileSystemException('', '', OSError('', 13))),
      DatabaseProblem.other,
    );
    expect(
      databaseProblemOf(
        SqliteException(extendedResultCode: 266, message: 'disk I/O error'),
      ),
      DatabaseProblem.readFailed,
    );
  });

  test('празен файл от прекъснат първи старт не пречи', () async {
    file().createSync(recursive: true);
    final database = await open();
    addTearDown(database.close);
    expect(await database.select(database.children).get(), isEmpty);
  });
}
