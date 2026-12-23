// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

import '../../../app/formats.dart';
import '../../../app/l10n.dart';
import '../../../app/labels.dart';
import '../../../domain/enums.dart';
import '../../../domain/models.dart';
import '../../../domain/rules/rules.dart';
import '../../../domain/time.dart';
import '../../details/observation_text.dart';
import '../../details/ready_answers.dart';
import '../../episode/episode_text.dart';
import '../../treatment/plan_periods.dart';
import '../../treatment/plan_text.dart';
import '../chart/diary_chart.dart';
import '../data/answers.dart';
import '../data/diary_index.dart';
import '../data/parts_course.dart';
import '../data/period_summary.dart';
import '../data/report_labels.dart';

typedef Fact = ({String value, String label});
typedef TreatmentRow = ({String name, String dose, String record});
typedef DetailRow = ({String date, String what, String more});
typedef ChangeRow = ({String date, String name, String text});

/// Отчетът с готови думи и числа. Екранът и PDF файлът показват точно тези
/// редове, затова не могат да се разминат.
class ReportContent {
  ReportContent({
    required this.child,
    required this.sources,
    required this.days,
    required this.formats,
    required this.printedOn,
  }) : counted = sources.index.countedDays(days),
       summary = PeriodSummary(sources.index, sources.index.countedDays(days)),
       changes = changesIn(sources.changes, days);

  final Child child;
  final ReportSources sources;

  /// Избраният период. Започва от първия видим ден.
  final List<Day> days;

  /// Дните от него, които се броят: без онези преди първия запис в дневника.
  final List<Day> counted;
  final Formats formats;

  /// Днес по телефона. За пациент [DiaryIndex.today] е денят на архива.
  final Day printedOn;
  final PeriodSummary summary;
  final List<PlanChange> changes;

  AppLocalizations get l10n => formats.l10n;
  DiaryIndex get index => sources.index;

  String get heading => l10n.reportsReportHeading(
    child.name,
    formats.age(child.birthDate, index.today),
  );

  List<String> get intro => [
    if (child.variant case final variant? when variant.trim().isNotEmpty)
      variant.trim(),
    l10n.reportsReportPeriod(
      formats.fullDate(days.first),
      formats.fullDate(days.last),
    ),
    if (!index.hasDiary)
      l10n.reportsNoDiaryYet
    else if (index.isBeforeDiary(days.first))
      l10n.reportsCountedSince(formats.fullDate(index.firstDay)),
  ];

  String get footer => switch (child.archiveDate) {
    final archive? when child.origin == ChildOrigin.patient =>
      l10n.reportsReportFooterPatient(
        formats.fullDate(archive),
        formats.fullDate(printedOn),
      ),
    _ => l10n.reportsReportFooter(formats.fullDate(printedOn)),
  };

  /// Празно без дневни записи и за период отпреди дневника: „0 от 30“ би изглеждало като
  /// непопълнени дни.
  List<Fact> get facts => !index.hasDiary || index.isBeforeDiary(days.last)
      ? const []
      : [
          (
            value: l10n.formatCountOf(
              summary.counts.withData,
              summary.counts.days,
            ),
            label: l10n.reportsFilledDays,
          ),
          (
            value: '${summary.counts.withEpisode}',
            label: l10n.reportsDaysWithEpisode,
          ),
          (
            value: '${summary.counts.withoutEpisode}',
            label: l10n.reportsDaysWithoutEpisode,
          ),
        ];

  String? get unclearNote => summary.unclearDays == 0
      ? null
      : l10n.reportsUnclearDays(summary.unclearDays);

  /// Когато няма пристъп: „нямаше“ само ако е отбелязано за всеки ден.
  String get noEpisodesText =>
      summary.counts.withoutEpisode == summary.counts.days
      ? l10n.reportsDayNoneConfirmed
      : l10n.reportsDayNoneRecorded;

  List<String> get typeColumns => [
    l10n.reportsColumnType,
    l10n.reportsColumnCount,
    l10n.reportsColumnMedian,
    l10n.reportsColumnTotal,
  ];

  late final List<List<String>> typeRows = [
    for (final row in summary.byType)
      [
        l10n.episodeType(row.type),
        '${row.count}',
        row.median == null ? '–' : formats.reportTime(row.median!),
        formats.reportTime(row.total),
      ],
  ];

