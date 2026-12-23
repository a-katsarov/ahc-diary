// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/l10n.dart';
import '../app/theme/app_colors.dart';
import '../data/providers.dart';
import '../domain/models.dart';
import '../features/children/children_routes.dart';
import 'app_card.dart';
import 'buttons.dart';
import 'icon_badge.dart';

/// Празно състояние с обяснение и по желание един бутон.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.tone = BadgeTone.blue,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final BadgeTone tone;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(24),
    child: Column(
      children: [
        IconBadge(icon, tone, size: 64),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (body case final body?) ...[
          const SizedBox(height: 8),
          Hint(body, textAlign: TextAlign.center),
        ],
        if (actionLabel case final label?) ...[
          const SizedBox(height: 20),
          PrimaryButton(label: label, onPressed: onAction),
        ],
      ],
    ),
  );
}

/// Показва стойността, зареждането или грешката на provider.
class AsyncContent<T> extends StatelessWidget {
  const AsyncContent({super.key, required this.value, required this.builder});

  final AsyncValue<T> value;
  final Widget Function(T value) builder;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return builder(value.requireValue);
    if (value.hasError) return NoticeBox(title: context.l10n.commonLoadError);
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

/// Съдържание за избраното дете; без деца кани да се добави.
class ActiveChildContent extends ConsumerWidget {
  const ActiveChildContent({super.key, required this.builder});

  final Widget Function(BuildContext context, Child child) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncContent(
    value: ref.watch(activeChildProvider),
    builder: (child) => child == null
        ? EmptyState(
            icon: Icons.person_add_alt,
            tone: BadgeTone.green,
            title: context.l10n.todayNoChildTitle,
            body: context.l10n.todayNoChildBody,
            actionLabel: context.l10n.childAdd,
            onAction: () => context.push(ChildrenRoutes.add),
          )
        : builder(context, child),
  );
}
