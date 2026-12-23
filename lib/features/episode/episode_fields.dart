// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../domain/enums.dart';
import '../../widgets/widgets.dart';

/// Видовете пристъп като плочки, по реда от мокъпа.
class EpisodeTypeTiles extends StatelessWidget {
  const EpisodeTypeTiles({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final EpisodeType? selected;
  final ValueChanged<EpisodeType> onSelected;

  @override
  Widget build(BuildContext context) => AdaptiveGrid(
    children: [
      for (final type in EpisodeType.values)
        ChoiceTile(
          label: context.l10n.episodeType(type),
          hint: context.l10n.episodeTypeHint(type),
          icon: type.symbol.icon,
          tone: type.symbol.tone,
          selected: type == selected,
          exclusive: true,
          onTap: () => onSelected(type),
        ),
    ],
  );
}

/// Видовете, при които има степен. Движението на очите го има или го няма.
/// Записаната степен се вижда винаги, и след смяна на вида.
bool offersSeverity(EpisodeType? type, Severity? saved) =>
    saved != null || type != EpisodeType.eyes;

/// Степента като плочки, с „Не мога да преценя“.
class SeverityTiles extends StatelessWidget {
  const SeverityTiles({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Severity? selected;
  final ValueChanged<Severity> onSelected;

  @override
  Widget build(BuildContext context) => AdaptiveGrid(
    children: [
      for (final value in Severity.values)
        ChoiceTile(
          label: context.l10n.severity(value),
          hint: context.l10n.severityHint(value),
          icon: value.symbol.icon,
          tone: value.symbol.tone,
          selected: value == selected,
          exclusive: true,
          onTap: () => onSelected(value),
        ),
    ],
  );
}

/// Степента на текущ пристъп: един ред и подсказките под него.
class SeverityNow extends StatelessWidget {
  const SeverityNow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Severity? selected;
  final ValueChanged<Severity> onSelected;

  static const _grades = [Severity.mild, Severity.moderate, Severity.severe];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.episodeSeverityNow),
        SegmentedChoice<Severity>(
          label: l10n.episodeSeverityNow,
          values: _grades,
          labelOf: l10n.severity,
          selected: selected,
          onChanged: onSelected,
        ),
        const SizedBox(height: 6),
        for (final value in _grades)
          Hint('${l10n.severity(value)}: ${l10n.severityHint(value)}'),
      ],
    );
  }
}

/// Няма такъв пристъп: изтрит е или вече е свършил.
class EpisodeGone extends StatelessWidget {
  const EpisodeGone({super.key, required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: Icons.help_outline,
    title: context.l10n.episodeMissing,
    body: context.l10n.episodeMissingBody,
    actionLabel: context.l10n.episodeToToday,
    onAction: onLeave,
  );
}
