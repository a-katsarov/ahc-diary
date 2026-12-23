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
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../reports/data/report_labels.dart';
import '../reports/reports_routes.dart';

/// „Последните 7 дни“: часове в пристъп и, отделно, слабост през деня.
class WeekCard extends ConsumerWidget {
  const WeekCard({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rules = ref.watch(ruleContextProvider);
    final today = ref.watch(todayProvider);
    final days = daysBetween(today.addDays(-6), today);
    return AppCard(
      // Седемте клетки искат почти цялата ширина на телефона: отстъпът е
      // около тях и около текста поотделно.
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: AsyncContent(
        value: ref.watch(diaryRecordsProvider(childId)),
        builder: (records) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CardTitle(
                l10n.todayWeekTitle,
                // Украсата отпада, когато думите нямат място до нея.
                icon: isLargeText(context)
                    ? null
                    : Icons.calendar_month_outlined,
                tone: BadgeTone.navy,
              ),
            ),
            _row([
              for (final day in days)
                _episodes(context, day, today, records, rules),
            ]),
            _caption('${l10n.todayWeekEpisodes}. ${l10n.todayWeekLegend}'),
            const SizedBox(height: 14),
            _row([
              for (final day in days) _weakness(context, day, today, records),
            ]),
            _caption(l10n.todayWeekWeakness),
          ],
        ),
      ),
    );
  }

  /// Докосването е поне 48 dp, докато екранът го побира. На 320 dp клетките
  /// са една до друга, от край до край, както в календара.
  Widget _row(List<Widget> cells) => LayoutBuilder(
    builder: (context, constraints) {
      final spare = constraints.maxWidth - cells.length * 48;
      final gap = spare < cells.length - 1 ? 0.0 : 1.0;
      final side = (spare - gap * (cells.length - 1)) / 2;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: side.clamp(0, 8)),
        child: Row(
          children: [
            for (final (index, cell) in cells.indexed) ...[
              if (index > 0) SizedBox(width: gap),
              Expanded(child: cell),
            ],
          ],
        ),
      );
    },
  );

  Widget _caption(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
    child: Hint(text),
  );

  Widget _episodes(
    BuildContext context,
    Day day,
    Day today,
    DiaryRecords records,
    RuleContext rules,
  ) {
    final l10n = context.l10n;
    final category = dayCategory(
      day,
      episodes: records.episodes,
      entries: records.entries,
      context: rules,
    );
    final time = timeInEpisodes(records.episodes, day, rules);
    // Както в календара: под 0,1 часа се пишат минути, а не „0,0“.
    final hours = context.formats.hoursOrMinutes(time.total);
    final about =
        !time.atLeast && timeIsApproximate(records.episodes, [day], rules);
    final duration = context.formats.episodeTime(time);
    final (value, level, spoken) = switch (category) {
      DayCategory.noData => ('', HeatLevel.noData, l10n.commonNoData),
      DayCategory.withoutEpisode => (
        '0',
        HeatLevel.zero,
        context.formats.duration(Duration.zero),
      ),
      DayCategory.unclear => ('?', HeatLevel.zero, l10n.todayWeekUnclear),
      DayCategory.withEpisode when time.total == Duration.zero => (
        '>0',
        HeatLevel.one,
        l10n.todayWeekUnknown,
      ),
      DayCategory.withEpisode => (
        time.atLeast
            ? '≥$hours'
            : about
            ? '~$hours'
            : hours,
        HeatLevel.ofEpisodeTime(time.total),
        about ? l10n.episodeAbout(duration) : duration,
      ),
    };
    return _cell(context, day, today, value, level, spoken);
  }

  Widget _weakness(
    BuildContext context,
    Day day,
    Day today,
    DiaryRecords records,
  ) {
    final l10n = context.l10n;
    final grade = stateFor(records.states, day, StateKind.weakness)?.grade;
    return _cell(
      context,
      day,
      today,
      '${grade?.index ?? ''}',
      HeatLevel.ofState(grade),
      '${l10n.stateKind(StateKind.weakness)}, '
          '${grade == null ? l10n.commonNoData : l10n.stateGrade(grade)}',
    );
  }

  Widget _cell(
    BuildContext context,
    Day day,
    Day today,
    String value,
    HeatLevel level,
    String spoken,
  ) => DayCell(
    top: context.formats.weekdayShort(day),
    value: value,
    level: level,
    isToday: day == today,
    semanticLabel: '${context.formats.dayMonth(day)}: $spoken',
    onTap: () => context.push(ReportsRoutes.day(day)),
  );
}
