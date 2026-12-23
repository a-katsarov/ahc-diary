// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../episode/episode_video.dart';
import 'delete_video.dart';
import 'unsaved_card.dart';
import 'video_providers.dart';
import 'video_routes.dart';
import 'video_text.dart';

/// Видеото, закачено към екраните на пристъпа.
class RecordedEpisodeVideo implements EpisodeVideo {
  const RecordedEpisodeVideo();

  @override
  Future<void> record(BuildContext context, WidgetRef ref, Episode episode) =>
      context.push(VideoRoutes.record(episode.id));

  @override
  Widget list(BuildContext context, Episode episode) =>
      _EpisodeVideos(episode.id);
}

class _EpisodeVideos extends ConsumerWidget {
  const _EpisodeVideos(this.episodeId);

  final String episodeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      UnsavedVideosCard(episodeId: episodeId),
      VideoListCard(
        ref.watch(episodeVideosProvider(episodeId)).value ?? const [],
        onDelete: (video) => deleteVideo(context, ref, video),
      ),
    ],
  );
}

/// Видеата едно под друго; без видеа не заема място. Без [onDelete] са само
/// за гледане.
class VideoListCard extends ConsumerWidget {
  const VideoListCard(this.attachments, {super.key, this.onDelete});

  final List<Attachment> attachments;
  final void Function(Attachment video)? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final videos = [
      for (final attachment in attachments)
        if (attachment.kind == AttachmentKind.video) attachment,
    ];
    if (videos.isEmpty) return const SizedBox.shrink();
    final store = ref.watch(videoStoreProvider);
    final delete = onDelete;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.videoListTitle),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              for (final (index, video) in videos.indexed)
                if (store.has(video.fileName) case final here)
                  AppListRow(
                    divider: index > 0,
                    leading: IconBadge(
                      here ? Icons.play_arrow : Icons.videocam_off_outlined,
                      here ? BadgeTone.blue : BadgeTone.slate,
                    ),
                    title: context.videoTime(video),
                    subtitle: here
                        ? [
                            if (video.durationSeconds case final seconds?)
                              l10n.videoLengthLabel(
                                videoLength(Duration(seconds: seconds)),
                              ),
                            l10n.videoBytes(video.byteSize),
                          ].join(', ')
                        : l10n.videoMissing,
                    trailing: delete == null
                        ? null
                        : IconButton(
                            tooltip: l10n.videoDeleteOne(
                              context.videoTime(video),
                            ),
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => delete(video),
                          ),
                    onTap: here
                        ? () => context.push(VideoRoutes.play(video.id))
                        : null,
                  ),
            ],
          ),
        ),
      ],
    );
  }
}
