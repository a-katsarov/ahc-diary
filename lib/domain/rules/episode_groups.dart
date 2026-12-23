// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../enums.dart';
import '../models.dart';
import '../time.dart';
import 'episode_chain.dart';
import 'episode_end.dart';
import 'episode_time.dart';

// Бройките за отчета. Само броят; не оценяват.

/// До толкова след края на предишния пристъп е „скоро след него“.
const recurrenceGap = Duration(hours: 2);

/// [within] от [known]: започнали до [recurrenceGap] след края на предишния.
/// [known] са тези, за които краят на предишния се знае. Първият пристъп в
/// дневника няма предишен и не е никъде.
typedef RecurrenceCounts = ({
  int within,
  int known,

  /// Започнали, докато друг още е траел.
  int overlapping,

  /// Не се знае кога е свършил предишният.
  int unknownEnd,

  /// Части на вече започнал пристъп според родителя: не са нов пристъп.
  int continued,
});

/// За пристъпите, започнали в [days]. [episodes] са всички, защото предишният
/// може да е преди периода.
RecurrenceCounts countRecurrences(
  Iterable<Episode> episodes,
  Iterable<Day> days,
) {
  final wanted = days.toSet();
  final sorted = episodes.where((e) => !e.isDeleted).toList()
    ..sort((a, b) {
      final byStart = a.startedAt.compareTo(b.startedAt);
      return byStart != 0 ? byStart : a.id.compareTo(b.id);
    });
  // Продължението не е нов пристъп, но краят му важи за следващия.
  final counted = {for (final e in countedEpisodes(sorted)) e.id};
  var within = 0, known = 0, overlapping = 0, unknownEnd = 0, continued = 0;
  Episode? previous;
  DateTime? latestEnd;
  var running = false;
  for (final episode in sorted) {
    if (previous != null && wanted.contains(episode.start.day)) {
      final start = episode.startedAt;
      if (!counted.contains(episode.id)) {
        continued++;
      } else if (running || (latestEnd != null && latestEnd.isAfter(start))) {
        overlapping++;
      } else if (previous.isEndUnknown) {
        unknownEnd++;
      } else {
        known++;
        if (start.difference(latestEnd!) <= recurrenceGap) within++;
      }
    }
    previous = episode;
    if (episode.isOpen) {
      running = true;
    } else if (!episode.isEndUnknown) {
      final end = episode.endedAt!;
      if (latestEnd == null || end.isAfter(latestEnd)) latestEnd = end;
    }
  }
  return (
    within: within,
    known: known,
    overlapping: overlapping,
    unknownEnd: unknownEnd,
    continued: continued,
  );
}

/// Границите от клиничните описания: 1, 6, 12 и 24 часа. Точно на границата е
/// в долната група.
enum DurationBand {
  upTo1h(Duration(hours: 1)),
  upTo6h(Duration(hours: 6)),
  upTo12h(Duration(hours: 12)),
  upTo24h(Duration(hours: 24)),
  over24h(null);

  const DurationBand(this.limit);

  final Duration? limit;

  static DurationBand of(Duration duration) => values.firstWhere(
    (band) => band.limit == null || duration <= band.limit!,
  );
}

/// Сборът на [bands], [open] и [unknownEnd] е броят на пристъпите: за
/// последните две продължителността не се знае.
typedef DurationCounts = ({
  Map<DurationBand, int> bands,
  int open,
  int unknownEnd,
});

/// [chains] са пристъпите с частите си от `episodeChains`. Продължителността е
/// сборът на частите.
DurationCounts countDurations(
  Iterable<List<Episode>> chains,
  RuleContext context,
) {
  final bands = {for (final band in DurationBand.values) band: 0};
  var open = 0, unknownEnd = 0;
  for (final chain in chains) {
    if (chain.any((part) => part.isOpen)) {
      open++;
    } else if (chain.any((part) => part.isEndUnknown)) {
      unknownEnd++;
    } else {
      final band = DurationBand.of(chainDuration(chain, context).total);
      bands[band] = bands[band]! + 1;
    }
  }
  return (bands: bands, open: open, unknownEnd: unknownEnd);
}

/// Засегната страна според ръцете и краката.
enum AffectedSide {
  left,
  right,
  both,

