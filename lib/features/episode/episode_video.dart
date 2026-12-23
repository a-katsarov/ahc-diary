// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../video/video_list.dart';

/// Единствената точка, през която видеото (етап H) се закача към пристъпа.
abstract interface class EpisodeVideo {
  /// Снима, без да спира часовника. Успешното видео добавя и събитие
  /// `EpisodeEventType.video` с часа си.
  Future<void> record(BuildContext context, WidgetRef ref, Episode episode);

  /// Вече заснетите: преглед и изтриване. Стои в текущия пристъп и в
  /// подробностите.
  Widget list(BuildContext context, Episode episode);
}

/// При `null` бутонът е изключен и пише, че още не е готово.
final episodeVideoProvider = Provider<EpisodeVideo?>(
  (ref) => const RecordedEpisodeVideo(),
);
