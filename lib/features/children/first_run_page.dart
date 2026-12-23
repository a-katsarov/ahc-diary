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
import '../../widgets/widgets.dart';
import '../backup/backup_routes.dart';
import '../doctor/doctor_routes.dart';
import '../feedback/crash_card.dart';
import '../quick_record/quick_record_pending.dart';
import '../settings/opened_archive.dart';
import '../video/unlinked_card.dart';
import 'children_routes.dart';

/// Първо стартиране: език, после дете или архив. Показва се на мястото на
/// разделите, докато няма нито едно дете.
class FirstRunPage extends ConsumerWidget {
  const FirstRunPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppPage(
      title: l10n.childWelcomeTitle,
      children: [
        AppCard(
          child: SegmentedChoice<AppLanguage>(
            label: l10n.settingsLanguage,
            values: AppLanguage.values,
            labelOf: (language) => switch (language) {
              AppLanguage.english => l10n.settingsLanguageEnglish,
              AppLanguage.bulgarian => l10n.settingsLanguageBulgarian,
            },
            selected: ref.watch(settingsProvider.select((s) => s.language)),
            onChanged: ref.read(settingsProvider.notifier).setLanguage,
          ),
        ),
        EmptyState(
          icon: Icons.groups_outlined,
          tone: BadgeTone.blue,
          title: l10n.childWelcomeAdd,
          body: l10n.childWelcomeBody,
        ),
        PrimaryButton(
          label: l10n.childAdd,
          icon: Icons.add,
          onPressed: () => context.push(ChildrenRoutes.add),
        ),
        SecondaryButton(
          label: l10n.childHaveArchive,
          onPressed: () => context.push(BackupRoutes.import),
        ),
        // Лекарят няма свое дете, а внася архиви от родители.
        SecondaryButton(
          label: l10n.doctorTitle,
          onPressed: () => context.push(DoctorRoutes.patients),
        ),
        // „Днес“ още не се показва: архив, който се отваря, и предишен срив.
        const OpenedArchiveCard(),
        const UnlinkedVideosCard(always: true),
        const CrashCard(),
        const QuickRecordQuestions(),
        Hint(l10n.childWelcomeNotice),
      ],
    );
  }
}