  /// Не е отбелязана: няма части или са само лицето и тялото.
  unmarked;

  static AffectedSide of(Set<BodyPart> parts) {
    final onLeft = parts.any(BodySide.left.limbs.contains);
    final onRight = parts.any(BodySide.right.limbs.contains);
    if (onLeft && onRight) return both;
    if (onLeft) return left;
    return onRight ? right : unmarked;
  }
}

/// Част от пристъп, през която са били засегнати едни и същи места.
typedef PartsSpan = ({DateTime from, Set<BodyPart> parts});

/// Какво се знае за една страна: колко пристъпа и колко часа. [approximate] е
/// при начало или край, които не са видени точно.
typedef SideTime = ({int episodes, EpisodeTime time, bool approximate});

/// Часовете плегия и дистония по страна. Смяната на страната дели пристъпа,
/// затова той може да е в два реда. Застъпените минути на една страна се броят
/// веднъж, а часовете са само тези през [days].
Map<AffectedSide, SideTime> countSides(
  Iterable<Episode> episodes,
  Iterable<Day> days,
  RuleContext context, {
  required List<PartsSpan> Function(Episode episode) spansOf,
}) {
  // Частите на един пристъп се броят като един.
  final firstPart = {
    for (final chain in episodeChains(episodes))
      for (final part in chain) part.id: chain.first.id,
  };
  final pieces = {for (final side in AffectedSide.values) side: <Episode>[]};
  for (final episode in episodes) {
    if (episode.isDeleted) continue;
    if (!EpisodeFilter.plegia.matches(episode.type) &&
        !EpisodeFilter.dystonia.matches(episode.type)) {
      continue;
    }
    final spans = spansOf(episode);
    for (final (index, span) in spans.indexed) {
      final last = index == spans.length - 1;
      pieces[AffectedSide.of(span.parts)]!.add(
        _piece(
          episode,
          context.zone,
          id: firstPart[episode.id]!,
          from: index == 0 ? episode.startedAt : span.from,
          to: last ? episode.endedAt : spans[index + 1].from,
          first: index == 0,
          last: last,
        ),
      );
    }
  }
  return {
    for (final MapEntry(key: side, value: list) in pieces.entries)
      side: _sideTime(list, days, context),
  };
}

/// Ден по ден само с отрязъците около него: при години записи целият списък
/// за всеки ден е бавен.
SideTime _sideTime(
  List<Episode> pieces,
  Iterable<Day> days,
  RuleContext context,
) {
  final ids = <String>{};
  var total = Duration.zero;
  var atLeast = false;
  var approximate = false;
  for (final day in days) {
    final touching = [
      for (final piece in pieces)
        if (piece.start.day <= day && touchesDay(piece, day, context)) piece,
    ];
    if (touching.isEmpty) continue;
    ids.addAll(touching.map((piece) => piece.id));
    final time = timeInEpisodes(touching, day, context);
    total += time.total;
    atLeast = atLeast || time.atLeast;
    approximate = approximate || touching.any(hasApproximateTime);
  }
  return (
    episodes: ids.length,
    time: (total: total, atLeast: atLeast),
    approximate: approximate,
  );
}

/// Отрязък от [episode], за да го смятат същите правила за часовете.
/// Отместването е по часа на самия отрязък: през пристъпа часовникът може да е
/// преместен, а то решава в кой ден започва.
Episode _piece(
  Episode episode,
  DayZone zone, {
  required String id,
  required DateTime from,
  required DateTime? to,
  required bool first,
  required bool last,
}) => Episode(
  id: id,
  childId: episode.childId,
  createdAt: episode.createdAt,
  updatedAt: episode.updatedAt,
  revision: episode.revision,
  deviceId: episode.deviceId,
  startedAt: from,
  startedAtOffset: first ? episode.startedAtOffset : zone.offsetAt(from),
  // Смяната на страната е отбелязана в мига си.
  startPrecision: first ? episode.startPrecision : StartPrecision.seen,
  endedAt: to,
  endedAtOffset: switch (to) {
    null => null,
    final to => last ? episode.endedAtOffset : zone.offsetAt(to),
  },
  endPrecision: last ? episode.endPrecision : EndPrecision.exact,
  type: episode.type,
);
