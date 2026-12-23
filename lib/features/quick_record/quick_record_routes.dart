// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import 'quick_record_page.dart';

abstract final class QuickRecordRoutes {
  static const lockScreen = '/lock-screen';
}

final quickRecordRoutes = <RouteBase>[
  GoRoute(
    path: QuickRecordRoutes.lockScreen,
    builder: (context, state) => const QuickRecordPage(),
  ),
];
