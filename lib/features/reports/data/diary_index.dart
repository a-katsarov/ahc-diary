// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/providers.dart';
import '../../../domain/enums.dart';
import '../../../domain/models.dart';
import '../../../domain/rules/rules.dart';
import '../../../domain/time.dart';
import '../../doctor/patient_data.dart';
import '../../treatment/plan_text.dart' show amountKey;

/// Време за показване: точно, „поне“ или „около“.
typedef ReportTime = ({Duration total, bool atLeast, bool approximate});

/// Записите, подредени по дни. Правилата обхождат целия списък за всеки ден,
/// а при години записи това е бавно; тук им се подават само записите около
/// деня. Смятат пак те: този клас само събира отговорите им.
class DiaryIndex {
  DiaryIndex(
    this.records,
    this.context, {
    Iterable<Observation> observations = const [],
  }) : _firstObservation = observations
           .where((item) => !item.isDeleted)
           .map((item) => item.day)
           .fold(
             null,
             (first, day) => first == null || day < first ? day : first,
           ) {
    for (final episode in records.episodes) {
      if (episode.isDeleted) continue;
      final end = Moment(
        episode.endedAt ?? context.now,
        episode.startedAtOffset,
      ).day;
      // Ден запас от двете страни; дали денят е засегнат, решава правилото.
      final last = end < episode.start.day ? episode.start.day : end;
      for (final day in daysBetween(
        episode.start.day.addDays(-1),
        last.addDays(1),
      )) {
        (_episodes[day] ??= []).add(episode);
      }
    }
    _group(records.entries, (entry) => entry.day, _entries);
    _group(records.states, (state) => state.day, _states);
    _group(records.exposures, (exposure) => exposure.day, _exposures);
    _group(records.intakes, (intake) => intake.day, _intakes);
  }

  final DiaryRecords records;
  final RuleContext context;
  final Day? _firstObservation;

  final _episodes = <Day, List<Episode>>{};
  final _entries = <Day, List<DayEntry>>{};
  final _states = <Day, List<DayState>>{};
  final _exposures = <Day, List<Exposure>>{};
  final _intakes = <Day, List<Intake>>{};
  final _times = <(Day, EpisodeFilter), EpisodeTime>{};

  static void _group<T extends DiaryRecord>(
    List<T> rows,
    Day Function(T) dayOf,
    Map<Day, List<T>> into,
  ) {
    for (final row in rows) {
      if (!row.isDeleted) (into[dayOf(row)] ??= []).add(row);
    }
  }

  Day get today => context.today;

  late final Day? _firstRecord = firstRecordedDay(records);

  /// Първият ден на дневника, от който се броят дните; при празен е днес.
  late final Day firstDay = _notAfterToday(_firstRecord);

  /// Първият ден с нещо записано, и само в „Подробности“: дотам се стига с
  /// календара и датите. Не е знаменател.
  late final Day firstVisibleDay = _notAfterToday(
    [?_firstRecord, ?_firstObservation].fold<Day?>(
      null,
      (first, day) => first == null || day < first ? day : first,
    ),
  );

  Day _notAfterToday(Day? day) => day == null || day > today ? today : day;

  bool get isEmpty => _firstRecord == null && _firstObservation == null;

  /// Без дневни записи няма какво да се брои, макар да има подробности.
  bool get hasDiary => _firstRecord != null;

  /// Всичко до [day] е отпреди първия запис в дневника: няма какво да се брои.
  bool isBeforeDiary(Day day) => _firstRecord != null && day < firstDay;

  /// Дните, които се броят: без онези преди първия запис. Ако дневник още не е
  /// воден, са всички.
  List<Day> countedDays(List<Day> days) {
    final counted = [
      for (final day in days)
        if (day >= firstDay) day,
    ];
    return _firstRecord == null || counted.isEmpty ? days : counted;
  }

  List<Episode> episodesNear(Day day) => _episodes[day] ?? const [];

  /// Записите на всеки за деня, най-новият първи; общият е [entryOn].
  List<DayEntry> entriesOn(Day day) => _newestFirst(_entries[day]);
  List<DayState> statesOn(Day day, StateKind kind) => [
    for (final state in _newestFirst(_states[day]))
      if (state.kind == kind) state,
  ];

