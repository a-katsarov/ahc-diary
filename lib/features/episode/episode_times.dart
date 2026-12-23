// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../domain/time.dart';

export '../../domain/rules/episode_end.dart';

enum TimeProblem { startInFuture, endInFuture, endBeforeStart }

/// Какво не е наред с часовете или `null`.
TimeProblem? checkTimes({
  required DateTime start,
  required DateTime? end,
  required DateTime now,
}) {
  if (start.isAfter(now)) return TimeProblem.startInFuture;
  if (end == null) return null;
  if (end.isAfter(now)) return TimeProblem.endInFuture;
  if (end.isBefore(start)) return TimeProblem.endBeforeStart;
  return null;
}

/// Дата и час от екрана като момент.
///
/// [recorded] е началото на вече записан пристъп: ако е записан в друга
/// часова зона, часовете му остават в нея. [notBefore] е началото, когато се
/// избира край: в същата минута краят съвпада с него, а от двата еднакви часа
/// през есента се взима този след началото.
Moment pickedMoment(
  DayZone zone,
  Day day,
  ClockTime time, {
  Moment? recorded,
  DateTime? notBefore,
}) {
  final wall = DateTime.utc(
    day.year,
    day.month,
    day.day,
    time.hour,
    time.minute,
  );
  Moment moment;
  if (recorded != null &&
      zone.offsetAt(recorded.utc) != recorded.offsetMinutes) {
    final offset = recorded.offsetMinutes;
    moment = Moment(wall.subtract(Duration(minutes: offset)), offset);
  } else {
    moment = zone.momentOf(day, time);
    if (notBefore != null && moment.utc.isBefore(notBefore)) {
      for (final shift in const [Duration(days: -1), Duration(days: 1)]) {
        final offset = zone.offsetAt(wall.add(shift));
        final other = wall.subtract(Duration(minutes: offset));
        if (zone.offsetAt(other) == offset && !other.isBefore(notBefore)) {
          return Moment(other, offset);
        }
      }
    }
  }
  if (notBefore != null &&
      moment.utc.isBefore(notBefore) &&
      notBefore.difference(moment.utc) < const Duration(minutes: 1)) {
    return Moment(notBefore, moment.offsetMinutes);
  }
  return moment;
}

/// „05:09“ или „26:05:09“: пристъпът може да трае и дни.
String elapsedText(Duration value) {
  final seconds = value.isNegative ? 0 : value.inSeconds;
  String two(int n) => n.toString().padLeft(2, '0');
  final minutesAndSeconds = '${two(seconds ~/ 60 % 60)}:${two(seconds % 60)}';
  final hours = seconds ~/ 3600;
  return hours == 0 ? minutesAndSeconds : '$hours:$minutesAndSeconds';
}
