// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../enums.dart';
import '../models.dart';
import '../time.dart';
import 'day_data.dart';
import 'day_states.dart';
import 'episode_chain.dart';
import 'episode_time.dart';
import 'intakes.dart';

/// Правило 7: дължината на периода от двете страни на промяната.
const beforeAfterDays = 28;

/// Само бройки. Без проценти, разлики и извод.
typedef PeriodCounts = ({
  int days,
  int daysWithData,
  int daysWithEpisode,
  int episodes,
  int episodesWithAid,
  int missedIntakeDays,

  /// Знаменателят на [missedIntakeDays]: дните с отбелязан прием.
  int markedIntakeDays,
  int weaknessDays,
  int stiffnessDays,
  int illnessDays,
  int travelDays,
});

final class BeforeAfter {
  const BeforeAfter({required this.before, required this.after});

  final PeriodCounts before;
  final PeriodCounts after;

  /// По-къс период се изписва на екрана.
  bool get beforeIsShort => before.days < beforeAfterDays;
  bool get afterIsShort => after.days < beforeAfterDays;
}

/// Записите на едно дете, от които се смята.
typedef DiaryRecords = ({
  List<Episode> episodes,
  List<AidGiven> aid,
  List<DayEntry> entries,
  List<DayState> states,
  List<Exposure> exposures,
  List<Intake> intakes,
});

/// Първият ден с какъвто и да е запис: преди него дневник още не е воден.
Day? firstRecordedDay(DiaryRecords records) {
  Day? first;
  void consider(Day day) {
    if (first == null || day < first!) first = day;
  }

  for (final e in records.episodes) {
    if (!e.isDeleted) consider(e.start.day);
  }
  for (final e in records.entries) {
    if (!e.isDeleted) consider(e.day);
  }
  for (final s in records.states) {
    if (!s.isDeleted) consider(s.day);
  }
  for (final x in records.exposures) {
    if (!x.isDeleted) consider(x.day);
  }
  for (final i in records.intakes) {
    if (!i.isDeleted) consider(i.day);
  }
  return first;
}

/// До [beforeAfterDays] дни преди [changedOn] и толкова от него нататък.
/// Днешният ден не влиза, защото още не е приключил.
BeforeAfter countBeforeAfter(
  Day changedOn, {
  required DiaryRecords records,
  required RuleContext context,
}) {
  final first = firstRecordedDay(records) ?? changedOn;
  final yesterday = context.today.addDays(-1);
  final earliest = changedOn.addDays(-beforeAfterDays);
  final latest = changedOn.addDays(beforeAfterDays - 1);
  final dayBefore = changedOn.addDays(-1);
  return BeforeAfter(
    before: _countPeriod(
      daysBetween(
        first > earliest ? first : earliest,
        dayBefore < yesterday ? dayBefore : yesterday,
      ),
      records,
      context,
    ),
    after: _countPeriod(
      daysBetween(changedOn, latest < yesterday ? latest : yesterday),
      records,
      context,
    ),
  );
}

PeriodCounts _countPeriod(
  List<Day> days,
  DiaryRecords records,
  RuleContext context,
) {
  final counts = countDays(
    days,
    episodes: records.episodes,
    entries: records.entries,
    context: context,
  );
  final wanted = days.toSet();
  // Свързаните части са един пристъп, в деня на първата.
  final started = [
    for (final chain in episodeChains(records.episodes))
      if (wanted.contains(chain.first.start.day)) chain,
  ];
  final aided = {
    for (final aid in records.aid)
      if (!aid.isDeleted) aid.episodeId,
  };
  final helped = started.where(
    (chain) => chain.any((part) => aided.contains(part.id)),
  );
  int withState(StateKind kind) => countStates(
    days,
    kind,
    states: records.states,
    episodes: records.episodes,
    entries: records.entries,
    context: context,
  ).daysWithState;
  int withFactor(Factor factor) => {
    for (final exposure in records.exposures)
      if (!exposure.isDeleted &&
          exposure.factor == factor.name &&
          wanted.contains(exposure.day))
        exposure.day,
  }.length;
  final intakes = countMissedDays(records.intakes, days);
  return (
    days: counts.days,
    daysWithData: counts.withData,
    daysWithEpisode: counts.withEpisode,
    episodes: started.length,
    episodesWithAid: helped.length,
    missedIntakeDays: intakes.missed,
    markedIntakeDays: intakes.marked,
    weaknessDays: withState(StateKind.weakness),
    stiffnessDays: withState(StateKind.stiffness),
    illnessDays: withFactor(Factor.illness),
    travelDays: withFactor(Factor.travel),
  );
}
