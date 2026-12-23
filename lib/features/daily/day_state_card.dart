// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../episode/save_queue.dart';
import 'other_parent.dart';

/// Слабост или скованост през деня: степен, къде и кога. Не е пристъп.
class DayStateCard extends ConsumerStatefulWidget {
  const DayStateCard({
    super.key,
    required this.childId,
    required this.day,
    required this.kind,
  });

  final String childId;
  final Day day;
  final StateKind kind;

  @override
  ConsumerState<DayStateCard> createState() => _DayStateCardState();
}

class _DayStateCardState extends ConsumerState<DayStateCard> with SaveQueue {
  static final _allDay = DayPart.values.toSet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final weakness = widget.kind == StateKind.weakness;
    final tone = weakness ? BadgeTone.blue : BadgeTone.crimson;
    return AppCard(
      child: AsyncContent(
        value: ref.watch(dayStatesProvider(widget.childId)),
        builder: (states) {
          final parents = splitByParent(
            states.where((s) => s.day == widget.day && s.kind == widget.kind),
            ref.watch(recordStampProvider),
            l10n,
          );
          // Избрано е само своето; отговорът на другия родител е отдолу.
          final state = latestRecord(parents.own);
          final other = latestRecord(parents.other);
          final grade = state?.grade;
          final dayParts = state?.dayParts ?? const <DayPart>{};
          final allDay = dayParts.length == DayPart.values.length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(weakness ? l10n.dailyWeakness : l10n.dailyStiffness),
              Hint(weakness ? l10n.dailyWeaknessHint : l10n.dailyStiffnessHint),
              const SizedBox(height: 10),
              AdaptiveGrid(
                children: [
                  for (final value in StateGrade.values)
                    ChoiceTile(
                      label: l10n.stateGrade(value),
                      hint: l10n.stateGradeHint(value),
                      icon: value.symbol.icon,
                      tone: value.symbol.tone,
                      selected: value == grade,
                      exclusive: true,
                      onTap: () => _setGrade(state, value),
                    ),
                ],
              ),
              if (other != null &&
                  (state == null ||
                      statesDiffer(states, widget.day, widget.kind)))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Hint(
                    l10n.dayStatusWho(
                      parents.who,
                      [
                        l10n.stateGrade(other.grade),
                        if (other.parts.isNotEmpty) l10n.bodyParts(other.parts),
                        ...other.dayParts.map(l10n.dayPart),
                      ].join(', '),
                    ),
                  ),
                ),
              if (state != null && grade != StateGrade.none) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 6),
                  child: Text(l10n.dailyWhere),
                ),
                BodyPartsPicker(
                  selected: state.parts,
                  tone: tone,
                  onChanged: (parts) => _change(
                    (saved) =>
                        (withChange(saved.parts, state.parts, parts), null),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 14, bottom: 6),
                  child: Text(l10n.dailyWhen),
                ),
                AdaptiveGrid(
                  children: [
                    ChoiceTile(
                      label: l10n.enumDayPartAll,
                      icon: Icons.schedule,
                      tone: BadgeTone.navy,
                      selected: allDay,
                      onTap: () =>
                          _change((_) => (null, allDay ? const {} : _allDay)),
                    ),
                    for (final part in DayPart.values)
                      ChoiceTile(
                        label: l10n.dayPart(part),
                        icon: part.symbol.icon,
                        tone: part.symbol.tone,
                        selected: !allDay && dayParts.contains(part),
                        onTap: () => _change((saved) {
                          // От „Цял ден“ изборът на част значи само нея.
                          if (allDay) return (null, {part});
                          return (
                            null,
                            saved.dayParts.contains(part)
                                ? saved.dayParts.difference({part})
                                : {...saved.dayParts, part},
                          );
                        }),
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Своето записано състояние; чуждото не се променя оттук.
  Future<DayState?> _saved() async {
    final stamp = ref.read(recordStampProvider);
    final states = await ref
        .read(dayStatesRepositoryProvider)
        .forChild(widget.childId);
    return latestRecord(
      states.where(
        (s) => s.day == widget.day && s.kind == widget.kind && stamp.signs(s),
      ),
    );
  }

  Future<void> _change(
    (Set<BodyPart>?, Set<DayPart>?) Function(DayState saved) next,
  ) => save(() async {
    final saved = await _saved();
    if (saved == null || !mounted) return;
    final (parts, dayParts) = next(saved);
    await ref
        .read(dayStatesRepositoryProvider)
        .save(
          widget.childId,
          widget.day,
          widget.kind,
          grade: saved.grade,
          parts: parts ?? saved.parts,
          dayParts: dayParts ?? saved.dayParts,
        );
  });

  /// Второ докосване маха своя отговор; този на другия родител остава. Ако
  /// отпадат и частите, може да се отмени.
  Future<void> _setGrade(DayState? state, StateGrade value) async {
    final repository = ref.read(dayStatesRepositoryProvider);
    final (childId, day, kind) = (widget.childId, widget.day, widget.kind);
    final clears = state?.grade == value;
    final saved = await save(
      () => clears
          ? repository.clear(childId, day, kind)
          : repository.save(
              childId,
              day,
              kind,
              grade: value,
              parts: state?.parts ?? const {},
              dayParts: state?.dayParts ?? const {},
            ),
    );
    final lost =
        state != null &&
        (clears || value == StateGrade.none) &&
        (state.parts.isNotEmpty || state.dayParts.isNotEmpty);
    if (!saved || !lost || !mounted) return;
    showMessage(
      context,
      context.l10n.dailyCleared,
      onUndo: () => repository.save(
        childId,
        day,
        kind,
        grade: state.grade,
        parts: state.parts,
        dayParts: state.dayParts,
      ),
    );
  }
}
