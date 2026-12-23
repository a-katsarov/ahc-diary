// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../../app/formats.dart';
import '../../../app/l10n.dart';
import '../../../app/labels.dart';
import '../../../domain/enums.dart';
import '../../../domain/models.dart';
import '../../../domain/rules/rules.dart';
import '../../../domain/time.dart';
import '../../details/observation_text.dart';
import '../../episode/episode_text.dart';
import '../../treatment/plan_text.dart';
import 'diary_index.dart';
import 'period_summary.dart';

/// Текстове, които се повтарят в справките и в PDF файла.
extension ReportLabels on AppLocalizations {
  /// Продуктът, какъвто е бил на [day]: промяна „от утре“ вече е в плана, а
  /// след преименуване миналото остава със старото име.
  PlanItem? planItemOf(ReportSources sources, String? id, Day day) {
    final item = sources.items.where((item) => item.id == id).firstOrNull;
    return item == null ? null : planItemOn(item, sources.changes, day);
  }

  String planItemName(ReportSources sources, String id, Day day) =>
      planItemOf(sources, id, day)?.name ?? reportsChangeUnknownItem;

  /// „от 25 на 50“; при начало или спиране само това, което е записано.
  String changeText(PlanChange change) =>
      switch ((_filled(change.before), _filled(change.after))) {
        (final before?, final after?) => reportsChangeFromTo(before, after),
        (null, final after?) => after,
        (final before?, null) => before,
        _ => '',
      };

  /// „силна, лява половина, сутрин“.
  String stateText(DayState? state) {
    if (state == null) return commonNoData;
    if (state.grade == StateGrade.none) {
      return stateGrade(state.grade).toLowerCase();
    }
    return [
      stateGrade(state.grade).toLowerCase(),
      if (state.parts.isNotEmpty) bodyParts(state.parts),
      if (state.dayParts.length == DayPart.values.length)
        enumDayPartAll.toLowerCase()
      else
        for (final part in DayPart.values)
          if (state.dayParts.contains(part)) dayPart(part).toLowerCase(),
    ].join(', ');
  }

  /// Състоянието за деня; при различни отговори на двамата са и двата.
  String stateOn(DiaryIndex index, Day day, StateKind kind) =>
      answersOf(index.statesOn(day, kind), (state) => stateText(state)) ??
      commonNoData;

  /// Отговорът на [records]: „8 ч“, а при различни този на всеки: „Мама – 8 ч /
  /// Татко – 6,5 ч“. Първи е този, който влиза в броя: [counted] или
  /// най-новият.
  String? answersOf<T extends DiaryRecord>(
    List<T> records,
    String? Function(T record) read, {
    String? counted,
  }) {
    final given = distinctAnswers(records, read, counted: counted);
    if (given.length < 2) return given.firstOrNull?.text;
    return [
      joinAnswers(given),
      // Без имена двата отговора биха изглеждали като един.
      if (given.any((answer) => answer.who.isEmpty))
        '($reportsAnsweredDiffers)',
    ].join(' ');
  }

  /// Отговорът за пристъпите през деня. Първи е общият: „може да съм пропуснал“
  /// се брои и когато е по-старият.
  String? statusOn(DiaryIndex index, Day day) => answersOf(
    index.entriesOn(day),
    statusText,
    counted: switch (index.entryOn(day)) {
      final entry? => statusText(entry),
      null => null,
    },
  );

  String? statusText(DayEntry entry) => switch (entry.episodeStatus) {
    final status? => episodeDayStatus(status),
    null => null,
  };

  /// „ (отбелязано от двама)“ или празно.
  String markNote(IntakeMark? mark) => switch (mark) {
    null => '',
    _ when mark.differs => ' ($reportsMarkedDiffers)',
    _ when mark.detailsDiffer => ' ($reportsMarkedDetails)',
    _ when mark.byTwo => ' ($reportsMarkedByTwo)',
    _ => '',
  };

  /// Как са броени сериите и свързаните записи; празно, ако няма такива.
  List<String> countingNotes(PeriodSummary summary) => [
    if (summary.series.records > 0)
      reportsSeries(summary.series.records, summary.series.episodes),
    if (summary.inParts > 0) reportsInParts(summary.inParts),
    if (summary.mixedTypes > 0) reportsMixedTypes(summary.mixedTypes),
  ];

  String durationBand(DurationBand value) => switch (value) {
    DurationBand.upTo1h => reportsBandUpTo1,
    DurationBand.upTo6h => reportsBandUpTo6,
    DurationBand.upTo12h => reportsBandUpTo12,
    DurationBand.upTo24h => reportsBandUpTo24,
    DurationBand.over24h => reportsBandOver24,
  };

  String affectedSide(AffectedSide value) => switch (value) {
    AffectedSide.left => bodyLeftSide,
    AffectedSide.right => bodyRightSide,
    AffectedSide.both => bodyBothSides,
    AffectedSide.unmarked => reportsSideUnmarked,
  };

  String outcome(FactorOutcome value) => switch (value) {
    FactorOutcome.episode => reportsOutcomeEpisode,
    FactorOutcome.weakness => reportsOutcomeWeakness,
    FactorOutcome.stiffness => reportsOutcomeStiffness,
  };

