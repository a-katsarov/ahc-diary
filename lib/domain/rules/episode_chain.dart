// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../models.dart';
import 'episode_time.dart';

// „Продължение след сън“: два записа, за които родителят е казал, че са един
// пристъп. Връзката е решение на родителя; приложението никога не я слага само.
//
// Как се брои:
// - броят на пристъпите е броят на веригите, в деня на първия запис;
// - часовете са само записаните: сънят между частите не е пристъп. Затова
//   `timeInEpisodes` не се променя;
// - продължителността на веригата е сборът на частите ѝ.

/// Записът, който [episode] пряко продължава. `null`, ако няма връзка или
/// предишният е изтрит: тогава този е отделен пристъп.
Episode? previousPart(Episode episode, Map<String, Episode> byId) {
  final previous = byId[episode.continuesEpisodeId];
  return previous == null || previous.isDeleted ? null : previous;
}

/// Веригите от [episodes], всяка по реда на започване; отделният пристъп е
/// верига от един. Подредени са по началото на първата си част.
List<List<Episode>> episodeChains(Iterable<Episode> episodes) {
  final live = episodes.where((e) => !e.isDeleted).toList()..sort(_byStart);
  final byId = {for (final episode in live) episode.id: episode};
  final chains = <String, List<Episode>>{};
  for (final episode in live) {
    (chains[_first(episode, byId).id] ??= []).add(episode);
  }
  return chains.values.toList()..sort((a, b) => _byStart(a.first, b.first));
}

/// Веригата, в която е [episode]; без връзки е само той.
List<Episode> chainOf(Episode episode, Iterable<Episode> episodes) =>
    episodeChains(episodes)
        .where((chain) => chain.any((e) => e.id == episode.id))
        .firstOrNull ??
    [episode];

/// Пристъпите, които се броят: по един за верига, с първата ѝ част. Подават се
/// всички записи, а периодът се избира след това, иначе продължение от
/// предишния ден би изглеждало като нов пристъп.
List<Episode> countedEpisodes(Iterable<Episode> episodes) => [
  for (final chain in episodeChains(episodes)) chain.first,
];

/// Сборът на частите, без времето между тях. „Поне“, ако някоя част още тече
/// или не се знае кога е свършила.
EpisodeTime chainDuration(List<Episode> chain, RuleContext context) {
  var total = Duration.zero;
  var atLeast = false;
  for (final part in chain) {
    final time = episodeDuration(part, context);
    total += time.total;
    atLeast = atLeast || time.atLeast;
  }
  return (total: total, atLeast: atLeast);
}

/// Може ли [episode] да е продължение на [candidate]: свършил е преди него и
/// не е по-рано от [within]. [all] са записите на детето: след поправка на час
/// по-ранният може вече да е продължение на този и веригата би се затворила.
bool mayContinue(
  Episode episode,
  Episode candidate,
  Iterable<Episode> all, {
  Duration within = const Duration(hours: 24),
}) {
  // При неизвестен край се мери от последното известно.
  final end = candidate.endedAt;
  return !candidate.isDeleted &&
      candidate.id != episode.id &&
      candidate.childId == episode.childId &&
      candidate.startedAt.isBefore(episode.startedAt) &&
      end != null &&
      !end.isAfter(episode.startedAt) &&
      episode.startedAt.difference(end) <= within &&
      !_isAfter(candidate, episode, {for (final e in all) e.id: e});
}

/// Дали [part] продължава, пряко или през други части, [earlier].
bool _isAfter(Episode part, Episode earlier, Map<String, Episode> byId) {
  final seen = {part.id};
  var previous = previousPart(part, byId);
  while (previous != null && seen.add(previous.id)) {
    if (previous.id == earlier.id) return true;
    previous = previousPart(previous, byId);
  }
  return false;
}

/// Първата част; при сгрешени данни със затворен кръг е най-ранната от него.
Episode _first(Episode episode, Map<String, Episode> byId) {
  final path = [episode];
  while (true) {
    final previous = previousPart(path.last, byId);
    if (previous == null) return path.last;
    final at = path.indexWhere((e) => e.id == previous.id);
    if (at >= 0) return (path.sublist(at)..sort(_byStart)).first;
    path.add(previous);
  }
}

int _byStart(Episode a, Episode b) {
  final byTime = a.startedAt.compareTo(b.startedAt);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}
