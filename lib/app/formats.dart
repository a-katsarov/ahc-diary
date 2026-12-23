// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../domain/rules/episode_time.dart';
import '../domain/time.dart';
import 'l10n.dart';

/// Дати, часове и продължителности на езика на приложението.
class Formats {
  const Formats(this.l10n);

  final AppLocalizations l10n;

  String get _locale => l10n.localeName;

  /// „22 декември“.
  String dayMonth(Day day) =>
      DateFormat('d MMMM', _locale).format(day.asDateTime);

  /// „22 декември 2026“.
  String fullDate(Day day) =>
      DateFormat('d MMMM y', _locale).format(day.asDateTime);

  /// „вторник, 22 декември“.
  String weekdayDate(Day day) =>
      DateFormat('EEEE, d MMMM', _locale).format(day.asDateTime);

  /// „декември 2026“.
  String monthYear(Day day) =>
      DateFormat('LLLL y', _locale).format(day.asDateTime);

  /// „вт“ за клетките на календара.
  String weekdayShort(Day day) =>
      DateFormat('E', _locale).format(day.asDateTime);

  /// „22.12“ за тесни места.
  String shortDate(Day day) =>
      DateFormat('dd.MM', _locale).format(day.asDateTime);

  /// „14:05“, винаги в 24-часов вид.
  String time(ClockTime time) => time.toString();

  /// „45 мин“, „1 ч 25 мин“. Под минута се показва като 1 мин.
  String duration(Duration value) {
    if (value <= Duration.zero) return l10n.formatMinutes(0);
    // Изминалото се отрязва надолу: „2 мин“ чак след цели две минути.
    final minutes = value.inMinutes;
    if (minutes < 60) return l10n.formatMinutes(minutes < 1 ? 1 : minutes);
    final rest = minutes % 60;
    return rest == 0
        ? l10n.formatHours(minutes ~/ 60)
        : l10n.formatHoursMinutes(minutes ~/ 60, rest);
  }

  /// Като [duration], но с „поне“, когато пристъпът още тече.
  String episodeTime(EpisodeTime time) => time.atLeast
      ? l10n.formatAtLeast(duration(time.total))
      : duration(time.total);

  /// „1,4“ или „1.4“ часа за календара.
  String decimalHours(Duration value) =>
      NumberFormat('0.0', _locale).format(value.inMinutes / 60);

  String age(Day birthDate, Day today) =>
      l10n.formatAge(ageInYears(birthDate, today));
}

extension FormatsContext on BuildContext {
  Formats get formats => Formats(l10n);
}
