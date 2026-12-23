// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'intakes_card.dart';

/// Приемите за един ден, днешен или минал.
class IntakesPage extends ConsumerStatefulWidget {
  const IntakesPage({super.key, this.day});

  final Day? day;

  @override
  ConsumerState<IntakesPage> createState() => _IntakesPageState();
}

class _IntakesPageState extends ConsumerState<IntakesPage> {
  /// `null` е днес, и след полунощ.
  late Day? _day = widget.day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final child = ref.watch(activeChildProvider).value;
    return AppPage(
      title: child == null
          ? l10n.treatmentIntakes
          : l10n.treatmentIntakesTitle(child.name),
      children: [
        ActiveChildContent(builder: (context, child) => _content(child)),
      ],
    );
  }

  Widget _content(Child child) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final first = child.birthDate < today ? child.birthDate : today;
    final chosen = _day ?? today;
    // Бъдещ ден няма приеми за отбелязване.
    final day = chosen > today ? today : (chosen < first ? first : chosen);
    void show(Day day) => setState(() => _day = day == today ? null : day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DateField(
          label: l10n.commonDate,
          value: day,
          first: first,
          last: today,
          onChanged: show,
        ),
        AdaptiveGrid(
          minWidth: 130,
          children: [
            SecondaryButton(
              label: l10n.treatmentPreviousDay,
              onPressed: day > first ? () => show(day.addDays(-1)) : null,
            ),
            SecondaryButton(
              label: l10n.treatmentNextDay,
              onPressed: day < today ? () => show(day.addDays(1)) : null,
            ),
          ],
        ),
        IntakesCard(childId: child.id, day: day),
        Hint(l10n.treatmentIntakesHint),
      ],
    );
  }
}
