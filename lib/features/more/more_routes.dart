// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import 'more_page.dart';

abstract final class MoreRoutes {
  static const more = '/more';
}

/// Разделът „Още“ от долното меню.
final moreTabRoutes = <RouteBase>[
  GoRoute(path: MoreRoutes.more, builder: (context, state) => const MorePage()),
];
