// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:ui';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/labels.dart';
import 'package:ahc_diary/data/backup/diary_rows.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/history_rows.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/record_history.dart';
import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../data/backup/backup_support.dart';
import '../../support/sofia_zone.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('bg'));
  final day = Day(2026, 12, 19);

  setUpAll(() => initializeDateFormatting('bg'));
  final testStart = DateTime.utc(2026, 12, 19, 10);
  late AppDatabase memory;
  setUp(() => memory = Phone('Проба').db);

  RecordHistory over(Phone phone, DiaryRows rows) => RecordHistory(
    database: phone.db,
    l10n: l10n,
    context: RuleContext(zone: const SofiaZone(), now: Phone.now),
    rows: rows,
    whoOf: (author, deviceId) => author ?? '?',
  );

  /// Двата телефона с един и същ дневник; после всеки сменя едно и също поле
  /// и татко внася архива на мама.
  Future<List<HistoryEntry>> diverge(
    Future<String> Function(Phone mom, String child) create,
    Future<void> Function(Phone phone, String id, bool mom) change, {
    required Future<DiaryRows> Function(HistoryRows, String child, String id)
    read,
    required List<HistoryEntry> Function(RecordHistory history, String id) list,
  }) async {
    final mom = Phone('Мама'), dad = Phone('Татко');
    final child = await mom.addChild();
    final id = await create(mom, child);
    await dad.import(await mom.export());
    await change(mom, id, true);
    await change(dad, id, false);
    await dad.import(await mom.export());
    final rows = await read(HistoryRows(dad.db), child, id);
    return list(over(dad, rows), id);
  }

  void expectHistory(
    List<HistoryEntry> entries, {
    required String original,
    required String dropped,
  }) {
    final all = [for (final entry in entries) ...entry.lines].join('\n');
    expect(all, isNot(contains(l10n.detailsHistoryUnseen)));
    final edits = entries.where((entry) => !entry.fromImport);
    // И двете поправки казват какво е пишело преди тях.
    expect({for (final edit in edits) edit.who}, {'Мама', 'Татко'});
    for (final edit in edits) {
      expect(edit.lines.join('\n'), contains(original));
    }
    final imported = entries.where((entry) => entry.fromImport).single;
    expect(imported.who, 'Мама');
    expect(imported.lines.join('\n'), contains(dropped));
    expect(imported.lines, isNot(contains(l10n.detailsHistoryBefore)));
  }

  test('измерване, сменено на двата телефона', () async {
    final entries = await diverge(
      (mom, child) => mom.observations.add(
        ObservationsCompanion(
          childId: Value(child),
          day: Value(day),
          kind: const Value(ObservationKind.temperature),
          numericValue: const Value(38.7),
        ),
      ),
      (phone, id, mom) => phone.observations.patch(
        id,
        ObservationsCompanion(numericValue: Value(mom ? 37.0 : 37.8)),
      ),
      read: (rows, child, id) => rows.ofRecord(child, 'observations', id),
      list: (history, id) => history.ofRecord('observations', id),
    );
    expectHistory(entries, original: '38,7', dropped: '37\u00A0°C');
  });

  test('пристъп, сменен на двата телефона', () async {
    final entries = await diverge(
      (mom, child) => mom.addEpisode(child, DateTime.utc(2026, 12, 19, 10)),
      (phone, id, mom) => phone.episodes.patch(
        id,
        EpisodesCompanion(
          type: Value(mom ? EpisodeType.plegia : EpisodeType.seizure),
        ),
      ),
      read: (rows, child, id) => rows.ofRecord(child, episodesTable, id),
      list: (history, id) => history.ofRecord(episodesTable, id),
    );
    expectHistory(
      entries,
      original: l10n.episodeType(EpisodeType.dystonia),
      dropped: l10n.episodeType(EpisodeType.plegia),
    );
  });

  test('дневен запис, сменен на двата телефона', () async {
    final entries = await diverge(
      (mom, child) async {
        await mom.entries.save(
          child,
          day,
          const DayEntriesCompanion(walking: Value(UsualLevel.usual)),
        );
        return (await mom.entries.forChild(child)).single.id;
      },
      (phone, id, mom) => phone.entries.patch(
        id,
        DayEntriesCompanion(
          walking: Value(mom ? UsualLevel.worse : UsualLevel.better),
        ),
      ),
      read: (rows, child, id) => rows.ofDay(child, day),
      list: (history, id) => history.ofDay(day),
    );
    expectHistory(
      entries,
      original: l10n.usualLevel(UsualLevel.usual),
      dropped: l10n.usualLevel(UsualLevel.worse),
    );
  });

  test('събрани пристъпи: запазеното не е „отпаднало“', () async {
    final mom = Phone('Мама'), dad = Phone('Татко');
    final child = await mom.addChild();
    await dad.import(await mom.export());
    final start = DateTime.utc(2026, 12, 19, 10);
    Future<String> add(Phone phone, BodyPart part, String note) async {
      final id = await phone.addEpisode(child, start, note: note);
      final episode = (await phone.episodes.byId(id))!;
      await phone.episodes.parts.setForEpisode(episode, {part});
      await phone.addAid(child, id, start.add(const Duration(minutes: 5)));
      await phone.episodes.events.add(
        EpisodeEventsCompanion(
          childId: Value(child),
          episodeId: Value(id),
          happenedAt: Value(start.add(const Duration(minutes: 9))),
          happenedAtOffset: const Value(120),
          type: const Value(EpisodeEventType.fellAsleep),
        ),
      );
      return id;
    }

    final atMom = await add(mom, BodyPart.face, 'от мама');
    final atDad = await add(dad, BodyPart.trunk, 'от татко');
    // Тежестта е само при единия: допълва се, нищо не отпада.
    await dad.episodes.patch(
      atDad,
      const EpisodesCompanion(severity: Value(Severity.mild)),
    );
    await mom.import(
      await dad.export(),
      MergeAnswers(sameEpisode: {(mineId: atMom, theirsId: atDad): true}),
    );
    final joined = (await mom.episodes.forChild(child)).single;
    expect(joined.note, contains('от мама'));
    expect(joined.note, contains('от татко'));
    final rows = await HistoryRows(mom.db)
        .ofRecord(child, episodesTable, joined.id);
    expect(
      rows[historyTable]!.values.where((row) => row['from_import'] == 1),
      isNotEmpty,
    );
    final entries = over(mom, rows).ofRecord(episodesTable, joined.id);
    expect(entries.where((entry) => entry.fromImport), isEmpty);
  });

  test('събрани пристъпи с различна тежест: отпадналата се казва', () async {
    final mom = Phone('Мама'), dad = Phone('Татко');
    final child = await mom.addChild();
    await dad.import(await mom.export());
    final start = DateTime.utc(2026, 12, 19, 10);
    final atMom = await mom.addEpisode(child, start);
    final atDad = await dad.addEpisode(child, start);
    await mom.episodes.patch(
      atMom,
      const EpisodesCompanion(severity: Value(Severity.mild)),
    );
    await dad.episodes.patch(
      atDad,
      const EpisodesCompanion(severity: Value(Severity.severe)),
    );
    await mom.import(
      await dad.export(),
      MergeAnswers(sameEpisode: {(mineId: atMom, theirsId: atDad): true}),
    );
    final joined = (await mom.episodes.forChild(child)).single;
    final momWins = joined.severity == Severity.mild;
    // Поправка след събирането не се брои за отпаднало.
    await mom.episodes.patch(
      joined.id,
      const EpisodesCompanion(note: Value('после')),
    );
    final rows = await HistoryRows(mom.db)
        .ofRecord(child, episodesTable, joined.id);
    final dropped = over(mom, rows)
        .ofRecord(episodesTable, joined.id)
        .where((entry) => entry.fromImport)
        .toList();
    expect(dropped, hasLength(1));
    expect(dropped.single.who, momWins ? 'Татко' : 'Мама');
    expect(dropped.single.lines, hasLength(1));
    expect(
      dropped.single.lines.single,
      contains(l10n.severity(momWins ? Severity.severe : Severity.mild)),
    );
  });

  Row episode(String id, {String? continues, String? joinedInto}) => {
    for (final column in tableNamed(memory, episodesTable).$columns)
      column.name: null,
    'id': id,
    'child_id': 'c',
    'created_at': 1,
    'updated_at': 2,
    'revision': 2,
    'device_id': 'x',
    'started_at': testStart.millisecondsSinceEpoch,
    'started_at_offset': 120,
    'start_precision': 'seen',
    'type': 'plegia',
    'continues_episode_id': continues,
    'joined_into_id': joinedInto,
    if (joinedInto != null) 'deleted_at': 3,
  };

  test('кръг от събрани пристъпи в развален архив не спира екрана', () async {
    final rows = emptyRows();
    for (final row in [
      episode('a', joinedInto: 'b'),
      episode('b', joinedInto: 'a')..['severity'] = 'mild',
      episode('c', joinedInto: 'c'),
    ]) {
      rows[episodesTable]![row.id] = row;
    }
    final history = RecordHistory(
      database: memory,
      l10n: l10n,
      context: RuleContext(zone: const SofiaZone(), now: Phone.now),
      rows: rows,
      whoOf: (_, deviceId) => deviceId,
    );
    expect(history.ofRecord(episodesTable, 'a'), hasLength(1));
    expect(history.ofRecord(episodesTable, 'c'), isEmpty);
    // И четенето от базата спира.
    final mom = Phone('Мама');
    final child = await mom.addChild();
    final start = DateTime.utc(2026, 12, 19, 10);
    final a = await mom.addEpisode(child, start);
    final b = await mom.addEpisode(child, start);
    for (final (id, into) in [(a, b), (b, a)]) {
      await mom.db.customStatement(
        'UPDATE episodes SET joined_into_id = ? WHERE id = ?',
        [into, id],
      );
    }
    final read = await HistoryRows(mom.db).ofRecord(child, episodesTable, a);
    expect(read[episodesTable]!.keys.toSet(), {a, b});
  });

  test('„продължение на“ отпада, освен когато сочи към събрания', () {
    List<HistoryEntry> history({required bool joined}) {
      final rows = emptyRows();
      for (final row in [
        episode('a', continues: 'new'),
        episode('new'),
        episode('old', joinedInto: joined ? 'new' : null),
      ]) {
        rows[episodesTable]![row.id] = row;
      }
      rows[historyTable]!['h'] = {
        'id': 'h',
        'child_id': 'c',
        'changed_table': episodesTable,
        'record_id': 'a',
        'changed_at': 2,
        'device_id': 'x',
        'author': 'Мама',
        'before': jsonEncode({'continues_episode_id': 'old'}),
        'from_import': 1,
      };
      return RecordHistory(
        database: memory,
        l10n: l10n,
        context: RuleContext(zone: const SofiaZone(), now: Phone.now),
        rows: rows,
        whoOf: (author, _) => author!,
      ).ofRecord(episodesTable, 'a');
    }

    expect(history(joined: true), isEmpty);
    expect(history(joined: false), hasLength(1));
  });

  test('връзка към изчистен ред казва, че вече го няма', () {
    final rows = emptyRows();
    for (final row in [
      episode('a'),
      {...episode('gone'), 'started_at': 0, 'deleted_at': 5},
    ]) {
      rows[episodesTable]![row.id] = row;
    }
    rows[historyTable]!['h'] = {
      'id': 'h',
      'child_id': 'c',
      'changed_table': episodesTable,
      'record_id': 'a',
      'changed_at': 2,
      'device_id': 'x',
      'author': 'Мама',
      'before': jsonEncode({'continues_episode_id': 'gone'}),
      'from_import': 0,
    };
    final text = RecordHistory(
      database: memory,
      l10n: l10n,
      context: RuleContext(zone: const SofiaZone(), now: Phone.now),
      rows: rows,
      whoOf: (author, _) => author!,
    ).ofRecord(episodesTable, 'a').single.lines.join('\n');
    expect(text, contains(l10n.backupRecordGone));
    expect(text, isNot(contains('1970')));
  });

  test('две бележки за деня се събират, а сменен отговор отпада', () async {
    final entries = await diverge(
      (mom, child) async {
        await mom.entries.save(
          child,
          day,
          const DayEntriesCompanion(walking: Value(UsualLevel.usual)),
        );
        return (await mom.entries.forChild(child)).single.id;
      },
      (phone, id, mom) => phone.entries.patch(
        id,
        DayEntriesCompanion(
          note: Value(mom ? 'от мама' : 'от татко'),
          walking: Value(mom ? UsualLevel.worse : UsualLevel.better),
        ),
      ),
      read: (rows, child, id) => rows.ofDay(child, day),
      list: (history, id) => history.ofDay(day),
    );
    final lines = entries
        .where((entry) => entry.fromImport)
        .expand((entry) => entry.lines)
        .join('\n');
    expect(lines, contains(l10n.usualLevel(UsualLevel.worse)));
  });

  test('общата бележка и решението за статуса не са отпаднали', () {
    // Както ги пише сливането: `before` са стойностите преди него.
    RecordHistory history(Map<String, Object?> before) {
      final rows = emptyRows();
      rows['day_entries']!['d'] = {
        for (final column in tableNamed(memory, 'day_entries').$columns)
          column.name: null,
        'id': 'd',
        'child_id': 'c',
        'created_at': 1,
        'updated_at': 2,
        'revision': 2,
        'device_id': 'x',
        'day': day.iso,
        'note': 'от мама\nот татко',
      };
      rows[historyTable]!['h'] = {
        'id': 'h',
        'child_id': 'c',
        'changed_table': 'day_entries',
        'record_id': 'd',
        'changed_at': 2,
        'device_id': 'x',
        'author': 'Мама',
        'before': jsonEncode(before),
        'from_import': 1,
      };
      return RecordHistory(
        database: memory,
        l10n: l10n,
        context: RuleContext(zone: const SofiaZone(), now: Phone.now),
        rows: rows,
        whoOf: (author, _) => author!,
      );
    }

    expect(history({'note': 'от мама'}).ofDay(day), isEmpty);
    expect(history({'status_decision': '{"a":"none"}'}).ofDay(day), isEmpty);
    expect(history({'note': 'друго'}).ofDay(day), hasLength(1));
  });

  test('стойност, върната обратно, пак се казва', () async {
    final mom = Phone('Мама');
    final child = await mom.addChild();
    final id = await mom.observations.add(
      ObservationsCompanion(
        childId: Value(child),
        day: Value(day),
        kind: const Value(ObservationKind.pulse),
        numericValue: const Value(100),
      ),
    );
    for (final value in [110.0, 100.0]) {
      await mom.observations.patch(
        id,
        ObservationsCompanion(numericValue: Value(value)),
      );
    }
    final rows = await HistoryRows(mom.db).ofRecord(child, 'observations', id);
    final lines = [
      for (final entry in over(mom, rows).ofRecord('observations', id))
        entry.lines.last,
    ];
    expect(lines, hasLength(2));
    expect(lines.first, contains('110'));
    expect(lines.last, contains('100'));
  });

  test('чете се само нужното, и при дневник от пет години', () async {
    final mom = Phone('Мама');
    final child = await mom.addChild();
    final other = await mom.addChild('Второ', Day(2021, 1, 1));
    final first = await mom.addEpisode(child, DateTime.utc(2026, 12, 19, 10));
    await mom.episodes.patch(
      first,
      const EpisodesCompanion(severity: Value(Severity.mild)),
    );
    // Пет години по десет измервания на ден, всяко поправяно веднъж.
    const count = 18250;
    const numbers =
        'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
        'WHERE i < $count)';
    await mom.db.customStatement(
      '$numbers INSERT INTO observations (id, created_at, updated_at, '
      'revision, device_id, child_id, day, kind, numeric_value) '
      "SELECT 'o' || i, 1, 1, 2, 'd', '$child', "
      "date('2021-12-22', '+' || (i / 10) || ' days'), 'pulse', 100 FROM n",
    );
    await mom.db.customStatement(
      '$numbers INSERT INTO record_changes (id, child_id, changed_table, '
      'record_id, changed_at, device_id, before) '
      "SELECT 'c' || i, '$child', 'observations', 'o' || i, 1, 'd', "
      "'{\"numeric_value\":90.0}' FROM n",
    );
    final watch = Stopwatch()..start();
    final rows = await HistoryRows(mom.db)
        .ofRecord(child, episodesTable, first);
    final entries = over(mom, rows).ofRecord(episodesTable, first);
    watch.stop();
    printOnFailure('${watch.elapsedMilliseconds} ms');
    expect(watch.elapsedMilliseconds, lessThan(500));
    expect(entries, hasLength(1));
    expect(rows[episodesTable]!.keys, [first]);
    expect(rows['observations'], isEmpty);
    expect(rows[historyTable], hasLength(1));
    // Чуждо дете не вижда записа и с верния му номер.
    final foreign = await HistoryRows(mom.db)
        .ofRecord(other, episodesTable, first);
    expect(foreign[episodesTable], isEmpty);
    final plan = await mom.db
        .customSelect(
          'EXPLAIN QUERY PLAN SELECT * FROM record_changes '
          'WHERE record_id IN (?) AND +child_id = ?',
          variables: [Variable<String>(first), Variable<String>(child)],
        )
        .get();
    expect('${plan.map((row) => row.data)}', contains('record_changes_record'));
    _report(watch.elapsedMilliseconds);
  });
}

/// Измереното време се вижда в изхода на теста.
void _report(int milliseconds) =>
    // ignore: avoid_print
    print('история при 36 500 реда: $milliseconds ms');
