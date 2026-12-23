// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../treatment/form_fields.dart';
import 'detail.dart';
import 'details_routes.dart';
import 'observation_text.dart';

/// Последното измерено тегло; `null`, ако няма. Докато се чете и при грешка
/// картата не бива да твърди, че няма.
final latestWeightProvider = Provider.autoDispose
    .family<AsyncValue<Observation?>, String>(
      (ref, childId) => ref
          .watch(observationsProvider(childId))
          .whenData(
            // Подредени са по ден и час: последното е най-новото.
            (items) => items
                .where(
                  (item) =>
                      item.kind == ObservationKind.weight &&
                      item.numericValue != null,
                )
                .lastOrNull,
          ),
    );

/// „18,4 кг, измерено на 12 декември 2026“: без датата подвежда, детето
/// расте. `null`, ако няма измерено; грешка при четене се казва.
String? emergencyWeight(
  AppLocalizations l10n,
  AsyncValue<Observation?> weight,
) {
  final item = weight.value;
  return item != null
      ? l10n.detailsWeightOn(
          l10n.observationValue(item),
          Formats(l10n).fullDate(item.day),
        )
      : weight.hasValue
      ? null
      : weight.hasError
      ? l10n.commonLoadError
      : l10n.detailsLoading;
}

/// Обичайният пристъп, какво успокоява и храненето: само въведеното.
List<({String label, String value})> emergencyCareLines(
  AppLocalizations l10n,
  Child child,
) => [
  for (final (label, value) in [
    (l10n.detailsUsualEpisode, child.usualEpisode),
    (l10n.detailsCalming, child.calming),
    (l10n.detailsFeeding, child.feeding),
  ])
    if (value != null) (label: label, value: value),
];

/// Попълненото в екрана за промяна, преди да е записано.
class EmergencyCareDraft {
  EmergencyCareDraft(this._child)
    : usualEpisode = TextEditingController(text: _child.usualEpisode),
      calming = TextEditingController(text: _child.calming),
      feeding = TextEditingController(text: _child.feeding);

  final Child _child;
  final TextEditingController usualEpisode;
  final TextEditingController calming;
  final TextEditingController feeding;

  void dispose() {
    usualEpisode.dispose();
    calming.dispose();
    feeding.dispose();
  }

  bool get isChanged =>
      textOrNull(usualEpisode) != _child.usualEpisode ||
      textOrNull(calming) != _child.calming ||
      textOrNull(feeding) != _child.feeding;

  /// Добавя полетата към записа на останалите от екрана.
  ChildrenCompanion addTo(ChildrenCompanion values) => values.copyWith(
    usualEpisode: Value(textOrNull(usualEpisode)),
    calming: Value(textOrNull(calming)),
    feeding: Value(textOrNull(feeding)),
  );
}

/// Полетата в екрана за промяна на спешната карта. Теглото се записва като
/// измерване, за да пази датата си.
class EmergencyCareFields extends ConsumerWidget {
  const EmergencyCareFields({
    super.key,
    required this.child,
    required this.draft,
    required this.onChanged,
  });

  final Child child;
  final EmergencyCareDraft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final weight = emergencyWeight(
      l10n,
      ref.watch(latestWeightProvider(child.id)),
    );
    Widget field(String label, String hint, TextEditingController controller) =>
        FormTextField(
          label: label,
          hint: hint,
          controller: controller,
          lines: 3,
          maxLength: 4000,
          onChanged: (_) => onChanged(),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.detailsLine(
            l10n.enumObservationWeight,
            weight ?? l10n.commonNoData,
          ),
        ),
        const SizedBox(height: 8),
        SecondaryButton(
          label: l10n.detailsWeightAdd,
          icon: Icons.monitor_weight_outlined,
          onPressed: () =>
              context.push(DetailsRoutes.add(child.id, Detail.weight)),
        ),
        const SizedBox(height: 8),
        field(
          l10n.detailsUsualEpisode,
          l10n.detailsUsualEpisodeHint,
          draft.usualEpisode,
        ),
        field(l10n.detailsCalming, l10n.detailsCalmingHint, draft.calming),
        field(l10n.detailsFeeding, l10n.detailsFeedingHint, draft.feeding),
      ],
    );
  }
}
