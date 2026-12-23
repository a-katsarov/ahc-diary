// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'details_routes.dart';

/// Бутонът „История на поправките“ на екрана на един запис.
class HistoryLink extends StatelessWidget {
  /// [table] е името на таблицата, например `episodes`.
  HistoryLink.record({
    super.key,
    required String childId,
    required String table,
    required String recordId,
  }) : _location = DetailsRoutes.history(childId, table, recordId);

  HistoryLink.day({super.key, required String childId, required Day day})
    : _location = DetailsRoutes.dayHistory(childId, day);

  final String _location;

  @override
  Widget build(BuildContext context) => SecondaryButton(
    label: context.l10n.detailsHistory,
    icon: Icons.history,
    onPressed: () => context.push(_location),
  );
}
