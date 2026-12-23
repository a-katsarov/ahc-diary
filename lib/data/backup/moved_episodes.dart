// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'diary_rows.dart';

// Пристъп, записан при грешното дете, е здравен запис на другото. Старият ред
// остава само за сливането и за „Отмени“: навън, на другите телефони и след
// изтриване на другото дете той е празна отметка.

/// Изтритите пристъпи, които вече са при друго дете, и събраните с тях.
Set<String> movedAway(Iterable<Row> episodes) {
  final gone = [
    for (final row in episodes)
      if (row.isDeleted) row,
  ];
  final result = {
    for (final row in gone)
      if (row['moved_to_id'] != null) row.id,
  };
  for (var before = -1; before != result.length;) {
    before = result.length;
    for (final row in gone) {
      if (result.contains(row['joined_into_id'])) result.add(row.id);
    }
  }
  return result;
}

/// Изтритите пристъпи, чието съдържание вече е при [childId], макар редът им
/// да е при друго дете.
Set<String> leadingTo(String childId, Iterable<Row> episodes) {
  final all = [...episodes];
  final reached = {
    for (final row in all)
      if (row.childId == childId) row.id,
  };
  final result = <String>{};
  for (var before = -1; before != reached.length;) {
    before = reached.length;
    for (final row in all) {
      if (row.isDeleted &&
          (reached.contains(row['moved_to_id']) ||
              reached.contains(row['joined_into_id'])) &&
          reached.add(row.id)) {
        result.add(row.id);
      }
    }
  }
  return result;
}

/// Празните отметки за [episodes] и всичко към тях, с историята им. Връща
/// само тези редове.
DiaryRows clearedRows(DiaryRows rows, Set<String> episodes) {
  final result = emptyRows();
  if (episodes.isEmpty) return result;
  final removedAt = <String, int>{};
  for (final table in [episodesTable, ...episodeTables]) {
    for (final row in rows[table]!.values) {
      final owner = table == episodesTable ? row.id : row['episode_id'];
      if (!episodes.contains(owner)) continue;
      final at =
          (row['deleted_at'] ?? rows[episodesTable]![owner]!['deleted_at'])!
              as int;
      removedAt[row.id] = at;
      result[table]![row.id] = clearedRow(table, row, at);
    }
  }
  for (final row in rows[historyTable]!.values) {
    final at = removedAt[row['record_id']];
    if (at == null) continue;
    // Номерата остават: по тях сливането познава коя версия е по-нова.
    result[historyTable]![row.id] = {
      ...row,
      'changed_at': at,
      'author': null,
      'before': clearedHistory,
    };
  }
  return result;
}

const clearedHistory = '{}';

/// Само номерът, връзките, подписът и часът на изтриване [at].
Row clearedRow(String table, Row row, int at) => {
  for (final MapEntry(:key, :value) in row.entries)
    key: _kept.contains(key) ? value : null,
  ..._neutral[table]!,
  if (table == 'attachments') 'file_name': '${row.id}.vid',
  'created_at': at,
  'deleted_at': at,
};

/// Дали пристъпът е останал само като празна отметка.
bool isCleared(DateTime startedAt) => startedAt.millisecondsSinceEpoch == 0;

const _kept = {
  'id',
  'child_id',
  'episode_id',
  'joined_into_id',
  'moved_to_id',
  'updated_at',
  'revision',
  'device_id',
};

/// Задължителните колони получават стойност, която не казва нищо.
const _neutral = <String, Row>{
  episodesTable: {
    'started_at': 0,
    'started_at_offset': 0,
    'start_precision': 'seen',
    'type': 'unknown',
  },
  'episode_events': {
    'happened_at': 0,
    'happened_at_offset': 0,
    'type': 'typeChanged',
  },
  'episode_parts': {'part': 'face'},
  'aid_given': {'given_at': 0, 'given_at_offset': 0},
  'observations': {'day': '1970-01-01', 'kind': 'symptom'},
  'attachments': {
    'kind': 'video',
    'byte_size': 0,
    'taken_at': 0,
    'taken_at_offset': 0,
  },
};
