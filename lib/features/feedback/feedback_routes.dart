// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import 'feedback_page.dart';

abstract final class FeedbackRoutes {
  static const feedback = '/feedback';
}

final feedbackRoutes = <RouteBase>[
  GoRoute(
    path: FeedbackRoutes.feedback,
    builder: (context, state) => const FeedbackPage(),
  ),
];
