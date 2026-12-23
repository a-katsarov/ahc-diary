// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../app/theme/app_colors.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../details/observation_list.dart';
import 'chart/chart_view.dart';
import 'chart/diary_chart.dart';
import 'data/diary_index.dart';
import 'data/period_summary.dart';
import 'data/report_labels.dart';
import 'widgets/report_widgets.dart';

/// Графика по дни и промените в лечението под нея.
class TimelineTab extends StatefulWidget {
  const TimelineTab({super.key, required this.sources, this.childId});

  final ReportSources sources;

  /// Внесен пациент; `null` е избраното дете.
  final String? childId;

  @override
  State<TimelineTab> createState() => _TimelineTabState();
}

class _TimelineTabState extends State<TimelineTab> {
  /// Колко периода назад от днес.
  int _back = 0;
  String? _openChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = context.formats;
    final index = widget.sources.index;
    // Първият запис може да се премести напред, например при изтриване.
    final earliest = index.firstVisibleDay;
    _back = math.min(_back, index.today.daysSince(earliest) ~/ chartDays);
    final last = index.today.addDays(-_back * chartDays);
    final start = last.addDays(1 - chartDays);
    final days = daysBetween(start < earliest ? earliest : start, last);
    final changes = changesIn(widget.sources.changes, days);
    final symptoms = [
      for (final item in formats.observationsIn(widget.sources, days))
        if (item.kind == ObservationKind.symptom) item,
    ];
    void move(int by) => setState(() {
      _back += by;
      _openChange = null;
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PeriodStepper(
          previousLabel: l10n.reportsChartEarlier,
          nextLabel: l10n.reportsChartLater,
          onPrevious: earliest < start ? () => move(1) : null,
          onNext: _back > 0 ? () => move(-1) : null,
          child: Text(
            formats.period(days),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.reportsChartTitle),
              ChartView(
                sources: widget.sources,
                childId: widget.childId,
                days: days,
                changes: changes,
              ),
            ],
          ),
        ),
        SectionTitle(l10n.reportsChangesTitle),
        if (changes.isEmpty) Hint(l10n.reportsChangesNone),
        for (final (number, change) in changes.indexed) ...[
          _ChangeTile(
            title:
                '${number + 1}. '
                '${l10n.planItemName(widget.sources, change.planItemId, change.changedOn)}: '
                '${l10n.planChange(change.type)}',
            subtitle: [
              formats.fullDate(change.changedOn),
              if (l10n.changeText(change) case final text when text.isNotEmpty)
                text,
              if (change.reason case final reason? when reason.isNotEmpty)
                reason,
            ].join(', '),
            open: _openChange == change.id,
            onTap: () => setState(
              () => _openChange = _openChange == change.id ? null : change.id,
            ),
          ),
          if (_openChange == change.id)
            BeforeAfterCard(sources: widget.sources, change: change),
        ],
        if (symptoms.isNotEmpty) ...[
          SectionTitle(l10n.detailsSymptom),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                for (final (number, item) in symptoms.indexed)
                  ObservationRow(item, divider: number > 0),
              ],
            ),
          ),
          Hint(l10n.reportsDetailsNote),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _ChangeTile extends StatelessWidget {
  const _ChangeTile({
    required this.title,
    required this.subtitle,
    required this.open,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: open,
    child: AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AppListRow(
        title: title,
        subtitle: subtitle,
        divider: false,
        trailing: Icon(
          open ? Icons.expand_less : Icons.expand_more,
          color: AppColors.of(context).muted,
        ),
      ),
    ),
  );
}

/// Правило 7: само бройки, без разлики, проценти и извод.
class BeforeAfterCard extends StatelessWidget {
  const BeforeAfterCard({
    super.key,
    required this.sources,
    required this.change,
  });

  final ReportSources sources;
  final PlanChange change;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final index = sources.index;
    final result = countBeforeAfter(
      change.changedOn,
      records: index.records,
      context: index.context,
    );
    final before = result.before, after = result.after;
    if (after.days == 0) {
      return AppCard(child: Text(l10n.reportsComparisonNoneAfter));
    }
    // Знаменателите на дневното състояние са за същите дни.
    final dayBefore = change.changedOn.addDays(-1);
    final daysBefore = daysBetween(
      dayBefore.addDays(1 - before.days),
      dayBefore,
    );
    final daysAfter = daysBetween(
      change.changedOn,
      change.changedOn.addDays(after.days - 1),
    );
    // Без нито един отговор числото би било измислена нула.
    String of(int count, int answered) =>
        answered == 0 ? l10n.commonNoData : l10n.formatCountOf(count, answered);
    String state(StateKind kind, int count, List<Day> days) =>
        of(count, index.stateCounts(days, kind).answeredDays);
    final others = [
      for (final other in changesIn(sources.changes, [
        ...daysBefore,
        ...daysAfter,
      ]))
        if (other.id != change.id)
          '${l10n.planItemName(sources, other.planItemId, other.changedOn)} '
              '(${context.formats.fullDate(other.changedOn)})',
    ];
    final differing = intakeMarks([
      for (final day in [...daysBefore, ...daysAfter]) ...index.intakesOn(day),
    ]).where((mark) => mark.differs).length;
    List<String> row(String label, int a, int b) => [label, '$a', '$b'];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(
            l10n.reportsComparisonTitle(
              context.formats.fullDate(change.changedOn),
            ),
          ),
          ReportTable(
            firstFlex: 2.4,
            columns: ['', l10n.reportsBefore, l10n.reportsAfter],
            rows: [
              row(l10n.reportsRowDays, before.days, after.days),
              row(
                l10n.reportsRowFilled,
                before.daysWithData,
                after.daysWithData,
              ),
              row(
                l10n.reportsRowWithEpisode,
                before.daysWithEpisode,
                after.daysWithEpisode,
              ),
              row(l10n.reportsRowEpisodes, before.episodes, after.episodes),
              row(
                l10n.reportsRowWithAid,
                before.episodesWithAid,
                after.episodesWithAid,
              ),
              [
                l10n.reportsRowMissed,
                of(before.missedIntakeDays, before.markedIntakeDays),
                of(after.missedIntakeDays, after.markedIntakeDays),
              ],
              [
                l10n.reportsRowState(l10n.stateKind(StateKind.weakness)),
                state(StateKind.weakness, before.weaknessDays, daysBefore),
                state(StateKind.weakness, after.weaknessDays, daysAfter),
              ],
              [
                l10n.reportsRowState(l10n.stateKind(StateKind.stiffness)),
                state(StateKind.stiffness, before.stiffnessDays, daysBefore),
                state(StateKind.stiffness, after.stiffnessDays, daysAfter),
              ],
              row(
                l10n.reportsRowIllness,
                before.illnessDays,
                after.illnessDays,
              ),
              row(l10n.reportsRowTravel, before.travelDays, after.travelDays),
            ],
          ),
          const SizedBox(height: 10),
          for (final note in [
            if (result.beforeIsShort)
              l10n.reportsComparisonBeforeShort(before.days),
            if (result.afterIsShort)
              l10n.reportsComparisonAfterShort(after.days),
            if (others.isNotEmpty)
              l10n.reportsComparisonOther(others.length, others.join(', ')),
            l10n.reportsComparisonStates,
            if (differing > 0) l10n.reportsDosesDiffer(differing),
            l10n.reportsComparisonFactors,
            l10n.reportsComparisonNote,
          ])
            Padding(padding: const EdgeInsets.only(top: 6), child: Hint(note)),
        ],
      ),
    );
  }
}
