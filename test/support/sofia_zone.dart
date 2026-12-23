// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/time.dart';

/// Правилата на София за 2026 г., независимо от зоната на машината.
/// 29.03 в 03:00 става 04:00 (ден от 23 ч), 25.10 в 04:00 става 03:00 (25 ч).
class SofiaZone implements DayZone {
  const SofiaZone();

  static final _summerStart = DateTime.utc(2026, 3, 29, 1);
  static final _summerEnd = DateTime.utc(2026, 10, 25, 1);

  @override
  int offsetAt(DateTime utc) =>
      !utc.isBefore(_summerStart) && utc.isBefore(_summerEnd) ? 180 : 120;

  @override
  DateTime startOf(Day day) {
    final midnight = DateTime.utc(day.year, day.month, day.day);
    final winter = midnight.subtract(const Duration(hours: 2));
    return offsetAt(winter) == 120
        ? winter
        : midnight.subtract(const Duration(hours: 3));
  }
}
