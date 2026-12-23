// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../daily/daily_routes.dart';

/// Колко дни назад се предлагат. По-старите остават „няма запис“.
const unfilledDaysBack = 3;

/// Дните преди днешния без нито един отговор за пристъпите (правило 4),
/// последният първи. Дните преди първия запис в дневника не се броят.
List<Day> unfilledDays(DiaryRecords records, RuleContext context) {
  final first = firstRecordedDay(records);
  if (first == null) return const [];
  return [
    for (var back = 1; back <= unfilledDaysBack; back++)
      if (context.today.addDays(-back) case final day
          when day >= first &&
              !dayCategory(
                day,
                episodes: records.episodes,
                entries: records.entries,
                context: context,
              ).hasData)
        day,
  ];
}

/// Денят е без отговор за пристъпите, но друго за него е записано.
bool _hasOther(DiaryRecords records, List<Observation> observations, Day day) =>
    records.entries.any((e) => e.day == day && !_isEmpty(e)) ||
    records.states.any((s) => s.day == day) ||
    records.exposures.any((e) => e.day == day) ||
    records.intakes.any((i) => i.day == day) ||
    observations.any((o) => o.day == day);

/// Записът за деня остава и когато всички отговори са върнати на празно.
bool _isEmpty(DayEntry entry) => [
  entry.episodeStatus,
  entry.overall,
  entry.walking,
  entry.speech,
  entry.eating,
  entry.mood,
  entry.sleepHours,
  entry.awakenings,
  entry.note,
  entry.fatigue,
  entry.pain,
  entry.falls,
  entry.choking,
  entry.bowelMovement,
  entry.vomiting,
].every((answer) => answer == null);

/// Последните непопълнени дни, за „Днес“. Без такива не заема място.
class UnfilledDaysCard extends ConsumerWidget {
  const UnfilledDaysCard({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(diaryRecordsProvider(childId)).value;
    if (records == null) return const SizedBox.shrink();
    final days = unfilledDays(records, ref.watch(ruleContextProvider));
    if (days.isEmpty) return const SizedBox.shrink();
    final observations =
        ref.watch(observationsProvider(childId)).value ?? const [];
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            l10n.detailsUnfilledTitle,
            icon: isLargeText(context) ? null : Icons.edit_calendar_outlined,
            tone: BadgeTone.slate,
          ),
          Hint(l10n.detailsUnfilledBody),
          const SizedBox(height: 8),
          for (final (index, day) in days.indexed)
            AppListRow(
              divider: index > 0,
              title: context.formats.weekdayDate(day),
              subtitle: _hasOther(records, observations, day)
                  ? l10n.detailsUnfilledPartly
                  : l10n.detailsUnfilledNone,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(DailyRoutes.entry(day)),
            ),
        ],
      ),
    );
  }
}
