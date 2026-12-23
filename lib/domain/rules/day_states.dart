// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../enums.dart';
import '../models.dart';
import '../time.dart';
import 'day_data.dart';
import 'episode_time.dart';

/// Правило 6: дневното състояние има собствен знаменател, [answeredDays].
typedef StateCounts = ({
  int answeredDays,
  int daysWithState,

  /// От [daysWithState]: дни, в които изрично не е имало пристъп.
  int withoutEpisode,
});

/// Състоянието за деня или `null`, ако родителят не е отговорил.
DayState? stateFor(Iterable<DayState> states, Day day, StateKind kind) =>
    latestRecord(states.where((s) => s.day == day && s.kind == kind));

/// Дали двамата родители са отговорили различно за състоянието в деня.
/// Показва се по-новият отговор, но с бележка.
bool statesDiffer(Iterable<DayState> states, Day day, StateKind kind) {
  final live = states
      .where((s) => !s.isDeleted && s.day == day && s.kind == kind)
      .toList();
  bool same<T>(Set<T> a, Set<T> b) => a.length == b.length && a.containsAll(b);
  return live.any(
    (s) =>
        s.grade != live.first.grade ||
        !same(s.parts, live.first.parts) ||
        !same(s.dayParts, live.first.dayParts),
  );
}

StateCounts countStates(
  Iterable<Day> days,
  StateKind kind, {
  required Iterable<DayState> states,
  required Iterable<Episode> episodes,
  required Iterable<DayEntry> entries,
  required RuleContext context,
}) {
  var answered = 0, withState = 0, withoutEpisode = 0;
  for (final day in days) {
    final state = stateFor(states, day, kind);
    if (state == null) continue;
    answered++;
    if (state.grade == StateGrade.none) continue;
    withState++;
    final category = dayCategory(
      day,
      episodes: episodes,
      entries: entries,
      context: context,
    );
    if (category == DayCategory.withoutEpisode) withoutEpisode++;
  }
  return (
    answeredDays: answered,
    daysWithState: withState,
    withoutEpisode: withoutEpisode,
  );
}
