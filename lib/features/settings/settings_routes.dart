// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import '../../domain/time.dart';
import 'about_page.dart';
import 'dose_hour_page.dart';
import 'factors_page.dart';
import 'opened_archive.dart';
import 'pin_page.dart';
import 'privacy_page.dart';
import 'settings_page.dart';

abstract final class SettingsRoutes {
  static const settings = '/settings';
  static const about = '/settings/about';
  static const privacy = '/settings/privacy';
  static const pin = '/settings/pin';

  /// Архив, отворен от поща или чат.
  static const openedArchive = '/settings/opened-archive';

  static String factors(String childId) => '/settings/factors/$childId';

  /// Приемите в един час за всички деца: отваря се от известие.
  static String doseHour(Day day, ClockTime time) =>
      '/settings/doses/$day/$time';
}

final settingsRoutes = <RouteBase>[
  GoRoute(
    path: SettingsRoutes.settings,
    builder: (context, state) => const SettingsPage(),
  ),
  GoRoute(
    path: SettingsRoutes.about,
    builder: (context, state) => const AboutPage(),
  ),
  GoRoute(
    path: SettingsRoutes.privacy,
    builder: (context, state) => const PrivacyPage(),
  ),
  GoRoute(
    path: SettingsRoutes.pin,
    builder: (context, state) => const PinPage(),
  ),
  GoRoute(
    path: SettingsRoutes.openedArchive,
    builder: (context, state) => const OpenedArchivePage(),
  ),
  GoRoute(
    path: '/settings/doses/:day/:time',
    builder: (context, state) => DoseHourPage(
      day: Day.parse(state.pathParameters['day']!),
      time: ClockTime.parse(state.pathParameters['time']!),
    ),
  ),
  GoRoute(
    path: '/settings/factors/:childId',
    builder: (context, state) =>
        FactorsPage(childId: state.pathParameters['childId']!),
  ),
];
