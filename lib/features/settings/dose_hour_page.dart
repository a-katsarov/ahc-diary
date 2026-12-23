// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/device/reminder_plan.dart';
import '../../data/providers.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../treatment/intakes_card.dart';

/// Приемите в един час, отделно за всяко дете. Тук се идва от известие за
/// повече от едно дете: там бутон „Дадено“ няма, за да не се отбележи на
/// едното това, което е дадено на другото.
class DoseHourPage extends ConsumerWidget {
  const DoseHourPage({super.key, required this.day, required this.time});

  final Day day;
  final ClockTime time;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final children = ref.watch(childrenProvider).value ?? const [];
    return AppPage(
      title: l10n.settingsHourTitle(context.formats.time(time)),
      children: [
        Hint(context.formats.weekdayDate(day)),
        for (final child in children)
          if (_isDue(ref, child.id)) ...[
            SectionTitle(child.name),
            IntakesCard(childId: child.id, day: day, time: time),
          ],
        Hint(l10n.treatmentIntakesHint),
      ],
    );
  }

  bool _isDue(WidgetRef ref, String childId) =>
      ReminderData(
        children: [
          ...?ref.watch(childrenProvider).value?.where((c) => c.id == childId),
        ],
        items: ref.watch(planItemsProvider(childId)).value ?? const [],
        changes: ref.watch(planChangesProvider(childId)).value ?? const [],
        intakes: const [],
        entries: const [],
      ).dosesOn(day, marked: true).containsKey(time) ||
      (ref.watch(intakesProvider(childId)).value ?? const []).any(
        (intake) => intake.day == day && intake.plannedTime == time,
      );
}
