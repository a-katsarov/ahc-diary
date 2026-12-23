// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/backup/diary_rows.dart';
import '../../data/backup/merge.dart';
import '../../data/db/database.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../backup/record_text.dart';
import 'observation_text.dart';

/// Едно действие от историята: кога, от кого и какво е пишело преди него.
class HistoryEntry {
  HistoryEntry(this.at, this.who, this.lines, {this.fromImport = false});

  final DateTime at;

  /// `null`, когато не се знае.
  final String? who;
  final List<String> lines;

  /// Отпаднало е при внасяне: [who] е този, чиято версия е отпаднала, а [at]
  /// не е часът на внасянето.
  final bool fromImport;
}

const _dayTables = ['day_entries', 'day_states', 'exposures'];

/// Подрежда поправките на запис. Казва се само какво е пишело преди: какво е
/// станало после, след сливане с другия телефон може да не е от същия човек.
class RecordHistory {
  RecordHistory({
    required AppDatabase database,
    required this.l10n,
    required RuleContext context,
    required this.rows,
    required this.whoOf,
  }) : _db = database,
       _text = RecordText(database, l10n, context, [rows]);

  final AppDatabase _db;
  final AppLocalizations l10n;
  final DiaryRows rows;

  /// Името по автор и телефон.
  final String Function(String? author, String deviceId) whoOf;
  final RecordText _text;

  /// Пристъпът заедно с хода, частите и даденото; друг запис е сам.
  List<HistoryEntry> ofRecord(String table, String id) => _grouped([
    ..._collect(
      roots: {(table: table, id: id)},
      related: {
        if (table == episodesTable)
          for (final name in episodeTables)
            for (final row in rows[name]!.values)
              if (row['episode_id'] == id) (table: name, id: row.id),
      },
      createdAt: rows[table]?[id]?['created_at'] as int?,
    ),
    if (table == episodesTable) ..._joinedInto(id, {id}),
  ]);

  /// Дневният запис: отговорите, състоянията и факторите и на двамата.
  List<HistoryEntry> ofDay(Day day) => _collect(
    roots: {
      for (final row in rows['day_entries']!.values)
        if (row['day'] == day.iso) (table: 'day_entries', id: row.id),
    },
    related: {
      for (final name in _dayTables.skip(1))
        for (final row in rows[name]!.values)
          if (row['day'] == day.iso) (table: name, id: row.id),
    },
  );

  List<HistoryEntry> _collect({
    required Set<RecordKey> roots,
    required Set<RecordKey> related,
    int? createdAt,
  }) {
    final changes = <RecordKey, List<Row>>{};
    for (final change in rows[historyTable]!.values) {
      final key = (
        table: change['changed_table']! as String,
        id: change['record_id']! as String,
      );
      if (roots.contains(key) || related.contains(key)) {
        changes.putIfAbsent(key, () => []).add(change);
      }
    }
    final entries = <HistoryEntry>[];
    // С изтрития пристъп си отиват и частите му: казва се веднъж.
    final wholeTimes = <int>{};
    for (final key in [...roots, ...related]) {
      final isRoot = roots.contains(key);
      var state = rows[key.table]?[key.id];
      if (state == null) continue;
      final own = (changes[key] ?? [])
        ..sort((a, b) {
          final byTime = (b['changed_at']! as int) - (a['changed_at']! as int);
          return byTime != 0 ? byTime : b.id.compareTo(a.id);
        });
      for (final change in own) {
        final at = change['changed_at']! as int;
        final before = _beforeOf(change);
        // Внасянето не е сменило нищо.
        if (before.isEmpty) continue;
        final after = state!;
        state = {...after, ...before};
        final fromImport = _isFromImport(change);
        final columns = fromImport
            ? _dropped(before, after)
            : [...before.keys.where((column) => column != 'deleted_at')];
        // Повторен ред от събрани пристъпи има същото съдържание в общия.
        final moved =
            before.containsKey('deleted_at') &&
            !(fromImport && before.keys.any(_joinColumns.contains));
        if (moved && isRoot) wholeTimes.add(at);
        if (moved && !isRoot && wholeTimes.any((t) => (t - at).abs() < 2000)) {
          continue;
        }
        final fields = _before(key, state, columns);
        if (fromImport && !moved && fields.isEmpty) continue;
        final deleted = before['deleted_at'] == null;
        entries.add(
          HistoryEntry(
            _time(at),
            whoOf(change['author'] as String?, change['device_id']! as String),
            [
              if (!isRoot && (fromImport || !moved)) _title(key.table, state),
              if (moved && fromImport)
                deleted
                    ? l10n.detailsHistoryImportLive
                    : l10n.detailsHistoryImportDeletion
              else if (moved)
                _moved(key.table, state, deleted, isRoot),
              if (fields.isNotEmpty) ...[
                if (!fromImport) l10n.detailsHistoryBefore,
                ...fields,
              ] else if (!moved)
                l10n.detailsHistoryUnseen,
            ],
            fromImport: fromImport,
          ),
        );
      }
      if (!isRoot &&
          _addedLater(key.table, rows[key.table]![key.id]!, createdAt)) {
        final row = rows[key.table]![key.id]!;
        entries.add(
          HistoryEntry(
            _time(row['created_at']! as int),
            // Сменян след това запис носи името на последния, който го е пипал.
            row.revision == 1
                ? whoOf(row['author'] as String?, row.deviceId)
                : null,
            [l10n.detailsHistoryAdded(_title(key.table, row))],
          ),
        );
      }
    }
    return _grouped(entries);
  }

