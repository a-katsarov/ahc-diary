// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/backup/moved_episodes.dart' show isCleared;
import '../../data/backup/export_table.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../details/intake_details.dart';
import '../details/observation_text.dart';
import '../details/ready_answers.dart';
import '../episode/episode_text.dart';
import '../reports/data/answers.dart';
import '../reports/data/report_labels.dart';
import '../treatment/given_dose.dart';
import '../treatment/plan_labels.dart';
import '../treatment/plan_text.dart';
import 'backup_labels.dart';

/// Неизтритите записи на едно дете.
class ChildRecords {
  ChildRecords({
    required this.child,
    this.episodes = const [],
    this.events = const [],
    this.parts = const [],
    this.aid = const [],
    this.entries = const [],
    this.states = const [],
    this.exposures = const [],
    this.planItems = const [],
    this.planChanges = const [],
    this.intakes = const [],
    this.observations = const [],
  });

  final Child child;
  final List<Episode> episodes;
  final List<EpisodeEvent> events;
  final List<EpisodePart> parts;
  final List<AidGiven> aid;
  final List<DayEntry> entries;
  final List<DayState> states;
  final List<Exposure> exposures;
  final List<PlanItem> planItems;
  final List<PlanChange> planChanges;
  final List<Intake> intakes;
  final List<Observation> observations;

  late final episodesById = {for (final e in episodes) e.id: e};
  late final itemsById = {for (final item in planItems) item.id: item};
  late final partsByEpisode = _group(parts, (part) => part.episodeId);
  late final aidByEpisode = _group(aid, (given) => given.episodeId);
}

Map<K, List<T>> _group<K, T>(Iterable<T> items, K Function(T) keyOf) {
  final result = <K, List<T>>{};
  for (final item in items) {
    result.putIfAbsent(keyOf(item), () => []).add(item);
  }
  return result;
}

/// Листовете на Excel; за CSV всеки е отделен файл.
enum ExportSheet {
  episodes,
  days,
  plan,
  intakes,
  aid,
  course,
  observations,
  changes,
  summary,
  fields,
}

/// Подрежда записите в таблици за четене, на езика на приложението.
class SheetBuilder {
  SheetBuilder(this.l10n, this.context, {this.first, Day? last})
    : last = last ?? context.today;

  final AppLocalizations l10n;
  final RuleContext context;

  /// `null` значи от първия запис.
  final Day? first;
  final Day last;

  bool _inPeriod(Day day) => (first == null || first! <= day) && day <= last;

  List<ExportTable> build(List<ChildRecords> records) {
    final sheets = [
      for (final sheet in ExportSheet.values)
        if (sheet != ExportSheet.fields) table(sheet, records),
    ];
    return [
      ...sheets,
      ExportTable(
        name: l10n.exportSheet(ExportSheet.fields),
        columns: columnsOf(ExportSheet.fields),
        rows: [
          for (final sheet in sheets)
            for (final column in sheet.columns)
              [sheet.name, column.title, column.description],
        ],
      ),
    ];
  }

  ExportTable table(ExportSheet sheet, List<ChildRecords> records) =>
      ExportTable(
        name: l10n.exportSheet(sheet),
        columns: [
          (title: l10n.backupColChild, description: l10n.backupColChildInfo),
          ...columnsOf(sheet),
        ],
        rows: [
          for (final child in records)
            for (final row in _rowsOf(sheet, child)) [child.child.name, ...row],
        ],
      );

