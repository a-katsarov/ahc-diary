// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../domain/enums.dart';
import '../db/database.dart';
import 'backup_failure.dart';

/// Ред от базата с имената на колоните и стойностите, както са в SQLite.
typedef Row = Map<String, Object?>;

/// Таблица, после `id`, после редът.
typedef DiaryRows = Map<String, Map<String, Row>>;

const childrenTable = 'children';
const episodesTable = 'episodes';

/// Таблиците: родителите са преди децата си, защото `foreign_keys` е включено.
const backupTables = [
  childrenTable,
  'plan_items',
  episodesTable,
  'episode_events',
  'episode_parts',
  'aid_given',
  'day_entries',
  'day_states',
  'exposures',
  'plan_changes',
  'intakes',
  'observations',
  'attachments',
  historyTable,
];

/// Историята на поправките: само се допълва, редовете не се променят.
const historyTable = 'record_changes';

/// Белезите за окончателно изтрити деца. Не са записи на дете, затова в
/// архива са отделно.
const deletedChildrenTable = 'deleted_children';

/// Таблиците, които вървят с пристъпа.
const episodeTables = [
  'episode_events',
  'episode_parts',
  'aid_given',
  'observations',
  'attachments',
];

/// Колона, която сочи към друга таблица.
const parentColumns = {
  'child_id': childrenTable,
  'episode_id': episodesTable,
  'plan_item_id': 'plan_items',
  'continues_episode_id': episodesTable,
  'joined_into_id': episodesTable,
  'continues_id': 'plan_items',
};

/// Общите полета, които не са съдържание.
const envelopeColumns = {
  'created_at',
  'updated_at',
  'revision',
  'device_id',
  'author',
};

extension RowFields on Row {
  String get id => this['id']! as String;
  int get revision => (this['revision'] ?? 1) as int;
  int get updatedAt => (this['updated_at'] ?? this['changed_at'])! as int;
  String get deviceId => this['device_id']! as String;
  bool get isDeleted => this['deleted_at'] != null;

  /// Детето на записа; за самото дете е неговото `id`.
  String get childId => (this['child_id'] ?? this['id'])! as String;
}

DiaryRows emptyRows() => {for (final table in backupTables) table: {}};

TableInfo<Table, Object?> tableNamed(AppDatabase db, String name) =>
    db.allTables.firstWhere((table) => table.actualTableName == name);

/// Всички редове, с изтритите. С [childIds] само за тези деца, а с [origin]
/// само за собствените или само за пациентите.
Future<DiaryRows> readRows(
  AppDatabase db, {
  Set<String>? childIds,
  ChildOrigin? origin,
}) async {
  final result = emptyRows();
  if (origin != null) {
    final children = await db
        .customSelect(
          'SELECT id FROM $childrenTable WHERE origin = ?',
          variables: [Variable<String>(origin.name)],
        )
        .get();
    final ids = {for (final row in children) row.read<String>('id')};
    childIds = childIds?.intersection(ids) ?? ids;
  }
  for (final table in backupTables) {
    final rows = await db
        .customSelect('SELECT * FROM $table ORDER BY id')
        .get();
    for (final row in rows) {
      final data = {...row.data};
      if (childIds == null || childIds.contains(data.childId)) {
        result[table]![data.id] = data;
      }
    }
  }
  return result;
}

/// Колко пристъпа са преместени от [childIds] при друго собствено дете. Архив
/// само за тези деца носи изтриването, но не и новия запис.
Future<int> countMovedAway(AppDatabase db, Set<String> childIds) async {
  final marks = childIds.map((_) => '?').join(', ');
  final row = await db
      .customSelect(
        'WITH RECURSIVE chain (first, id) AS ('
        'SELECT id, moved_to_id FROM $episodesTable '
        'WHERE deleted_at IS NOT NULL AND moved_to_id IS NOT NULL '
        'AND child_id IN ($marks) '
        'UNION SELECT chain.first, e.moved_to_id FROM chain '
        'JOIN $episodesTable e ON e.id = chain.id '
        'WHERE e.deleted_at IS NOT NULL AND e.moved_to_id IS NOT NULL) '
        'SELECT COUNT(DISTINCT chain.first) AS moved FROM chain '
        'JOIN $episodesTable e ON e.id = chain.id AND e.deleted_at IS NULL '
        'AND e.child_id NOT IN ($marks) '
        'JOIN $childrenTable child ON child.id = e.child_id '
        "AND child.origin = 'own'",
        variables: [
          for (var i = 0; i < 2; i++)
            for (final id in childIds) Variable<String>(id),
        ],
      )
      .getSingle();
  return row.read<int>('moved');
}

/// Окончателно изтритите собствени деца: `id` и кога.
Future<Map<String, int>> readDeletedChildren(AppDatabase db) async => {
  for (final row
      in await db.customSelect('SELECT * FROM $deletedChildrenTable').get())
    row.read<String>('id'): row.read<int>('deleted_at'),
};

