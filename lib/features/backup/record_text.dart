// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/backup/backup_failure.dart';
import '../../data/backup/diary_rows.dart';
import '../../data/backup/merge.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../episode/episode_text.dart';
import '../treatment/plan_text.dart';
import 'backup_labels.dart';
import 'export_sheets.dart';

/// Описва записи от прегледа със същите думи, с които са в таблиците.
class RecordText {
  RecordText(this.db, this.l10n, RuleContext context, this._rows)
    : _sheets = SheetBuilder(l10n, context);

  final AppDatabase db;
  final AppLocalizations l10n;
  final SheetBuilder _sheets;

  /// Къде се търсят пристъпът и продуктът на записа: първо тук, после във
  /// файла.
  final List<DiaryRows> _rows;

  Formats get _formats => Formats(l10n);

  Object _model(String table, Row row) =>
      tableNamed(db, table).map(row)! as Object;

  T? _find<T>(String table, String? id) {
    for (final rows in _rows) {
      final row = rows[table]![id];
      if (row != null) return _model(table, row) as T;
    }
    return null;
  }

  String _moment(Moment moment) =>
      '${_formats.shortDate(moment.day)}, ${_formats.time(moment.time)}';

  String _product(String id) =>
      _find<PlanItem>('plan_items', id)?.name ?? l10n.episodeAidGone;

  /// „Пристъп, 20.12, 17:05“.
  String title(String table, Row row) => switch (_model(table, row)) {
    final Child child => child.name,
    final Episode episode =>
      '${l10n.episodeDetailsTitle}, ${_moment(episode.start)}',
    final EpisodeEvent event =>
      '${l10n.episodeCourse}, ${_moment(event.moment)}',
    final EpisodePart part => switch (_find<Episode>(
      episodesTable,
      part.episodeId,
    )) {
      final episode? =>
        '${l10n.episodeDetailsTitle}, ${_moment(episode.start)}: '
            '${l10n.bodyPart(part.part)}',
      null => l10n.bodyPart(part.part),
    },
    final AidGiven given => '${l10n.backupSheetAid}, ${_moment(given.start)}',
    final DayEntry entry =>
      '${l10n.todayDailyTitle}, ${_formats.shortDate(entry.day)}',
    final DayState state =>
      '${l10n.stateKind(state.kind)}, ${_formats.shortDate(state.day)}',
    final Exposure exposure =>
      '${l10n.factorCode(exposure.factor)}, '
          '${_formats.shortDate(exposure.day)}',
    final Observation item =>
      '${l10n.observationKind(item.kind)}, ${_formats.shortDate(item.day)}',
    final Attachment item =>
      '${l10n.attachmentKind(item.kind)}, ${_moment(item.taken)}',
    final PlanItem item => '${l10n.backupSheetPlan}: ${l10n.planName(item)}',
    final PlanChange change =>
      '${_product(change.planItemId)}, ${_formats.shortDate(change.changedOn)}',
    final Intake intake => [
      _product(intake.planItemId),
      _formats.shortDate(intake.day),
      ?intake.plannedTime?.toString(),
    ].join(', '),
    _ => table,
  };

  /// „20.12, 17:05, дистония, 40 мин“.
  String episodeLine(Row row) {
    final episode = _model(episodesTable, row) as Episode;
    final minutes = _fields(episodesTable, row)[l10n.backupColMinutes];
    return [
      _moment(episode.start),
      switch (l10n.episodeKind(episode)) {
        final kind when kind == l10n.episodeType(episode.type) =>
          kind.toLowerCase(),
        final ownName => ownName,
      },
      if (minutes case final minutes?)
        _formats.duration(Duration(minutes: int.parse(minutes))),
    ].join(', ');
  }

