// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/foundation.dart' show ValueKey;
import 'package:go_router/go_router.dart';

import 'episode_details_page.dart';
import 'episode_live_page.dart';
import 'episode_past_page.dart';

abstract final class EpisodeRoutes {
  /// Текущият пристъп на избраното дете; при няколко, последният.
  static const live = '/episode/live';

  /// Определен текущ пристъп, когато са повече от един.
  static String liveOf(String episodeId) => '/episode/live/$episodeId';

  /// Отворен с докосване от „Днес“: кратко изчаква второто от две бързи.
  static String fromToday(String episodeId) => '${liveOf(episodeId)}?tap=1';

  /// Добавяне на минал пристъп.
  static const past = '/episode/past';

  /// Въпросите след пристъпа и поправка на записан пристъп.
  static String details(String episodeId) => '/episode/details/$episodeId';

  /// Същият екран веднага след края: първо кратките въпроси.
  static String questions(String episodeId) => '${details(episodeId)}?new=1';
}

final episodeRoutes = <RouteBase>[
  GoRoute(
    path: EpisodeRoutes.live,
    builder: (context, state) => const EpisodeLivePage(),
  ),
  GoRoute(
    path: '/episode/live/:episodeId',
    builder: (context, state) => EpisodeLivePage(
      key: ValueKey(state.pathParameters['episodeId']),
      episodeId: state.pathParameters['episodeId'],
      justTapped: state.uri.queryParameters.containsKey('tap'),
    ),
  ),
  GoRoute(
    path: EpisodeRoutes.past,
    builder: (context, state) => const EpisodePastPage(),
  ),
  GoRoute(
    path: '/episode/details/:episodeId',
    builder: (context, state) => EpisodeDetailsPage(
      key: ValueKey(state.pathParameters['episodeId']),
      episodeId: state.pathParameters['episodeId']!,
      isNew: state.uri.queryParameters.containsKey('new'),
    ),
  ),
];
