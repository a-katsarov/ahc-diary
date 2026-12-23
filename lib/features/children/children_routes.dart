// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';

import 'child_page.dart';
import 'children_page.dart';

abstract final class ChildrenRoutes {
  static const list = '/children';
  static const add = '/children/new';

  static String edit(String childId) => '/children/edit/$childId';
}

final childrenRoutes = <RouteBase>[
  GoRoute(
    path: ChildrenRoutes.list,
    builder: (context, state) => const ChildrenPage(),
  ),
  GoRoute(
    path: ChildrenRoutes.add,
    builder: (context, state) => const ChildPage(),
  ),
  GoRoute(
    path: '/children/edit/:childId',
    builder: (context, state) =>
        ChildPage(childId: state.pathParameters['childId']),
  ),
];
