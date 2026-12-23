// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/sofia_zone.dart';

void main() {
  const zone = SofiaZone();

  test('денят се чете и пише като ГГГГ-ММ-ДД', () {
    expect(Day.parse('2026-02-09').iso, '2026-02-09');
    expect(() => Day.parse('2026-02-30'), throwsFormatException);
    expect(() => Day.parse('9.2.2026'), throwsFormatException);
  });

  test('дните се броят по календар и през смяната на времето', () {
    expect(Day(2026, 3, 28).addDays(2), Day(2026, 3, 30));
    expect(Day(2026, 10, 26).daysSince(Day(2026, 10, 24)), 2);
    expect(daysBetween(Day(2026, 12, 30), Day(2027, 1, 2)), hasLength(4));
    expect(daysBetween(Day(2026, 12, 2), Day(2026, 12, 1)), isEmpty);
  });

  test('възраст: на рождения ден и ден преди него', () {
    final born = Day(2020, 6, 15);
    expect(ageInYears(born, Day(2026, 6, 14)), 5);
    expect(ageInYears(born, Day(2026, 6, 15)), 6);
    expect(ageInYears(Day(2020, 2, 29), Day(2021, 2, 28)), 0);
    expect(ageInYears(Day(2020, 2, 29), Day(2021, 3, 1)), 1);
  });

  test('час: само валидни стойности', () {
    expect(ClockTime.parse('08:05').toString(), '08:05');
    expect(() => ClockTime.parse('24:00'), throwsFormatException);
    expect(() => ClockTime.parse('8:05'), throwsFormatException);
  });

  test('моментът пази часа, видян при записа', () {
    final moment = Moment(DateTime.utc(2026, 12, 1, 22, 30), 120);
    expect(moment.day, Day(2026, 12, 2));
    expect(moment.time, const ClockTime(0, 30));
  });

  test('избран час при смяна на времето', () {
    // 03:30 на 29.03 не съществува и става 04:30.
    final spring = zone.momentOf(Day(2026, 3, 29), const ClockTime(3, 30));
    expect(spring.time, const ClockTime(4, 30));
    expect(spring.offsetMinutes, 180);
    // 03:30 на 25.10 се случва два пъти: взима се първият.
    final autumn = zone.momentOf(Day(2026, 10, 25), const ClockTime(3, 30));
    expect(autumn.utc, DateTime.utc(2026, 10, 25, 0, 30));
    expect(autumn.offsetMinutes, 180);
    final after = zone.momentOf(Day(2026, 10, 25), const ClockTime(12, 0));
    expect(after.utc, DateTime.utc(2026, 10, 25, 10));
  });

  test('зоната на телефона: денят започва в него и е от 23 до 25 часа', () {
    const device = DeviceZone();
    for (final day in daysBetween(Day(2026, 1, 1), Day(2026, 12, 31))) {
      final start = device.startOf(day);
      expect(device.dayOf(start), day);
      expect(
        device.dayOf(start.subtract(const Duration(seconds: 1))),
        day.addDays(-1),
      );
      final hours = device.startOf(day.addDays(1)).difference(start).inHours;
      expect(hours, inInclusiveRange(23, 25));
    }
  });
}
