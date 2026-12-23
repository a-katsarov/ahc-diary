// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';

import 'sofia_zone.dart';

// Измислени записи за правилата. Без имена, лекарства и дози.

const zone = SofiaZone();
final _stamp = DateTime.utc(2026);
var _nextId = 0;

String _id() => 'record-${_nextId++}';

/// Момент по часовника в София: `at('2026-12-01', '23:30')`.
Moment at(String day, String time) =>
    zone.momentOf(Day.parse(day), ClockTime.parse(time));

Episode episode(
  Moment start,
  Moment? end, {
  EpisodeType type = EpisodeType.plegia,
  EndPrecision? endPrecision,
  StartPrecision startPrecision = StartPrecision.seen,
  bool deleted = false,
  String? id,
  String? continues,
}) => Episode(
  id: id ?? _id(),
  childId: 'child',
  createdAt: _stamp,
  updatedAt: _stamp,
  revision: 1,
  deviceId: 'device',
  deletedAt: deleted ? _stamp : null,
  startedAt: start.utc,
  startedAtOffset: start.offsetMinutes,
  startPrecision: startPrecision,
  endedAt: end?.utc,
  endedAtOffset: end?.offsetMinutes,
  endPrecision: endPrecision,
  type: type,
  continuesEpisodeId: continues,
);

DayEntry entry(
  String day,
  EpisodeDayStatus? status, {
  bool deleted = false,
  int version = 0,
  String device = 'device',
  String? author,
}) => DayEntry(
  id: _id(),
  childId: 'child',
  createdAt: _stamp,
  updatedAt: _stamp.add(Duration(minutes: version)),
  revision: 1,
  deviceId: device,
  author: author,
  deletedAt: deleted ? _stamp : null,
  day: Day.parse(day),
  episodeStatus: status,
);

DayState state(
  String day,
  StateKind kind,
  StateGrade grade, {
  bool deleted = false,
  int version = 0,
  String device = 'device',
}) => DayState(
  id: _id(),
  childId: 'child',
  createdAt: _stamp,
  updatedAt: _stamp.add(Duration(minutes: version)),
  revision: 1,
  deviceId: device,
  deletedAt: deleted ? _stamp : null,
  day: Day.parse(day),
  kind: kind,
  grade: grade,
  parts: const {},
  dayParts: const {},
);

Exposure exposure(String day, Factor factor, {bool deleted = false}) =>
    Exposure(
      id: _id(),
      childId: 'child',
      createdAt: _stamp,
      updatedAt: _stamp,
      revision: 1,
      deviceId: 'device',
      deletedAt: deleted ? _stamp : null,
      day: Day.parse(day),
      factor: factor.name,
    );

Intake intake(
  String day,
  IntakeStatus status, {
  String item = 'item',
  ClockTime? time,
  int version = 0,
  bool deleted = false,
}) => Intake(
  id: _id(),
  childId: 'child',
  createdAt: _stamp,
  updatedAt: _stamp.add(Duration(minutes: version)),
  revision: 1,
  deviceId: 'device',
  deletedAt: deleted ? _stamp : null,
  planItemId: item,
  day: Day.parse(day),
  plannedTime: time,
  status: status,
);

AidGiven aid(String episodeId, {bool deleted = false, Moment? given}) =>
    AidGiven(
      id: _id(),
      childId: 'child',
      createdAt: _stamp,
      updatedAt: _stamp,
      revision: 1,
      deviceId: 'device',
      deletedAt: deleted ? _stamp : null,
      episodeId: episodeId,
      givenAt: given?.utc ?? _stamp,
      givenAtOffset: given?.offsetMinutes ?? 120,
    );
