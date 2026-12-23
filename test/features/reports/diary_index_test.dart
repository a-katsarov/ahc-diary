// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui' show Locale;

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/reports/chart/diary_chart.dart';
import 'package:ahc_diary/features/reports/data/diary_index.dart';
import 'package:ahc_diary/features/reports/data/parts_course.dart';
import 'package:ahc_diary/features/reports/data/period_summary.dart';
import 'package:ahc_diary/features/reports/report_period.dart';
import 'package:ahc_diary/features/treatment/plan_periods.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/records.dart' as fake;
import 'sample_diary.dart';

DiaryRecords _records({
  List<dynamic> episodes = const [],
  List<dynamic> aid = const [],
}) => (
  episodes: episodes.cast(),
  aid: aid.cast(),
  entries: [],
  states: [],
  exposures: [],
  intakes: [],
);

void main() {
  test('подреденият по дни дневник дава същото като правилата върху целия', () {
    // 330 дни назад: през двете смени на часа.
    final diary = SampleDiary(days: 330, openEpisode: true);
    final index = DiaryIndex(diary.records, diary.context);
    final days = daysBetween(index.firstDay, index.today);
    final records = diary.records, context = diary.context;

    expect(
      index.counts(days),
      countDays(
        days,
        episodes: records.episodes,
        entries: records.entries,
        context: context,
      ),
    );
    expect(
      (index.timeOver(days).total, index.timeOver(days).atLeast),
      (
        timeInEpisodesOver(records.episodes, days, context).total,
        timeInEpisodesOver(records.episodes, days, context).atLeast,
      ),
    );
    for (final day in days) {
      for (final filter in EpisodeFilter.values) {
        expect(
          index.time(day, filter),
          timeInEpisodes(records.episodes, day, context, filter: filter),
          reason: '$day ${filter.name}',
        );
      }
    }
    for (final kind in StateKind.values) {
      expect(
        index.stateCounts(days, kind),
        countStates(
          days,
          kind,
          states: records.states,
          episodes: records.episodes,
          entries: records.entries,
          context: context,
        ),
      );
    }
    for (final outcome in FactorOutcome.values) {
      final all = countFactors(
        days,
        exposures: records.exposures,
        episodes: records.episodes,
        entries: records.entries,
        states: records.states,
        context: context,
        outcome: outcome,
      );
      expect(index.factors(days, outcome).toSet(), all.toSet());
    }
  });

  test('факторите са в постоянен ред, а не по резултат', () {
    expect(sortedFactors(['custom:я', 'noise', 'custom:а', 'water', 'noise']), [
      'water',
      'noise',
      'custom:а',
      'custom:я',
    ]);
  });

  test('бройките за периода са тези от „преди и след“', () {
    final diary = SampleDiary(days: 120);
    final index = DiaryIndex(diary.records, diary.context);
    final changedOn = index.today.addDays(-50);
    final after = countBeforeAfter(
      changedOn,
      records: diary.records,
      context: diary.context,
    ).after;
    final summary = PeriodSummary(
      index,
      daysBetween(changedOn, changedOn.addDays(27)),
    );
    expect(after.days, 28);
    expect(summary.counts.withData, after.daysWithData);
    expect(summary.counts.withEpisode, after.daysWithEpisode);
    expect(summary.episodes.length, after.episodes);
    expect(summary.episodesWithAid, after.episodesWithAid);
    expect(after.episodesWithAid, greaterThan(0));
  });

  test('видове: медиана, отворен пристъп и часове отпреди периода', () {
    final records = _records(
      episodes: [
        fake.episode(
          fake.at('2026-12-01', '10:00'),
          fake.at('2026-12-01', '10:20'),
        ),
        fake.episode(
          fake.at('2026-12-02', '10:00'),
          fake.at('2026-12-02', '11:00'),
        ),
        // Застъпва се с предишния: общото време не се удвоява.
        fake.episode(
          fake.at('2026-12-02', '10:30'),
          fake.at('2026-12-02', '11:30'),
        ),
        fake.episode(
          fake.at('2026-11-30', '23:00'),
          fake.at('2026-12-01', '02:00'),
          type: EpisodeType.dystonia,
        ),
        fake.episode(
          fake.at('2026-12-03', '10:00'),
          null,
          type: EpisodeType.unknown,
        ),
      ],
    );
    final index = DiaryIndex(
      records,
      RuleContext(zone: fake.zone, now: fake.at('2026-12-03', '12:00').utc),
    );
    final summary = PeriodSummary(
      index,
      daysBetween(Day(2026, 12, 1), Day(2026, 12, 3)),
    );
    expect(summary.byType, [
      (
        type: EpisodeType.plegia,
        count: 3,
        median: (
          total: const Duration(hours: 1),
          atLeast: false,
          approximate: false,
        ),
        total: (
          total: const Duration(minutes: 110),
          atLeast: false,
          approximate: false,
        ),
      ),
      (
        type: EpisodeType.dystonia,
        count: 0,
        median: null,
        total: (
          total: const Duration(hours: 2),
          atLeast: false,
          approximate: false,
        ),
      ),
      (
        type: EpisodeType.unknown,
        count: 1,
        median: (
          total: const Duration(hours: 2),
          atLeast: true,
          approximate: false,
        ),
        total: (
          total: const Duration(hours: 2),
          atLeast: true,
          approximate: false,
        ),
      ),
    ]);
    expect(summary.longest, (
      total: const Duration(hours: 2),
      atLeast: true,
      approximate: false,
    ));
    expect(summary.within30, (count: 1, total: 3));
  });

  test('помощ: медиана на минутите, без изтритите и без чуждия период', () {
    Episode started(String day) =>
        fake.episode(fake.at(day, '10:00'), fake.at(day, '12:00'));
    final first = started('2026-12-01'), second = started('2026-12-02');
    final outside = started('2026-11-20');
    AidGiven given(Episode episode, String day, String time, {bool? deleted}) =>
        fake.aid(
          episode.id,
          given: fake.at(day, time),
          deleted: deleted ?? false,
        );
    final index = DiaryIndex(
      _records(
        episodes: [first, second, outside],
        aid: [
          given(first, '2026-12-01', '10:10'),
          given(first, '2026-12-01', '10:20'),
          given(second, '2026-12-02', '11:00'),
          given(second, '2026-12-02', '10:01', deleted: true),
          given(outside, '2026-11-20', '10:01'),
        ],
      ),
      RuleContext(zone: fake.zone, now: fake.at('2026-12-03', '12:00').utc),
    );
    final summary = PeriodSummary(
      index,
      daysBetween(Day(2026, 12, 1), Day(2026, 12, 2)),
    );
    expect(summary.episodesWithAid, 2);
    // 10, 20 и 60 минути.
    expect(summary.aidByName((_) => 'помощ'), [
      (
        name: 'помощ',
        times: 3,
        medianDelay: (
          total: const Duration(minutes: 20),
          atLeast: false,
          approximate: false,
        ),
      ),
    ]);
  });

  test('готовите периоди свършват вчера и не са преди първия запис', () {
    final long = SampleDiary(days: 800);
    final index = DiaryIndex(long.records, long.context);
    expect(ReportPeriod.weeks4.days(index).length, 28);
    expect(ReportPeriod.weeks12.days(index).length, 84);
    expect(ReportPeriod.months6.days(index).first, Day(2026, 6, 22));
    expect(ReportPeriod.year.days(index).first, Day(2025, 12, 22));
    expect(ReportPeriod.year.days(index).last, Day(2026, 12, 21));

    final empty = SampleDiary(days: 0);
    expect(
      ReportPeriod.weeks12.days(DiaryIndex(empty.records, empty.context)),
      [Day(2026, 12, 22)],
    );
  });

  test('номерата на промените съвпадат със списъка', () {
    final diary = SampleDiary(days: 84, changes: 3);
    final days = daysBetween(Day(2026, 9, 29), Day(2026, 12, 21));
    final changes = changesIn(diary.planChanges, days);
    expect(changes, hasLength(3));
    expect(chartMarkers(changes, days).map((m) => m.label), ['1', '2', '3']);
    // Две промени в един ден са под един знак.
    expect(
      chartMarkers([
        changes[0],
        changes[0],
        changes[2],
      ], days).map((m) => m.label),
      ['1–2', '3'],
    );
  });

  test('пет години записи: смята се бързо', () {
    final diary = SampleDiary(days: 5 * 365);
    expect(diary.episodes.length, greaterThan(800));
    final watch = Stopwatch()..start();
    final sources = diary.sources;
    final index = sources.index;
    final days = daysBetween(index.firstDay, index.today);
    PeriodSummary(index, days)
      ..states
      ..recurrences
      ..durations
      ..byType;
    countSides(
      diary.episodes,
      days,
      diary.context,
      spansOf: (e) => partsCourse(e, diary.parts[e.id]!, const []),
    );
    final l10n = lookupAppLocalizations(const Locale('bg'));
    for (final item in diary.items) {
      planDoses(
        l10n,
        item,
        changes: diary.planChanges,
        intakes: diary.intakes,
        days: days,
      );
    }
    for (final day in days) {
      ChartDay.of(sources, day);
    }
    index.factors(ReportPeriod.year.days(index), FactorOutcome.episode);
    countBeforeAfter(
      diary.planChanges[1].changedOn,
      records: diary.records,
      context: diary.context,
    );
    // ignore: avoid_print
    print('пет години: ${watch.elapsedMilliseconds} ms');
    // Широка граница: тестът лови квадратично забавяне, не бавна машина.
    expect(watch.elapsed, lessThan(const Duration(seconds: 6)));
  });
}
