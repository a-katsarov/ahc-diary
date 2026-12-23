// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../episode/save_queue.dart';
import 'other_parent.dart';

/// Факторите за един ден. Ползва се и в дневния запис, и след пристъп:
/// записът е един и същ.
class FactorPicker extends ConsumerStatefulWidget {
  const FactorPicker({
    super.key,
    required this.childId,
    required this.day,
    this.extra = const [],
  });

  final String childId;
  final Day day;

  /// Още избори в същия списък, например „Нищо особено“ след пристъп.
  final List<Widget> extra;

  @override
  ConsumerState<FactorPicker> createState() => _FactorPickerState();
}

class _FactorPickerState extends ConsumerState<FactorPicker> with SaveQueue {
  @override
  Widget build(BuildContext context) {
    final child = ref
        .watch(childrenProvider)
        .value
        ?.where((c) => c.id == widget.childId)
        .firstOrNull;
    return AsyncContent(
      value: ref.watch(exposuresProvider(widget.childId)),
      builder: (exposures) {
        final parents = splitByParent(
          exposures.where((exposure) => exposure.day == widget.day),
          ref.watch(recordStampProvider),
          context.l10n,
        );
        final own = {for (final exposure in parents.own) exposure.factor};
        // Избрано е само своето. Отбелязаното само от другия родител стои
        // отдолу и с докосване може да стане и свое.
        final others = {
          for (final exposure in parents.other)
            if (!own.contains(exposure.factor)) exposure.factor,
        };
        // Отбелязаното се вижда и ако факторът вече не е сред избраните.
        final codes = {
          ...child?.selectedFactors ?? Factor.defaults.map((f) => f.name),
          ...own,
          ...others,
        };
        final chips = ChipWrap(
          children: [
            for (final code in codes)
              ChoicePill(
                label: context.l10n.factorCode(code),
                icon: Factor.values.asNameMap()[code]?.icon,
                selected: own.contains(code),
                onTap: () async {
                  final repository = ref.read(exposuresRepositoryProvider);
                  final (childId, day) = (widget.childId, widget.day);
                  final present = !own.contains(code);
                  await save(() async {
                    await repository.setFactor(
                      childId,
                      day,
                      code,
                      present: present,
                    );
                  });
                },
              ),
            ...widget.extra,
          ],
        );
        if (others.isEmpty) return chips;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            chips,
            const SizedBox(height: 8),
            Hint(
              context.l10n.dayStatusWho(
                parents.who,
                others.map(context.l10n.factorCode).join('; '),
              ),
            ),
          ],
        );
      },
    );
  }
}
