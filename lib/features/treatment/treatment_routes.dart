// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import '../../domain/enums.dart';
import '../../domain/time.dart';
import 'intakes_page.dart';
import 'plan_item_page.dart';
import 'treatment_page.dart';

abstract final class TreatmentRoutes {
  static const treatment = '/treatment';
  static const add = '/plan-item/new';

  /// Нов ред, при който вече е ясно кога се дава.
  static String addFor(PlanRole role) => '$add?role=${role.name}';

  static String edit(String planItemId) => '/plan-item/edit/$planItemId';

  /// Приемите за [day]; без ден са за днес.
  static String intakes([Day? day]) =>
      day == null ? '/intakes' : '/intakes/$day';
}

/// Разделът „Лечение“ от долното меню.
final treatmentTabRoutes = <RouteBase>[
  GoRoute(
    path: TreatmentRoutes.treatment,
    builder: (context, state) => const TreatmentPage(),
  ),
];

final treatmentRoutes = <RouteBase>[
  GoRoute(
    path: TreatmentRoutes.add,
    builder: (context, state) => PlanItemPage(
      role: PlanRole.values.asNameMap()[state.uri.queryParameters['role']],
    ),
  ),
  GoRoute(
    path: '/plan-item/edit/:planItemId',
    builder: (context, state) =>
        PlanItemPage(planItemId: state.pathParameters['planItemId']),
  ),
  GoRoute(path: '/intakes', builder: (context, state) => const IntakesPage()),
  GoRoute(
    path: '/intakes/:day',
    builder: (context, state) =>
        IntakesPage(day: Day.parse(state.pathParameters['day']!)),
  ),
];