  List<List<Object?>> _rowsOf(ExportSheet sheet, ChildRecords records) =>
      switch (sheet) {
        ExportSheet.episodes => [
          for (final episode in _sorted(records.episodes, (e) => e.start))
            if (_inPeriod(episode.start.day)) episodeRow(records, episode),
        ],
        ExportSheet.days => _dayRows(records),
        ExportSheet.plan => [
          for (final item in records.planItems)
            planRow(item, records.planChanges),
        ],
        ExportSheet.intakes => [
          // Един ред за прием, както в отчета: при двама показва по-новия.
          for (final mark in _sorted(
            intakeMarks(records.intakes, amountKey: amountKey),
            (mark) => mark.intake.day,
          ))
            if (_inPeriod(mark.intake.day))
              intakeRow(records, mark.intake, byTwo: _byTwo(records, mark)),
        ],
        ExportSheet.aid => [
          for (final given in _sorted(records.aid, (a) => a.start))
            if (_inPeriod(given.start.day)) aidRow(records, given),
        ],
        ExportSheet.course => [
          for (final event in _sorted(records.events, (e) => e.moment))
            if (_inPeriod(event.moment.day)) eventRow(records, event),
        ],
        ExportSheet.observations => [
          for (final item in _sorted(records.observations, (o) => o.day))
            if (_inPeriod(item.day)) observationRow(records, item),
        ],
        ExportSheet.changes => [
          for (final change in _sorted(records.planChanges, (c) => c.changedOn))
            if (_inPeriod(change.changedOn)) changeRow(records, change),
        ],
        ExportSheet.summary => [_summaryRow(records)],
        ExportSheet.fields => const [],
      };

  static List<T> _sorted<T, K extends Comparable<K>>(
    List<T> items,
    K Function(T) keyOf,
  ) => [...items]..sort((a, b) => keyOf(a).compareTo(keyOf(b)));

