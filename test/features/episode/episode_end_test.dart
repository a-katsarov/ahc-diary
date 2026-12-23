// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/records.dart';

Episode _unknownEnd(Moment start, Moment lastKnown) => Episode(
  id: 'unknown-end',
  childId: 'child',
  createdAt: start.utc,
  updatedAt: start.utc,
  revision: 1,
  deviceId: 'device',
  startedAt: start.utc,
  startedAtOffset: start.offsetMinutes,
  startPrecision: StartPrecision.approximate,
  endedAt: lastKnown.utc,
  endedAtOffset: lastKnown.offsetMinutes,
  endPrecision: EndPrecision.unknown,
  ending: EpisodeEnding.notSeen,
  type: EpisodeType.plegia,
);

void main() {
  final day = Day(2026, 12, 1);
  final rules = RuleContext(zone: zone, now: at('2026-12-05', '12:00').utc);

  test('неизвестен край: „поне“ до последното известно', () {
    final start = at('2026-12-01', '10:00');
    final episode = _unknownEnd(start, at('2026-12-01', '10:40'));
    expect(episode.isOpen, isFalse);
    expect(episode.isEndUnknown, isTrue);
    expect(episode.isDurationUnknown, isFalse);
    const expected = (total: Duration(minutes: 40), atLeast: true);
    expect(episodeDuration(episode, rules), expected);
    expect(timeInEpisodes([episode], day, rules), expected);
    // Не се брои до момента като отворения.
    expect(timeInEpisodes([episode], day.addDays(1), rules), (
      total: Duration.zero,
      atLeast: false,
    ));
  });

  test('известно е само началото: няма продължителност', () {
    final start = at('2026-12-01', '10:00');
    final episode = _unknownEnd(start, start);
    expect(episode.isDurationUnknown, isTrue);
    expect(episodeDuration(episode, rules).atLeast, isTrue);
    expect(episodesStartedOn([episode], day), hasLength(1));
  });

  test('записаният край си остава точен', () {
    final known = episode(at('2026-12-01', '10:00'), at('2026-12-01', '10:00'));
    expect(known.isEndUnknown, isFalse);
    expect(episodeDuration(known, rules).atLeast, isFalse);
  });
}
