// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/l10n.dart';
import '../app/theme/app_colors.dart';
import 'icon_badge.dart';

/// Мрежа с еднакви по ширина плочки. При едър текст колоните намаляват.
class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.minWidth = 140,
    this.spacing = 8,
  });

  final List<Widget> children;

  /// Най-много колони.
  final int columns;

  /// Най-малката ширина на плочка при обикновен текст.
  final double minWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, constraints) {
        final needed = minWidth * math.max(1.0, scale * 0.85) + spacing;
        final fitting = ((constraints.maxWidth + spacing) / needed).floor();
        final count = fitting.clamp(1, columns);
        return Column(
          children: [
            for (var i = 0; i < children.length; i += count)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i + count < children.length ? spacing : 0,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = i; j < i + count; j++) ...[
                        if (j > i) SizedBox(width: spacing),
                        Expanded(
                          child: j < children.length
                              ? children[j]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Цветна плочка с икона: вид на пристъп, степен, част от деня, действие.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.icon,
    required this.tone,
    required this.onTap,
    this.hint,
    this.selected = false,
    this.exclusive = false,
  });

  final String label;
  final String? hint;
  final IconData icon;
  final BadgeTone tone;
  final bool selected;

  /// Само една плочка от групата може да е избрана (за екранния четец).
  final bool exclusive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final ink = selected ? Colors.white : colors.ink;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: exclusive,
      child: Material(
        color: selected ? colors.strongBadge(tone) : colors.tile(tone),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  IconBadge(icon, tone, size: 36, inverted: selected),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: text.titleSmall?.copyWith(
                            fontSize: 15,
                            color: ink,
                          ),
                        ),
                        if (hint case final hint?)
                          Text(
                            hint,
                            style: text.labelMedium?.copyWith(color: ink),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Избор между два или три сегмента. Допуска и нищо да не е избрано.
/// Когато надписите не се събират, сегментите се подреждат един под друг.
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
    this.label,
  });

  final List<T> values;
  final String Function(T) labelOf;
  final T? selected;
  final ValueChanged<T> onChanged;

  /// За екранния четец: за какво е изборът.
  final String? label;

  static const _iconSpace = 24.0;
  static const _padding = 10.0;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall!
        .copyWith(fontWeight: FontWeight.w600);
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width =
              constraints.maxWidth / values.length - 2 * _padding - _iconSpace;
          final fits = values.every(
            (value) =>
                _longestWord(context, labelOf(value), style, scaler) <= width,
          );
          final colors = AppColors.of(context);
          final segments = [
            for (final (index, value) in values.indexed) ...[
              if (index > 0)
                SizedBox(
                  width: fits ? 1 : null,
                  height: fits ? null : 1,
                  child: ColoredBox(color: colors.outline),
                ),
              _Segment(
                label: labelOf(value),
                style: style,
                selected: value == selected,
                onTap: () => onChanged(value),
              ),
            ],
          ];
          return Material(
            color: colors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
              side: BorderSide(color: colors.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: fits
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final segment in segments)
                          segment is _Segment
                              ? Expanded(child: segment)
                              : segment,
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: segments,
                  ),
          );
        },
      ),
    );
  }

  double _longestWord(
    BuildContext context,
    String text,
    TextStyle style,
    TextScaler scaler,
  ) {
    var longest = 0.0;
    for (final word in text.split(' ')) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        locale: Localizations.maybeLocaleOf(context),
      )..layout();
      longest = math.max(longest, painter.width);
      painter.dispose();
    }
    return longest;
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? colors.selected : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SegmentedChoice._padding,
                vertical: 6,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selected) ...[
                    Icon(Icons.check, size: 18, color: colors.onSelected),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: style.copyWith(
                        color: selected ? colors.onSelected : colors.ink,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Чип за списък с много избори, например факторите. Редят се в [ChipWrap].
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.selectedIcon = Icons.check,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  /// Отметката до „Пропуснато“ би се чела като „дадено“: там е друг знак.
  final IconData selectedIcon;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final symbol = selected ? selectedIcon : icon;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.selected : colors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: selected ? colors.selected : colors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (symbol != null) ...[
                    Icon(
                      symbol,
                      size: 20,
                      color: selected ? colors.onSelected : colors.primaryText,
                    ),
                    const SizedBox(width: 7),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: selected ? colors.onSelected : colors.ink,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChipWrap extends StatelessWidget {
  const ChipWrap({super.key, required this.children, this.centered = false});

  final List<Widget> children;
  final bool centered;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      children: children,
    ),
  );
}

/// Число с „−“ и „+“, например часове сън. `null` се показва като „?“.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.valueText,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;

  /// `null`, докато няма отговор.
  final String? valueText;

  /// `null` изключва бутона на границата.
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    Widget button(IconData icon, String tooltip, VoidCallback? onPressed) =>
        IconButton.outlined(
          tooltip: tooltip,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(icon),
          onPressed: onPressed,
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text(label, style: text.bodyLarge),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                button(Icons.remove, l10n.commonDecrease(label), onDecrease),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 64),
                  child: Text(
                    valueText ?? '?',
                    semanticsLabel: '$label: ${valueText ?? l10n.commonNoData}',
                    textAlign: TextAlign.center,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                button(Icons.add, l10n.commonIncrease(label), onIncrease),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