  late final List<String> typeNotes = () {
    final total = summary.episodes.length;
    final sides = summary.bilateral(_spansOf);
    final within30 = summary.within30;
    return [
      if (total > 0) ...[
        if (sides.total > 0) l10n.reportsBilateral(sides.count, sides.total),
        if (within30.total > 0)
          l10n.reportsWithin30(within30.count, within30.total),
        if (summary.endUnknown > 0) l10n.reportsEndUnknown(summary.endUnknown),
        ...l10n.countingNotes(summary),
        if (summary.ownTypes.isNotEmpty)
          l10n.reportsOwnTypes(
            [
              for (final MapEntry(key: name, value: count)
                  in summary.ownTypes.entries)
                '$name ($count)',
            ].join(', '),
          ),
        if (summary.longest case final longest?)
          l10n.reportsLongest(formats.reportTime(longest)),
        l10n.reportsWithAid(summary.episodesWithAid, total),
        if (summary.approximateTimes > 0)
          l10n.reportsStartNotSeen(summary.approximateTimes, total),
      ],
      if (typeRows.isNotEmpty) l10n.reportsTypesNote,
    ];
  }();

  List<String> get aidColumns => [
    '',
    l10n.reportsColumnTimes,
    l10n.reportsColumnMinutes,
  ];

  late final List<List<String>> aidRows = [
    for (final row in summary.aidByName(
      (aid) => l10n.aidName(
        aid,
        l10n.planItemOf(sources, aid.planItemId, days.last),
      ),
    ))
      [row.name, '${row.times}', formats.reportTime(row.medianDelay)],
  ];

  /// Постоянното лечение, давано поне един ден от периода, с режима, който е
  /// важал тогава, а не с днешния.
  late final List<TreatmentRow> treatmentRows = [
    for (final item in _ongoing())
      if (days.any(item.isActiveOn))
        (
          name: planItemOn(item, sources.changes, days.last).name,
          dose: _doses(item),
          record:
              dosesText(
                l10n,
                planDoses(
                  l10n,
                  item,
                  changes: sources.changes,
                  intakes: index.records.intakes,
                  days: counted,
                ),
              ) ??
              l10n.reportsTreatmentNoRecord,
        ),
  ];

  /// Започнатият отново продукт е веднага след спрения, който продължава.
  List<PlanItem> _ongoing() {
    final all = [
      for (final item in sources.items)
        if (!item.isDeleted && item.role == PlanRole.ongoing) item,
    ];
    final ids = {for (final item in all) item.id};
    final result = <PlanItem>[];
    void add(PlanItem item) {
      if (result.contains(item)) return;
      result.add(item);
      all.where((next) => next.continuesId == item.id).forEach(add);
    }

    all.where((item) => !ids.contains(item.continuesId)).forEach(add);
    // Сгрешена връзка в кръг не бива да скрие продукт.
    all.forEach(add);
    return result;
  }

  /// Един ред за всеки режим; при повече от един с датите му. После кога е
  /// започнат и спрян, ако е в периода.
  String _doses(PlanItem item) {
    final periods = planPeriods(l10n, item, sources.changes, days);
    // Начинът и формата се пишат само когато са се сменили.
    bool varies(Object? Function(PlanItem) field) =>
        {for (final period in periods) field(period.item)}.length > 1;
    final showRoute = varies((item) => item.route);
    final showForm = varies((item) => _form(item));
    String text(PlanPeriod period) => [
      planVersionText(l10n, period.plan),
      if (period.item.concentration?.trim() case final value?
          when value.isNotEmpty)
        l10n.reportsDoseStrength(value),
      if (showRoute)
        if (period.item.route case final route?) l10n.givingRoute(route),
      if (showForm) ?_form(period.item),
    ].where((part) => part.isNotEmpty).join(', ');
    final started = item.startedOn;
    final ended = item.endedOn;
    return [
      for (final period in periods)
        if (periods.length > 1)
          '${formats.shortRange(period.days.first, period.days.last)}: '
              '${text(period)}'
        else if (text(period) case final only when only.isNotEmpty)
          only,
      if (started == null)
        switch (countedFrom(item, index.records.intakes)) {
          final first? => l10n.reportsTreatmentCountedFrom(
            formats.fullDate(first),
          ),
          null => l10n.reportsTreatmentNoStart,
        }
      else if (started > days.first)
        item.continuesId == null
            ? l10n.reportsTreatmentFrom(formats.fullDate(started))
            : l10n.reportsTreatmentAgain(formats.fullDate(started)),
      if (ended != null && ended <= index.today)
        l10n.reportsTreatmentUntil(formats.fullDate(ended.addDays(-1))),
    ].join('\n');
  }