  List<ExportColumn> columnsOf(ExportSheet sheet) => [
    for (final (title, description) in switch (sheet) {
      ExportSheet.episodes => [
        (l10n.commonDate, l10n.backupColDateInfo),
        (l10n.backupColStart, l10n.backupColStartInfo),
        (l10n.backupColPrecision, l10n.backupColPrecisionInfo),
        (l10n.backupColEndDate, l10n.backupColEndDateInfo),
        (l10n.backupColEnd, l10n.backupColEndInfo),
        (l10n.backupColEndPrecision, l10n.backupColEndPrecisionInfo),
        (l10n.backupColMinutes, l10n.backupColMinutesInfo),
        (l10n.backupColType, l10n.backupColTypeInfo),
        (l10n.backupColSeries, l10n.backupColSeriesInfo),
        (l10n.backupColWhere, l10n.backupColWhereInfo),
        (l10n.backupColSeverity, l10n.backupColSeverityInfo),
        (l10n.backupColPain, l10n.backupColAnswerInfo),
        (l10n.backupColBreathing, l10n.backupColAnswerInfo),
        (l10n.backupColSwallowing, l10n.backupColAnswerInfo),
        (l10n.backupColResponds, l10n.backupColAnswerInfo),
        (l10n.backupColColour, l10n.backupColAnswerInfo),
        (l10n.backupColPause, l10n.backupColAnswerInfo),
        (l10n.backupColStridor, l10n.backupColAnswerInfo),
        (l10n.backupColSeizure, l10n.backupColSeizureInfo),
        (l10n.detailsEpisodeDoctorConfirmed, l10n.backupColDoctorInfo),
        (l10n.backupColBeforeIt, l10n.backupColBeforeItInfo),
        (l10n.backupColPlace, l10n.backupColPlaceInfo),
        (l10n.backupColEnding, l10n.backupColEndingInfo),
        (l10n.backupColUsual, l10n.backupColAnswerInfo),
        (l10n.backupColContinues, l10n.backupColContinuesInfo),
        (l10n.backupColAid, l10n.backupColAidInfo),
        (l10n.backupColAidEffect, l10n.backupColAidEffectInfo),
        (l10n.backupColNote, l10n.backupColNoteInfo),
        (l10n.backupColAuthor, l10n.backupColAuthorInfo),
      ],
      ExportSheet.days => [
        (l10n.commonDate, l10n.backupColDayInfo),
        (l10n.backupColStatus, l10n.backupColStatusInfo),
        (l10n.backupColStarted, l10n.backupColStartedInfo),
        (l10n.backupColDayMinutes, l10n.backupColDayMinutesInfo),
        (l10n.backupColOverall, l10n.backupColUsualInfo),
        (l10n.backupColWalking, l10n.backupColUsualInfo),
        (l10n.backupColSpeech, l10n.backupColUsualInfo),
        (l10n.backupColEating, l10n.backupColUsualInfo),
        (l10n.backupColMood, l10n.backupColUsualInfo),
        (l10n.backupColSleep, l10n.backupColSleepInfo),
        (l10n.backupColAwakenings, l10n.backupColAwakeningsInfo),
        (l10n.backupColFatigue, l10n.backupColGradeInfo),
        (l10n.backupColDayPain, l10n.backupColGradeInfo),
        (l10n.backupColFalls, l10n.backupColNumberInfo),
        (l10n.backupColChoking, l10n.backupColNumberInfo),
        (l10n.backupColBowel, l10n.backupColAnswerInfo),
        (l10n.backupColVomiting, l10n.backupColAnswerInfo),
        for (final kind in StateKind.values) ...[
          (l10n.stateKind(kind), l10n.backupColStateInfo),
          (
            l10n.backupColStateWhere(l10n.stateKind(kind)),
            l10n.backupColWhereInfo,
          ),
          (
            l10n.backupColStateWhen(l10n.stateKind(kind)),
            l10n.backupColStateWhenInfo,
          ),
        ],
        (l10n.backupColFactors, l10n.backupColFactorsInfo),
        (l10n.backupColNote, l10n.backupColNoteInfo),
        (l10n.backupColByTwo, l10n.backupColDayByTwoInfo),
      ],
      ExportSheet.plan => [
        (l10n.backupColProduct, l10n.backupColProductInfo),
        (l10n.backupColRole, l10n.backupColRoleInfo),
        (l10n.backupColCategory, l10n.backupColCategoryInfo),
        (l10n.backupColDose, l10n.backupColDoseInfo),
        (l10n.backupColStrength, l10n.backupColStrengthInfo),
        (l10n.backupColRoute, l10n.backupColRouteInfo),
        (l10n.backupColTimes, l10n.backupColTimesInfo),
        (l10n.backupColWeekdays, l10n.backupColWeekdaysInfo),
        (l10n.backupColAhead, l10n.backupColAheadInfo),
        (l10n.backupColWhen, l10n.backupColWhenInfo),
        (l10n.backupColRepeat, l10n.backupColRepeatInfo),
        (l10n.backupColDetails, l10n.backupColDetailsInfo),
        (l10n.backupChildNoStop, l10n.backupColNoStopInfo),
        (l10n.backupColForm, l10n.backupColFormInfo),
        (l10n.backupColDrops, l10n.backupColDropsInfo),
        (l10n.backupColExpires, l10n.backupColExpiresInfo),
        (l10n.backupColPrescribed, l10n.backupColPrescribedInfo),
        (l10n.backupColFrom, l10n.backupColFromInfo),
        (l10n.backupColUntil, l10n.backupColUntilInfo),
      ],
      ExportSheet.intakes => [
        (l10n.commonDate, l10n.backupColIntakeDayInfo),
        (l10n.backupColProduct, l10n.backupColProductInfo),
        (l10n.backupColPlanned, l10n.backupColPlannedInfo),
        (l10n.backupColPlannedAmount, l10n.backupColPlannedAmountInfo),
        (l10n.backupColIntake, l10n.backupColIntakeInfo),
        (l10n.backupColTaken, l10n.backupColTakenInfo),
        (l10n.backupColAmount, l10n.backupColAmountInfo),
        (l10n.backupColMissed, l10n.backupColReasonInfo),
        (l10n.backupColGivenBy, l10n.backupColGivenByInfo),
        (l10n.backupColByTwo, l10n.backupColByTwoInfo),
        (l10n.backupColStrength, l10n.backupColMarkedDoseInfo),
        (l10n.backupColDrops, l10n.backupColMarkedDoseInfo),
      ],
      ExportSheet.aid => [
        (l10n.commonDate, l10n.backupColDateInfo),
        (l10n.commonTime, l10n.backupColGivenInfo),
        (l10n.backupColEpisodeStart, l10n.backupColEpisodeStartInfo),
        (l10n.backupColProduct, l10n.backupColProductInfo),
        (l10n.backupColAmount, l10n.backupColAmountInfo),
        (l10n.backupColEnd, l10n.backupColAidEndInfo),
        (l10n.backupColTolerance, l10n.backupColToleranceInfo),
        (l10n.backupColStopReason, l10n.backupColReasonInfo),
        (l10n.backupColAfterEffects, l10n.backupColNoteInfo),
        (l10n.backupColMarkedDose, l10n.backupColMarkedDoseInfo),
        (l10n.backupColStrength, l10n.backupColMarkedDoseInfo),
        (l10n.backupColDrops, l10n.backupColMarkedDoseInfo),
        (l10n.backupColCategory, l10n.backupColCategoryInfo),
      ],
      ExportSheet.observations => [
        (l10n.commonDate, l10n.backupColDateInfo),
        (l10n.commonTime, l10n.backupColObservedInfo),
        (l10n.backupColKind, l10n.backupColKindInfo),
        (l10n.backupColValue, l10n.backupColValueInfo),
        (l10n.backupColUnit, l10n.backupColUnitInfo),
        (l10n.backupColGrade, l10n.backupColGradeInfo),
        (l10n.backupColLastDay, l10n.backupColLastDayInfo),
        (l10n.backupColText, l10n.backupColNoteInfo),
        (l10n.backupColEpisodeStart, l10n.backupColEpisodeStartInfo),
        (l10n.backupColProduct, l10n.backupColProductInfo),
        (l10n.backupColAnaesthesia, l10n.backupColAnswerInfo),
        (l10n.backupColHadComplications, l10n.backupColAnswerInfo),
        (l10n.backupColComplications, l10n.backupColNoteInfo),
      ],
      ExportSheet.course => [
        (l10n.commonDate, l10n.backupColDateInfo),
        (l10n.commonTime, l10n.backupColEventTimeInfo),
        (l10n.backupColEpisodeStart, l10n.backupColEpisodeStartInfo),
        (l10n.backupColEvent, l10n.backupColEventInfo),
      ],
      ExportSheet.changes => [
        (l10n.commonDate, l10n.backupColChangeDayInfo),
        (l10n.backupColProduct, l10n.backupColProductInfo),
        (l10n.backupColChange, l10n.backupColChangeInfo),
        (l10n.backupColBefore, l10n.backupColBeforeInfo),
        (l10n.backupColAfter, l10n.backupColAfterInfo),
        (l10n.backupColReason, l10n.backupColReasonInfo),
      ],
      ExportSheet.summary => [
        (l10n.backupColFrom, l10n.backupColPeriodInfo),
        (l10n.backupColUntil, l10n.backupColPeriodInfo),
        (l10n.backupColDays, l10n.backupColDaysInfo),
        (l10n.backupColFilled, l10n.backupColFilledInfo),
        (l10n.backupColWith, l10n.backupColWithInfo),
        (l10n.backupColWithout, l10n.backupColWithoutInfo),
        (l10n.backupColCount, l10n.backupColCountInfo),
        (l10n.backupColDayMinutes, l10n.backupColTotalInfo),
        (l10n.backupColPlegia, l10n.backupColMixedInfo),
        (l10n.backupColDystonia, l10n.backupColMixedInfo),
      ],
      ExportSheet.fields => [
        (l10n.backupColSheet, ''),
        (l10n.backupColColumn, ''),
        (l10n.backupColMeaning, ''),
      ],
    })
      (title: title, description: description),
  ];

