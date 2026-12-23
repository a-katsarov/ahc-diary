// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/backup/archive_content.dart';
import 'package:ahc_diary/data/backup/archive_format.dart';
import 'package:ahc_diary/data/backup/backup_failure.dart';
import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/backup/diary_rows.dart';
import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/local_values.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'backup_support.dart';

void main() {
  late Phone mum, dad;
  final start = DateTime.utc(2026, 12, 20, 15, 5);

  setUp(() {
    mum = Phone('мама');
    dad = Phone('татко');
  });

  group('съдържание', () {
    late Map<String, Object?> payload;

    setUp(() async {
      await mum.fill();
      payload =
          (await openArchive(await mum.export(), testPassword))!
              as Map<String, Object?>;
    });

    Map<String, Object?> table(String name) =>
        (payload['tables']! as Map)[name] as Map<String, Object?>;

    void put(String name, String column, Object? value, [int row = 0]) {
      final index = (table(name)['columns']! as List).indexOf(column);
      expect(index, isNonNegative, reason: '$name.$column');
      ((table(name)['rows']! as List)[row] as List)[index] = value;
    }

    void expectRefused(BackupProblem problem) => expect(
      () => ArchiveContent.fromJson(dad.db, payload),
      failsWith(problem),
    );

    test('вярното минава', () async {
      expect(ArchiveContent.fromJson(dad.db, payload).author, 'мама');
    });

    for (final (name, column, value) in <(String, String, Object?)>[
      ('episodes', 'type', 'headache'),
      ('episodes', 'type', null),
      ('episodes', 'started_at', 'вчера'),
      ('episodes', 'started_at', 1 << 60),
      ('episodes', 'started_at_offset', 99999),
      ('episodes', 'pain', 2),
      ('episodes', 'pain', true),
      ('episodes', 'revision', 0),
      ('episodes', 'note', 5),
      ('episodes', 'note', 'a\u0000b'),
      ('episodes', 'id', '../../etc/passwd'),
      ('episodes', 'child_id', '00000000-0000-7000-8000-000000000000'),
      ('episode_events', 'value', 'headache'),
      ('episode_parts', 'part', 'tail'),
      ('day_entries', 'day', '2026-02-30'),
      ('day_entries', 'sleep_hours', 25),
      ('day_entries', 'sleep_hours', -1),
      ('day_entries', 'awakenings', 1.5),
      ('day_states', 'parts', '["tail"]'),
      ('day_states', 'parts', 'не е списък'),
      ('exposures', 'factor', 'непознат'),
      ('plan_items', 'times', '["25:00"]'),
      ('intakes', 'plan_item_id', '00000000-0000-7000-8000-000000000000'),
      ('plan_items', 'amounts_by_time', '{"08:00":"1"}'),
      ('plan_items', 'amounts_by_time', '{"08:00":"1","21:00":"1"}'),
      ('plan_items', 'weekdays', '[0]'),
      ('plan_items', 'weekdays', '[8]'),
      ('observations', 'kind', 'headache'),
      ('observations', 'numeric_value', 'много'),
      ('attachments', 'file_name', '../diary.db'),
      ('record_changes', 'before', '{"no_such_column":1}'),
      ('record_changes', 'before', '[]'),
      ('record_changes', 'changed_table', 'sqlite_master'),
      ('children', 'name', null),
      ('children', 'birth_date', '04.05.2019'),
    ]) {
      test('отказва $name.$column = $value', () {
        put(name, column, value);
        expectRefused(BackupProblem.invalidContent);
      });
    }

    test('верни количества по часове и дни минават', () {
      put('plan_items', 'amounts_by_time', '{"08:00":"1","20:00":"2"}');
      put('plan_items', 'weekdays', '[1,4]');
      ArchiveContent.fromJson(dad.db, payload);
    });

    test('липсваща колона и таблица от по-стар архив се допълват', () {
      void drop(String name, String column) {
        final index = (table(name)['columns']! as List).indexOf(column);
        (table(name)['columns']! as List).removeAt(index);
        for (final row in table(name)['rows']! as List) {
          (row as List).removeAt(index);
        }
      }

      drop('children', 'origin');
      drop('children', 'enabled_details');
      drop('plan_items', 'weekdays');
      (payload['tables']! as Map).remove('observations');
      final content = ArchiveContent.fromJson(dad.db, payload);
      final child = content.rows[childrenTable]!.values.single;
      expect(child['origin'], 'own');
      expect(child['enabled_details'], '[]');
      expect(content.rows['plan_items']!.values.single['weekdays'], isNull);
      expect(content.rows['observations'], isEmpty);
      // Задължителна колона не може да се измисли.
      drop('children', 'name');
      expectRefused(BackupProblem.invalidContent);
    });

    test('отказва къс ред и повторен id', () {
      final rows = table('exposures')['rows']! as List;
      rows.add(rows.first);
      expectRefused(BackupProblem.invalidContent);
      rows.removeLast();
      (rows.first as List).removeLast();
      expectRefused(BackupProblem.invalidContent);
    });

    test('настройките се проверяват; непозната иска обновяване', () {
      payload['settings'] = {
        'emergency.number': '+359112',
        'reminders.daily': true,
        'reminders.dailyTime': '20:15',
      };
      expect(
        ArchiveContent.fromJson(dad.db, payload).settings,
        payload['settings'],
      );
      payload['settings'] = {'emergency.number': 'call me'};
      expectRefused(BackupProblem.invalidContent);
      payload['settings'] = {'lock.enabled': true};
      expectRefused(BackupProblem.newerVersion);
    });

    test('непозната колона или таблица иска обновяване, не се губи', () {
      (table('children')['columns']! as List).add('extra');
      for (final row in table('children')['rows']! as List) {
        (row as List).add(1);
      }
      expectRefused(BackupProblem.newerVersion);
      (table('children')['columns']! as List).removeLast();
      for (final row in table('children')['rows']! as List) {
        (row as List).removeLast();
      }
      ArchiveContent.fromJson(dad.db, payload);
      (payload['tables']! as Map)['photos'] = {'columns': [], 'rows': []};
      expectRefused(BackupProblem.newerVersion);
      (payload['tables']! as Map).remove('photos');
      payload['more'] = <Object?>[];
      expectRefused(BackupProblem.newerVersion);
    });

    test('по-нова схема или съдържание иска обновяване', () {
      payload['schemaVersion'] = dad.db.schemaVersion + 1;
      expectRefused(BackupProblem.newerVersion);
      payload['schemaVersion'] = dad.db.schemaVersion;
      payload['payloadVersion'] = 2;
      expectRefused(BackupProblem.newerVersion);
    });

    test('архив без деца или с чужд вид се отказва', () {
      expect(
        () => ArchiveContent.fromJson(dad.db, const ['списък']),
        failsWith(BackupProblem.invalidContent),
      );
      payload['exportedAt'] = 'днес';
      expectRefused(BackupProblem.invalidContent);
    });
  });

  test('грешен файл не променя нищо', () async {
    await mum.fill();
    await dad.addChild();
    final before = await dad.rows();
    final file = await mum.export();
    await expectLater(
      dad.service.open(file, 'грешна парола, но дълга'),
      failsWith(BackupProblem.cannotOpen),
    );
    file[file.length ~/ 2] ^= 1;
    await expectLater(dad.open(file), failsWith(BackupProblem.cannotOpen));
    expect(await dad.rows(), before);
    expect(dad.directory.listSync(), isEmpty);
  });

  test('внесено лечение маха „Не приема нищо“', () async {
    final child = await mum.addChild();
    await dad.service.apply(
      await dad.service.preview(await dad.open(await mum.export())),
    );
    final local = LocalValuesStore(dad.db);
    await local.setTakesNothing(child, value: true);
    await mum.addPlanItem(child);
    await dad.service.apply(
      await dad.service.preview(await dad.open(await mum.export())),
    );
    expect(await local.takesNothing(child), isFalse);
  });

  test('прекъсване по средата не оставя частични данни', () async {
    await mum.fill();
    await dad.addChild('Друго');
    final before = await dad.rows();
    final preview = await dad.service.preview(
      await dad.open(await mum.export()),
    );
    // Последната таблица отказва записа, след като другите вече са минали.
    await dad.db.customStatement('''
      CREATE TRIGGER stop_import BEFORE INSERT ON intakes
      BEGIN SELECT RAISE(ABORT, 'stop'); END''');
    await expectLater(dad.service.apply(preview), throwsA(anything));
    expect(await dad.rows(), before);
    expect(await dad.undo.read(), isNull);
    expect(dad.settings.get<Object>('backup.sync'), isNull);

    await dad.db.customStatement('DROP TRIGGER stop_import');
    await dad.service.apply(preview);
    expect((await dad.rows())['intakes'], hasLength(1));
  });

  test('промяна след прегледа спира внасянето', () async {
    await mum.fill();
    final child = await dad.addChild('Друго');
    final preview = await dad.service.preview(
      await dad.open(await mum.export()),
    );
    await dad.addEpisode(child, start);
    final before = await dad.rows();
    await expectLater(
      dad.service.apply(preview),
      failsWith(BackupProblem.changedMeanwhile),
    );
    expect(await dad.rows(), before);
  });

  test('без копие за отмяна не се внася', () async {
    await mum.fill();
    dad.keys.key = null;
    final file = await dad.open(await mum.export());
    await expectLater(
      dad.service.apply(await dad.service.preview(file)),
      failsWith(BackupProblem.noUndo),
    );
    expect((await dad.rows())[childrenTable], isEmpty);
  });

  group('отмяна', () {
    test('връща точно предишното състояние', () async {
      final child = await mum.addChild();
      final episode = await mum.addEpisode(child, start);
      await dad.import(await mum.export());
      final settings = dad.settings.get<Object>('backup.sync');
      await dad.addEpisode(child, start.add(const Duration(days: 2)));
      final before = await dad.rows();

      await mum.episodes.patch(
        episode,
        const EpisodesCompanion(severity: Value(Severity.severe)),
      );
      final added = await mum.addEpisode(
        child,
        start.add(const Duration(days: 1)),
      );
      await mum.addAid(child, added, start);
      final file = await mum.export();
      await dad.import(file);
      expect(await dad.rows(), isNot(before));

      final undo = (await dad.undo.read())!;
      expect(undo.author, 'мама');
      expect(await dad.service.undoLast(undo), 0);
      expect(await dad.rows(), before);
      expect(dad.settings.get<Object>('backup.sync'), settings);
      expect(await dad.undo.read(), isNull);

      // Същият файл може да се внесе отново.
      expect((await dad.import(file)).updated, hasLength(1));
      expect((await dad.episodes.forChild(child)), hasLength(3));
    });

    test('пази промененото след внасянето и това, към което сочи', () async {
      final child = await mum.addChild();
      final episode = await mum.addEpisode(child, start);
      final other = await mum.addEpisode(
        child,
        start.add(const Duration(days: 1)),
      );
      await dad.import(await mum.export());
      final aid = await dad.addAid(child, episode, start);
      expect(await dad.service.undoLast((await dad.undo.read())!), 2);
      final rows = await dad.rows();
      expect(rows['aid_given']!.keys, [aid]);
      expect(rows[episodesTable]!.keys, [episode]);
      expect(rows[episodesTable]!.keys, isNot(contains(other)));
      expect(rows[childrenTable]!.keys, [child]);
    });

    test('копието е шифровано', () async {
      await mum.fill();
      await dad.import(await mum.export());
      final file = File('${dad.directory.path}/import-undo.bin');
      final text = String.fromCharCodes(await file.readAsBytes());
      expect(text, isNot(contains('episodes')));
      expect(text, isNot(contains(mum.deviceId)));
    });

    test('спиране точно преди смяната на копието не губи отмяната', () async {
      await mum.fill();
      await dad.import(await mum.export());
      final file = File('${dad.directory.path}/import-undo.bin');
      await file.rename('${file.path}.new');
      expect(await dad.undo.read(), isNotNull);
    });
  });

  test('номерът за помощ и напомнянето влизат в архива, PIN не', () async {
    await mum.fill();
    await mum.settings.set('emergency.number', '150');
    await mum.settings.set('reminders.dailyTime', '19:00');
    await mum.settings.set('lock.enabled', true);
    final content = await dad.open(await mum.export());
    expect(content.settings, {
      'emergency.number': '150',
      'reminders.dailyTime': '19:00',
    });
    await dad.service.apply(
      await dad.service.preview(content),
      settings: {'emergency.number': '150'},
    );
    expect(dad.settings.get<String>('emergency.number'), '150');
    expect(dad.settings.get<String>('reminders.dailyTime'), isNull);
    await dad.service.undoLast((await dad.undo.read())!);
    expect(dad.settings.get<String>('emergency.number'), isNull);
  });

  test('отмяната не връща настройка, сменена след внасянето', () async {
    await mum.fill();
    await mum.settings.set('emergency.number', '150');
    await mum.settings.set('reminders.dailyTime', '19:00');
    await dad.settings.set('reminders.dailyTime', '21:00');
    final content = await dad.open(await mum.export());
    await dad.service.apply(
      await dad.service.preview(content),
      settings: content.settings,
    );
    await dad.settings.set('emergency.number', '166');
    await dad.service.undoLast((await dad.undo.read())!);
    expect(dad.settings.get<String>('emergency.number'), '166');
    expect(dad.settings.get<String>('reminders.dailyTime'), '21:00');
  });

  test('грешка след успешна отмяна се казва отделно', () async {
    await mum.fill();
    await dad.import(await mum.export());
    final service = BackupService(
      db: dad.db,
      settings: _ReadOnlySettings(dad.settings),
      deviceId: dad.deviceId,
      clock: Phone.tick,
      undo: dad.undo,
      run: runHere,
      cost: cheapCost,
    );
    await expectLater(
      service.undoLast((await dad.undo.read())!),
      failsWith(BackupProblem.undoneInPart),
    );
    expect((await dad.rows())[childrenTable], isEmpty);
  });

  test('грешка след записа не е неуспешно внасяне', () async {
    await mum.fill();
    dad.undo = _NoCommit(dad.directory, dad.keys);
    final file = await dad.open(await mum.export());
    final trouble = await dad.service.apply(await dad.service.preview(file));
    expect(trouble, {ImportTrouble.undo});
    expect((await dad.rows())[childrenTable], hasLength(1));
  });

  test('незаписани настройки след внасяне не са неуспешно внасяне', () async {
    await mum.fill();
    await mum.settings.set('emergency.number', '150');
    final service = BackupService(
      db: dad.db,
      settings: _ReadOnlySettings(dad.settings),
      deviceId: dad.deviceId,
      clock: Phone.tick,
      undo: dad.undo,
      run: runHere,
      cost: cheapCost,
    );
    final file = await service.open(await mum.export(), testPassword);
    final trouble = await service.apply(
      await service.preview(file),
      settings: file.settings,
    );
    expect(trouble, {ImportTrouble.settings});
    expect((await dad.rows())[childrenTable], hasLength(1));
    expect(await dad.undo.read(), isNotNull);
  });

  test('невалиден запис се назовава; архив без него се отваря', () async {
    final child = await mum.addChild();
    final good = await mum.addEpisode(child, start);
    final bad = await mum.addEpisode(child, start.add(const Duration(days: 1)));
    await mum.addAid(child, bad, start);
    await mum.db.customStatement(
      "UPDATE episodes SET started_at_offset = 5000 WHERE id = '$bad'",
    );
    await expectLater(
      mum.export(),
      throwsA(
        isA<InvalidRecordsException>()
            .having((e) => e.records.single.id, 'id', bad)
            .having((e) => e.records.single.column, 'column', isNotEmpty)
            .having((e) => e.total, 'total', 2),
      ),
    );
    final content = await dad.open(
      await mum.service.create(password: testPassword, withoutInvalid: true),
    );
    expect(content.rows[episodesTable]!.keys, [good]);
    expect(content.rows['aid_given'], isEmpty);
  });

  test('запазеният архив от версия 1 се отваря', () async {
    final file = File('test/data/backup/fixtures/archive-v1.diary');
    final content = await dad.service.open(
      await file.readAsBytes(),
      'облак-мост-круша-лампа-север-чук',
    );
    expect(content.author, 'мама');
    expect(content.rows[childrenTable]!.values.single['name'], 'Първо');
    final result = (await dad.service.preview(content)).result;
    expect(result.added, 9);
    await dad.service.apply(await dad.service.preview(content));
    expect(contentOf(await dad.rows()), contentOf(content.rows));
  });
}

class _NoCommit extends UndoStore {
  _NoCommit(Directory directory, MemoryKeyStore keys)
    : super(directory, keys, runHere);

  @override
  Future<void> commit() async => throw const FileSystemException('диск');
}

/// Файлът с настройките не може да се запише.
class _ReadOnlySettings implements SettingsStore {
  const _ReadOnlySettings(this._store);

  final SettingsStore _store;

  @override
  T? get<T>(String key) => _store.get<T>(key);

  @override
  Future<void> set(String key, Object? value) async =>
      throw const FileSystemException('диск');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
