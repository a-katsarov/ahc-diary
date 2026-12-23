// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import 'record_page.dart';
import 'video_page.dart';

abstract final class VideoRoutes {
  static String record(String episodeId) => '/video/record/$episodeId';
  static String play(String videoId) => '/video/play/$videoId';
}

final videoRoutes = <RouteBase>[
  GoRoute(
    path: '/video/record/:id',
    builder: (context, state) =>
        RecordVideoPage(episodeId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: '/video/play/:id',
    builder: (context, state) =>
        VideoPage(videoId: state.pathParameters['id']!),
  ),
];
