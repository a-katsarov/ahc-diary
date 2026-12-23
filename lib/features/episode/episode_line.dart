// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'episode_records.dart';
import 'episode_routes.dart';
import 'episode_text.dart';

/// Пристъп като ред в списък: вид, време, място, тежест и дадена помощ.
/// Докосването отваря подробностите или текущия пристъп.
class EpisodeLine extends ConsumerWidget {
  const EpisodeLine(
    this.episode, {
    super.key,
    required this.day,
    this.divider = true,
  });

  final Episode episode;

  /// Денят на списъка: начало от друг ден се изписва с датата.
  final Day day;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final childId = episode.childId;
    final parts = ref.watch(episodePartsProvider(childId)).value ?? const {};
    final aid = ref.watch(aidGivenProvider(childId)).value ?? const [];
    final plan = ref.watch(planItemsProvider(childId)).value ?? const [];
    final changes = ref.watch(planChangesProvider(childId)).value ?? const [];
    return AppListRow(
      divider: divider,
      leading: EpisodeMark(episode.type),
      title: [
        l10n.episodeKind(episode),
        ?l10n.seriesText(episode),
        context.durationText(episode, ref.watch(ruleContextProvider)),
      ].join(', '),
      subtitle: [
        context.startText(episode, day),
        l10n.bodyParts(parts[episode.id] ?? const {}),
        if (episode.severity case final severity?)
          l10n.severity(severity).toLowerCase(),
        for (final given in aid)
          if (given.episodeId == episode.id)
            l10n.aidText(given, givenPlanItem(given, plan, changes)),
      ].join(', '),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(
        episode.isOpen
            ? EpisodeRoutes.liveOf(episode.id)
            : EpisodeRoutes.details(episode.id),
      ),
    );
  }
}
