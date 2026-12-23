// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/l10n.dart';
import '../../../app/theme/app_colors.dart';
import '../../../domain/enums.dart';
import '../../../domain/models.dart';
import '../../../domain/rules/rules.dart';
import '../../../widgets/widgets.dart';
import '../data/answers.dart';
import '../data/diary_index.dart';
import '../report/report_content.dart';

/// Какво показват календарът и факторите: пристъпи, слабост или скованост.
/// Пристъпът и дневното състояние никога не се смесват.
class OutcomeChoice extends StatelessWidget {
  const OutcomeChoice({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final FactorOutcome selected;
  final ValueChanged<FactorOutcome> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SegmentedChoice<FactorOutcome>(
        label: l10n.reportsModeLabel,
        values: FactorOutcome.values,
        labelOf: (value) => switch (value) {
          FactorOutcome.episode => l10n.reportsModeEpisodes,
          FactorOutcome.weakness => l10n.enumStateWeakness,
          FactorOutcome.stiffness => l10n.enumStateStiffness,
        },
        selected: selected,
        onChanged: onChanged,
      ),
    );
  }
}

/// За кое дневно състояние е изборът; `null` е за пристъпите.
StateKind? stateKindOf(FactorOutcome outcome) => switch (outcome) {
  FactorOutcome.episode => null,
  FactorOutcome.weakness => StateKind.weakness,
  FactorOutcome.stiffness => StateKind.stiffness,
};

/// Големите числа с надпис под тях. Един цвят за всички: зелено и червено биха
/// изглеждали като оценка.
class FactGrid extends StatelessWidget {
  const FactGrid(this.facts, {super.key});

  final List<Fact> facts;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return AdaptiveGrid(
      columns: 3,
      minWidth: 84,
      children: [
        for (final fact in facts)
          MergeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.tile(BadgeTone.blue),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fact.value,
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      fact.label,
                      style: text.labelMedium?.copyWith(color: colors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Слабост и скованост извън пристъпите, всяка със своя знаменател.
class StatesCard extends StatelessWidget {
  const StatesCard(this.rows, {super.key});

  final List<StateRow> rows;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CardTitle(context.l10n.reportsStatesTitle),
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const SizedBox(height: 8),
          LabelledText(label: row.label, value: row.value),
          if (row.detail case final detail?) Hint(detail),
        ],
      ],
    ),
  );
}

/// „Надпис: стойност“ с подчертана стойност.
class LabelledText extends StatelessWidget {
  const LabelledText({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      text: '$label: ',
      children: [
        TextSpan(
          text: value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
    style: Theme.of(context).textTheme.bodyMedium,
  );
}

/// Таблица, която при едър текст става на редове „колона: стойност“.
class ReportTable extends StatelessWidget {
  const ReportTable({
    super.key,
    required this.columns,
    required this.rows,
    this.firstFlex = 1.4,
  });

  /// Първата колона може да е без име.
  final List<String> columns;
  final List<List<String>> rows;
  final double firstFlex;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final head = text.labelMedium?.copyWith(color: colors.muted);
    if (isLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final row in rows) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.first, style: text.titleSmall),
                  for (var i = 1; i < row.length; i++)
                    LabelledText(label: columns[i], value: row[i]),
                ],
              ),
            ),
          ],
        ],
      );
    }
    Widget cell(int column, String value, {String? semantics}) => Padding(
      padding: EdgeInsetsDirectional.only(
        top: 8,
        bottom: 8,
        start: column == 0 ? 0 : 6,
      ),
      child: Text(
        value,
        semanticsLabel: semantics,
        textAlign: column == 0 ? TextAlign.start : TextAlign.end,
        style: semantics == null && column > 0 ? head : text.bodySmall,
      ),
    );
    return Table(
      columnWidths: {0: FlexColumnWidth(firstFlex)},
      border: TableBorder(horizontalInside: BorderSide(color: colors.line)),
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          children: [
            for (final (index, column) in columns.indexed)
              index == 0
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(column, style: head),
                    )
                  : ExcludeSemantics(child: cell(index, column)),
          ],
        ),
        for (final row in rows)
          TableRow(
            children: [
              for (final (index, value) in row.indexed)
                cell(
                  index,
                  value,
                  semantics: index == 0 ? value : '${columns[index]}: $value',
                ),
            ],
          ),
      ],
    );
  }
}

/// Стрелки назад и напред около надпис: месец или период.
class PeriodStepper extends StatelessWidget {
  const PeriodStepper({
    super.key,
    required this.child,
    required this.previousLabel,
    required this.nextLabel,
    required this.onPrevious,
    required this.onNext,
  });

  final Widget child;
  final String previousLabel;
  final String nextLabel;

  /// `null` на границата.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        IconButton(
          tooltip: previousLabel,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const Icon(Icons.chevron_left),
          onPressed: onPrevious,
        ),
        Expanded(child: Center(child: child)),
        IconButton(
          tooltip: nextLabel,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const Icon(Icons.chevron_right),
          onPressed: onNext,
        ),
      ],
    ),
  );
}

/// Съдържание за [childId], а без него за избраното дете.
class ReportChildContent extends ConsumerWidget {
  const ReportChildContent({
    super.key,
    required this.childId,
    required this.builder,
  });

  final String? childId;
  final Widget Function(BuildContext context, Child child) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = childId;
    if (id == null) return ActiveChildContent(builder: builder);
    return AsyncContent(
      value: ref.watch(reportChildProvider(id)),
      builder: (child) => child == null
          ? NoticeBox(title: context.l10n.commonLoadError)
          : builder(context, child),
    );
  }
}

/// Празен дневник: справките нямат какво да покажат.
class NoRecordsYet extends StatelessWidget {
  const NoRecordsYet({super.key});

  @override
  Widget build(BuildContext context) =>
      EmptyState(icon: Icons.bar_chart, title: context.l10n.reportsReportEmpty);
}
