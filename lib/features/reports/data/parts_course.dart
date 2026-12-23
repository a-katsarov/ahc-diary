// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../../domain/enums.dart';
import '../../../domain/models.dart';
import '../../../domain/rules/rules.dart';
import '../../episode/episode_actions.dart' show decodeParts;

/// Кои места са били засегнати през пристъпа, по реда на промените.
///
/// [parts] са сегашните отбелязани места: ако са поправени след края, важат
/// за последния отрязък. Преди първото отбелязване важи първото отбелязано, а
/// преди „Смени страната“ огледалната страна.
List<PartsSpan> partsCourse(
  Episode episode,
  Set<BodyPart> parts,
  Iterable<EpisodeEvent> events,
) {
  final changes = [
    for (final event in events)
      if (!event.isDeleted &&
          event.episodeId == episode.id &&
          (event.type == EpisodeEventType.partsChanged ||
              event.type == EpisodeEventType.sideSwitched))
        event,
  ]..sort((a, b) => a.happenedAt.compareTo(b.happenedAt));
  final spans = <PartsSpan>[];
  for (final (index, change) in changes.indexed) {
    final switched = change.type == EpisodeEventType.sideSwitched;
    final before = spans.lastOrNull?.parts;
    final now = change.value != null
        ? decodeParts(change.value)
        // Стар запис: казва само, че страната е сменена.
        : _mirrored(before ?? _mirrored(parts));
    if (index == 0) {
      spans.add((
        from: episode.startedAt,
        parts: switched ? _mirrored(now) : now,
      ));
      if (!switched) continue;
    }
    final at = change.happenedAt;
    final end = episode.endedAt;
    // Час извън пристъпа остава след поправка на началото или края.
    if (!at.isAfter(episode.startedAt)) {
      spans.last = (from: episode.startedAt, parts: now);
    } else if (end == null || at.isBefore(end)) {
      spans.add((from: at, parts: now));
    }
  }
  if (spans.isEmpty) return [(from: episode.startedAt, parts: parts)];
  spans.last = (from: spans.last.from, parts: parts);
  return spans;
}

Set<BodyPart> _mirrored(Set<BodyPart> parts) => {
  for (final part in parts)
    switch (part) {
      BodyPart.leftArm => BodyPart.rightArm,
      BodyPart.rightArm => BodyPart.leftArm,
      BodyPart.leftLeg => BodyPart.rightLeg,
      BodyPart.rightLeg => BodyPart.leftLeg,
      BodyPart.face || BodyPart.trunk => part,
    },
};
