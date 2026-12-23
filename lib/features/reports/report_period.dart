// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../domain/time.dart';
import 'data/diary_index.dart';

/// Готовите периоди. Свършват вчера, защото днес още не е приключил.
enum ReportPeriod {
  weeks4,
  weeks12,
  months6,
  year;

  String label(AppLocalizations l10n) => switch (this) {
    weeks4 => l10n.reportsPeriod4Weeks,
    weeks12 => l10n.reportsPeriod12Weeks,
    months6 => l10n.reportsPeriod6Months,
    year => l10n.reportsPeriodYear,
  };

  /// Никога преди първия запис; в първия ден на дневника е само днес.
  List<Day> days(DiaryIndex index) {
    final yesterday = index.today.addDays(-1);
    if (index.firstVisibleDay > yesterday) return [index.today];
    final next = index.today;
    final start = switch (this) {
      weeks4 => next.addDays(-28),
      weeks12 => next.addDays(-84),
      months6 => Day(next.year, next.month - 6, next.day),
      year => Day(next.year - 1, next.month, next.day),
    };
    return daysBetween(
      start < index.firstVisibleDay ? index.firstVisibleDay : start,
      yesterday,
    );
  }
}