/// Подменя всички белези. Вика се в транзакция.
Future<void> writeDeletedChildren(AppDatabase db, Map<String, int> marks) =>
    db.batch((batch) {
      final updates = [TableUpdate.onTable(db.deletedChildren)];
      batch.customStatement('DELETE FROM $deletedChildrenTable', [], updates);
      for (final MapEntry(key: id, value: at) in marks.entries) {
        batch.customStatement(
          'INSERT INTO $deletedChildrenTable (id, deleted_at) VALUES (?, ?)',
          [id, at],
          updates,
        );
      }
    });

/// Записва редовете точно както са, родителите първо. Вика се в транзакция.
/// Без `INSERT OR REPLACE`: то първо изтрива реда, към който сочат други.
Future<void> writeRows(AppDatabase db, DiaryRows rows) async {
  // Ред може да продължава друг от същата таблица: връзките се проверяват
  // накрая, а не по реда на записване.
  await db.customStatement('PRAGMA defer_foreign_keys = ON');
  await db.batch((batch) {
    for (final name in backupTables) {
      final changed = rows[name]?.values ?? const <Row>[];
      if (changed.isEmpty) continue;
      final table = tableNamed(db, name);
      final columns = [for (final column in table.$columns) column.name];
      final sql =
          'INSERT INTO $name (${columns.join(', ')}) '
          'VALUES (${columns.map((_) => '?').join(', ')}) '
          'ON CONFLICT (id) DO UPDATE SET '
          '${columns.map((name) => '$name = excluded.$name').join(', ')}';
      for (final row in changed) {
        batch.customStatement(
          sql,
          [for (final column in columns) row[column]],
          [TableUpdate.onTable(table)],
        );
      }
    }
  });
}

// ------------------------------------------------------------- проверка

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);
final _latest = DateTime.utc(2200).millisecondsSinceEpoch;
final _earliest = DateTime.utc(1900).millisecondsSinceEpoch;
const _maxText = 1000000;

bool isRecordId(Object? value) => value is String && _uuid.hasMatch(value);

bool isTimestamp(Object? value) =>
    value is int && value >= _earliest && value < _latest;

/// Проверява реда колона по колона и през самия модел на приложението.
/// Връща го подравнен, готов за сравнение и запис.
Row checkedRow(AppDatabase db, String table, Map<String, Object?> raw) {
  Never fail(String column) =>
      throw BackupException(BackupProblem.invalidContent, '$table.$column');
  final info = tableNamed(db, table);
  final columns = info.$columns;
  if (raw.length != columns.length) fail('columns');
  final row = <String, Object?>{};
  for (final column in columns) {
    final name = column.name;
    if (!raw.containsKey(name)) fail(name);
    var value = raw[name];
    if (value == null) {
      if (!column.$nullable) fail(name);
    } else {
      switch (column.type) {
        case DriftSqlType.string:
          if (value is! String ||
              value.length > _maxText ||
              value.contains('\u0000')) {
            fail(name);
          }
        case DriftSqlType.bool:
          if (value != 0 && value != 1) fail(name);
        case DriftSqlType.double:
          if (value is! num || !value.isFinite) fail(name);
          value = value.toDouble();
        case DriftSqlType.int:
          if (value is! int || !_isAllowed(name, value)) fail(name);
        default:
          fail(name);
      }
    }
    row[name] = value;
  }
  if (!isRecordId(row['id'])) fail('id');
  for (final parent in parentColumns.keys) {
    if (row[parent] != null && !isRecordId(row[parent])) fail(parent);
  }
  final hours = row['sleep_hours'] as double?;
  if (hours != null && (hours < 0 || hours > 24)) fail('sleep_hours');
  if (table == 'exposures' && !_isFactor(row['factor']! as String)) {
    fail('factor');
  }
  if (table == 'episode_events' && !_isEventValue(row)) fail('value');
  if (table == episodesTable) {
    for (final link in const ['continues_episode_id', 'joined_into_id']) {
      if (row[link] == row['id']) fail(link);
    }
  }
  // Не е връзка към запис от набора: другото дете може да не е в архива.
  if (row['moved_to_id'] case final moved?
      when !isRecordId(moved) || moved == row['id']) {
    fail('moved_to_id');
  }
  if (table == 'plan_items' && row['continues_id'] == row['id']) {
    fail('continues_id');
  }
  if (table == 'attachments' && !_isFileName(row['file_name']! as String)) {
    fail('file_name');
  }
  if (table == 'plan_items' && !_hasMatchingAmounts(row)) {
    fail('amounts_by_time');
  }
  if (table == historyTable && !_isHistory(db, row)) fail('before');
  try {
    // Непозната стойност на enum, грешна дата или списък хвърлят тук.
    info.map(row);
  } on Object {
    fail('value');
  }
  return row;
}

