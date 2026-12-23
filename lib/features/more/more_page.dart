// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../widgets/widgets.dart';
import '../backup/backup_routes.dart';
import '../backup/last_backup.dart';
import '../children/children_routes.dart';
import '../details/details_routes.dart';
import '../doctor/doctor_routes.dart';
import '../emergency/emergency_routes.dart';
import '../feedback/feedback_routes.dart';
import '../quick_record/quick_record_routes.dart';
import '../reports/reports_routes.dart';
import '../settings/settings_routes.dart';
import '../setup/setup_routes.dart';
import '../setup/setup_state.dart';

class MorePage extends ConsumerWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unfinished = ref.watch(activeSetupProvider);
    final rows = [
      if (unfinished != null)
        (
          Icons.checklist,
          BadgeTone.navy,
          l10n.setupFinishTitle,
          l10n.setupFinishHint,
          () => context.push(SetupRoutes.of(unfinished.childId)),
        ),
      (
        Icons.people_outline,
        BadgeTone.navy,
        l10n.moreChildren,
        l10n.moreChildrenHint,
        () => context.push(ChildrenRoutes.list),
      ),
      (
        Icons.tune,
        BadgeTone.plum,
        l10n.detailsTitle,
        l10n.detailsMoreHint,
        () => context.push(DetailsRoutes.details),
      ),
      (
        Icons.emergency,
        BadgeTone.crimson,
        l10n.emergencyTitle,
        l10n.moreEmergencyHint,
        () => context.push(EmergencyRoutes.card),
      ),
      (
        Icons.assignment_outlined,
        BadgeTone.blue,
        l10n.reportsDoctorReport,
        l10n.moreReportHint,
        () => context.push(ReportsRoutes.doctorReport),
      ),
      (
        Icons.backup_outlined,
        BadgeTone.green,
        l10n.moreBackup,
        l10n.moreBackupHint,
        () => context.push(BackupRoutes.backup),
      ),
      (
        Icons.download_outlined,
        BadgeTone.leaf,
        l10n.backupImportTitle,
        l10n.moreImportHint,
        () => context.push(BackupRoutes.import),
      ),
      (
        Icons.medical_information_outlined,
        BadgeTone.navy,
        l10n.doctorTitle,
        l10n.doctorMoreHint,
        () => context.push(DoctorRoutes.patients),
      ),
      (
        Icons.lock_outline,
        BadgeTone.slate,
        l10n.quickRecordTitle,
        l10n.quickRecordMoreHint,
        () => context.push(QuickRecordRoutes.lockScreen),
      ),
      (
        Icons.settings_outlined,
        BadgeTone.slate,
        l10n.settingsTitle,
        l10n.moreSettingsHint,
        () => context.push(SettingsRoutes.settings),
      ),
      (
        Icons.edit_note,
        BadgeTone.blue,
        l10n.feedbackTitle,
        l10n.feedbackMoreHint,
        () => context.push(FeedbackRoutes.feedback),
      ),
      (
        Icons.description_outlined,
        BadgeTone.slate,
        l10n.moreLicenses,
        l10n.moreLicensesHint,
        () => showLicensePage(
          context: context,
          applicationName: l10n.appName,
          useRootNavigator: true,
        ),
      ),
    ];
    return AppPage(
      title: l10n.moreTitle,
      actions: const [EmergencyButton()],
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              for (final (index, (icon, tone, title, hint, open))
                  in rows.indexed)
                AppListRow(
                  divider: index > 0,
                  leading: IconBadge(icon, tone),
                  title: title,
                  subtitle: hint,
                  onTap: open,
                ),
            ],
          ),
        ),
        const LastBackupHint(),
        Hint(l10n.appName, textAlign: TextAlign.center),
      ],
    );
  }
}