  /// Различните полета на двете версии: „Тежест: Лек“ и „Тежест: Среден“.
  ({String mine, String theirs}) difference(MergeConflict conflict) {
    final (:table, id: _) = conflict.key;
    final MergeConflict(:mine, :theirs, :kind) = conflict;
    // Лечението се избира цяло, затова и двете версии са изписани докрай.
    final whole =
        kind == ConflictKind.edited &&
        const {'plan_items', 'aid_given', 'intakes'}.contains(table);
    final a = _fields(table, mine), b = _fields(table, theirs);
    String side(Row row, Map<String, String?> own, Map<String, String?> other) {
      if (row.isDeleted) return l10n.backupDeletedVersion;
      if (kind == ConflictKind.deleted) {
        return table == episodesTable || table == 'plan_items'
            ? l10n.backupKeptWithAdded
            : l10n.backupKeptVersion;
      }
      final different = [
        for (final MapEntry(:key, :value) in own.entries)
          if ((whole ? value != null : other[key] != value) &&
              // Празното се допълва от другия запис и не е спор.
              (kind != ConflictKind.sameSlot ||
                  (value != null && other[key] != null)))
            '$key: ${value ?? l10n.backupEmptyValue}',
      ];
      return different.isEmpty ? l10n.backupKeptVersion : different.join('\n');
    }

    return (mine: side(mine, a, b), theirs: side(theirs, b, a));
  }

  /// Едно спорно поле с двата отговора; празно, ако не се вижда на екран.
  ({String mine, String theirs}) fieldChoice(
    MergeConflict conflict,
    FieldClash clash,
  ) {
    final table = conflict.key.table;
    final mine = _fields(table, conflict.mine);
    final theirs = _fields(table, {
      ...conflict.mine,
      for (final column in clash.columns) column: conflict.theirs[column],
    });
    String side(Map<String, String?> own, Map<String, String?> other) => [
      for (final MapEntry(:key, :value) in own.entries)
        if (other[key] != value) '$key: ${value ?? l10n.backupEmptyValue}',
    ].join('\n');
    return (mine: side(mine, theirs), theirs: side(theirs, mine));
  }

  /// „Тежест: Лек → Среден“; празно, ако промяната е само в хода или частите.
  String change(MergeChange change) {
    final mine = _fields(change.key.table, change.mine);
    final theirs = _fields(change.key.table, change.theirs);
    final empty = l10n.backupEmptyValue;
    return [
      for (final MapEntry(:key, :value) in theirs.entries)
        if (mine[key] != value)
          '$key: ${mine[key] ?? empty} → ${value ?? empty}',
    ].join('\n');
  }

  Map<String, String?> _fields(String table, Row row) {
    final model = _model(table, row);
    if (model is Child) return _childFields(model);
    // Редовете за таблиците търсят само по `id`; тук стига един запис.
    final child = Child(
      id: row.childId,
      createdAt: DateTime.utc(2000),
      updatedAt: DateTime.utc(2000),
      revision: 1,
      deviceId: '',
      name: '',
      birthDate: Day(2000, 1, 1),
      avatarColor: 0,
    );
    final records = ChildRecords(
      child: child,
      episodes: [
        ?switch (model) {
          final EpisodeEvent event => _find(episodesTable, event.episodeId),
          final AidGiven given => _find(episodesTable, given.episodeId),
          final Observation item => _find(episodesTable, item.episodeId),
          final Episode item => _find(episodesTable, item.continuesEpisodeId),
          _ => null,
        },
      ],
      planItems: [
        ?switch (model) {
          final AidGiven given => _find('plan_items', given.planItemId),
          final Observation item => _find('plan_items', item.planItemId),
          final PlanChange change => _find('plan_items', change.planItemId),
          final Intake intake => _find('plan_items', intake.planItemId),
          _ => null,
        },
      ],
    );
    Map<String, String?> of(ExportSheet sheet, List<Object?> values) => {
      for (final (index, column) in _sheets.columnsOf(sheet).indexed)
        // Кой го е записал не е разлика в самия запис.
        if (column.title != l10n.backupColAuthor)
          column.title: values[index]?.toString(),
    };
    final days = _sheets.columnsOf(ExportSheet.days);
    return switch (model) {
      final Episode episode => of(
        ExportSheet.episodes,
        _sheets.episodeRow(records, episode),
      ),
      final EpisodeEvent event => of(
        ExportSheet.course,
        _sheets.eventRow(records, event),
      ),
      final AidGiven given => of(
        ExportSheet.aid,
        _sheets.aidRow(records, given),
      ),
      final DayEntry entry => {
        l10n.backupColStatus: switch (entry.episodeStatus) {
          final status? => l10n.dayStatusText(status),
          null => null,
        },
        for (final (index, value) in _sheets.entryCells(entry).indexed)
          days[4 + index].title: value?.toString(),
        l10n.backupColNote: entry.note,
      },
      final DayState state => {
        for (final (index, value) in _sheets.stateCells(state).indexed)
          days[days.indexWhere(
                    (column) => column.title == l10n.stateKind(state.kind),
                  ) +
                  index]
              .title: value
              ?.toString(),
      },
      final Observation item => of(
        ExportSheet.observations,
        _sheets.observationRow(records, item),
      ),
      final Exposure exposure => {l10n.commonTime: exposure.time?.toString()},
      final PlanItem item => {
        ...of(ExportSheet.plan, _sheets.planRow(item, const [])),
        l10n.backupColReminder: item.reminder ? l10n.commonOn : l10n.commonOff,
      },
      final PlanChange change => of(
        ExportSheet.changes,
        _sheets.changeRow(records, change),
      ),
      final Intake intake => of(
        ExportSheet.intakes,
        _sheets.intakeRow(records, intake),
      ),
      _ => const {},
    };
  }

