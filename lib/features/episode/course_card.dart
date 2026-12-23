// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'episode_actions.dart';
import 'episode_records.dart';
import 'episode_text.dart';
import 'episode_times.dart';
import 'inline_undo.dart';
import 'save_queue.dart';

/// „Ход на пристъпа“: всичко с час. Грешно докосване се маха оттук, а
/// „Отмени“ е на мястото му, за да не закрива бутона за край.
class CourseCard extends ConsumerStatefulWidget {
  const CourseCard(this.record, {super.key});

  final EpisodeRecord record;

  @override
  ConsumerState<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends ConsumerState<CourseCard> with SaveQueue {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final record = widget.record;
    final episode = record.episode;
    final firstType = record.events
        .where((e) => e.type == EpisodeEventType.typeChanged)
        .firstOrNull;
    final rows = <(Moment, String, EpisodeEvent?)>[
      (episode.start, l10n.episodeLogStart, null),
      for (final event in record.events)
        (
          event.moment,
          l10n.episodeEvent(event, firstType: event.id == firstType?.id),
          event,
        ),
      for (final given in record.aid) ..._aidRows(given),
      if (episode.end case final end? when !episode.isEndUnknown)
        (end, l10n.episodeLogEnd, null),
    ];
    // Подредбата пази реда на редовете с еднакъв час.
    final sorted = [...rows.indexed]
      ..sort((a, b) {
        final byTime = a.$2.$1.compareTo(b.$2.$1);
        return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
      });
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (_, (moment, text, event))) in sorted.indexed)
            AppListRow(
              divider: index > 0,
              title: text,
              subtitle: context.momentText(moment, episode.start.day),
              trailing: event == null
                  ? null
                  : IconButton(
                      tooltip: l10n.episodeLogRemove(text),
                      icon: const Icon(Icons.close),
                      onPressed: () => _remove(event, text),
                    ),
            ),
          InlineUndo(episode.id, UndoPlace.course, inCard: true),
        ],
      ),
    );
  }

  Iterable<(Moment, String, EpisodeEvent?)> _aidRows(AidGiven given) sync* {
    final l10n = context.l10n;
    final item = widget.record.planItemOf(given);
    final text = l10n.aidText(given, item);
    yield (
      given.start,
      switch (given.categoryOr(item)) {
        PlanCategory.oxygen => l10n.episodeLogOxygenOn(text),
        PlanCategory.measure => l10n.episodeLogTried(text),
        _ => l10n.episodeLogGiven(text),
      },
      null,
    );
    if (given.end case final end?) {
      yield (
        end,
        l10n.episodeLogOxygenOff(
          context.formats.duration(end.utc.difference(given.givenAt)),
        ),
        null,
      );
    }
  }

  Future<void> _remove(EpisodeEvent event, String text) async {
    final actions = ref.read(episodeActionsProvider);
    final undo = ref.read(episodeUndoProvider(event.episodeId).notifier);
    final removed = context.l10n.episodeLogRemoved(text);
    Future<void> Function()? back;
    if (await save(() async => back = await actions.removeEvent(event))) {
      undo.offer(UndoPlace.course, removed, back!);
    }
  }
}
