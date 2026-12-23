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

Moment _moment(String text) {
  final [day, time] = text.split(' ');
  return at('2026-12-$day', time);
}

Episode _part(
  String id,
  String start,
  String? end, {
  String? continues,
  bool deleted = false,
}) {
  final from = _moment(start);
  final to = end == null ? null : _moment(end);
  return Episode(
    id: id,
    childId: 'child',
    createdAt: from.utc,
    updatedAt: from.utc,
    revision: 1,
    deviceId: 'device',
    deletedAt: deleted ? from.utc : null,
    startedAt: from.utc,
    startedAtOffset: from.offsetMinutes,
    startPrecision: StartPrecision.seen,
    endedAt: to?.utc,
    endedAtOffset: to?.offsetMinutes,
    type: EpisodeType.plegia,
    continuesEpisodeId: continues,
  );
}

void main() {
  final rules = RuleContext(zone: zone, now: at('2026-12-05', '12:00').utc);
  final evening = _part('a', '01 20:00', '01 21:00');
  final morning = _part('b', '02 07:00', '02 07:30', continues: 'a');
  final noon = _part('c', '02 12:00', '02 12:10', continues: 'b');

  test('без връзка всеки запис е отделен пристъп', () {
    final other = _part('b', '02 07:00', '02 07:30');
    expect(countedEpisodes([evening, other]), hasLength(2));
    expect(chainOf(other, [evening, other]), [other]);
  });

  test('веригата е един пристъп в деня на първата част', () {
    final all = [noon, morning, evening];
    final counted = countedEpisodes(all);
    expect(counted.single.id, 'a');
    expect(episodesStartedOn(counted, Day(2026, 12, 2)), isEmpty);
    expect(
      [for (final part in chainOf(morning, all)) part.id],
      ['a', 'b', 'c'],
    );
  });

  test('сънят между частите не се брои за пристъп', () {
    final all = [evening, morning, noon];
    expect(chainDuration(all, rules), (
      total: const Duration(minutes: 100),
      atLeast: false,
    ));
    expect(
      timeInEpisodes(all, Day(2026, 12, 2), rules).total,
      const Duration(minutes: 40),
    );
  });

  test('отворена част прави сбора „поне“', () {
    final open = _part('d', '05 11:00', null, continues: 'a');
    expect(chainDuration([evening, open], rules), (
      total: const Duration(hours: 2),
      atLeast: true,
    ));
  });

  test('изтритата първа част не скрива продължението', () {
    final gone = _part('a', '01 20:00', '01 21:00', deleted: true);
    expect(countedEpisodes([gone, morning]).single.id, 'b');
  });

  test('затворен кръг от сгрешени данни не увисва', () {
    final a = _part('a', '01 20:00', '01 21:00', continues: 'b');
    expect(countedEpisodes([a, morning, noon]).single.id, 'a');
  });

  test('само по-ранен и свършил до 24 часа може да е продължен', () {
    final all = [evening, morning];
    expect(mayContinue(morning, evening, all), isTrue);
    expect(mayContinue(evening, morning, all), isFalse);
    expect(mayContinue(evening, evening, all), isFalse);
    expect(mayContinue(_part('e', '03 08:00', null), evening, all), isFalse);
    expect(mayContinue(evening, _part('f', '01 19:00', null), all), isFalse);
  });

  test('част от своята верига не се предлага, и след поправен час', () {
    // „b“ продължава „a“, после началото на „a“ е поправено за след „b“.
    final late = _part('a', '02 09:00', '02 10:00');
    final all = [late, morning, noon];
    expect(mayContinue(late, morning, all), isFalse);
    expect(mayContinue(noon, late, all), isTrue);
    // През средна част, също.
    final last = _part('a', '02 13:00', '02 14:00');
    expect(mayContinue(last, noon, [last, morning, noon]), isFalse);
    // Веригата си остава една, в деня на най-ранния запис.
    expect(countedEpisodes(all).single.id, 'b');
  });
}
