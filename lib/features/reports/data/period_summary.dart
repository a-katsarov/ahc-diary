// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../../domain/enums.dart';
import '../../../domain/models.dart';
import '../../../domain/rules/rules.dart';
import '../../../domain/time.dart';
import 'diary_index.dart';

typedef TypeSummary = ({
  EpisodeType type,
  int count,

  /// `null`, когато няма пристъп с известен край: започнал е преди периода
  /// или не се знае кога е свършил.
  ReportTime? median,
  ReportTime total,
});

typedef AidSummary = ({String name, int times, ReportTime medianDelay});

typedef StateSummary = ({StateKind kind, StateCounts counts});

/// Числата за един период: календарът, екранът с отчета и PDF файлът ги
/// взимат оттук, за да са еднакви.
class PeriodSummary {
  PeriodSummary(this.index, this.days)
    : counts = index.counts(days),
      chains = index.chainsIn(days),
      time = index.timeOver(days);

  final DiaryIndex index;
  final List<Day> days;
  final DayCounts counts;

  /// Започналите в периода, с частите си: това, което родителят е свързал като
  /// един пристъп, се брои веднъж.
  final List<List<Episode>> chains;

  /// Първите им части, по една за пристъп.
  late final List<Episode> episodes = [for (final chain in chains) chain.first];

  bool _isKnown(List<Episode> chain) =>
      !chain.any((part) => part.isOpen || part.isEndUnknown);
  final ReportTime time;

  /// Попълнени дни без записан пристъп, за които не е казано „нямаше“.
  late final int unclearDays = index.unclearDays(days);

  late final ReportTime? longest = _longest();

  late final List<AidGiven> aid = () {
    final started = {
      for (final chain in chains)
        for (final part in chain) part.id,
    };
    return [
      for (final given in index.records.aid)
        if (!given.isDeleted && started.contains(given.episodeId)) given,
    ];
  }();

  late final int episodesWithAid = () {
    final aided = {for (final given in aid) given.episodeId};
    return chains
        .where((chain) => chain.any((part) => aided.contains(part.id)))
        .length;
  }();

  /// Знаменателят са свършилите с известен край: за другите не се знае.
  ({int count, int total}) get within30 {
    final ended = chains.where(_isKnown);
    return (
      count: ended
          .where(
            (chain) =>
                chainDuration(chain, index.context).total <=
                const Duration(minutes: 30),
          )
          .length,
      total: ended.length,
    );
  }

  /// Свършили, но не се знае кога. Не влизат в медианата и „до 30 мин“.
  int get endUnknown =>
      chains.where((chain) => chain.any((part) => part.isEndUnknown)).length;

  /// С приблизително начало или край; неизвестният край се брои отделно.
  int get approximateTimes => chains
      .where(
        (chain) => chain.any(
          (e) =>
              e.startPrecision != StartPrecision.seen ||
              e.endPrecision == EndPrecision.approximate,
        ),
      )
      .length;

  /// Серии от кратки пристъпи: всяка е един запис и един пристъп в бройките,
  /// а приблизителният брой в нея се казва отделно.
  ({int records, int episodes}) get series {
    final counts = [
      for (final chain in chains)
        for (final part in chain) ?part.approximateCount,
    ];
    return (
      records: counts.length,
      episodes: counts.fold(0, (sum, count) => sum + count),
    );
  }

  /// Пристъпи, записани на части, които родителят е свързал.
  int get inParts => chains.where((chain) => chain.length > 1).length;

  /// Свързани записи от различен вид: броят се при вида на първата част, а
  /// часовете на всяка са при нейния.
  int get mixedTypes => chains
      .where((chain) => {for (final part in chain) part.type}.length > 1)
      .length;

  /// Имената, които родителят е дал на „Друго“, с броя им, по азбучен ред.
  Map<String, int> get ownTypes {
    final counts = <String, int>{};
    for (final episode in episodes) {
      final name = episode.ownType?.trim() ?? '';
      if (episode.type != EpisodeType.other || name.isEmpty) continue;
      counts.update(name, (count) => count + 1, ifAbsent: () => 1);
    }
    return {
      for (final name in counts.keys.toList()..sort()) name: counts[name]!,
    };
  }

  late final RecurrenceCounts recurrences = countRecurrences(
    index.records.episodes,
    days,
  );