  String? _form(PlanItem item) => ReadyAnswers.form.translated(l10n, item.form);

  late final List<StateRow> stateRows = stateRowsOf(l10n, summary);

  late final List<ChangeRow> changeRows = [
    for (final change in changes)
      (
        date: formats.fullDate(change.changedOn),
        name: l10n.planItemName(sources, change.planItemId, change.changedOn),
        text: [
          l10n.planChange(change.type),
          if (l10n.changeText(change) case final text when text.isNotEmpty)
            text,
        ].join(': '),
      ),
  ];

  /// Повторенията до два часа, с броя, от който се смята.
  late final List<String> recurrenceNotes = [
    if (summary.recurrences.known > 0)
      l10n.reportsRecurrence(
        summary.recurrences.within,
        summary.recurrences.known,
      ),
    if (summary.recurrences.overlapping > 0)
      l10n.reportsRecurrenceOverlap(summary.recurrences.overlapping),
    if (summary.recurrences.unknownEnd > 0)
      l10n.reportsRecurrenceUnknown(summary.recurrences.unknownEnd),
    if (summary.recurrences.continued > 0)
      l10n.reportsRecurrenceContinued(summary.recurrences.continued),
  ];

  List<String> get durationColumns => [
    l10n.reportsColumnDuration,
    l10n.reportsColumnCount,
  ];

  /// Всички групи, и празните: сборът е броят на пристъпите от заглавието.
  late final List<List<String>> durationRows = [
    for (final MapEntry(key: band, value: count)
        in summary.durations.bands.entries)
      [l10n.durationBand(band), '$count'],
    if (summary.durations.unknownEnd > 0)
      [l10n.episodeDurationUnknown, '${summary.durations.unknownEnd}'],
    if (summary.durations.open > 0)
      [l10n.reportsBandOpen, '${summary.durations.open}'],
  ];

  String get durationTitle =>
      l10n.reportsDurationsTitle(summary.episodes.length);

  List<String> get sideColumns => [
    l10n.reportsColumnSide,
    l10n.reportsModeEpisodes,
    l10n.reportsColumnTotal,
  ];

  /// Празно, ако в периода няма плегия и дистония.
  late final List<List<String>> sideRows = () {
    final sides = countSides(
      // Всички, за да се познаят частите, започнали преди периода.
      index.records.episodes,
      counted,
      index.context,
      spansOf: _spansOf,
    );
    if (sides.values.every((side) => side.episodes == 0)) {
      return const <List<String>>[];
    }
    return [
      for (final MapEntry(key: side, value: counts) in sides.entries)
        if (side != AffectedSide.unmarked || counts.episodes > 0)
          [
            l10n.affectedSide(side),
            '${counts.episodes}',
            formats.reportTime((
              total: counts.time.total,
              atLeast: counts.time.atLeast,
              approximate: counts.approximate,
            )),
          ],
    ];
  }();

  List<PartsSpan> _spansOf(Episode episode) => partsCourse(
    episode,
    sources.parts[episode.id] ?? const {},
    sources.events[episode.id] ?? const [],
  );

  /// Второстепенното за пристъпите; стои след основното.
  bool get hasMore => summary.episodes.isNotEmpty || sideRows.isNotEmpty;

  /// Над толкова измервания от един вид се пишат границите, а не всяко.
  static const _listedMeasures = 6;

  /// Записаното от „Подробности“ за периода: дата, какво и останалото.
  late final List<DetailRow> detailRows = () {
    final items = formats.observationsIn(sources, days);
    return [
      for (final item in formats.openBefore(sources, days.first))
        _detail(item, date: l10n.reportsStartedNoEnd(_startOf(item))),
      for (final item in items)
        if (item.kind.measure == null) _detail(item),
      for (final kind in ObservationKind.values)
        if (kind.measure != null)
          ..._measures([
            for (final item in items)
              if (item.kind == kind && item.numericValue != null) item,
          ]),
    ];
  }();