  /// Към кой пристъп е редът: сменят се при събиране на два пристъпа.
  static const _joinColumns = {'episode_id', 'joined_into_id'};

  /// Връзки и решения на самото внасяне: в тях няма нищо, въведено от човек.
  static const _importColumns = {
    ..._joinColumns,
    'status_decision',
    'deleted_at',
  };

  /// Кое наистина е отпаднало при внасяне. Празното е допълнено, а бележката,
  /// която влиза в общата, е запазена.
  List<String> _dropped(Map<String, Object?> before, Row after) => [
    for (final MapEntry(key: column, :value) in before.entries)
      if (value != null &&
          !_importColumns.contains(column) &&
          !(column == 'continues_episode_id' &&
              _isJoinedInto(value, after[column])) &&
          !(column == 'note' && '${after[column] ?? ''}'.contains('$value')))
        column,
  ];

  /// „Продължение на“ сочи вече към пристъпа, в който е събран предишният, или
  /// към нищо, ако двата са станали един: връзката не е отпаднала.
  bool _isJoinedInto(Object old, Object? now) {
    final target = rows[episodesTable]!['$old'];
    final joined = target?['joined_into_id'];
    return joined != null && (now == null || joined == now);
  }

  static bool _isFromImport(Row change) => change['from_import'] == 1;

  /// Различното в пристъпите, събрани в този при внасяне. Редът им е изтрит, но
  /// пази каквото е въведено; без него то не личи никъде. [seen] спира кръг от
  /// развален архив.
  List<HistoryEntry> _joinedInto(String id, Set<String> seen) {
    final all = rows[episodesTable]!;
    return [
      for (final row in all.values)
        if (row['joined_into_id'] == id && seen.add(row.id)) ...[
          if (_droppedByJoin(row, _atJoin(all[id]!, row)) case final lines
              when lines.isNotEmpty)
            HistoryEntry(
              _time((row['deleted_at'] ?? row.updatedAt) as int),
              whoOf(row['author'] as String?, row.deviceId),
              lines,
              fromImport: true,
            ),
          ..._joinedInto(row.id, seen),
        ],
    ];
  }

  /// Общият пристъп веднага след събирането: поправеното по-късно от родителя
  /// не е отпаднало при внасяне.
  Row _atJoin(Row kept, Row joined) {
    final later = [
      for (final change in rows[historyTable]!.values)
        if (change['record_id'] == kept.id &&
            !_isFromImport(change) &&
            (change['changed_at']! as int) >
                ((joined['deleted_at'] ?? joined.updatedAt) as int))
          change,
    ]..sort((a, b) => (b['changed_at']! as int) - (a['changed_at']! as int));
    return {...kept, for (final change in later) ..._beforeOf(change)};
  }

  List<String> _droppedByJoin(Row joined, Row kept) {
    final key = (table: episodesTable, id: joined.id);
    return {
      for (final column in _dropped(joined, kept))
        if (column != 'id' &&
            column != 'child_id' &&
            !envelopeColumns.contains(column) &&
            kept[column] != joined[column])
          ..._lines(key, joined, {...joined, column: kept[column]}, column),
    }.toList();
  }

  static DateTime _time(int at) =>
      DateTime.fromMillisecondsSinceEpoch(at, isUtc: true);

  /// Смяната на части или фактор е махнат ред и нов ред: новият се казва само
  /// когато е добавен след самия запис или на мястото на махнат.
  bool _addedLater(String table, Row row, int? createdAt) {
    final created = row['created_at']! as int;
    if (table == 'episode_parts') {
      return createdAt != null && created - createdAt > 60000;
    }
    final slot = switch (table) {
      'exposures' => 'factor',
      'day_states' => 'kind',
      _ => null,
    };
    return slot != null &&
        rows[table]!.values.any(
          (other) =>
              other.id != row.id &&
              other['day'] == row['day'] &&
              other[slot] == row[slot] &&
              other.isDeleted &&
              (other['deleted_at']! as int) <= created,
        );
  }

  String _title(String table, Row row) => switch (table) {
    'episode_parts' => l10n.bodyPart(
      BodyPart.values.byName(row['part']! as String),
    ),
    'day_states' => l10n.stateKind(
      StateKind.values.byName(row['kind']! as String),
    ),
    'exposures' => l10n.factorCode(row['factor']! as String),
    _ => _text.title(table, row),
  };

