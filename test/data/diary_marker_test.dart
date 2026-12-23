// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _Keys implements DatabaseKeyStore {
  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String key) async => this.key = key;
}

/// Белегът, че на този телефон вече е воден дневник.
void main() {
  late Directory directory;
  final keys = _Keys();
  setUp(() => directory = Directory.systemTemp.createTempSync('marker_test'));
  tearDown(() => directory.deleteSync(recursive: true));

  File settingsFile() => File(p.join(directory.path, SettingsStore.fileName));

  /// Едно пускане на приложението.
  Future<T> run<T>(Future<T> Function(ProviderContainer) work) async {
    final container = ProviderContainer(
      overrides: [
        dataDirectoryProvider.overrideWithValue(directory),
        databaseKeyStoreProvider.overrideWithValue(keys),
        settingsStoreProvider.overrideWithValue(
          await SettingsStore.load(directory),
        ),
      ],
    );
    try {
      return await work(container);
    } finally {
      await container.read(settingsStoreProvider).saved;
      // Файловете на базата се освобождават чак след затварянето.
      final opening = container.read(databaseOpeningProvider);
      if (opening.hasValue) await opening.requireValue.close();
      container.dispose();
      await pumpEventQueue();
    }
  }

  Future<bool> open() => run((container) async {
    await container.read(databaseOpeningProvider.future);
    return container.read(settingsProvider).hasDiary;
  });

  Future<void> addChild() => run((container) async {
    await container.read(databaseOpeningProvider.future);
    await container
        .read(childrenRepositoryProvider)
        .add(
          ChildrenCompanion(
            name: const Value('Първо'),
            birthDate: Value(Day(2020, 1, 1)),
            avatarColor: const Value(0),
          ),
        );
  });

  void loseDatabase() {
    for (final suffix in ['', '-wal', '-shm']) {
      final file = File(p.join(directory.path, '$databaseFileName$suffix'));
      if (file.existsSync()) file.deleteSync();
    }
  }

  final isMissing = throwsA(
    isA<DatabaseOpenException>().having(
      (e) => e.problem,
      'problem',
      DatabaseProblem.missing,
    ),
  );

  test('празна база няма белег и след загубата ѝ се започва отново', () async {
    expect(await open(), isFalse);
    loseDatabase();
    expect(await open(), isFalse);
  });

  test('с дете белегът стига и без избрано дете', () async {
    await addChild();
    expect(await open(), isTrue);
    loseDatabase();
    await expectLater(open(), isMissing);
    expect(
      File(p.join(directory.path, databaseFileName)).existsSync(),
      isFalse,
    );
  });

  test('повредени настройки: белегът преживява и първия запис', () async {
    await addChild();
    expect(await open(), isTrue);
    settingsFile().writeAsBytesSync(List.filled(200, 0));
    loseDatabase();
    await expectLater(open(), isMissing);
    // Първият запис вече е махнал копието `.bad`.
    expect(File('${settingsFile().path}.bad').existsSync(), isFalse);
    await expectLater(open(), isMissing);
  });

  test('спиране точно след преименуването: чете се и .bad', () async {
    await addChild();
    settingsFile().renameSync('${settingsFile().path}.bad');
    loseDatabase();
    await expectLater(open(), isMissing);
  });

  test('повредени настройки с наличен дневник не пречат', () async {
    await addChild();
    settingsFile().writeAsStringSync('{');
    expect(await open(), isTrue);
  });

  test('файл без таблици не се брои за дневник', () async {
    await addChild();
    await open();
    loseDatabase();
    File(p.join(directory.path, databaseFileName)).createSync();
    await expectLater(open(), isMissing);
  });
}
