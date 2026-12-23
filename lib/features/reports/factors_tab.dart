// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../app/theme/app_colors.dart';
import '../../domain/enums.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'data/diary_index.dart';
import 'data/report_labels.dart';
import 'report_period.dart';
import 'widgets/report_widgets.dart';

/// Правило 8: какво се е случвало в едни и същи дни. Без класация.
class FactorsTab extends StatefulWidget {
  const FactorsTab({
    super.key,
    required this.index,
    required this.outcome,
    required this.onOutcome,
  });

  final DiaryIndex index;
  final FactorOutcome outcome;
  final ValueChanged<FactorOutcome> onOutcome;

  @override
  State<FactorsTab> createState() => _FactorsTabState();
}

class _FactorsTabState extends State<FactorsTab> {
  static const _periods = [
    ReportPeriod.weeks12,
    ReportPeriod.months6,
    ReportPeriod.year,
  ];

  var _period = ReportPeriod.weeks12;
  late List<Day> _days;
  late List<FactorCounts> _factors;

  /// Попълнени дни, за които не е потвърдено, че е нямало пристъп.
  late int _unclear;

  @override
  void initState() {
    super.initState();
    _count();
  }

  @override
  void didUpdateWidget(FactorsTab old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index || old.outcome != widget.outcome) _count();
  }

  void _count() {
    _days = widget.index.countedDays(_period.days(widget.index));
    _factors = widget.index.factors(_days, widget.outcome);
    _unclear = widget.index.unclearDays(_days);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutcomeChoice(selected: widget.outcome, onChanged: widget.onOutcome),
        SegmentedChoice<ReportPeriod>(
          label: l10n.reportsPeriodLabel,
          values: _periods,
          labelOf: (period) => period.label(l10n),
          selected: _period,
          onChanged: (period) => setState(() {
            _period = period;
            _count();
          }),
        ),
        const SizedBox(height: 14),
        Text.rich(
          TextSpan(
            text: '${l10n.reportsFactorsIntro} ',
            children: [
              TextSpan(
                text: l10n.reportsFactorsNoCause,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          style: text.bodyMedium,
        ),
        const SizedBox(height: 14),
        if (_factors.isEmpty)
          EmptyState(icon: Icons.bar_chart, title: l10n.reportsFactorsEmpty),
        for (final factor in _factors)
          _FactorCard(counts: factor, outcome: widget.outcome),
        Hint(l10n.reportsFactorsNote(minFactorDays)),
        const SizedBox(height: 6),
        Hint(l10n.reportsFactorsMissing),
        if (widget.outcome == FactorOutcome.episode && _unclear > 0) ...[
          const SizedBox(height: 6),
          Hint(l10n.reportsFactorsUnclear(_unclear)),
        ],
        const SizedBox(height: 14),
      ],
    );
  }
}

class _FactorCard extends StatelessWidget {
  const _FactorCard({required this.counts, required this.outcome});

  final FactorCounts counts;
  final FactorOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final style = Theme.of(context).textTheme.bodySmall;
    final name = l10n.outcome(outcome);
    final known = Factor.values.asNameMap()[counts.factor];
    Widget bar(int hits, int days, Color color) => ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 12,
            child: ColoredBox(
              color: colors.soft,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: days == 0 ? 0 : hits / days,
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ),
      ),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            l10n.factorCode(counts.factor),
            // Иконата е украса; едрият надпис се нуждае от мястото ѝ.
            icon: isLargeText(context)
                ? null
                : known?.icon ?? Icons.label_outline,
          ),
          Text(
            l10n.reportsFactorWith(name, counts.withHits, counts.withDays),
            style: style,
          ),
          bar(counts.withHits, counts.withDays, colors.plegia),
          Text(
            l10n.reportsFactorWithout(
              name,
              counts.withoutHits,
              counts.withoutDays,
            ),
            style: style,
          ),
          bar(counts.withoutHits, counts.withoutDays, colors.muted),
        ],
      ),
    );
  }
}
