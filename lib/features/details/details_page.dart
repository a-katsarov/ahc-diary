// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'detail.dart';
import 'details_routes.dart';
import 'observation_list.dart';

/// Дете или пациент по `id`; `null`, ако вече го няма.
final detailsChildProvider = Provider.autoDispose
    .family<AsyncValue<Child?>, String>((ref, id) {
      final own = ref.watch(childrenProvider);
      final patients = ref.watch(patientsProvider);
      for (final children in [own, patients]) {
        for (final child in children.value ?? const <Child>[]) {
          if (child.id == id) return AsyncData(child);
        }
      }
      return own.hasValue
          ? patients.whenData((_) => null)
          : own.whenData((_) => null);
    });

/// Подробностите на едно дете: ново записване и всичко записано досега. Без
/// [childId] е за избраното дете.
class DetailsPage extends ConsumerWidget {
  const DetailsPage({super.key, this.childId});

  final String? childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final childId = this.childId;
    final value = childId == null
        ? ref.watch(activeChildProvider)
        : ref.watch(detailsChildProvider(childId));
    final name = value.value?.name;
    return AppPage(
      title: name == null ? l10n.detailsTitle : l10n.detailsTitleFor(name),
      header: childId == null ? const ChildSwitcher() : null,
      children: [
        if (childId == null)
          ActiveChildContent(builder: (_, child) => _content(context, child))
        else
          AsyncContent(
            value: value,
            builder: (child) => child == null
                ? NoticeBox(title: l10n.commonLoadError)
                : _content(context, child),
          ),
      ],
    );
  }

  Widget _content(BuildContext context, Child child) => Column(
    // Филтърът на едно дете не важи за другото.
    key: ValueKey(child.id),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!child.isPatient) _Add(child),
      ObservationList(childId: child.id),
    ],
  );
}

class _Add extends StatelessWidget {
  const _Add(this.child);

  final Child child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = [
      for (final detail in Detail.values)
        if (detail.kinds.isNotEmpty && child.shows(detail)) detail,
    ];
    void choose() => context.push(DetailsRoutes.settings(child.id));
    if (shown.isEmpty) {
      return EmptyState(
        icon: Icons.tune,
        title: l10n.detailsNoneTitle,
        body: l10n.detailsNoneBody,
        actionLabel: l10n.detailsChoose,
        onAction: choose,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.detailsAdd, first: true),
        AdaptiveGrid(
          // Две колони само когато и „Температура“ се събира цяла.
          minWidth: 164,
          children: [
            for (final detail in shown)
              ChoiceTile(
                label: l10n.detail(detail),
                icon: detail.kinds.first.symbol.icon,
                tone: detail.kinds.first.symbol.tone,
                onTap: () => context.push(DetailsRoutes.add(child.id, detail)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SecondaryButton(
          label: l10n.detailsChoose,
          icon: Icons.tune,
          onPressed: choose,
        ),
      ],
    );
  }
}
