// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'diary_rows.dart';
import 'merge.dart';

/// Какво в записите на пациента двамата родители са въвели отделно. Лекарят
/// само го вижда: решава родителят, в своя дневник.
typedef PatientDoubts = ({
  /// Двойки пристъпи от различни телефони, които може да са един.
  int episodes,

  /// Дни и приеми с различни отговори.
  int answers,
});

const _slots = {
  'day_entries': ['child_id', 'day'],
  'day_states': ['child_id', 'day', 'kind'],
  'intakes': ['plan_item_id', 'day', 'planned_time'],
};

PatientDoubts doubtsIn(DiaryRows rows, DateTime now) {
  Object? parentOf(Row row) => row['author'] ?? row.deviceId;
  final at = now.millisecondsSinceEpoch;
  final episodes = [
    for (final row in rows[episodesTable]!.values)
      if (!row.isDeleted) row,
  ]..sort((a, b) => (a['started_at']! as int) - (b['started_at']! as int));
  final paired = <String>{};
  var pairs = 0;
  for (final (index, row) in episodes.indexed) {
    if (paired.contains(row.id)) continue;
    for (final other in episodes.skip(index + 1)) {
      if (paired.contains(other.id) ||
          parentOf(row) == parentOf(other) ||
          !looksLikeSameEpisode(row, other, at)) {
        continue;
      }
      paired.addAll([row.id, other.id]);
      pairs++;
      break;
    }
  }
  var answers = 0;
  for (final MapEntry(key: table, value: columns) in _slots.entries) {
    final bySlot = <String, List<Row>>{};
    for (final row in rows[table]!.values) {
      if (row.isDeleted) continue;
      (bySlot[jsonEncode([for (final column in columns) row[column]])] ??= [])
          .add(row);
    }
    answers += bySlot.values
        .where(
          (same) => same.any(
            (row) => clashingColumns(table, same.first, row).isNotEmpty,
          ),
        )
        .length;
  }
  return (episodes: pairs, answers: answers);
}
