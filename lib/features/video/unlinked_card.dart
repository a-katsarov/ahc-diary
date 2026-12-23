// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import '../backup/backup_routes.dart';
import 'video_providers.dart';

/// Видеа и снимки от предишния дневник, за които в този няма запис. Трият се
/// само оттук. Без такива не заема място.
class UnlinkedVideosCard extends ConsumerWidget {
  const UnlinkedVideosCard({super.key, this.always = false});

  /// В „Архив“ се вижда и след „Остави ги засега“.
  final bool always;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final names = ref.watch(unlinkedVideosProvider).value ?? const [];
    final isHidden = ref.watch(
      settingsProvider.select((s) => s.hidesUnlinkedVideos),
    );
    if (names.isEmpty || isHidden && !always) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.videoUnlinkedTitle, icon: Icons.videocam_outlined),
          Text(l10n.videoUnlinkedBody(names.length)),
          const SizedBox(height: 12),
          SecondaryButton(
            label: l10n.databaseMissingImport,
            onPressed: () => context.push(BackupRoutes.import),
          ),
          if (!isHidden)
            SecondaryButton(
              label: l10n.videoUnlinkedLater,
              onPressed: () {
                // Пропуснат запис само връща картата при следващото отваряне.
                ref
                    .read(settingsProvider.notifier)
                    .hideUnlinkedVideos()
                    .ignore();
                showMessage(context, l10n.videoUnlinkedKept(l10n.backupTitle));
              },
            ),
          SecondaryButton(
            label: l10n.videoUnlinkedDelete,
            danger: true,
            onPressed: () => _delete(context, ref, names),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    List<String> names,
  ) async {
    final l10n = context.l10n;
    final videos = ref.read(videoServiceProvider);
    final agreed = await confirm(
      context,
      title: l10n.videoUnlinkedDeleteTitle(names.length),
      body: l10n.videoUnlinkedDeleteBody,
      confirmLabel: l10n.videoUnlinkedDelete,
    );
    if (!agreed) return;
    var isDone = false;
    try {
      await videos.deleteUnlinked(names);
      isDone = !(await videos.unlinked()).any(names.contains);
    } on Object {
      // Останалите се виждат пак в картата.
    }
    if (!context.mounted) return;
    ref.invalidate(unlinkedVideosProvider);
    showMessage(
      context,
      isDone ? l10n.videoUnlinkedDeleted : l10n.videoUnlinkedNotDeleted,
    );
  }
}
