// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../video/unsaved_videos.dart';
import 'episode_records.dart';
import 'episode_routes.dart';
import 'episode_text.dart';
import 'inline_undo.dart';
import 'move_episode.dart';
import 'save_queue.dart';

/// „Премести при друго дете“, за запис при грешното дете, например от
/// заключения екран. С едно собствено дете не заема място.
class MoveEpisodeButton extends ConsumerStatefulWidget {
  const MoveEpisodeButton(
    this.record, {
    super.key,
    this.beforeMove,
    this.onLeaving,
  });

  final EpisodeRecord record;

  /// Дописва незаписаното на екрана; `false` спира местенето.
  final Future<bool> Function()? beforeMove;

  /// Старият запис изчезва: екранът се пази цял, докато се смени.
  final ValueChanged<bool>? onLeaving;

  @override
  ConsumerState<MoveEpisodeButton> createState() => _MoveEpisodeButtonState();
}

class _MoveEpisodeButtonState extends ConsumerState<MoveEpisodeButton>
    with SaveQueue {
  bool _moving = false;

  Episode get _episode => widget.record.episode;

  @override
  Widget build(BuildContext context) {
    final others = [
      for (final child in ref.watch(childrenProvider).value ?? const <Child>[])
        if (child.id != _episode.childId) child,
    ];
    if (others.isEmpty) return const SizedBox.shrink();
    return SecondaryButton(
      label: context.l10n.episodeMove,
      icon: isLargeText(context) ? null : Icons.swap_horiz,
      onPressed: _moving ? null : () => _start(others),
    );
  }

  Future<void> _start(List<Child> others) async {
    final l10n = context.l10n;
    if (_hasUnsavedVideo(ref.read(unsavedVideosProvider), _episode.id)) {
      showMessage(context, l10n.episodeMoveUnsavedVideo);
      return;
    }
    // Планът остава при старото дете: без отговор сега количеството се губи.
    final open = [
      for (final given in widget.record.aid)
        if (given.actualAmount == null &&
            l10n.aidPlanAmount(given, widget.record.planItemOf(given)) != null)
          l10n.aidName(given, widget.record.planItemOf(given)),
    ];
    if (open.isNotEmpty) {
      showMessage(context, l10n.episodeMoveUnconfirmed(open.join(', ')));
      return;
    }
    final child = await _choose(others);
    if (child == null || !mounted) return;
    if (!(await widget.beforeMove?.call() ?? true) || !mounted) return;
    await _move(child);
  }

  Future<Child?> _choose(List<Child> others) {
    final l10n = context.l10n;
    return showDialog<Child>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(
          l10n.episodeMove,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.episodeMoveBody),
            const SizedBox(height: 16),
            for (final child in others)
              SecondaryButton(
                label: child.name,
                onPressed: () => Navigator.pop(context, child),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }

  Future<void> _move(Child child) async {
    final l10n = context.l10n;
    final record = widget.record;
    final old = _episode;
    final mover = ref.read(moveEpisodeProvider);
    final router = GoRouter.of(context);
    // „Отмени“ се натиска от друг екран, когато този вече го няма.
    final container = ProviderScope.containerOf(context, listen: false);
    Future<void> show(String id, String childId) async {
      // При текущ пристъп се избира и детето, иначе „Днес“ показва другото.
      if (old.isOpen) {
        await container.read(settingsProvider.notifier).setActiveChild(childId);
      }
      router.pushReplacement(
        old.isOpen ? EpisodeRoutes.liveOf(id) : EpisodeRoutes.details(id),
      );
    }

    setState(() => _moving = true);
    widget.onLeaving?.call(true);
    late String moved;
    late Set<(String, int)> before;
    final done = await save(() async {
      moved = await mover.move(record, child.id);
      before = await mover.trace(moved);
    });
    if (!done) {
      widget.onLeaving?.call(false);
      if (mounted) setState(() => _moving = false);
      return;
    }
    container.read(episodeUndoProvider(moved).notifier).offer(
      UndoPlace.top,
      l10n.episodeMoved(child.name),
      () async {
        final back = await mover.undo(
          moved: moved,
          originalId: old.id,
          originalChild: old.childId,
          before: before,
        );
        await show(back, old.childId);
      },
      blockedBy: () =>
          _hasUnsavedVideo(container.read(unsavedVideosProvider), moved)
          ? l10n.episodeMoveUnsavedVideo
          : null,
    );
    await show(moved, child.id);
  }
}

/// Видеото се записва към пристъпа по номер, а местенето го сменя.
bool _hasUnsavedVideo(UnsavedVideosState unsaved, String episodeId) =>
    unsaved.videos.any((video) => video.episode.id == episodeId);
