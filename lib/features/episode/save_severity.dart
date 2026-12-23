// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../domain/enums.dart';
import 'episode_actions.dart';
import 'inline_undo.dart';
import 'save_queue.dart';

/// Записва степента от екрана [state]. Махнатата се връща с „Отмени“ до нея.
Future<void> saveSeverity(
  SaveQueue state,
  WidgetRef ref,
  String episodeId,
  Severity value,
) async {
  final l10n = state.context.l10n;
  final actions = ref.read(episodeActionsProvider);
  final undo = ref.read(episodeUndoProvider(episodeId).notifier);
  Future<void> Function()? back;
  if (!await state.save(
    () async => back = await actions.chooseSeverity(episodeId, value),
  )) {
    return;
  }
  if (back case final restore?) {
    undo.offer(
      UndoPlace.severity,
      l10n.episodeLogRemoved(l10n.severity(value)),
      restore,
    );
  } else {
    // Новият избор отменя старото „Отмени“: то би върнало махнатото под него.
    undo.clear(UndoPlace.severity);
  }
}
