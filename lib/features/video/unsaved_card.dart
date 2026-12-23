// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../widgets/widgets.dart';
import 'unsaved_videos.dart';
import 'video_text.dart';

/// „Има незаписано видео“ за „Днес“ и за пристъпа. Без такова не заема място.
class UnsavedVideosCard extends ConsumerWidget {
  const UnsavedVideosCard({super.key, this.episodeId});

  /// Само за този пристъп; `null` е за всички.
  final String? episodeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(unsavedVideosProvider);
    final unsaved = ref.read(unsavedVideosProvider.notifier);
    final id = episodeId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.lost && id == null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(
                  l10n.videoLostTitle,
                  icon: Icons.videocam_off_outlined,
                ),
                Text(l10n.videoLostBody),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: l10n.videoLostOk,
                  onPressed: unsaved.forgetLost,
                ),
              ],
            ),
          ),
        for (final video in state.videos)
          if (id == null || video.episode.id == id)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CardTitle(
                    l10n.videoUnsavedTitle,
                    icon: Icons.videocam_outlined,
                  ),
                  Text(
                    '${context.formats.dayMonth(video.takenAt.day)}, '
                    '${context.formats.time(video.takenAt.time)}. '
                    '${switch (video.problem) {
                      final problem? => l10n.videoProblem(problem),
                      null => l10n.videoSaving,
                    }}',
                  ),
                  const SizedBox(height: 6),
                  Hint(l10n.videoKept),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: l10n.videoTryAgain,
                    onPressed: video.problem == null
                        ? null
                        : () async {
                            final problem = await unsaved.retry(video);
                            if (!context.mounted) return;
                            showMessage(
                              context,
                              problem == null
                                  ? l10n.videoSaved
                                  : l10n.videoProblem(problem),
                            );
                          },
                  ),
                  SecondaryButton(
                    label: l10n.videoDiscard,
                    danger: true,
                    onPressed: video.problem == null
                        ? null
                        : () => discardUnsaved(context, ref, video),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

/// Пита и изтрива заснетото. `true`, ако вече го няма.
Future<bool> discardUnsaved(
  BuildContext context,
  WidgetRef ref,
  UnsavedVideo video,
) async {
  final l10n = context.l10n;
  final unsaved = ref.read(unsavedVideosProvider.notifier);
  final agreed = await confirm(
    context,
    title: l10n.videoDiscardTitle,
    body: l10n.videoDiscardBody,
    confirmLabel: l10n.videoDiscard,
  );
  if (agreed) await unsaved.discard(video);
  return agreed;
}