  late final DurationCounts durations = countDurations(chains, index.context);

  List<StateSummary> get states => [
    for (final kind in StateKind.values)
      (kind: kind, counts: index.stateCounts(days, kind)),
  ];

  List<TypeSummary> get byType {
    final result = <TypeSummary>[];
    for (final type in EpisodeType.values) {
      final started = chains.where((c) => c.first.type == type).toList();
      final total = index.timeOver(days, type: type);
      if (started.isEmpty && total.total == Duration.zero && !total.atLeast) {
        continue;
      }
      result.add((
        type: type,
        count: started.length,
        median: _medianDuration(started),
        total: total,
      ));
    }
    return result;
  }

  /// Двустранен е пристъпът, в който поне за малко са засегнати двете страни
  /// наведнъж; преминаването от едната на другата не е. Знаменателят са
  /// пристъпите с отбелязана ръка или крак.
  ({int count, int total}) bilateral(
    List<PartsSpan> Function(Episode episode) spansOf,
  ) {
    final known = [
      for (final chain in chains)
        {
          for (final part in chain)
            for (final span in spansOf(part)) AffectedSide.of(span.parts),
        }..remove(AffectedSide.unmarked),
    ].where((sides) => sides.isNotEmpty);
    return (
      count: known.where((sides) => sides.contains(AffectedSide.both)).length,
      total: known.length,
    );
  }

  /// Помощта по име; [nameOf] дава името на продукта от плана.
  List<AidSummary> aidByName(String Function(AidGiven) nameOf) {
    // От началото на частта, в която е дадена: сънят преди нея не е чакане.
    final byId = {
      for (final chain in chains)
        for (final part in chain) part.id: part,
    };
    final delays = <String, List<Duration>>{};
    final uncertain = <String>{};
    for (final given in aid) {
      final episode = byId[given.episodeId]!;
      final name = nameOf(given);
      final delay = given.givenAt.difference(episode.startedAt);
      if (episode.startPrecision != StartPrecision.seen) uncertain.add(name);
      (delays[name] ??= []).add(delay.isNegative ? Duration.zero : delay);
    }
    final names = delays.keys.toList()..sort();
    return [
      for (final name in names)
        (
          name: name,
          times: delays[name]!.length,
          medianDelay: (
            total: _median(delays[name]!),
            atLeast: false,
            approximate: uncertain.contains(name),
          ),
        ),
    ];
  }

  /// Пристъп, за който се знае само началото, не участва.
  ReportTime? _longest() {
    ReportTime? longest;
    for (final chain in chains) {
      if (chain.every((part) => part.isDurationUnknown)) continue;
      final time = _timeOf(chain);
      if (longest == null || time.total > longest.total) longest = time;
    }
    return longest;
  }

  ReportTime _timeOf(List<Episode> chain) {
    final time = chainDuration(chain, index.context);
    return (
      total: time.total,
      atLeast: time.atLeast,
      approximate: chain.any(hasApproximateTime),
    );
  }

  ReportTime? _medianDuration(List<List<Episode>> chains) {
    final times = [
      for (final chain in chains)
        if (!chain.any((part) => part.isEndUnknown)) _timeOf(chain),
    ];
    if (times.isEmpty) return null;
    return (
      total: _median([for (final time in times) time.total]),
      // Когато отвореният пристъп свърши, медианата може само да порасне.
      atLeast: times.any((time) => time.atLeast),
      approximate: times.any((time) => time.approximate),
    );
  }
}

Duration _median(List<Duration> values) {
  final sorted = [...values]..sort();
  final middle = sorted.length ~/ 2;
  return sorted.length.isOdd
      ? sorted[middle]
      : (sorted[middle - 1] + sorted[middle]) ~/ 2;
}

/// Промените с дата в [days], подредени по време.
List<PlanChange> changesIn(List<PlanChange> changes, List<Day> days) {
  if (days.isEmpty) return const [];
  return [
    for (final change in changes)
      if (!change.isDeleted &&
          change.changedOn >= days.first &&
          change.changedOn <= days.last)
        change,
  ]..sort((a, b) {
    final byDay = a.changedOn.compareTo(b.changedOn);
    return byDay != 0 ? byDay : a.createdAt.compareTo(b.createdAt);
  });
}