  List<Object?> episodeRow(ChildRecords records, Episode episode) {
    // Без известен край в базата стои последният сигурен час, не краят.
    final end = episode.isEndUnknown ? null : episode.end;
    final parts = {
      for (final part in records.partsByEpisode[episode.id] ?? const [])
        part.part as BodyPart,
    };
    final aid = records.aidByEpisode[episode.id] ?? const <AidGiven>[];
    return [
      episode.start.day,
      episode.start.time,
      l10n.startPrecision(episode.startPrecision),
      end?.day,
      end?.time,
      _label(episode.endPrecision, l10n.endPrecision),
      // Отворен пристъп няма продължителност; нула би била невярна.
      if (end == null)
        null
      else
        (episodeDuration(episode, context).total.inSeconds / 60).round(),
      l10n.episodeKind(episode),
      episode.approximateCount,
      if (parts.isEmpty) null else l10n.bodyParts(parts),
      _label(episode.severity, l10n.severity),
      _yesNo(episode.pain),
      _yesNo(episode.breathing),
      _label(episode.swallowing, l10n.answer),
      _label(episode.responds, l10n.answer),
      _label(episode.colourChange, l10n.answer),
      _label(episode.breathingPause, l10n.answer),
      _label(episode.stridor, l10n.answer),
      _label(episode.seizureOpinion, l10n.answer),
      _label(episode.doctorConfirmed, l10n.answer),
      _label(episode.beforeAnswer, l10n.beforeAnswer),
      _label(episode.place, l10n.place),
      _label(episode.ending, l10n.episodeEnding),
      _label(episode.backToUsual, l10n.answer),
      if (episode.continuesEpisodeId case final id?)
        _startOf(records, id)
      else
        null,
      _joined([
        for (final given in aid)
          _joined([_productOf(records, given), given.actualAmount], ' '),
      ], '; '),
      _label(episode.aidEffect, l10n.aidEffect),
      _text(episode.note),
      _text(episode.author),
    ];
  }

