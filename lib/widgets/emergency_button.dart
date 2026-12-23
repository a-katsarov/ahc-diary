// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/l10n.dart';
import '../features/emergency/emergency_routes.dart';

/// Спешната карта: в заглавната част на почти всеки екран.
class EmergencyButton extends StatelessWidget {
  const EmergencyButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.todayEmergencyCard,
    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    padding: EdgeInsets.zero,
    icon: Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFCC3446),
        boxShadow: [BoxShadow(color: Colors.white, spreadRadius: 2)],
      ),
      child: const Icon(Icons.emergency, size: 22, color: Colors.white),
    ),
    onPressed: () => context.push(EmergencyRoutes.card),
  );
}