  String? _filled(String? text) =>
      text == null || text.trim().isEmpty ? null : text.trim();
}

extension ReportFormats on Formats {
  /// „1 ч“, „поне 1 ч“ или „около 1 ч“. Когато се знае само, че е имало
  /// пристъп, това не е „0 мин“.
  String reportTime(ReportTime time) =>
      time.atLeast && time.total == Duration.zero
      ? l10n.episodeDurationUnknown
      : _qualified(time, duration(time.total));

  /// „1,4“ часа, а под 0,1 ч минути, за да не пише „0,0“.
  String hoursOrMinutes(Duration time, {bool unit = false}) {
    if (time > Duration.zero && time < const Duration(minutes: 6)) {
      return duration(time);
    }
    final hours = time == Duration.zero ? '0' : decimalHours(time);
    return unit ? l10n.reportsDaySleepHours(hours) : hours;
  }

  /// „29.09–31.10.2026“ за тесни места.
  String shortRange(Day from, Day to) => [
    shortDate(from),
    if (from.year != to.year) '.${from.year}',
    '–${shortDate(to)}.${to.year}',
  ].join();

  /// „вторник, 22 декември“, а за друга година и тя.
  String dayTitle(Day day, Day today) => day.year == today.year
      ? weekdayDate(day)
      : '${weekdayDate(day)} ${day.year}';

  /// Същото в часове за големите числа: „поне 32,5 ч“.
  String reportHours(ReportTime time) =>
      time.atLeast && time.total == Duration.zero
      ? '>0'
      : _qualified(time, hoursOrMinutes(time.total, unit: true));

  String _qualified(ReportTime time, String text) {
    if (time.atLeast) return l10n.formatAtLeast(text);
    return time.approximate ? l10n.episodeAbout(text) : text;
  }

  /// Числото за календара: „1,4“, „≥1,4“ при поне, „~1,4“ при приблизителен
  /// час или „>0“ при неизвестен край.
  String cellHours(ReportTime time) {
    final hours = hoursOrMinutes(time.total);
    if (!time.atLeast) return time.approximate ? '~$hours' : hours;
    return time.total == Duration.zero ? '>0' : '≥$hours';
  }

  String period(List<Day> days) =>
      l10n.reportsPeriodRange(fullDate(days.first), fullDate(days.last));

  /// Записаното от „Подробности“ за [days]: проявите и през дните им до края.
  /// Без записан край проявата е само в първия си ден.
  List<Observation> observationsIn(ReportSources sources, List<Day> days) =>
      [
        for (final item in sources.observations)
          if (!item.isDeleted &&
              item.day <= days.last &&
              (item.endedOn ?? item.day) >= days.first)
            item,
      ]..sort((a, b) {
        final byDay = a.day.compareTo(b.day);
        if (byDay != 0) return byDay;
        return (a.time?.minutesOfDay ?? -1).compareTo(
          b.time?.minutesOfDay ?? -1,
        );
      });

  /// Проявите без записан край, започнали преди [day]: не се знае дали са
  /// били и тогава.
  List<Observation> openBefore(ReportSources sources, Day day) => [
    for (final item in sources.observations)
      if (!item.isDeleted &&
          item.kind == ObservationKind.symptom &&
          item.endedOn == null &&
          item.day < day)
        item,
  ]..sort((a, b) => a.day.compareTo(b.day));

  /// Един ден с думи: под графиката и за екранните четци.
  List<String> daySummary(ReportSources sources, Day day) {
    final index = sources.index;
    final missed = {
      for (final mark in index.marksOn(day))
        if (mark.intake.status == IntakeStatus.missed)
          l10n.planItemName(sources, mark.intake.planItemId, day) +
              l10n.markNote(mark),
    };
    final started = episodesStartedOn(index.episodesNear(day), day);
    final others = {
      for (final episode in started)
        if (!EpisodeFilter.plegia.matches(episode.type) &&
            !EpisodeFilter.dystonia.matches(episode.type))
          l10n.episodeKind(episode),
    };
    String hours(EpisodeFilter filter) =>
        reportTime(index.reportTime(day, filter));
    final factors = index.factorsOn(day);
    return [
      if (index.category(day) == DayCategory.noData)
        l10n.commonNoData
      else ...[
        if (index.category(day) == DayCategory.unclear)
          l10n.reportsLegendUnclear,
        '${l10n.enumEpisodePlegia}: ${hours(EpisodeFilter.plegia)}',
        '${l10n.enumEpisodeDystonia}: ${hours(EpisodeFilter.dystonia)}',
        ...others,
      ],
      for (final kind in StateKind.values)
        '${l10n.stateKind(kind)}: ${l10n.stateOn(index, day, kind)}',
      if (missed.isNotEmpty) '${l10n.enumIntakeMissed}: ${missed.join(', ')}',
      if (factors.isNotEmpty)
        '${l10n.reportsDayFactors}: '
            '${factors.map(l10n.factorCode).join('; ')}',
      for (final item in observationsIn(sources, [day]))
        l10n.observationTitle(item),
    ];
  }
}
