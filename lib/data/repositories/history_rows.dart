// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';

import '../../domain/time.dart';
import '../backup/diary_rows.dart';
import '../db/database.dart';

/// Редовете за историята на поправките: само нужните записи, поправките им и
/// записите, към които сочат. Чете се по индексите, а не целият дневник.
class HistoryRows {
  const HistoryRows(this._db);

  final AppDatabase _db;

  static const _dayTables = ['day_entries', 'day_states', 'exposures'];

  /// Един запис; при пристъп и всичко, което върви с него.
  Future<DiaryRows> ofRecord(String childId, String table, String id) async {
    final rows = emptyRows();
    if (!rows.containsKey(table) || table == historyTable) return rows;
    await _read(rows, table, childId, 'id = ?', [id]);
    if (table == episodesTable && rows[table]!.isNotEmpty) {
      // Събраните в него при внасяне, и събраните в тях.
      var into = {id};
      while (into.isNotEmpty) {
        final known = {...rows[table]!.keys};
        for (final target in into) {
          await _read(rows, table, childId, 'joined_into_id = ?', [target]);
        }
        into = rows[table]!.keys.toSet().difference(known);
      }
      for (final name in episodeTables) {
        await _read(rows, name, childId, 'episode_id = ?', [id]);
      }
    }
    return _withHistory(rows, childId);
  }

  /// Дневният запис на двамата родители: отговори, състояния и фактори.
  Future<DiaryRows> ofDay(String childId, Day day) async {
    final rows = emptyRows();
    for (final table in _dayTables) {
      await _read(rows, table, childId, 'day = ?', [day.iso]);
    }
    return _withHistory(rows, childId);
  }

  Future<DiaryRows> _withHistory(DiaryRows rows, String childId) async {
    final ids = [for (final table in rows.values) ...table.keys];
    // SQLite приема ограничен брой променливи наведнъж.
    for (var i = 0; i < ids.length; i += 500) {
      final part = ids.skip(i).take(500).toList();
      await _read(
        rows,
        historyTable,
        childId,
        'record_id IN (${part.map((_) => '?').join(', ')})',
        part,
      );
    }
    // Имената на пристъпа и продукта, сега и преди поправките.
    for (final (parent, column) in [
      (episodesTable, 'episode_id'),
      (episodesTable, 'continues_episode_id'),
      ('plan_items', 'plan_item_id'),
    ]) {
      final wanted = {
        for (final table in rows.values)
          for (final row in table.values)
            if (row[column] case final String id) id,
        for (final change in rows[historyTable]!.values)
          ...RegExp('"$column":"([^"]+)"')
              .allMatches(change['before']! as String)
              .map((match) => match[1]!),
      }.difference(rows[parent]!.keys.toSet());
      for (final id in wanted) {
        await _read(rows, parent, childId, 'id = ?', [id]);
      }
    }
    return rows;
  }

  Future<void> _read(
    DiaryRows rows,
    String table,
    String childId,
    String where,
    List<String> values,
  ) async {
    // Плюсът спира индекса по дете: при години записи той води през всичките
    // му редове. Денят е в един индекс с детето.
    final owner = table == childrenTable
        ? 'id'
        : where.startsWith('day')
        ? 'child_id'
        : '+child_id';
    final found = await _db
        .customSelect(
          'SELECT * FROM "$table" WHERE $where AND $owner = ?',
          variables: [
            for (final value in [...values, childId]) Variable<String>(value),
          ],
        )
        .get();
    for (final row in found) {
      final data = {...row.data};
      rows[table]![data.id] = data;
    }
  }
}
