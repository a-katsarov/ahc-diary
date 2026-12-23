// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../enums.dart';
import '../models.dart';
import '../time.dart';
import 'day_data.dart';
import 'day_states.dart';
import 'episode_time.dart';

/// Правило 8: фактор се показва при поне толкова дни с него.
const minFactorDays = 5;

/// Какво се търси в дните с и без фактора.
enum FactorOutcome { episode, weakness, stiffness }

/// „Пристъп в [withHits] от [withDays] дни“ и същото за останалите дни.
/// Това не показва причина.
typedef FactorCounts = ({
  String factor,
  int withDays,
  int withHits,
  int withoutDays,
  int withoutHits,
});

/// Факторите с поне [minFactorDays] попълнени дни. За пристъп попълнен е ден
/// с данни, а за слабост и скованост е ден, в който е отговорено за тях.
List<FactorCounts> countFactors(
  Iterable<Day> days, {
  required Iterable<Exposure> exposures,
  required Iterable<Episode> episodes,
  required Iterable<DayEntry> entries,
  required Iterable<DayState> states,
  required RuleContext context,
  FactorOutcome outcome = FactorOutcome.episode,
}) {
  final hits = <Day, bool>{};
  for (final day in days) {
    final hit = _outcomeOn(day, outcome, episodes, entries, states, context);
    if (hit != null) hits[day] = hit;
  }
  final daysByFactor = <String, Set<Day>>{};
  for (final exposure in exposures) {
    if (exposure.isDeleted || !hits.containsKey(exposure.day)) continue;
    daysByFactor.putIfAbsent(exposure.factor, () => {}).add(exposure.day);
  }
  final allHits = hits.values.where((hit) => hit).length;
  return [
    for (final MapEntry(key: factor, value: withFactor) in daysByFactor.entries)
      if (withFactor.length >= minFactorDays)
        if (withFactor.where((day) => hits[day]!).length case final withHits)
          (
            factor: factor,
            withDays: withFactor.length,
            withHits: withHits,
            withoutDays: hits.length - withFactor.length,
            withoutHits: allHits - withHits,
          ),
  ];
}

/// `null` значи, че денят не е попълнен за това и не се брои.
bool? _outcomeOn(
  Day day,
  FactorOutcome outcome,
  Iterable<Episode> episodes,
  Iterable<DayEntry> entries,
  Iterable<DayState> states,
  RuleContext context,
) {
  if (outcome == FactorOutcome.episode) {
    final category = dayCategory(
      day,
      episodes: episodes,
      entries: entries,
      context: context,
    );
    return category.hasData ? category == DayCategory.withEpisode : null;
  }
  final kind = outcome == FactorOutcome.weakness
      ? StateKind.weakness
      : StateKind.stiffness;
  final state = stateFor(states, day, kind);
  return state == null ? null : state.grade != StateGrade.none;
}
