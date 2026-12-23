// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/video/video_failure.dart';
import '../../domain/models.dart';

/// „1:05“.
String videoLength(Duration value) {
  final seconds = value.isNegative ? 0 : value.inSeconds;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

extension VideoText on AppLocalizations {
  /// „58 MB“, а под 10 с един знак след запетаята.
  String videoBytes(int bytes) {
    final megabytes = bytes / (1000 * 1000);
    final pattern = megabytes < 10 ? '0.0' : '0';
    return videoMegabytes(NumberFormat(pattern, localeName).format(megabytes));
  }

  String videoProblem(VideoProblem problem) => switch (problem) {
    VideoProblem.missing => videoMissing,
    VideoProblem.noKey => videoNoKey,
    VideoProblem.damaged => videoDamaged,
    VideoProblem.cannotSave => videoSaveError,
    VideoProblem.noSpace => videoSaveNoSpace,
    VideoProblem.keyLost => videoKeyLost,
    VideoProblem.cameraStopped => videoCameraStopped,
    VideoProblem.episodeDeleted => videoEpisodeDeleted,
    VideoProblem.inUse => videoInUse,
  };
}

extension VideoTitle on BuildContext {
  /// „22 декември, 14:05“.
  String videoTime(Attachment video) =>
      '${formats.dayMonth(video.taken.day)}, ${formats.time(video.taken.time)}';
}