/// Името става път до файл, затова е само номер и разширение.
bool _isFileName(String name) =>
    RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}\.[a-z0-9]{2,5}$')
        .hasMatch(name);

/// Количествата са точно за часовете от плана.
bool _hasMatchingAmounts(Row row) {
  try {
    final amounts = row['amounts_by_time'] as String?;
    if (amounts != null) {
      final times = (jsonDecode(row['times']! as String) as List).toSet();
      final keys = (jsonDecode(amounts) as Map).keys.toSet();
      if (keys.length != times.length || !keys.containsAll(times)) return false;
    }
    return true;
  } on Object {
    return false;
  }
}

/// Старите стойности са за съществуваща таблица и колони.
bool _isHistory(AppDatabase db, Row row) {
  final table = row['changed_table'];
  if (table == historyTable || !backupTables.contains(table)) return false;
  if (!isRecordId(row['record_id'])) return false;
  try {
    final before = jsonDecode(row['before']! as String) as Map<String, Object?>;
    final columns = tableNamed(db, '$table').columnsByName;
    return before.entries.every(
      (e) =>
          columns.containsKey(e.key) &&
          (e.value == null || e.value is num || e.value is String),
    );
  } on Object {
    return false;
  }
}

bool _isAllowed(String column, int value) {
  if (column.endsWith('_at')) return isTimestamp(value);
  if (column.endsWith('_offset')) return value.abs() <= 18 * 60;
  if (column == 'revision') return value >= 1 && value < 1 << 40;
  if (column == 'byte_size') return value >= 0 && value < 1 << 40;
  return value >= 0 && value <= 1000000;
}

bool _isFactor(String code) =>
    code.startsWith(customFactorPrefix) ||
    Factor.values.asNameMap().containsKey(code);

bool _isEventValue(Row row) {
  final value = row['value'] as String?;
  if (value == null) return true;
  return switch (EpisodeEventType.values.asNameMap()[row['type']]) {
    EpisodeEventType.typeChanged => EpisodeType.values.asNameMap().containsKey(
      value,
    ),
    EpisodeEventType.afterSleep => AfterSleep.values.asNameMap().containsKey(
      value,
    ),
    EpisodeEventType.responds => Answer.values.asNameMap().containsKey(value),
    EpisodeEventType.severity => Severity.values.asNameMap().containsKey(value),
    EpisodeEventType.partsChanged =>
      value.isEmpty ||
          value.split(',').every(BodyPart.values.asNameMap().containsKey),
    null => false,
    _ => true,
  };
}

/// Само описанието на таблиците, за проверка в друг isolate. Не се отваря.
AppDatabase schemaOnly() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Стойността на колона, която по-старият архив не познава.
Object? columnDefault(GeneratedColumn<Object> column) =>
    switch (column.defaultValue) {
      Constant(value: final bool value) => value ? 1 : 0,
      Constant(:final value) => value,
      _ => null,
    };

/// Записите, които не биха минали проверката при внасяне, и всички заедно с
/// тези, които сочат към тях.
({List<InvalidRecord> records, Set<(String, String)> all}) findInvalid(
  AppDatabase db,
  DiaryRows rows,
) {
  final records = <InvalidRecord>[];
  final all = <(String, String)>{};
  for (final table in backupTables) {
    for (final row in rows[table]!.values) {
      try {
        checkedRow(db, table, row);
      } on BackupException catch (error) {
        all.add((table, row.id));
        records.add((
          table: table,
          id: row.id,
          column: error.detail?.split('.').last ?? '',
          row: row,
        ));
      }
    }
  }
  for (var before = -1; before != all.length;) {
    before = all.length;
    for (final table in backupTables) {
      for (final row in rows[table]!.values) {
        if (all.contains((table, row.id))) continue;
        for (final MapEntry(key: column, value: parent)
            in parentColumns.entries) {
          final id = row[column] as String?;
          if (id == null) continue;
          final target = rows[parent]![id];
          if (target == null ||
              all.contains((parent, id)) ||
              (parent != childrenTable && target.childId != row.childId)) {
            all.add((table, row.id));
          }
        }
      }
    }
  }
  return (records: records, all: all);
}

/// Всяка връзка сочи към запис в същия набор и на същото дете.
void checkReferences(DiaryRows rows) {
  for (final table in backupTables) {
    for (final row in rows[table]!.values) {
      for (final MapEntry(key: column, value: parent)
          in parentColumns.entries) {
        final id = row[column];
        if (id == null) continue;
        final target = rows[parent]![id];
        if (target == null ||
            (parent != childrenTable && target.childId != row.childId)) {
          throw BackupException(BackupProblem.invalidContent, '$table.$column');
        }
      }
    }
  }
}
