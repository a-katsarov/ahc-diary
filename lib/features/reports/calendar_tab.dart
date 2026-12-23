// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../app/theme/app_colors.dart';
import '../../domain/enums.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'data/diary_index.dart';
import 'data/period_summary.dart';
import 'data/report_labels.dart';
import 'report/report_content.dart';
import 'reports_routes.dart';
import 'widgets/report_widgets.dart';

/// Календар по месеци с числата за месеца.
class CalendarTab extends StatelessWidget {
  const CalendarTab({
    super.key,
    required this.index,
    required this.month,
    required this.onMonth,
    required this.outcome,
    required this.onOutcome,
    this.childId,
    this.inset = EdgeInsets.zero,
  });

  final DiaryIndex index;

  /// Отстъп за всичко освен решетката, която на тесен екран е по-широка.
  final EdgeInsets inset;

  /// Внесен пациент; `null` е избраното дете.
  final String? childId;

  /// Който и да е ден от месеца.
  final Day month;
  final ValueChanged<Day> onMonth;
  final FactorOutcome outcome;
  final ValueChanged<FactorOutcome> onOutcome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = context.formats;
    final first = Day(month.year, month.month, 1);
    final last = Day(month.year, month.month + 1, 0);
    // Дните преди първия запис и след днес не са „без данни“.
    final earliest = index.firstVisibleDay;
    final from = first < earliest ? earliest : first;
    final to = last > index.today ? index.today : last;
    final summary = PeriodSummary(
      index,
      index.countedDays(daysBetween(from, to)),
    );
    final hasEarlier = earliest < first;
    final hasLater = last < index.today;
    final title = formats.monthYear(first);
    Widget inside(Widget child) => Padding(padding: inset, child: child);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        inside(OutcomeChoice(selected: outcome, onChanged: onOutcome)),
        inside(
          PeriodStepper(
            previousLabel: l10n.reportsPreviousMonth,
            nextLabel: l10n.reportsNextMonth,
            onPrevious: hasEarlier ? () => onMonth(first.addDays(-1)) : null,
            onNext: hasLater ? () => onMonth(last.addDays(1)) : null,
            child: TextButton(
              onPressed: hasEarlier || hasLater
                  ? () => _chooseMonth(context, first)
                  : null,
              style: TextButton.styleFrom(
                disabledForegroundColor: AppColors.of(context).ink,
                foregroundColor: AppColors.of(context).ink,
              ),
              child: Text(
                title,
                semanticsLabel: hasEarlier || hasLater
                    ? l10n.reportsChooseMonth(title)
                    : title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ),
        _MonthGrid(
          index: index,
          first: first,
          last: last,
          kind: stateKindOf(outcome),
          childId: childId,
        ),
        const SizedBox(height: 12),
        inside(_HeatLegend(kind: stateKindOf(outcome))),
        const SizedBox(height: 12),
        if (!index.hasDiary)
          inside(Hint(l10n.reportsNoDiaryYet))
        else if (index.isBeforeDiary(to))
          inside(
            Hint(l10n.reportsCountedSince(formats.fullDate(index.firstDay))),
          )
        else ...[
          inside(
            AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FactGrid(_facts(formats, summary)),
                  if (index.isBeforeDiary(from)) ...[
                    const SizedBox(height: 10),
                    Hint(
                      l10n.reportsCountedSince(
                        formats.fullDate(index.firstDay),
                      ),
                    ),
                  ],
                  if (summary.unclearDays > 0) ...[
                    const SizedBox(height: 10),
                    Hint(l10n.reportsUnclearDays(summary.unclearDays)),
                  ],
                  if (summary.endUnknown > 0) ...[
                    const SizedBox(height: 10),
                    Hint(l10n.reportsEndUnknown(summary.endUnknown)),
                  ],
                  for (final note in l10n.countingNotes(summary)) ...[
                    const SizedBox(height: 10),
                    Hint(note),
                  ],
                ],
              ),
            ),
          ),
          inside(StatesCard(stateRowsOf(l10n, summary))),
        ],
      ],
    );
  }

  List<Fact> _facts(Formats formats, PeriodSummary summary) {
    final l10n = formats.l10n;
    return [
      (
        value: l10n.formatCountOf(summary.counts.withData, summary.counts.days),
        label: l10n.reportsFilledDays,
      ),
      (
        value: '${summary.counts.withoutEpisode}',
        label: l10n.reportsDaysWithoutEpisode,
      ),
      (
        value: '${summary.episodes.length}',
        label: l10n.reportsEpisodesCount(summary.episodes.length),
      ),
      (value: formats.reportHours(summary.time), label: l10n.reportsHoursTotal),
      (
        value: summary.longest == null
            ? '–'
            : formats.reportHours(summary.longest!),
        label: l10n.reportsHoursLongest,
      ),
      (
        value: '${summary.episodesWithAid}',
        label: l10n.reportsEpisodesWithAid(summary.episodesWithAid),
      ),
    ];
  }

  /// При години записи стрелките са бавни, затова месецът се избира и направо.
  Future<void> _chooseMonth(BuildContext context, Day first) async {
    final picked = await showDatePicker(
      context: context,
      initialDatePickerMode: DatePickerMode.year,
      firstDate: index.firstVisibleDay.asDateTime,
      lastDate: index.today.asDateTime,
      initialDate:
          (first < index.firstVisibleDay ? index.firstVisibleDay : first)
              .asDateTime,
    );
    if (picked != null) onMonth(Day.of(picked));
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.index,
    required this.first,
    required this.last,
    required this.kind,
    required this.childId,
  });

  final DiaryIndex index;
  final Day first;
  final Day last;
  final StateKind? kind;
  final String? childId;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: AppColors.of(context).muted);
    final start = first.addDays(1 - first.weekday);
    Widget plain(String text) => ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Text(text, style: muted),
        ),
      ),
    );
    Widget cell(Day day) {
      if (day < first || day > last) return const SizedBox.shrink();
      if (day < index.firstVisibleDay || day > index.today) {
        return plain('${day.day}');
      }
      return _cell(context, day);
    }

    Widget row(Widget Function(Day) build, Day monday) => Row(
      children: [
        for (var i = 0; i < 7; i++) Expanded(child: build(monday.addDays(i))),
      ],
    );

    return Column(
      children: [
        row((day) => plain(context.formats.weekdayShort(day)), start),
        for (var monday = start; monday <= last; monday = monday.addDays(7))
          row(cell, monday),
      ],
    );
  }

  Widget _cell(BuildContext context, Day day) {
    final l10n = context.l10n;
    final formats = context.formats;
    final date = formats.fullDate(day);
    void open() => context.push(ReportsRoutes.day(day, childId: childId));
    // Докосва се цялата клетка от решетката, и разстоянието между цветовете.
    Widget tappable(DayCell cell) => Semantics(
      button: true,
      label: cell.semanticLabel,
      excludeSemantics: true,
      onTap: open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5, vertical: 2),
          child: cell,
        ),
      ),
    );
    if (kind case final kind?) {
      final grade = index.stateOn(day, kind)?.grade;
      return tappable(
        DayCell(
          top: '${day.day}',
          value: '${grade?.index}',
          level: HeatLevel.ofState(grade),
          isToday: day == index.today,
          semanticLabel: grade == null
              ? l10n.reportsCellNoData(date)
              : '$date: ${l10n.stateKind(kind)}, '
                    '${l10n.stateGrade(grade).toLowerCase()}',
          onTap: open,
        ),
      );
    }
    final category = index.category(day);
    final time = index.reportTime(day);
    final hours = formats.duration(time.total);
    return tappable(
      DayCell(
        top: '${day.day}',
        value: switch (category) {
          DayCategory.unclear => '?',
          DayCategory.withoutEpisode => '0',
          _ => formats.cellHours(time),
        },
        level: category.hasData
            ? category == DayCategory.withEpisode
                  // Пристъп под минута също не е „нула часа“.
                  ? switch (HeatLevel.ofEpisodeTime(time.total)) {
                      HeatLevel.zero => HeatLevel.one,
                      final level => level,
                    }
                  : HeatLevel.zero
            : HeatLevel.noData,
        isToday: day == index.today,
        semanticLabel: switch (category) {
          DayCategory.noData => l10n.reportsCellNoData(date),
          DayCategory.withoutEpisode => l10n.reportsCellNoEpisode(date),
          DayCategory.unclear => l10n.reportsCellUnconfirmed(date),
          DayCategory.withEpisode
              when time.atLeast && time.total == Duration.zero =>
            '$date: ${l10n.reportsOutcomeEpisode}, '
                '${l10n.episodeDurationUnknown}',
          DayCategory.withEpisode =>
            time.atLeast
                ? l10n.reportsCellAtLeast(date, hours)
                : l10n.reportsCellHours(
                    date,
                    time.approximate ? l10n.episodeAbout(hours) : hours,
                  ),
        },
        onTap: open,
      ),
    );
  }
}