  String _startOf(Observation item) => [
    formats.fullDate(item.day),
    if (item.time case final time?) formats.time(time),
  ].join(', ');

  DetailRow _detail(Observation item, {String? date}) {
    final product = l10n.planItemOf(sources, item.planItemId, item.day);
    // Първият ред е датата, а при проява откога докога.
    final lines = l10n
        .observationDetails(item, product: product?.name)
        .split('\n');
    return (
      date: date ?? lines.first,
      what: l10n.observationTitle(item),
      more: lines.skip(1).join('; '),
    );
  }

  List<DetailRow> _measures(List<Observation> items) {
    if (items.length <= _listedMeasures) {
      return [for (final item in items) _detail(item)];
    }
    final sorted = [...items]
      ..sort((a, b) {
        final byValue = a.numericValue!.compareTo(b.numericValue!);
        // При еднакви стойности датата е на първата.
        return byValue != 0 ? byValue : a.day.compareTo(b.day);
      });
    final highest = sorted.firstWhere(
      (item) => item.numericValue == sorted.last.numericValue,
    );
    String at(Observation item) =>
        '${l10n.observationValue(item)} (${formats.fullDate(item.day)})';
    return [
      (
        date: formats.period([items.first.day, items.last.day]),
        what: l10n.reportsMeasures(
          l10n.observationKind(items.first.kind),
          items.length,
        ),
        more: l10n.reportsMeasuresRange(
          at(sorted.first),
          at(highest),
          at(items.first),
          at(items.last),
        ),
      ),
    ];
  }

  /// Отговорите от „Подробности“ за дните и за пристъпите: само тези, на
  /// които е отговорено поне веднъж.
  late final List<StateRow> dayAnswerRows = l10n.dayAnswerRows([
    for (final day in counted) ?index.entryOn(day),
  ]);

  late final List<StateRow> episodeAnswerRows = l10n.episodeAnswerRows(
    summary.chains,
  );

  /// Дните, за които двама души са отговорили различно. В броя влиза общият
  /// отговор, а тук са и двата.
  late final List<({String date, String text})> differingRows = [
    for (final day in counted)
      if (l10n.differingOn(index, day) case final lines when lines.isNotEmpty)
        (date: formats.fullDate(day), text: lines.join('; ')),
  ];

  /// Двете със заглавията си; празната се пропуска.
  List<(String, List<StateRow>)> get answerTables => [
    (l10n.reportsAnswersDayTitle, dayAnswerRows),
    (l10n.reportsAnswersEpisodeTitle, episodeAnswerRows),
  ];

  bool get hasDetails =>
      dayAnswerRows.isNotEmpty ||
      episodeAnswerRows.isNotEmpty ||
      detailRows.isNotEmpty;

  /// По [chartDays] дни на графика; всички са с една и съща ос.
  late final List<List<Day>> chartPeriods = [
    for (var i = 0; i < days.length; i += chartDays)
      days.sublist(i, math.min(i + chartDays, days.length)),
  ];

  /// За всички дни от отчета, за да са сравними графиките.
  late final List<ChartDay> chart = [
    for (final day in days) ChartDay.of(sources, day),
  ];

  late final int chartMaxHours = DiaryChart.maxHoursOf(chart);

  bool get isEmpty =>
      summary.counts.withData == 0 &&
      stateRows.every((row) => row.detail == null) &&
      treatmentRows.isEmpty &&
      !hasDetails &&
      changes.isEmpty;
}

List<StateRow> stateRowsOf(AppLocalizations l10n, PeriodSummary summary) => [
  for (final (:kind, :counts) in summary.states)
    counts.answeredDays == 0
        ? (label: l10n.stateKind(kind), value: l10n.commonNoData, detail: null)
        : (
            label: l10n.stateKind(kind),
            value: l10n.reportsStateDays(
              counts.daysWithState,
              counts.answeredDays,
            ),
            detail: l10n.reportsStateWithoutEpisode(counts.withoutEpisode),
          ),
];
