// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import 'converters.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Children,
    Episodes,
    EpisodeEvents,
    EpisodeParts,
    AidGivenTable,
    DayEntries,
    DayStates,
    Exposures,
    PlanItems,
    PlanChanges,
    Intakes,
    Observations,
    Attachments,
    RecordChanges,
    DeletedChildren,
    LocalValues,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Изтритото се презаписва с нули, а не остава в свободните страници.
      await customStatement('PRAGMA secure_delete = ON');
    },
  );
}
