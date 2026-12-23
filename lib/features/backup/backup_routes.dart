// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import 'backup_page.dart';
import 'import_page.dart';

abstract final class BackupRoutes {
  static const backup = '/backup';
  static const import = '/import';
}

final backupRoutes = <RouteBase>[
  GoRoute(
    path: BackupRoutes.backup,
    builder: (context, state) => const BackupPage(),
  ),
  GoRoute(
    path: BackupRoutes.import,
    builder: (context, state) => const ImportPage(),
  ),
];
