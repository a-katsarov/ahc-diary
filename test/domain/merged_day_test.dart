// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/records.dart' show zone;

void main() {
  final day = Day(2026, 12, 1);
  final context = RuleContext(zone: zone, now: DateTime.utc(2026, 12, 22));

  DayEntry entry(
    int minute, {
    EpisodeDayStatus? status,
    double? sleep,
    UsualLevel? mood,
    int? falls,
    String? note,
    bool deleted = false,
  }) => DayEntry(
    id: 'entry-$minute',
    childId: 'child',
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026, 12, 1, 20, minute),
    revision: 1,
    deviceId: 'device-$minute',
    deletedAt: deleted ? DateTime.utc(2026, 12, 2) : null,
    day: day,
    episodeStatus: status,
    sleepHours: sleep,
    mood: mood,
    falls: falls,
    note: note,
  );

  DayCategory category(List<DayEntry> entries) =>
      dayCategory(day, episodes: const [], entries: entries, context: context);

  test('празното се допълва от другия родител', () {
    final mum = entry(1, status: EpisodeDayStatus.none, note: 'Спокоен ден.');
    final dad = entry(2, sleep: 9.5);
    for (final entries in [
      [mum, dad],
      [dad, mum],
    ]) {
      final merged = entryFor(entries, day)!;
      expect(merged.episodeStatus, EpisodeDayStatus.none);
      expect(merged.sleepHours, 9.5);
      expect(merged.note, 'Спокоен ден.');
      expect(merged.id, dad.id);
      expect(category(entries), DayCategory.withoutEpisode);
    }
  });

  test('при различни отговори важи по-новият, нулата също е отговор', () {
    final merged = entryFor([
      entry(2, status: EpisodeDayStatus.mayHaveMissed, falls: 0),
      entry(1, status: EpisodeDayStatus.none, falls: 3),
    ], day)!;
    expect(merged.episodeStatus, EpisodeDayStatus.mayHaveMissed);
    expect(merged.falls, 0);
  });

  test('по-новото „нямаше“ не отменя „може да съм пропуснал“', () {
    // Само по правилото „важи по-новият“ отговорът би бил „нямаше“.
    final entries = [
      entry(1, status: EpisodeDayStatus.mayHaveMissed),
      entry(2, status: EpisodeDayStatus.none),
    ];
    expect(
      entryFor(entries, day)!.episodeStatus,
      EpisodeDayStatus.mayHaveMissed,
    );
    expect(category(entries), DayCategory.unclear);
    // Без пропуснато важи по-новият.
    expect(
      entryFor([
        entry(1, status: EpisodeDayStatus.none),
        entry(2, status: EpisodeDayStatus.allRecorded),
      ], day)!.episodeStatus,
      EpisodeDayStatus.allRecorded,
    );
  });

  test('бележките остават и двете, еднаквата веднъж', () {
    String? note(List<String?> notes) => entryFor([
      for (final (index, text) in notes.indexed) entry(index, note: text),
    ], day)?.note;
    expect(note(['първа', 'втора']), 'първа\nвтора');
    expect(note(['същата', ' същата ']), 'същата');
    expect(note(['', null]), isNull);
  });

  test('„няма отговор“ никога не става „нямаше“', () {
    final entries = [entry(1, sleep: 8), entry(2, mood: UsualLevel.usual)];
    expect(entryFor(entries, day)!.episodeStatus, isNull);
    expect(category(entries), DayCategory.noData);
  });

  test('изтритият запис и другите дни не участват', () {
    final deleted = entry(2, status: EpisodeDayStatus.none, deleted: true);
    final merged = entryFor([deleted, entry(1, sleep: 8)], day)!;
    expect(merged.episodeStatus, isNull);
    expect(entryFor([deleted], day), isNull);
    expect(entryFor([entry(1)], day.addDays(1)), isNull);
  });
}
