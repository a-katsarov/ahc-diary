// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_times.dart';
import 'package:ahc_diary/features/episode/save_queue.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/records.dart';

Moment _picked(String day, String time, {Moment? recorded, DateTime? after}) =>
    pickedMoment(
      zone,
      Day.parse(day),
      ClockTime.parse(time),
      recorded: recorded,
      notBefore: after,
    );

void main() {
  test('край преди началото и бъдещо време не се приемат', () {
    final now = at('2026-12-22', '14:20').utc;
    final start = at('2026-12-22', '13:00').utc;
    TimeProblem? check(DateTime start, DateTime? end) =>
        checkTimes(start: start, end: end, now: now);
    expect(check(start, null), isNull);
    expect(check(start, start), isNull);
    expect(check(start, now), isNull);
    expect(
      check(start, at('2026-12-22', '12:59').utc),
      TimeProblem.endBeforeStart,
    );
    expect(
      check(start, at('2026-12-22', '14:21').utc),
      TimeProblem.endInFuture,
    );
    expect(
      check(at('2026-12-22', '14:21').utc, null),
      TimeProblem.startInFuture,
    );
  });

  test('край в минутата на началото не е преди него', () {
    final start = at(
      '2026-12-22',
      '13:00',
    ).utc.add(const Duration(seconds: 40));
    expect(_picked('2026-12-22', '13:00', after: start).utc, start);
    expect(
      _picked('2026-12-22', '12:59', after: start).utc.isBefore(start),
      isTrue,
    );
  });

  test('есенната смяна: краят в повторения час е след началото', () {
    // 25.10.2026: 03:45 лятно време, после стрелките се връщат в 03:00.
    final start = at('2026-10-25', '03:45');
    expect(start.offsetMinutes, 180);
    final end = _picked('2026-10-25', '03:30', after: start.utc);
    expect(end.offsetMinutes, 120);
    expect(end.utc.difference(start.utc), const Duration(minutes: 45));
  });

  test('пристъп от друга часова зона се поправя в нея', () {
    final start = Moment(DateTime.utc(2026, 12, 20, 10), 540);
    final end = _picked('2026-12-20', '20:00', recorded: start);
    expect(end.offsetMinutes, 540);
    expect(end.utc, DateTime.utc(2026, 12, 20, 11));
  });

  test('изминалото време може да е и дни', () {
    expect(elapsedText(const Duration(minutes: 5, seconds: 9)), '05:09');
    expect(elapsedText(const Duration(hours: 50, seconds: 9)), '50:00:09');
    expect(elapsedText(const Duration(seconds: -3)), '00:00');
  });

  test('две бързи промени не се изтриват взаимно', () {
    // Екранът още показва празно, а първото докосване вече е записано.
    expect(withChange({1}, <int>{}, {2}), {1, 2});
    expect(withChange({1, 2}, {1, 2}, {2}), {2});
  });
}