  List<Object?> entryCells(DayEntry? entry) => [
    _label(entry?.overall, l10n.overall),
    _label(entry?.walking, l10n.usualLevel),
    _label(entry?.speech, l10n.usualLevel),
    _label(entry?.eating, l10n.usualLevel),
    _label(entry?.mood, l10n.usualLevel),
    entry?.sleepHours,
    entry?.awakenings,
    _label(entry?.fatigue, l10n.stateGrade),
    _label(entry?.pain, l10n.stateGrade),
    entry?.falls,
    entry?.choking,
    _label(entry?.bowelMovement, l10n.answer),
    _label(entry?.vomiting, l10n.answer),
  ];

  List<Object?> stateCells(DayState? state) => [
    _label(state?.grade, l10n.stateGrade),
    if (state == null || state.parts.isEmpty)
      null
    else
      l10n.bodyParts(state.parts),
    _joined([
      for (final part in DayPart.values)
        if (state?.dayParts.contains(part) ?? false) l10n.dayPart(part),
    ], ', '),
  ];

  List<List<Object?>> _dayRows(ChildRecords records) {
    final episodes = _episodesByDay(records);
    final counted = _group(
      countedEpisodes(records.episodes),
      (episode) => episode.start.day,
    );
    final entries = _group(records.entries, (entry) => entry.day);
    final states = _group(records.states, (state) => state.day);
    final factors = _group(records.exposures, (exposure) => exposure.day);
    final days = {
      ...episodes.keys,
      ...entries.keys,
      ...states.keys,
      ...factors.keys,
    }.where(_inPeriod).toList()..sort();
    return [
      for (final day in days)
        _dayRow(
          day,
          episodes[day] ?? const [],
          counted[day]?.length ?? 0,
          entries[day] ?? const [],
          states[day] ?? const [],
          factors[day] ?? const [],
        ),
    ];
  }

  List<Object?> _dayRow(
    Day day,
    List<Episode> episodes,
    int started,
    List<DayEntry> entries,
    List<DayState> states,
    List<Exposure> exposures,
  ) {
    final entry = entryFor(entries, day);
    final category = dayCategory(
      day,
      episodes: episodes,
      entries: entries,
      context: context,
    );
    // Нула се пише само когато родителят изрично е отбелязал „нямаше“.
    final known =
        category == DayCategory.withEpisode ||
        category == DayCategory.withoutEpisode;
    return [
      day,
      _label(entry?.episodeStatus, l10n.dayStatusText),
      known ? started : null,
      known ? timeInEpisodes(episodes, day, context).total.inMinutes : null,
      ...entryCells(entry),
      for (final kind in StateKind.values)
        ...stateCells(stateFor(states, day, kind)),
      _joined({
        for (final exposure in exposures)
          _joined([
            l10n.factorCode(exposure.factor),
            exposure.time?.toString(),
          ], ' ')!,
      }, '; '),
      dayNotes(entries),
      _dayByTwo(day, entries, states),
    ];
  }

