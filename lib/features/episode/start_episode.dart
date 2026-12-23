// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../widgets/widgets.dart';
import 'episode_actions.dart';
import 'episode_routes.dart';

final _starting = <String>{};

/// „Пристъп сега“: първо записва часа на докосването, после отваря екрана.
/// Двойно докосване не прави втори пристъп.
Future<void> startEpisodeNow(
  BuildContext context,
  WidgetRef ref,
  String childId,
) async {
  final actions = ref.read(episodeActionsProvider);
  final at = actions.now();
  if (!_starting.add(childId)) return;
  final router = GoRouter.of(context);
  try {
    final open = await actions.openEpisode(childId);
    final id = open?.id ?? await actions.start(childId, at);
    final location = EpisodeRoutes.fromToday(id);
    final here = router.routerDelegate.currentConfiguration.uri.path;
    here.startsWith(EpisodeRoutes.live)
        ? router.pushReplacement(location)
        : router.push(location);
  } on Object {
    if (context.mounted) showMessage(context, context.l10n.commonSaveError);
  } finally {
    _starting.remove(childId);
  }
}
