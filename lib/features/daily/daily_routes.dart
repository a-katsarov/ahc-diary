// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import '../../domain/time.dart';
import 'daily_page.dart';

abstract final class DailyRoutes {
  /// Дневният запис за [day]; без ден е за днес.
  static String entry([Day? day]) => day == null ? '/daily' : '/daily/$day';
}

final dailyRoutes = <RouteBase>[
  GoRoute(path: '/daily', builder: (context, state) => const DailyPage()),
  GoRoute(
    path: '/daily/:day',
    builder: (context, state) =>
        DailyPage(day: Day.parse(state.pathParameters['day']!)),
  ),
];
