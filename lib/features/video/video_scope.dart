// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'unsaved_videos.dart';
import 'video_providers.dart';

/// Почиства видеата при отваряне и при връщане в приложението.
class VideoScope extends ConsumerStatefulWidget {
  const VideoScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<VideoScope> createState() => _VideoScopeState();
}

class _VideoScopeState extends ConsumerState<VideoScope> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      // „Отмени“ може още да стои на екрана.
      onResume: () => unawaited(_onResume()),
    );
    unawaited(_onStart());
  }

  Future<void> _onStart() async {
    await _clean(Duration.zero);
    if (!mounted) return;
    try {
      await ref.read(unsavedVideosProvider.notifier).checkLost();
    } on Object {
      // Само за съобщението.
    }
  }

  Future<void> _onResume() async {
    final unsaved = ref.read(unsavedVideosProvider.notifier);
    await _clean(undoWindow);
    // Мястото може вече да се е освободило.
    await unsaved.retryAll();
  }

  Future<void> _clean(Duration window) async {
    try {
      await ref.read(videoStoreProvider).cleanTemporary();
    } on Object {
      // Ще се опита пак при следващото отваряне.
    }
    await _sweep(window);
  }

  Future<void> _sweep(Duration window) async {
    if (!mounted) return;
    try {
      await ref.read(videoSweepProvider)(window);
    } on Object {
      // Без съобщение: родителят няма какво да направи.
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
