// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../treatment/plan_text.dart';
import '../treatment/treatment_routes.dart';
import 'episode_actions.dart';
import 'episode_records.dart';
import 'episode_text.dart';
import 'save_queue.dart';

/// Какво е дадено: средствата при пристъп от плана и „Нещо друго“.
/// Докосването записва часа веднага; количеството се потвърждава после.
class AidPanel extends ConsumerStatefulWidget {
  const AidPanel({
    super.key,
    required this.record,
    required this.live,
    required this.onDone,
  });

  final EpisodeRecord record;

  /// По време на пристъпа часът е сега, после е началото и се поправя.
  final bool live;

  /// Получава записаното или `null`, когато няма какво да се допълва.
  final ValueChanged<String?> onDone;

  @override
  ConsumerState<AidPanel> createState() => _AidPanelState();
}

class _AidPanelState extends ConsumerState<AidPanel> with SaveQueue {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final episode = widget.record.episode;
    final day = widget.live ? ref.watch(todayProvider) : episode.start.day;
    // Доза и концентрация от този ден: насрочената промяна още не важи.
    final changes = ref.watch(planChangesProvider(episode.childId));
    final items = [
      if (changes.hasValue)
        for (final item in widget.record.plan)
          if (item.role == PlanRole.duringEpisode && item.isActiveOn(day))
            planItemOn(item, changes.requireValue, day),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            widget.live
                ? l10n.episodeAidTitle(
                    context.formats.time(
                      ref.read(episodeActionsProvider).now().time,
                    ),
                  )
                : l10n.episodeAidTitlePast,
          ),
          if (!changes.hasValue)
            AsyncContent(value: changes, builder: (_) => const SizedBox())
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l10n.episodeAidNone),
            ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ChoiceTile(
                label: [
                  _name(item),
                  if (l10n.planAmount(item) case final amount?)
                    l10n.amountText(amount),
                ].join(', '),
                hint: _detail(item),
                icon: item.category.symbolFor(item.role).icon,
                tone: item.category.symbolFor(item.role).tone,
                onTap: () => _give(item),
              ),
            ),
          SecondaryButton(
            label: l10n.episodeAidOther,
            icon: Icons.add,
            onPressed: () => _give(null),
          ),
          if (items.any((i) => i.category == PlanCategory.oxygen)) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: Text(l10n.episodeAidNoOxygen),
            ),
            ChipWrap(
              children: [
                for (final reason in NoOxygenReason.values)
                  ChoicePill(
                    label: l10n.noOxygenReason(reason),
                    selected: false,
                    onTap: () => _notGiven(reason),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          SecondaryButton(
            label: items.isEmpty ? l10n.treatmentAdd : l10n.episodeAidSetUp,
            icon: isLargeText(context) ? null : Icons.medication_outlined,
            onPressed: () => items.isEmpty
                ? context.push(TreatmentRoutes.add)
                : context.go(TreatmentRoutes.treatment),
          ),
        ],
      ),
    );
  }

  String _name(PlanItem item) => item.category == PlanCategory.oxygen
      ? context.l10n.episodeAidStartOxygen
      : context.l10n.planName(item);

  String? _detail(PlanItem item) {
    final when = item.whenToGive?.trim() ?? '';
    final parts = [
      if (item.route case final route?) context.l10n.givingRoute(route),
      if (when.isNotEmpty) when,
    ];
    return parts.isEmpty ? null : parts.join('\n');
  }

  Future<void> _give(PlanItem? item) async {
    if (_busy) return;
    _busy = true;
    final actions = ref.read(episodeActionsProvider);
    final episode = widget.record.episode;
    final Moment at = widget.live ? actions.now() : episode.start;
    String? id;
    final saved = await save(
      () async => id = await actions.give(episode, at, item: item),
    );
    _busy = false;
    if (saved && mounted) {
      // Свободният текст и часът на вече минал пристъп се допълват веднага.
      widget.onDone(item == null || !widget.live ? id : null);
    }
  }

  Future<void> _notGiven(NoOxygenReason reason) async {
    if (_busy) return;
    _busy = true;
    final actions = ref.read(episodeActionsProvider);
    final saved = await save(
      () => actions.addEvent(
        widget.record.episode.id,
        EpisodeEventType.oxygenNotGiven,
        reason.name,
      ),
    );
    _busy = false;
    if (saved && mounted) widget.onDone(null);
  }
}
