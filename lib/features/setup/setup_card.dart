// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'setup_routes.dart';
import 'setup_state.dart';
import 'setup_steps.dart';

/// „Довърши настройката“ в „Днес“, докато не се довърши или махне.
class SetupCard extends ConsumerWidget {
  const SetupCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(activeSetupProvider);
    if (progress == null || progress.hidden) return const SizedBox.shrink();
    // Преди лечението не се знае дали има напомняния.
    final children = ref.watch(childrenProvider).value ?? const <Child>[];
    final child = children.where((c) => c.id == progress.childId).firstOrNull;
    if (child == null ||
        !ref.watch(planItemsProvider(progress.childId)).hasValue) {
      return const SizedBox.shrink();
    }
    final step = currentSetupStep(
      progress.step,
      setupSteps(
        whole: progress.whole,
        reminders: SetupFacts.watch(ref, child, progress).scheduled.isNotEmpty,
      ),
    );
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            l10n.setupFinishTitle,
            icon: isLargeText(context) ? null : Icons.checklist,
            tone: BadgeTone.navy,
          ),
          Text(l10n.setupFinishBody(l10n.setupStepTitle(step))),
          const SizedBox(height: 12),
          SecondaryButton(
            label: l10n.setupResume,
            onPressed: () => context.push(SetupRoutes.of(progress.childId)),
          ),
          SecondaryButton(
            label: l10n.setupHide,
            onPressed: () async {
              try {
                await ref
                    .read(setupProvider.notifier)
                    .save(progress.copyWith(hidden: true));
              } on Object {
                if (context.mounted) {
                  showMessage(context, l10n.commonSaveError);
                }
                return;
              }
              if (context.mounted) showMessage(context, l10n.setupHidden);
            },
          ),
        ],
      ),
    );
  }
}
