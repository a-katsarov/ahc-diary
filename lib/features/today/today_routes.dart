// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import 'today_page.dart';

abstract final class TodayRoutes {
  static const today = '/today';
}

/// Разделът „Днес“ от долното меню.
final todayTabRoutes = <RouteBase>[
  GoRoute(
    path: TodayRoutes.today,
    builder: (context, state) => const TodayPage(),
  ),
];