  String _moved(String table, Row row, bool deleted, bool isRoot) {
    if (isRoot) {
      return deleted ? l10n.detailsHistoryDeleted : l10n.detailsHistoryRestored;
    }
    final title = _title(table, row);
    return deleted
        ? l10n.detailsHistoryRemoved(title)
        : l10n.detailsHistoryReturned(title);
  }

  /// Старите стойности на сменените полета, с думите от таблиците. [columns]
  /// са от самата поправка: след сливане по-нова поправка може да е върнала
  /// същата стойност и разликата с нея да е празна.
  List<String> _before(RecordKey key, Row state, List<String> columns) {
    final lines = <String>{};
    for (final column in columns) {
      for (final other in _otherValues(key, column, state[column])) {
        final found = _lines(key, state, {...state, column: other}, column);
        lines.addAll(found);
        if (found.isNotEmpty) break;
      }
    }
    return [...lines];
  }

  /// Стойности, различни от [value], с които личи кое поле е колоната:
  /// останалите ѝ стойности от записа и историята и накрая празното.
  Iterable<Object?> _otherValues(RecordKey key, String column, Object? value) {
    final known = {
      rows[key.table]![key.id]?[column],
      for (final change in rows[historyTable]!.values)
        if (change['record_id'] == key.id &&
            change['changed_table'] == key.table)
          if (_beforeOf(change) case final before
              when before.containsKey(column))
            before[column],
    }..remove(null);
    return [...known, null].where((other) => other != value);
  }

  static Map<String, Object?> _beforeOf(Row change) =>
      (jsonDecode(change['before']! as String) as Map).cast<String, Object?>();

  /// Полетата, които се различават, със стойностите от [state].
  List<String> _lines(RecordKey key, Row state, Row other, String column) {
    try {
      final text = key.table == 'observations'
          ? _observation(state, other)
          : _text
                .fieldChoice(
                  MergeConflict(
                    kind: ConflictKind.edited,
                    key: key,
                    mine: state,
                    theirs: other,
                    suggested: MergeSide.mine,
                    chosen: MergeSide.mine,
                  ),
                  FieldClash(
                    key: (table: key.table, id: key.id, column: column),
                    columns: [column],
                    suggested: MergeSide.mine,
                    chosen: MergeSide.mine,
                  ),
                )
                .mine;
      return text.isEmpty ? const [] : text.split('\n');
    } on Object {
      // Задължителна колона не може да е празна, а стойност от по-нова версия
      // може да е непозната.
      return const [];
    }
  }

  String _observation(Row before, Row after) {
    final a = _observationFields(before), b = _observationFields(after);
    return [
      for (final MapEntry(:key, :value) in a.entries)
        if (b[key] != value)
          l10n.detailsLine(key, value ?? l10n.detailsHistoryEmpty),
    ].join('\n');
  }

  Map<String, String?> _observationFields(Row row) {
    final item = tableNamed(_db, 'observations').map(row)! as Observation;
    final formats = Formats(l10n);
    String? answer(Answer? value) => value == null ? null : l10n.answer(value);
    return {
      l10n.detailsKind: l10n.observationKind(item.kind),
      l10n.commonDate: formats.fullDate(item.day),
      l10n.commonTime: item.time?.toString(),
      l10n.detailsValue: item.numericValue == null
          ? null
          : l10n.observationValue(item),
      l10n.detailsHowStrongTitle: item.grade == null
          ? null
          : l10n.stateGrade(item.grade!),
      l10n.detailsUntil: item.endedOn == null
          ? null
          : formats.fullDate(item.endedOn!),
      l10n.detailsNote: item.description,
      l10n.detailsProduct: item.planItemId == null
          ? null
          : rows['plan_items']![item.planItemId]?['name'] as String?,
      l10n.detailsAnaesthesia: answer(item.anaesthesia),
      l10n.detailsComplications: answer(item.hadComplications),
      l10n.detailsComplicationsWhat: item.complications,
    };
  }

  /// Записаното от един човек в една минута е едно действие; последното е
  /// първо.
  List<HistoryEntry> _grouped(List<HistoryEntry> entries) {
    entries.sort((a, b) => b.at.compareTo(a.at));
    final result = <HistoryEntry>[];
    int minute(HistoryEntry e) => e.at.millisecondsSinceEpoch ~/ 60000;
    for (final entry in entries) {
      final last = result.lastOrNull;
      if (last != null &&
          last.who == entry.who &&
          last.fromImport == entry.fromImport &&
          minute(last) == minute(entry)) {
        last.lines.addAll(entry.lines);
      } else {
        result.add(
          HistoryEntry(entry.at, entry.who, [
            ...entry.lines,
          ], fromImport: entry.fromImport),
        );
      }
    }
    return result;
  }
}
