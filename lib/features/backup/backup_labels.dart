// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../data/backup/backup_failure.dart';
import '../../domain/enums.dart';
import 'export_sheets.dart';

/// Надписи, които трябват само на износа и внасянето.
extension BackupLabels on AppLocalizations {
  String exportSheet(ExportSheet value) => switch (value) {
    ExportSheet.episodes => backupSheetEpisodes,
    ExportSheet.days => backupSheetDays,
    ExportSheet.plan => backupSheetPlan,
    ExportSheet.intakes => backupSheetIntakes,
    ExportSheet.aid => backupSheetAid,
    ExportSheet.course => backupSheetCourse,
    ExportSheet.observations => backupSheetObservations,
    ExportSheet.changes => backupSheetChanges,
    ExportSheet.summary => backupSheetSummary,
    ExportSheet.fields => backupSheetFields,
  };

  String dayStatusText(EpisodeDayStatus value) => switch (value) {
    EpisodeDayStatus.none => dailyStatusNone,
    EpisodeDayStatus.allRecorded => dailyStatusAll,
    EpisodeDayStatus.mayHaveMissed => dailyStatusMissed,
  };

  String planRole(PlanRole value) => switch (value) {
    PlanRole.ongoing => treatmentOngoing,
    PlanRole.duringEpisode => treatmentDuring,
  };

  String backupProblem(BackupProblem value) => switch (value) {
    BackupProblem.notBackup => backupErrorNotBackup,
    BackupProblem.newerVersion => backupErrorNewer,
    BackupProblem.cannotOpen => backupErrorCannotOpen,
    BackupProblem.noSpace => videoFromArchiveSpace,
    BackupProblem.tooLarge => backupErrorTooLarge,
    BackupProblem.unreadable => settingsArchiveUnreadable,
    BackupProblem.invalidContent => backupErrorInvalid,
    BackupProblem.changedMeanwhile => backupErrorChanged,
    BackupProblem.noUndo => backupErrorNoUndo,
    BackupProblem.undoneInPart => backupUndoneInPart,
    BackupProblem.cannotCreate => backupErrorCreate,
  };
}
