// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'episode_actions.dart';
import 'episode_text.dart';
import 'inline_undo.dart';

/// „Още продължава“: маха края, с „Отмени“. Ако краят е отдавна, първо пита,
/// защото целият изминал час ще се брои за пристъп. [save] е опашката на
/// екрана. `true`, ако пристъпът пак тече.
Future<bool> reopenEpisode(
  BuildContext context,
  WidgetRef ref,
  Episode episode,
  Future<bool> Function(Future<void> Function() action) save,
) async {
  final l10n = context.l10n;
  final actions = ref.read(episodeActionsProvider);
  final undo = ref.read(episodeUndoProvider(episode.id).notifier);
  final ago = actions.now().utc.difference(episode.endedAt!);
  if (ago > const Duration(hours: 1)) {
    final end = context.momentText(episode.end!, ref.read(todayProvider));
    final sure = await confirm(
      context,
      title: l10n.episodeReopenTitle,
      body: l10n.episodeReopenBody(end),
      confirmLabel: l10n.episodeReopen,
    );
    if (!sure) return false;
  }
  if (!await save(() => actions.reopen(episode.id))) return false;
  undo.offer(
    UndoPlace.top,
    l10n.episodeReopened,
    () => actions.restoreEnd(episode),
  );
  return true;
}

/// Пристъп над едно денонощие се записва само след потвърждение: по-често е
/// сбъркана дата.
Future<bool> confirmLongEpisode(
  BuildContext context, {
  required String start,
  required String end,
}) => confirm(
  context,
  title: context.l10n.episodeLongTitle,
  body: context.l10n.episodeLongBody(start, end),
  confirmLabel: context.l10n.commonYes,
  cancelLabel: context.l10n.episodeLongFix,
);
