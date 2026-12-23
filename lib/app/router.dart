// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/backup/backup_routes.dart';
import '../features/children/children_routes.dart';
import '../features/daily/daily_routes.dart';
import '../features/details/details_routes.dart';
import '../features/doctor/doctor_routes.dart';
import '../features/emergency/emergency_routes.dart';
import '../features/episode/episode_routes.dart';
import '../features/feedback/feedback_routes.dart';
import '../features/more/more_routes.dart';
import '../features/quick_record/quick_record_routes.dart';
import '../features/reports/reports_routes.dart';
import '../features/settings/settings_routes.dart';
import '../features/setup/setup_routes.dart';
import '../features/today/today_routes.dart';
import '../features/treatment/treatment_routes.dart';
import '../features/video/video_routes.dart';
import 'home_shell.dart';

/// Събира маршрутите на функциите. Нов екран се добавя във файла
/// `*_routes.dart` на функцията, не тук.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: TodayRoutes.today,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: todayTabRoutes),
          StatefulShellBranch(routes: reportsTabRoutes),
          StatefulShellBranch(routes: treatmentTabRoutes),
          StatefulShellBranch(routes: moreTabRoutes),
        ],
      ),
      ...episodeRoutes,
      ...dailyRoutes,
      ...reportsRoutes,
      ...treatmentRoutes,
      ...emergencyRoutes,
      ...backupRoutes,
      ...quickRecordRoutes,
      ...settingsRoutes,
      ...feedbackRoutes,
      ...childrenRoutes,
      ...setupRoutes,
      ...videoRoutes,
      ...doctorRoutes,
      ...detailsRoutes,
    ],
    // Непознат адрес връща към „Днес“ вместо екран с техническа грешка.
    onException: (context, state, router) => router.go(TodayRoutes.today),
  );
  ref.onDispose(router.dispose);
  return router;
});