  /// Различните отговори за деня с имената: „Часове сън: Мама – 8 / Татко – 6“.
  /// В самите колони е общият запис; бележките там вече са събрани.
  String? _dayByTwo(Day day, List<DayEntry> entries, List<DayState> states) {
    final titles = [
      for (final column in columnsOf(ExportSheet.days)) column.title,
    ];
    final cells = {
      for (final entry in entries)
        entry: [
          _label(entry.episodeStatus, l10n.dayStatusText),
          ...entryCells(entry),
        ],
    };
    return _joined([
      for (var index = 0; index <= entryCells(null).length; index++)
        _different(
          titles[index == 0 ? 1 : index + 3],
          entries,
          (entry) => cells[entry]![index],
          // „Може да съм пропуснал“ се брои и когато е по-старият отговор.
          counted: index == 0
              ? _label(
                  entryFor(entries, day)?.episodeStatus,
                  l10n.dayStatusText,
                )
              : null,
        ),
      for (final kind in StateKind.values)
        _different(
          l10n.stateKind(kind),
          states.where((state) => state.kind == kind),
          l10n.stateText,
        ),
    ], '; ');
  }

  /// `null`, ако отговорът е само един.
  String? _different<T extends DiaryRecord>(
    String title,
    Iterable<T> records,
    Object? Function(T record) read, {
    String? counted,
  }) {
    final distinct = distinctAnswers(
      records,
      (record) => switch (read(record)) {
        null => null,
        final num value => l10n.measureNumber(value),
        final value => '$value',
      },
      counted: counted,
    );
    return distinct.length < 2 ? null : '$title: ${joinAnswers(distinct)}';
  }

  /// Всеки пристъп стои само при дните, които засяга: иначе дълъг дневник
  /// се смята минути.
  Map<Day, List<Episode>> _episodesByDay(ChildRecords records) {
    final result = <Day, List<Episode>>{};
    final now = context.zone.momentAt(context.now).day;
    for (final episode in records.episodes) {
      // По един ден повече от двете страни заради друга часова зона.
      final until = (episode.end?.day ?? now).addDays(1);
      for (
        var day = episode.start.day.addDays(-1);
        day <= until;
        day = day.addDays(1)
      ) {
        if (touchesDay(episode, day, context)) {
          result.putIfAbsent(day, () => []).add(episode);
        }
      }
    }
    return result;
  }

  /// Планът към последния ден на справката. Промяна „важи от утре“ вече е в
  /// самия продукт, затова тя стои отделно, с датата си.
  List<Object?> planRow(PlanItem item, List<PlanChange> changes) {
    final ahead = [
      for (final change in changes)
        if (!change.isDeleted &&
            change.planItemId == item.id &&
            change.changedOn > last &&
            change.type != PlanChangeType.started &&
            change.type != PlanChangeType.stopped)
          change,
    ]..sort((a, b) => a.changedOn.compareTo(b.changedOn));
    final then = planItemOn(item, changes, last);
    return [
      then.name,
      l10n.planRole(then.role),
      l10n.planCategory(then.category),
      l10n.planDose(then),
      _text(then.concentration),
      _label(then.route, l10n.givingRoute),
      _joined(then.times.map((time) => '$time'), ', '),
      // Без избрани дни продуктът е за всеки ден.
      _joined([
        for (final day in (then.weekdays ?? const <int>{}).toList()..sort())
          l10n.weekdayNames({day}),
      ], ', '),
      _joined([
        for (final change in ahead)
          '${change.changedOn}: ${l10n.historyText(change, change.after)}',
      ], '; '),
      _text(then.whenToGive),
      _text(then.repeatRule),
      _joined([
        _label(then.cbdType, l10n.cbdType),
        _label(then.food, l10n.foodRule),
        _text(then.brandAndBatch),
        _label(then.oxygenDevice, l10n.oxygenDevice),
        _label(then.oxygenSource, l10n.oxygenSource),
      ], '; '),
      // Без отметка не значи, че може да се спре: лекарят не е казал.
      then.doNotStopAbruptly ? l10n.commonYes : null,
      _text(ReadyAnswers.form.translated(l10n, then.form)),
      then.dropsPerMl,
      then.expiresOn,
      _text(then.prescribedBy),
      then.startedOn,
      then.endedOn,
    ];
  }

  List<Object?> intakeRow(
    ChildRecords records,
    Intake intake, {
    String? byTwo,
  }) => [
    intake.day,
    _nameOn(records, intake.planItemId, intake.day),
    intake.plannedTime,
    // От самата отметка, не от днешния план; стара отметка без записана доза
    // е с плана за своя ден.
    l10n.doseText(_doseOf(records, intake)),
    l10n.intakeStatus(intake.status),
    _takenAt(intake),
    _text(intake.actualAmount),
    _text(ReadyAnswers.missedReason.translated(l10n, intake.missedReason)),
    _text(intake.givenBy),
    byTwo,
    _text(_doseOf(records, intake).concentration),
    _doseOf(records, intake).dropsPerMl,
  ];

