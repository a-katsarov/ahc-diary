// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../enums.dart';
import '../models.dart';
import '../time.dart';
import 'episode_end.dart';

/// Спрямо коя зона и кой момент се смята.
final class RuleContext {
  RuleContext({required this.zone, required DateTime now}) : now = now.toUtc();

  final DayZone zone;
  final DateTime now;

  Day get today => zone.dayOf(now);
}

/// Правило 2: смесеният пристъп се брои и за плегия, и за дистония.
enum EpisodeFilter {
  all,
  plegia,
  dystonia,
  seizure;

  bool matches(EpisodeType type) => switch (this) {
    all => true,
    plegia => type == EpisodeType.plegia || type == EpisodeType.mixed,
    dystonia => type == EpisodeType.dystonia || type == EpisodeType.mixed,
    seizure => type == EpisodeType.seizure,
  };
}

/// Правило 5: [atLeast] значи „поне толкова“: пристъп още тече или не се
/// знае кога е свършил.
typedef EpisodeTime = ({Duration total, bool atLeast});

/// Отрязък от пристъп в рамките на един ден, за графиките.
typedef EpisodeSlice = ({Episode episode, Duration from, Duration to});

/// Продължителност на един пристъп; отвореният се брои до момента.
EpisodeTime episodeDuration(Episode episode, RuleContext context) {
  final span = _spanOf(episode, context);
  return (
    total: span.end.difference(span.start),
    atLeast: episode.isOpen || episode.isEndUnknown,
  );
}

/// Началото или краят не са точни. Часовете се смятат по записаното, но до
/// тях се казва, че са приблизителни.
bool hasApproximateTime(Episode episode) =>
    episode.startPrecision != StartPrecision.seen ||
    episode.endPrecision == EndPrecision.approximate ||
    episode.endPrecision == EndPrecision.unknown;

/// Дали в часовете за тези дни влиза пристъп с приблизително време.
/// Подават се същите пристъпи и филтър като на [timeInEpisodesOver].
bool timeIsApproximate(
  Iterable<Episode> episodes,
  Iterable<Day> days,
  RuleContext context, {
  EpisodeFilter filter = EpisodeFilter.all,
}) {
  final uncertain = [
    for (final e in episodes)
      if (!e.isDeleted && filter.matches(e.type) && hasApproximateTime(e)) e,
  ];
  return uncertain.isNotEmpty &&
      days.any((day) => uncertain.any((e) => touchesDay(e, day, context)));
}

/// Правило 1: часове в пристъп за деня. Интервалите се обединяват и се режат
/// по местната полунощ, затова застъпените минути се броят веднъж.
EpisodeTime timeInEpisodes(
  Iterable<Episode> episodes,
  Day day,
  RuleContext context, {
  EpisodeFilter filter = EpisodeFilter.all,
}) {
  final dayStart = context.zone.startOf(day);
  final dayEnd = context.zone.startOf(day.addDays(1));
  final pieces = <({DateTime start, DateTime end})>[];
  var atLeast = false;
  for (final episode in episodes) {
    if (episode.isDeleted || !filter.matches(episode.type)) continue;
    if (!touchesDay(episode, day, context)) continue;
    final span = _spanOf(episode, context);
    final lowerBound = episode.isOpen || episode.isEndUnknown;
    if (lowerBound && span.end.isBefore(dayEnd)) atLeast = true;
    final start = span.start.isBefore(dayStart) ? dayStart : span.start;
    final end = span.end.isAfter(dayEnd) ? dayEnd : span.end;
    if (end.isAfter(start)) pieces.add((start: start, end: end));
  }
  pieces.sort((a, b) => a.start.compareTo(b.start));
  var total = Duration.zero;
  DateTime? covered;
  for (final piece in pieces) {
    final from = covered != null && covered.isAfter(piece.start)
        ? covered
        : piece.start;
    if (piece.end.isAfter(from)) {
      total += piece.end.difference(from);
      covered = piece.end;
    }
  }
  return (total: total, atLeast: atLeast);
}

/// Сборът за няколко дни.
EpisodeTime timeInEpisodesOver(
  Iterable<Episode> episodes,
  Iterable<Day> days,
  RuleContext context, {
  EpisodeFilter filter = EpisodeFilter.all,
}) {
  var total = Duration.zero;
  var atLeast = false;
  for (final day in days) {
    final time = timeInEpisodes(episodes, day, context, filter: filter);
    total += time.total;
    atLeast = atLeast || time.atLeast;
  }
  return (total: total, atLeast: atLeast);
}

/// Правило 3: пристъпът принадлежи на деня, в който е започнал по часовника
/// на мястото, където е записан.
List<Episode> episodesStartedOn(Iterable<Episode> episodes, Day day) =>
    episodes.where((e) => !e.isDeleted && e.start.day == day).toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

/// Пристъпите, които засягат деня, включително започналите по-рано.
List<Episode> episodesTouching(
  Iterable<Episode> episodes,
  Day day,
  RuleContext context,
) =>
    episodes.where((e) => !e.isDeleted && touchesDay(e, day, context)).toList()
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

/// Дали пристъпът засяга деня. Край точно в полунощ не засяга новия ден.
bool touchesDay(Episode episode, Day day, RuleContext context) {
  if (episode.start.day == day) return true;
  final span = _spanOf(episode, context);
  return span.start.isBefore(context.zone.startOf(day.addDays(1))) &&
      span.end.isAfter(context.zone.startOf(day));
}

/// Къде в деня са пристъпите, като време от местната полунощ.
List<EpisodeSlice> slicesOf(
  Iterable<Episode> episodes,
  Day day,
  RuleContext context,
) {
  final dayStart = context.zone.startOf(day);
  final length = lengthOfDay(day, context.zone);
  Duration clip(DateTime moment) {
    final offset = moment.difference(dayStart);
    if (offset.isNegative) return Duration.zero;
    return offset > length ? length : offset;
  }

  return [
    for (final episode in episodesTouching(episodes, day, context))
      if (_spanOf(episode, context) case final span)
        (episode: episode, from: clip(span.start), to: clip(span.end)),
  ];
}

/// 23, 24 или 25 часа според смяната на времето.
Duration lengthOfDay(Day day, DayZone zone) =>
    zone.startOf(day.addDays(1)).difference(zone.startOf(day));

/// Начало и край в зоната на справката. Пристъп, записан в друга зона, се
/// мести така, че часът му да остане този, който родителят е видял.
({DateTime start, DateTime end}) _spanOf(Episode episode, RuleContext context) {
  // Отвореният се смята по истинското време до сега; преместен в друга зона
  // той би свършвал в бъдещето или преди да е започнал.
  if (episode.isOpen) {
    final start = episode.startedAt.toUtc();
    final now = context.now;
    return (start: start, end: now.isBefore(start) ? start : now);
  }
  final shift = Duration(
    minutes: episode.startedAtOffset - context.zone.offsetAt(episode.startedAt),
  );
  final start = episode.startedAt.toUtc();
  final end = episode.endedAt!.toUtc();
  // Край преди началото е грешен запис: броим го за нула минути.
  final safeEnd = end.isBefore(start) ? start : end;
  return (start: start.add(shift), end: safeEnd.add(shift));
}
