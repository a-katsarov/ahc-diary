// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/backup/sync_state.dart';
import '../../data/providers.dart';
import '../children/child_deletion.dart';
import 'unsaved_videos.dart';
import 'video_providers.dart';

/// След изтриване на дете или пациент: файловете му и каквото се помни за
/// архивите му.
final videoCleanupProvider = Provider<ChildDeletedHook>(
  (ref) => (traces) async {
    final videos = ref.read(videoServiceProvider);
    final left = <String>[];
    for (final name in traces.attachmentFiles) {
      if (!await videos.deleteFile(name)) left.add(name);
    }
    await ref.read(unsavedVideosProvider.notifier).forgetChild(traces.childId);
    final settings = ref.read(settingsStoreProvider);
    await SyncState.read(settings).without(traces.childId).write(settings);
    // Изтриването не е докрай: повтаря се при следващото отваряне.
    if (left.isNotEmpty) throw const FileSystemException('video');
  },
);
