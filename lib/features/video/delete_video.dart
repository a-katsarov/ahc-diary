// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'video_providers.dart';

/// Пита и изтрива видеото завинаги. `true`, ако вече го няма.
Future<bool> deleteVideo(
  BuildContext context,
  WidgetRef ref,
  Attachment video,
) async {
  final l10n = context.l10n;
  final videos = ref.read(videoServiceProvider);
  final agreed = await confirm(
    context,
    title: l10n.videoDeleteTitle,
    body: l10n.videoDeleteBody,
    confirmLabel: l10n.videoDelete,
  );
  if (!agreed) return false;
  try {
    await videos.remove(video);
    if (context.mounted) showMessage(context, l10n.videoDeleted);
    return true;
  } on Object {
    if (context.mounted) showMessage(context, l10n.commonSaveError);
    return false;
  }
}
