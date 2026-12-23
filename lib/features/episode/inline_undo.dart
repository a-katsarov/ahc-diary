// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'save_queue.dart';

/// Къде на екрана стои „Отмени“: до това, което е махнато.
enum UndoPlace { top, severity, happenings, aid, course }

typedef UndoEntry = ({
  UndoPlace place,
  String text,
  DateTime at,
  Future<void> Function() undo,

  /// Защо сега не може да се отмени; `null`, когато може.
  String? Function()? blockedBy,
});

/// Последното махнато от един пристъп. Не е съобщение отдолу, защото то би
/// закрило „Пристъпът свърши“.
final episodeUndoProvider =
    NotifierProvider.family<EpisodeUndo, UndoEntry?, String>(EpisodeUndo.new);

class EpisodeUndo extends Notifier<UndoEntry?> {
  EpisodeUndo(this.episodeId);

  final String episodeId;

  @override
  UndoEntry? build() => null;

  void offer(
    UndoPlace place,
    String text,
    Future<void> Function() undo, {
    String? Function()? blockedBy,
  }) => state = (
    place: place,
    text: text,
    at: ref.read(clockProvider)(),
    undo: undo,
    blockedBy: blockedBy,
  );

  /// С [place] маха само предложеното там.
  void clear([UndoPlace? place]) {
    if (place == null || state?.place == place) state = null;
  }
}

class InlineUndo extends ConsumerStatefulWidget {
  const InlineUndo(
    this.episodeId,
    this.place, {
    super.key,
    this.inCard = false,
  });

  final String episodeId;
  final UndoPlace place;

  /// Вече е в карта: само ред с черта отгоре.
  final bool inCard;

  @override
  ConsumerState<InlineUndo> createState() => _InlineUndoState();
}

class _InlineUndoState extends ConsumerState<InlineUndo> with SaveQueue {
  /// Приема се едно докосване: повторната отмяна би направила втори запис.
  bool _running = false;

  Future<void> _undo(UndoEntry entry) async {
    // И преди прерисуването: две докосвания може да дойдат в един кадър.
    if (_running) return;
    if (entry.blockedBy?.call() case final reason?) {
      showMessage(context, reason);
      return;
    }
    setState(() => _running = true);
    final notifier = ref.read(episodeUndoProvider(widget.episodeId).notifier);
    if (await save(entry.undo)) notifier.clear();
    if (mounted) setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final entry = ref.watch(episodeUndoProvider(widget.episodeId));
    final now = ref.watch(clockProvider)();
    if (entry == null ||
        entry.place != widget.place ||
        now.difference(entry.at) > const Duration(minutes: 10)) {
      return const SizedBox.shrink();
    }
    final row = AppListRow(
      divider: widget.inCard,
      title: entry.text,
      trailing: TextButton(
        onPressed: _running ? null : () => _undo(entry),
        child: Text(context.l10n.commonUndo),
      ),
    );
    return widget.inCard
        ? row
        : AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: row,
          );
  }
}
