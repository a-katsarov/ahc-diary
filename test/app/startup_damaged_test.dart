// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/startup_error.dart';

void main() =>
    testWidgets('истинско стартиране: базата е повредена', (tester) async {
      await expectDatabaseError(
        tester,
        problem: DatabaseProblem.cannotRead,
        hasFile: true,
        key: generateDatabaseKey(),
      );
    });