  /// Знакът, че приемът е отбелязан от двамата, и каквото другият е записал
  /// различно или само той, с името му. Важи последният запис, но и другият се
  /// вижда, както в „Ден“ и отчета.
  String? _byTwo(ChildRecords records, IntakeMark mark) {
    final shown = mark.intake;
    if (!mark.byTwo) return null;
    final others = [
      for (final other in records.intakes)
        if (!other.isDeleted &&
            other.id != shown.id &&
            other.planItemId == shown.planItemId &&
            other.day == shown.day &&
            other.plannedTime == shown.plannedTime)
          if (_added(records, mark, other) case final added
              when added.isNotEmpty)
            switch (_text(other.author)) {
              final who? => '$who: $added',
              null => l10n.reportsOtherMark(added),
            },
    ];
    return [
      if (mark.differs)
        l10n.reportsMarkedDiffers
      else if (mark.detailsDiffer)
        l10n.reportsMarkedDetails
      else
        l10n.reportsMarkedByTwo,
      if (_text(shown.author) case final who? when others.isNotEmpty)
        l10n.backupShownBy(who),
      ...others,
    ].join('; ');
  }

  /// Записаното в [other], което в показаната отметка го няма или е друго.
  String _added(ChildRecords records, IntakeMark mark, Intake other) {
    final shown = mark.intake;
    final amount = _text(other.actualAmount);
    final dose = other.dose;
    return [
      if (other.status != shown.status) l10n.intakeStatus(other.status),
      if (amount != null &&
          amountKey(amount) != amountKey(_text(shown.actualAmount) ?? ''))
        l10n.amountText(amount),
      if (other.takenAt != null && other.takenAt != shown.takenAt)
        '${_takenAt(other)}',
      if (!isRecordedWith(dose, _doseOf(records, shown)))
        if (l10n.doseWithConcentration(dose) case final text?
            when text != l10n.doseWithConcentration(_doseOf(records, shown)))
          '${l10n.backupColMarkedDose}: $text',
      if (addsIntakeDetails(shown, other)) ?l10n.intakeDetails(other),
    ].join(', ');
  }

  /// Часът; прием за 23:30, даден след полунощ, е с датата си.
  Object? _takenAt(Intake intake) => switch (intake.takenAt) {
    null => null,
    final at => switch (Moment(at, intake.takenAtOffset ?? 0)) {
      final taken when taken.day == intake.day => taken.time,
      final taken => '${taken.day} ${taken.time}',
    },
  };

  GivenDose _doseOf(ChildRecords records, Intake intake) =>
      switch (records.itemsById[intake.planItemId]) {
        final item? => intakeDoseOn(intake, item, records.planChanges),
        null => intake.dose,
      };

  List<Object?> aidRow(ChildRecords records, AidGiven given) => [
    given.start.day,
    given.start.time,
    _startOf(records, given.episodeId),
    _productOf(records, given),
    _text(given.actualAmount),
    given.end?.time,
    _label(given.tolerance, l10n.tolerance),
    _text(ReadyAnswers.oxygenStop.translated(l10n, given.stopReason)),
    _text(ReadyAnswers.oxygenAfter.translated(l10n, given.afterEffects)),
    l10n.doseText(_aidDose(records, given)),
    _text(_aidDose(records, given).concentration),
    _aidDose(records, given).dropsPerMl,
    _label(given.productCategory, l10n.planCategory),
  ];

  GivenDose _aidDose(ChildRecords records, AidGiven given) => aidDoseOn(
    given,
    records.itemsById[given.planItemId],
    records.planChanges,
  );

