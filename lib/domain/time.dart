// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

/// Календарен ден без час и часова зона.
final class Day implements Comparable<Day> {
  Day(int year, int month, int day) : this._(DateTime.utc(year, month, day));

  const Day._(this._utc);

  /// Чете `ГГГГ-ММ-ДД`.
  factory Day.parse(String iso) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(iso);
    if (match == null) throw FormatException('Not a day', iso);
    final day = Day(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
    );
    if (day.iso != iso) throw FormatException('No such day', iso);
    return day;
  }

  /// Денят от полетата на [wallClock], без преобразуване на зоната.
  factory Day.of(DateTime wallClock) =>
      Day(wallClock.year, wallClock.month, wallClock.day);

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// 1 = понеделник, 7 = неделя.
  int get weekday => _utc.weekday;

  /// `ГГГГ-ММ-ДД`: така се пази в базата.
  String get iso =>
      '${year.toString().padLeft(4, '0')}-${_two(month)}-${_two(day)}';

  /// Само за форматиране на датата, не е реален момент.
  DateTime get asDateTime => DateTime(year, month, day);

  Day addDays(int count) => Day(year, month, day + count);

  /// Брой дни от [other] до този ден.
  int daysSince(Day other) => _utc.difference(other._utc).inDays;

  bool operator <(Day other) => compareTo(other) < 0;
  bool operator <=(Day other) => compareTo(other) <= 0;
  bool operator >(Day other) => compareTo(other) > 0;
  bool operator >=(Day other) => compareTo(other) >= 0;

  @override
  int compareTo(Day other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is Day && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => iso;
}

/// Всички дни от [first] до [last] включително; празно, ако [last] е по-рано.
List<Day> daysBetween(Day first, Day last) => [
  for (var day = first; day <= last; day = day.addDays(1)) day,
];

/// Навършени години към [today]; роден на 29 февруари навършва на 1 март.
int ageInYears(Day birthDate, Day today) {
  final hadBirthday =
      today.month > birthDate.month ||
      (today.month == birthDate.month && today.day >= birthDate.day);
  final years = today.year - birthDate.year - (hadBirthday ? 0 : 1);
  return years < 0 ? 0 : years;
}

/// Час от денонощието, без дата.
final class ClockTime implements Comparable<ClockTime> {
  const ClockTime(this.hour, this.minute)
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  /// Чете `ЧЧ:ММ`.
  factory ClockTime.parse(String text) {
    final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(text);
    if (match == null) throw FormatException('Not a time', text);
    return ClockTime(int.parse(match[1]!), int.parse(match[2]!));
  }

  final int hour;
  final int minute;

  int get minutesOfDay => hour * 60 + minute;

  @override
  int compareTo(ClockTime other) => minutesOfDay.compareTo(other.minutesOfDay);

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.minutesOfDay == minutesOfDay;

  @override
  int get hashCode => minutesOfDay;

  /// `ЧЧ:ММ`: така се пази и така се показва.
  @override
  String toString() => '${_two(hour)}:${_two(minute)}';
}

/// Момент в UTC заедно с отместването на зоната, в която е записан.
final class Moment implements Comparable<Moment> {
  Moment(DateTime instant, this.offsetMinutes) : utc = instant.toUtc();

  /// Моментът с отместването на телефона към него.
  factory Moment.onDevice(DateTime instant) =>
      Moment(instant, instant.toLocal().timeZoneOffset.inMinutes);

  final DateTime utc;
  final int offsetMinutes;

  /// Часът, който родителят е видял на часовника при записа.
  DateTime get wallClock => utc.add(Duration(minutes: offsetMinutes));

  Day get day => Day.of(wallClock);
  ClockTime get time => ClockTime(wallClock.hour, wallClock.minute);

  @override
  int compareTo(Moment other) => utc.compareTo(other.utc);

  @override
  bool operator ==(Object other) =>
      other is Moment &&
      other.utc == utc &&
      other.offsetMinutes == offsetMinutes;

  @override
  int get hashCode => Object.hash(utc, offsetMinutes);

  @override
  String toString() => '${wallClock.toIso8601String()} ($offsetMinutes min)';
}

/// Правилата на една часова зона. Отделена е, за да се тестват дни от 23 и 25 ч.
abstract interface class DayZone {
  /// Първият момент на [day] в UTC.
  DateTime startOf(Day day);

  /// Отместването в минути към [utc].
  int offsetAt(DateTime utc);
}

/// Зоната на телефона.
final class DeviceZone implements DayZone {
  const DeviceZone();

  @override
  DateTime startOf(Day day) {
    var start = DateTime(day.year, day.month, day.day);
    // В някои зони лятното време започва в полунощ и 00:00 не съществува.
    while (Day.of(start) < day) {
      start = start.add(const Duration(minutes: 15));
    }
    return start.toUtc();
  }

  @override
  int offsetAt(DateTime utc) => utc.toLocal().timeZoneOffset.inMinutes;
}

extension DayZoneMoments on DayZone {
  Moment momentAt(DateTime instant) =>
      Moment(instant, offsetAt(instant.toUtc()));

  Day dayOf(DateTime instant) => momentAt(instant).day;

  /// Дата и час, избрани на екран, превърнати в момент.
  /// Несъществуващ час (пролетната смяна) се мести напред с един час, а от
  /// двата еднакви часа през есента се взима първият.
  Moment momentOf(Day day, ClockTime time) {
    final wall = DateTime.utc(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
    );
    final before = offsetAt(wall.subtract(const Duration(days: 1)));
    final after = offsetAt(wall.add(const Duration(days: 1)));
    final early = wall.subtract(Duration(minutes: before));
    if (offsetAt(early) == before) return Moment(early, before);
    final late = wall.subtract(Duration(minutes: after));
    if (offsetAt(late) == after) return Moment(late, after);
    return Moment(early, offsetAt(early));
  }
}

String _two(int value) => value.toString().padLeft(2, '0');
