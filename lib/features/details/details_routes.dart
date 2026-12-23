// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/foundation.dart' show ValueKey;
import 'package:go_router/go_router.dart';

import '../../domain/time.dart';
import 'detail.dart';
import 'details_page.dart';
import 'details_settings_page.dart';
import 'history_page.dart';
import 'observation_page.dart';
import 'photo_page.dart';
import 'take_photo_page.dart';

abstract final class DetailsRoutes {
  /// Подробностите на избраното дете.
  static const details = '/details';

  /// На едно дете или пациент; за пациент е само за четене.
  static String detailsFor(String childId) => '/details/of/$childId';

  /// Кои полета се показват за детето.
  static String settings(String childId) => '/details/settings/$childId';

  /// Ново измерване, проява, умение, процедура, изследване или посещение.
  /// [day] е денят, от който е отворено; без него се избира.
  static String add(String childId, Detail detail, {Day? day}) =>
      '/details/new/$childId/${detail.name}${day == null ? '' : '?day=$day'}';

  static String edit(String observationId) => '/details/edit/$observationId';

  /// Поправките на един запис и на това, което върви с него.
  static String history(String childId, String table, String recordId) =>
      '/details/history/$childId/$table/$recordId';

  /// Поправките на дневния запис: отговорите, състоянията и факторите.
  static String dayHistory(String childId, Day day) =>
      '/details/day-history/$childId/$day';

  static String takePhoto(String childId, String planItemId) =>
      '/details/photo/new/$childId/$planItemId';

  static String photo(String attachmentId) =>
      '/details/photo/view/$attachmentId';
}

final detailsRoutes = <RouteBase>[
  GoRoute(
    path: DetailsRoutes.details,
    builder: (context, state) => const DetailsPage(),
  ),
  GoRoute(
    path: '/details/of/:childId',
    builder: (context, state) =>
        DetailsPage(childId: state.pathParameters['childId']),
  ),
  GoRoute(
    path: '/details/settings/:childId',
    builder: (context, state) =>
        DetailsSettingsPage(childId: state.pathParameters['childId']!),
  ),
  GoRoute(
    path: '/details/new/:childId/:detail',
    redirect: (context, state) =>
        Detail.values
                .asNameMap()[state.pathParameters['detail']]
                ?.kinds
                .isNotEmpty ??
            false
        ? null
        : DetailsRoutes.details,
    builder: (context, state) => NewObservationPage(
      childId: state.pathParameters['childId']!,
      detail: Detail.values.byName(state.pathParameters['detail']!),
      day: switch (state.uri.queryParameters['day']) {
        final day? => Day.parse(day),
        null => null,
      },
    ),
  ),
  GoRoute(
    path: '/details/edit/:id',
    builder: (context, state) =>
        ObservationPage(observationId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: '/details/history/:childId/:table/:id',
    builder: (context, state) => HistoryPage(
      childId: state.pathParameters['childId']!,
      table: state.pathParameters['table']!,
      recordId: state.pathParameters['id'],
    ),
  ),
  GoRoute(
    path: '/details/day-history/:childId/:day',
    builder: (context, state) => HistoryPage(
      childId: state.pathParameters['childId']!,
      day: Day.parse(state.pathParameters['day']!),
    ),
  ),
  GoRoute(
    path: '/details/photo/new/:childId/:planItemId',
    builder: (context, state) => TakePhotoPage(
      // Друго дете е друг екран: камерата тръгва наново.
      key: ValueKey(state.uri.path),
      childId: state.pathParameters['childId']!,
      planItemId: state.pathParameters['planItemId']!,
    ),
  ),
  GoRoute(
    path: '/details/photo/view/:id',
    builder: (context, state) =>
        PhotoPage(attachmentId: state.pathParameters['id']!),
  ),
];