  List<Object?> observationRow(ChildRecords records, Observation item) => [
    item.day,
    item.time,
    l10n.observationKind(item.kind),
    item.numericValue,
    switch (item.kind) {
      ObservationKind.temperature => '°C',
      ObservationKind.oxygenSaturation => '%',
      ObservationKind.pulse => l10n.backupUnitPerMinute,
      ObservationKind.weight => l10n.backupUnitKilogram,
      _ => null,
    },
    _label(item.grade, l10n.stateGrade),
    item.endedOn,
    _text(item.description),
    if (item.episodeId case final id?) _startOf(records, id) else null,
    _nameOn(records, item.planItemId, item.day),
    _label(item.anaesthesia, l10n.answer),
    _label(item.hadComplications, l10n.answer),
    _text(item.complications),
  ];

  List<Object?> eventRow(ChildRecords records, EpisodeEvent event) => [
    event.moment.day,
    event.moment.time,
    _startOf(records, event.episodeId),
    l10n.episodeEvent(event),
  ];

  List<Object?> changeRow(ChildRecords records, PlanChange change) => [
    change.changedOn,
    _nameOn(records, change.planItemId, change.changedOn),
    l10n.planChange(change.type),
    _text(change.before),
    _text(change.after),
    _text(change.reason),
  ];

  List<Object?> _summaryRow(ChildRecords records) {
    final recorded = firstRecordedDay((
      episodes: records.episodes,
      aid: records.aid,
      entries: records.entries,
      states: records.states,
      exposures: records.exposures,
      intakes: records.intakes,
    ));
    // Дните преди първия запис не се броят, както в отчета.
    final begin = switch ((first, recorded)) {
      (final first?, final recorded?)
          when recorded > first && recorded <= last =>
        recorded,
      _ => first ?? recorded,
    };
    if (begin == null) return List.filled(10, null);
    final byDay = _episodesByDay(records);
    final entries = _group(records.entries, (entry) => entry.day);
    var filled = 0, withEpisode = 0, without = 0;
    var all = Duration.zero, plegia = Duration.zero, dystonia = Duration.zero;
    final days = daysBetween(begin, last);
    for (final day in days) {
      final episodes = byDay[day] ?? const <Episode>[];
      final category = dayCategory(
        day,
        episodes: episodes,
        entries: entries[day] ?? const [],
        context: context,
      );
      if (category.hasData) filled++;
      if (category == DayCategory.withEpisode) withEpisode++;
      if (category == DayCategory.withoutEpisode) without++;
      Duration time(EpisodeFilter filter) =>
          timeInEpisodes(episodes, day, context, filter: filter).total;
      all += time(EpisodeFilter.all);
      plegia += time(EpisodeFilter.plegia);
      dystonia += time(EpisodeFilter.dystonia);
    }
    final some = filled > 0;
    return [
      begin,
      last,
      days.length,
      filled,
      some ? withEpisode : null,
      some ? without : null,
      if (some)
        // Пристъпът на части е един и е в деня на първата, както в отчета.
        countedEpisodes(records.episodes)
            .where((e) => _inPeriod(e.start.day))
            .length
      else
        null,
      some ? all.inMinutes : null,
      some ? plegia.inMinutes : null,
      some ? dystonia.inMinutes : null,
    ];
  }

  String? _startOf(ChildRecords records, String episodeId) {
    final episode = records.episodesById[episodeId];
    if (episode == null) return null;
    // Преместен при дете, което вече е изтрито: часът му не е истински.
    if (isCleared(episode.startedAt)) return l10n.backupRecordGone;
    final start = episode.start;
    return '${start.day} ${start.time}';
  }

  /// Името, каквото е било на [day]: след преименуване миналото си остава.
  String? _nameOn(ChildRecords records, String? id, Day day) =>
      switch (records.itemsById[id]) {
        final item? => planItemOn(item, records.planChanges, day).name,
        null => null,
      };

  String? _productOf(ChildRecords records, AidGiven given) =>
      _text(given.productName) ??
      _nameOn(records, given.planItemId, given.start.day) ??
      _text(given.freeText);

  String? _yesNo(bool? value) =>
      value == null ? null : (value ? l10n.commonYes : l10n.commonNo);
}

String? _label<T>(T? value, String Function(T) labelOf) =>
    value == null ? null : labelOf(value);

String? _text(String? value) =>
    value == null || value.trim().isEmpty ? null : value.trim();

String? _joined(Iterable<String?> parts, String separator) {
  final filled = parts.map(_text).nonNulls;
  return filled.isEmpty ? null : filled.join(separator);
}
