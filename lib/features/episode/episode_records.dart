// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../treatment/plan_text.dart';
import 'episode_actions.dart';

/// Продуктът към дадена помощ с името и дозата от деня на даването: насрочена
/// промяна още не важи, а минала вече важи.
PlanItem? givenPlanItem(
  AidGiven given,
  Iterable<PlanItem> plan,
  Iterable<PlanChange> changes,
) {
  final item = plan.where((item) => item.id == given.planItemId).firstOrNull;
  return item == null ? null : planItemOn(item, changes, given.start.day);
}

/// Всичко за един пристъп наведнъж.
class EpisodeRecord {
  const EpisodeRecord({
    required this.episode,
    required this.parts,
    required this.events,
    required this.aid,
    required this.plan,
    required this.changes,
  });

  final Episode episode;
  final Set<BodyPart> parts;

  /// По реда на случване.
  final List<EpisodeEvent> events;
  final List<AidGiven> aid;

  /// Целият план на детето: и спреният продукт има име.
  final List<PlanItem> plan;

  final List<PlanChange> changes;

  /// Продуктът, какъвто е бил в деня на даването.
  PlanItem? planItemOf(AidGiven given) => givenPlanItem(given, plan, changes);

  /// Дали още боли или трудно диша: „мина“ го затваря, без да го трие.
  bool isOngoing(EpisodeEventType sign) {
    final last = events.where((e) => e.type == sign).lastOrNull;
    if (last != null) return last.value != passedSign;
    return switch (sign) {
      EpisodeEventType.pain => episode.pain ?? false,
      EpisodeEventType.breathing => episode.breathing ?? false,
      EpisodeEventType.colourChange => episode.colourChange == Answer.yes,
      EpisodeEventType.breathingPause => episode.breathingPause == Answer.yes,
      EpisodeEventType.stridor => episode.stridor == Answer.yes,
      EpisodeEventType.swallowing => episode.swallowing == Answer.yes,
      _ => false,
    };
  }

  /// Последно отбелязаната тежест. `episode.severity` е най-тежката.
  Severity? get severityNow {
    final last = events
        .where((e) => e.type == EpisodeEventType.severity)
        .lastOrNull;
    return Severity.values.asNameMap()[last?.value] ?? episode.severity;
  }

  /// Видът винаги има стойност в базата; „не знам“ без събитие значи, че още
  /// не е избиран.
  bool get isTypeChosen =>
      episode.type != EpisodeType.unknown ||
      events.any((e) => e.type == EpisodeEventType.typeChanged);

  EpisodeEvent? get _lastSleepEvent => events
      .where(
        (e) => const {
          EpisodeEventType.fellAsleep,
          EpisodeEventType.wokeUp,
          EpisodeEventType.afterSleep,
        }.contains(e.type),
      )
      .lastOrNull;

  bool get isAsleep => _lastSleepEvent?.type == EpisodeEventType.fellAsleep;

  /// Събуди се, а още не е отбелязано как е.
  bool get asksAfterSleep => _lastSleepEvent?.type == EpisodeEventType.wokeUp;

  bool get isGoneAfterSleep =>
      _lastSleepEvent?.type == EpisodeEventType.afterSleep &&
      _lastSleepEvent?.value == AfterSleep.gone.name;

  /// Записано е само началото: случайното докосване се отменя без загуба.
  bool get hasOnlyStart =>
      !isTypeChosen &&
      parts.isEmpty &&
      events.isEmpty &&
      aid.isEmpty &&
      episode.pain == null &&
      episode.breathing == null;
}

final _episodeProvider = StreamProvider.autoDispose.family<Episode?, String>(
  (ref, id) => ref.watch(episodesRepositoryProvider).watchById(id),
);
final _partsProvider = StreamProvider.autoDispose.family<Set<BodyPart>, String>(
  (ref, id) => ref.watch(episodesRepositoryProvider).parts.watchForEpisode(id),
);
final _eventsProvider = StreamProvider.autoDispose
    .family<List<EpisodeEvent>, String>(
      (ref, id) =>
          ref.watch(episodesRepositoryProvider).events.watchForEpisode(id),
    );
final _aidProvider = StreamProvider.autoDispose.family<List<AidGiven>, String>(
  (ref, id) => ref.watch(episodesRepositoryProvider).aid.watchForEpisode(id),
);

/// `null`, ако пристъпът е изтрит или го няма.
final episodeRecordProvider = Provider.autoDispose
    .family<AsyncValue<EpisodeRecord?>, String>((ref, id) {
      final episode = ref.watch(_episodeProvider(id));
      if (episode.hasError && !episode.hasValue) {
        return AsyncError(episode.error!, episode.stackTrace!);
      }
      if (!episode.hasValue) return const AsyncLoading();
      final current = episode.value;
      if (current == null) return const AsyncData(null);
      final parts = ref.watch(_partsProvider(id));
      final events = ref.watch(_eventsProvider(id));
      final aid = ref.watch(_aidProvider(id));
      final plan = ref.watch(planItemsProvider(current.childId));
      final changes = ref.watch(planChangesProvider(current.childId));
      for (final part in [parts, events, aid, plan, changes]) {
        if (part.hasError && !part.hasValue) {
          return AsyncError(part.error!, part.stackTrace!);
        }
        if (!part.hasValue) return const AsyncLoading();
      }
      return AsyncData(
        EpisodeRecord(
          episode: current,
          parts: parts.requireValue,
          events: events.requireValue,
          aid: aid.requireValue,
          plan: plan.requireValue,
          changes: changes.requireValue,
        ),
      );
    });
