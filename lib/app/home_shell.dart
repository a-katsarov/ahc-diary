// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../features/children/first_run_page.dart';
import 'l10n.dart';

/// Долното меню с четирите раздела.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Пациентите на лекар също са дневници: тогава разделите остават.
    final children = ref.watch(childrenProvider).value;
    final patients = ref.watch(patientsProvider).value;
    // Записва се още при първото дете, а не чак при следващото отваряне.
    for (final provider in [childrenProvider, patientsProvider]) {
      ref.listen(provider, (_, next) {
        if (next.value?.isEmpty ?? true) return;
        ref.read(settingsProvider.notifier).setHasDiary(true).ignore();
      });
    }
    if (children == null || patients == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (children.isEmpty && patients.isEmpty) return const FirstRunPage();
    final l10n = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        // Второ докосване връща в началото на раздела.
        onDestinationSelected: (index) =>
            shell.goBranch(index, initialLocation: index == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart),
            label: l10n.navReports,
          ),
          NavigationDestination(
            icon: const Icon(Icons.medication_outlined),
            selectedIcon: const Icon(Icons.medication),
            label: l10n.navTreatment,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu),
            label: l10n.navMore,
          ),
        ],
      ),
    );
  }
}