  static List<T> _newestFirst<T extends DiaryRecord>(List<T>? records) =>
      [...?records]..sort((a, b) {
        final byTime = b.updatedAt.compareTo(a.updatedAt);
        return byTime != 0 ? byTime : b.id.compareTo(a.id);
      });

  DayEntry? entryOn(Day day) => entryFor(_entries[day] ?? const [], day);
  DayState? stateOn(Day day, StateKind kind) =>
      stateFor(_states[day] ?? const [], day, kind);
  List<Intake> intakesOn(Day day) => _intakes[day] ?? const [];
  List<IntakeMark> marksOn(Day day) =>
      intakeMarks(intakesOn(day), amountKey: amountKey);

  /// Няма записан пристъп, но не е потвърдено, че е нямало.
  int unclearDays(Iterable<Day> days) =>
      days.where((day) => category(day) == DayCategory.unclear).length;

  List<Exposure> exposuresOn(Day day) => _exposures[day] ?? const [];

  /// Факторите за деня без повторения, в постоянен ред.
  List<String> factorsOn(Day day) => sortedFactors({
    for (final exposure in _exposures[day] ?? const <Exposure>[])
      exposure.factor,
  });

  DayCategory category(Day day) => dayCategory(
    day,
    episodes: episodesNear(day),
    entries: _entries[day] ?? const [],
    context: context,
  );

  EpisodeTime time(Day day, [EpisodeFilter filter = EpisodeFilter.all]) =>
      _times[(day, filter)] ??= timeInEpisodes(
        episodesNear(day),
        day,
        context,
        filter: filter,
      );

  /// Часовете за деня заедно с това дали са точни.
  ReportTime reportTime(Day day, [EpisodeFilter filter = EpisodeFilter.all]) {
    final part = time(day, filter);
    return (
      total: part.total,
      atLeast: part.atLeast,
      approximate: timeIsApproximate(
        episodesNear(day),
        [day],
        context,
        filter: filter,
      ),
    );
  }

  /// Часовете за периода; с [type] само за пристъпите точно от този вид.
  ReportTime timeOver(Iterable<Day> days, {EpisodeType? type}) {
    var total = Duration.zero;
    var atLeast = false;
    var approximate = false;
    for (final day in days) {
      final near = type == null
          ? episodesNear(day)
          : episodesNear(day).where((e) => e.type == type).toList();
      final part = type == null
          ? time(day)
          : timeInEpisodes(near, day, context);
      total += part.total;
      atLeast = atLeast || part.atLeast;
      approximate = approximate || timeIsApproximate(near, [day], context);
    }
    return (total: total, atLeast: atLeast, approximate: approximate);
  }

  /// Пристъпите с частите си: свързаните записи са един, в деня на първия.
  late final List<List<Episode>> _chains = episodeChains(records.episodes);

  List<List<Episode>> chainsIn(Iterable<Day> days) {
    final wanted = days.toSet();
    return [
      for (final chain in _chains)
        if (wanted.contains(chain.first.start.day)) chain,
    ];
  }

  /// Първите части: по една за пристъп.
  List<Episode> startedIn(Iterable<Day> days) => [
    for (final chain in chainsIn(days)) chain.first,
  ];

  DayCounts counts(Iterable<Day> days) {
    var all = 0, withData = 0, withEpisode = 0, withoutEpisode = 0;
    for (final day in days) {
      final one = countDays(
        [day],
        episodes: episodesNear(day),
        entries: _entries[day] ?? const [],
        context: context,
      );
      all += one.days;
      withData += one.withData;
      withEpisode += one.withEpisode;
      withoutEpisode += one.withoutEpisode;
    }
    return (
      days: all,
      withData: withData,
      withEpisode: withEpisode,
      withoutEpisode: withoutEpisode,
    );
  }

  StateCounts stateCounts(Iterable<Day> days, StateKind kind) {
    var answered = 0, withState = 0, withoutEpisode = 0;
    for (final day in days) {
      final one = countStates(
        [day],
        kind,
        states: _states[day] ?? const [],
        episodes: episodesNear(day),
        entries: _entries[day] ?? const [],
        context: context,
      );
      answered += one.answeredDays;
      withState += one.daysWithState;
      withoutEpisode += one.withoutEpisode;
    }
    return (
      answeredDays: answered,
      daysWithState: withState,
      withoutEpisode: withoutEpisode,
    );
  }

