// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'children_routes.dart';

class ChildrenPage extends ConsumerWidget {
  const ChildrenPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    return AppPage(
      title: l10n.childListTitle,
      children: [
        AsyncContent(
          value: ref.watch(childrenProvider),
          builder: (children) => children.isEmpty
              ? EmptyState(
                  icon: Icons.people_outline,
                  tone: BadgeTone.navy,
                  title: l10n.childNone,
                )
              : AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      for (final (index, child) in children.indexed)
                        AppListRow(
                          divider: index > 0,
                          leading: ChildAvatar(child),
                          title: child.name,
                          subtitle: context.formats.age(child.birthDate, today),
                          trailing: PillLabel(l10n.childEdit),
                          onTap: () =>
                              context.push(ChildrenRoutes.edit(child.id)),
                        ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 4),
        PrimaryButton(
          label: l10n.childAdd,
          icon: Icons.add,
          onPressed: () => context.push(ChildrenRoutes.add),
        ),
        Hint(l10n.childListHint),
      ],
    );
  }
}
