// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import 'emergency_edit_page.dart';
import 'emergency_page.dart';

abstract final class EmergencyRoutes {
  static const card = '/emergency';
  static const edit = '/emergency/edit';

  /// Същата форма, само с контактите.
  static const contacts = '/emergency/contacts';
}

final emergencyRoutes = <RouteBase>[
  GoRoute(
    path: EmergencyRoutes.card,
    builder: (context, state) => const EmergencyPage(),
  ),
  GoRoute(
    path: EmergencyRoutes.edit,
    builder: (context, state) => const EmergencyEditPage(),
  ),
  GoRoute(
    path: EmergencyRoutes.contacts,
    builder: (context, state) => const EmergencyEditPage(contactsOnly: true),
  ),
];