  /// Факторите за периода. Подават се само записите от него, иначе за
  /// дълъг дневник смятането се усеща.
  List<FactorCounts> factors(List<Day> days, FactorOutcome outcome) {
    final counts = countFactors(
      days,
      exposures: [for (final day in days) ...?_exposures[day]],
      episodes: {for (final day in days) ...episodesNear(day)},
      entries: [for (final day in days) ...?_entries[day]],
      states: [for (final day in days) ...?_states[day]],
      context: context,
      outcome: outcome,
    );
    final byFactor = {for (final count in counts) count.factor: count};
    return [
      for (final factor in sortedFactors(byFactor.keys)) byFactor[factor]!,
    ];
  }
}

/// Постоянен ред, нарочно не по резултат: подредба по бройки би изглеждала
/// като „най-вероятна причина“.
List<String> sortedFactors(Iterable<String> factors) {
  final order = Factor.values.asNameMap().keys.toList();
  int rank(String factor) {
    final index = order.indexOf(factor);
    return index < 0 ? order.length : index;
  }

  return factors.toSet().toList()..sort((a, b) {
    final byRank = rank(a).compareTo(rank(b));
    return byRank != 0 ? byRank : a.compareTo(b);
  });
}

/// Подредените записи на детето. Опреснява се всяка минута само докато има
/// отворен пристъп; иначе числата се менят чак на другия ден.
final diaryIndexProvider = Provider.autoDispose
    .family<AsyncValue<DiaryIndex>, String>((ref, childId) {
      final observations = ref.watch(observationsProvider(childId));
      if (observations.hasError && !observations.hasValue) {
        return AsyncError(observations.error!, observations.stackTrace!);
      }
      if (!observations.hasValue) return const AsyncLoading();
      DiaryIndex build(DiaryRecords records, RuleContext context) =>
          DiaryIndex(records, context, observations: observations.requireValue);
      return ref.watch(diaryRecordsProvider(childId)).whenData((records) {
        final archived = ref.watch(patientContextProvider(childId));
        if (archived != null) return build(records, archived);
        final running = records.episodes.any((e) => e.isOpen);
        if (running) return build(records, ref.watch(ruleContextProvider));
        ref.watch(todayProvider);
        return build(records, ruleContextNow(ref));
      });
    });

/// Дете по идентификатор, независимо дали е сред собствените.
final reportChildProvider = StreamProvider.autoDispose.family<Child?, String>(
  (ref, id) => ref.watch(childrenRepositoryProvider).watchById(id),
);

/// Каквото още трябва за справките освен записите по дни.
typedef ReportSources = ({
  DiaryIndex index,
  Map<String, Set<BodyPart>> parts,
  List<PlanItem> items,
  List<PlanChange> changes,
  Map<String, List<EpisodeEvent>> events,

  /// Записаното от „Подробности“. Вижда се и при изключено поле: настройката
  /// решава само дали се предлага ново въвеждане.
  List<Observation> observations,
});

final reportSourcesProvider = Provider.autoDispose
    .family<AsyncValue<ReportSources>, String>((ref, childId) {
      final index = ref.watch(diaryIndexProvider(childId));
      final parts = ref.watch(episodePartsProvider(childId));
      final items = ref.watch(planItemsProvider(childId));
      final changes = ref.watch(planChangesProvider(childId));
      final events = ref.watch(episodeEventsProvider(childId));
      final observations = ref.watch(observationsProvider(childId));
      for (final part in <AsyncValue<Object?>>[
        index,
        parts,
        items,
        changes,
        events,
        observations,
      ]) {
        if (part.hasError && !part.hasValue) {
          return AsyncError(part.error!, part.stackTrace!);
        }
        if (!part.hasValue) return const AsyncLoading();
      }
      final byEpisode = <String, List<EpisodeEvent>>{};
      for (final event in events.requireValue) {
        (byEpisode[event.episodeId] ??= []).add(event);
      }
      return AsyncData((
        index: index.requireValue,
        parts: parts.requireValue,
        items: items.requireValue,
        changes: changes.requireValue,
        events: byEpisode,
        observations: observations.requireValue,
      ));
    });
