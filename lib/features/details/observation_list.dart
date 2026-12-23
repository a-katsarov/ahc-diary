// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../treatment/plan_text.dart';
import 'detail.dart';
import 'details_routes.dart';
import 'observation_text.dart';

/// Името на продукта към [item], каквото е било в деня на записа: след
/// преименуване миналото си остава, както в отчета.
String? observationProduct(WidgetRef ref, Observation item) {
  final id = item.planItemId;
  if (id == null) return null;
  final product = ref
      .watch(planItemsProvider(item.childId))
      .value
      ?.where((plan) => plan.id == id)
      .firstOrNull;
  final changes = ref.watch(planChangesProvider(item.childId)).value;
  return product == null || changes == null
      ? null
      : planItemOn(product, changes, item.day).name;
}

/// Едно записано нещо; докосването го отваря. За екрана на деня и отчета се
/// ползва същият ред.
class ObservationRow extends ConsumerWidget {
  const ObservationRow(this.item, {super.key, this.divider = true});

  final Observation item;
  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppListRow(
      divider: divider,
      leading: isLargeText(context)
          ? null
          : IconBadge(item.kind.symbol.icon, item.kind.symbol.tone),
      title: l10n.observationTitle(item),
      subtitle: l10n.observationDetails(
        item,
        product: observationProduct(ref, item),
      ),
      onTap: () => context.push(DetailsRoutes.edit(item.id)),
    );
  }
}

/// Записаното през един ден, заедно с проявите, продължили от по-рано. Без
/// записи не заема място.
class DayObservationsCard extends ConsumerWidget {
  const DayObservationsCard({
    super.key,
    required this.childId,
    required this.day,
  });

  final String childId;
  final Day day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = [
      for (final item
          in ref.watch(observationsProvider(childId)).value ??
              const <Observation>[])
        if (item.day == day ||
            (item.day < day && item.endedOn != null && item.endedOn! >= day))
          item,
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            context.l10n.detailsTitle,
            icon: isLargeText(context) ? null : Icons.tune,
          ),
          for (final (index, item) in items.indexed)
            ObservationRow(item, divider: index > 0),
          const SizedBox(height: 8),
          Hint(context.l10n.reportsDetailsNoCause),
        ],
      ),
    );
  }
}

/// Всичко записано, последното първо, с избор само на един вид. Скритите от
/// настройката полета също се виждат тук.
class ObservationList extends ConsumerStatefulWidget {
  const ObservationList({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<ObservationList> createState() => _ObservationListState();
}

class _ObservationListState extends ConsumerState<ObservationList> {
  static const _page = 30;

  ObservationKind? _kind;
  int _count = _page;

  @override
  Widget build(BuildContext context) => AsyncContent(
    value: ref.watch(observationsProvider(widget.childId)),
    builder: _list,
  );

  Widget _list(List<Observation> all) {
    final l10n = context.l10n;
    final kinds = [
      for (final kind in ObservationKind.values)
        if (all.any((item) => item.kind == kind)) kind,
    ];
    final kind = kinds.contains(_kind) ? _kind : null;
    final items = [
      for (final item in all.reversed)
        if (kind == null || item.kind == kind) item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.detailsRecorded),
        if (items.isEmpty) Hint(l10n.detailsNothingRecorded),
        if (kinds.length > 1) ...[
          ChipWrap(
            children: [
              for (final value in kinds)
                ChoicePill(
                  label: l10n.observationKind(value),
                  selected: kind == value,
                  onTap: () => setState(() {
                    _kind = kind == value ? null : value;
                    _count = _page;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (items.isNotEmpty)
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                for (final (index, item) in items.take(_count).indexed)
                  ObservationRow(item, divider: index > 0),
              ],
            ),
          ),
        if (items.length > _count)
          SecondaryButton(
            label: l10n.detailsShowMore,
            onPressed: () => setState(() => _count += _page),
          ),
      ],
    );
  }
}