class _HeatLegend extends StatelessWidget {
  const _HeatLegend({required this.kind});

  final StateKind? kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    Widget item(HeatLevel level, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 14,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: level.index >= HeatLevel.one.index
                  ? colors.heat[level.index - HeatLevel.one.index]
                  : level == HeatLevel.zero
                  ? colors.background
                  : null,
              border: Border.all(color: colors.outline),
              borderRadius: BorderRadius.circular(3),
            ),
            child: level == HeatLevel.noData
                ? ClipRect(
                    child: CustomPaint(painter: HatchPainter(colors.hatch)),
                  )
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(child: Hint(text)),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        item(HeatLevel.noData, l10n.commonNoData),
        if (kind == null) ...[
          item(HeatLevel.zero, l10n.reportsLegendZero),
          item(HeatLevel.one, l10n.reportsLegendUnder1),
          item(HeatLevel.two, l10n.reportsLegend1to3),
          item(HeatLevel.three, l10n.reportsLegend3to6),
          item(HeatLevel.four, l10n.reportsLegendOver6),
          Hint(l10n.todayWeekLegend),
        ] else
          for (final grade in StateGrade.values)
            item(
              HeatLevel.ofState(grade),
              '${grade.index} ${l10n.stateGrade(grade).toLowerCase()}',
            ),
      ],
    );
  }
}