  Map<String, String?> _childFields(Child child) {
    String? answer(Answer? value) => value == null ? null : l10n.answer(value);
    return {
      l10n.childName: child.name,
      l10n.childBirthDate: _formats.fullDate(child.birthDate),
      l10n.backupChildVariant: child.variant,
      l10n.backupChildEpilepsy: answer(child.epilepsy),
      l10n.backupChildQtc: child.qtcMs?.toString(),
      l10n.backupChildQtcDate: child.qtcDate?.iso,
      l10n.backupChildApnea: answer(child.apnea),
      l10n.backupChildAnaesthesia: child.anaesthesia,
      l10n.backupChildAllergies: child.allergies,
      l10n.emergencyContactsNote: child.contacts,
      l10n.backupChildPlan: child.doctorPlan,
      l10n.backupChildUsual: child.usualEpisode,
      l10n.backupChildCalming: child.calming,
      l10n.backupChildFeeding: child.feeding,
      l10n.emergencyDoNotGiveLabel: child.doNotGive,
      l10n.emergencyContacts: child.contactList.isEmpty
          ? null
          : [
              for (final contact in child.contactList)
                '${contact.name}, ${contact.phone}',
            ].join('; '),
      l10n.backupChildPlanChanged: child.doctorPlanChangedOn?.iso,
      l10n.backupChildFactors: child.selectedFactors
          ?.map(l10n.factorCode)
          .join('; '),
    };
  }
}

/// Името на запис с невярна стойност. Стойността може да пречи и на самото
/// описание; тогава остават видът и денят на записване.
String invalidRecordName(
  WidgetRef ref,
  AppLocalizations l10n,
  InvalidRecord record,
) {
  try {
    return RecordText(
      ref.read(databaseProvider),
      l10n,
      RuleContext(
        zone: ref.read(dayZoneProvider),
        now: ref.read(clockProvider)(),
      ),
      [emptyRows()],
    ).title(record.table, record.row);
  } on Object {
    final kind = switch (record.table) {
      childrenTable => l10n.backupColChild,
      episodesTable => l10n.episodeDetailsTitle,
      'episode_events' || 'episode_parts' => l10n.episodeCourse,
      'aid_given' => l10n.backupSheetAid,
      'day_entries' || 'day_states' || 'exposures' => l10n.todayDailyTitle,
      'plan_items' || 'plan_changes' => l10n.backupSheetPlan,
      'intakes' => l10n.backupSheetIntakes,
      'observations' => l10n.backupSheetObservations,
      'attachments' =>
        record.row['kind'] == AttachmentKind.photo.name
            ? l10n.enumAttachmentPhoto
            : l10n.enumAttachmentVideo,
      _ => l10n.backupInvalidHistory,
    };
    final at = record.row['created_at'] ?? record.row['changed_at'];
    if (at is! int) return kind;
    final day = ref
        .read(dayZoneProvider)
        .dayOf(DateTime.fromMillisecondsSinceEpoch(at, isUtc: true));
    return '$kind, ${Formats(l10n).fullDate(day)}';
  }
}
