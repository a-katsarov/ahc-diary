// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/formats.dart';
import '../app/l10n.dart';
import '../app/theme/app_colors.dart';
import '../data/providers.dart';
import '../domain/models.dart';

/// Кръг с първата буква от името.
class ChildAvatar extends StatelessWidget {
  const ChildAvatar(this.child, {super.key, this.size = 44});

  final Child child;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.avatars[child.avatarColor % AppColors.avatars.length],
        border: Border.all(color: const Color(0x80FFFFFF), width: 2),
      ),
      child: Text(
        child.name.characters.firstOrNull?.toUpperCase() ?? '?',
        textScaler: TextScaler.noScaling,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: Colors.white),
      ),
    ),
  );
}

/// Децата в заглавната част, когато са поне две. Избраното е бяло; повече от
/// две се превъртат.
class ChildSwitcher extends ConsumerWidget {
  const ChildSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childrenProvider).value ?? const [];
    // При едно дете няма какво да се избира.
    if (children.length < 2) return const SizedBox(height: 8);
    final active = ref.watch(activeChildProvider).value;
    final today = ref.watch(todayProvider);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.childSwitcher,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 10.0, side = 16.0;
          const shown = 2;
          final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
          final share =
              (constraints.maxWidth - 2 * side - gap * (shown - 1)) / shown;
          final width = share < 110 * scale + 60 ? 110 * scale + 60 : share;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(side, 2, side, 18),
            child: Row(
              children: [
                for (final (index, child) in children.indexed) ...[
                  if (index > 0) const SizedBox(width: gap),
                  SizedBox(
                    width: width.clamp(0, constraints.maxWidth - 2 * side),
                    child: _ChildButton(
                      child: child,
                      selected: child.id == active?.id,
                      detail: _detail(context, ref, child, today),
                      onTap: () => ref
                          .read(settingsProvider.notifier)
                          .setActiveChild(child.id),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _detail(BuildContext context, WidgetRef ref, Child child, today) {
    final open = ref.watch(openEpisodesProvider(child.id)).value ?? const [];
    return open.isNotEmpty
        ? context.l10n.childEpisodeRunning
        : context.formats.age(child.birthDate, today);
  }
}

class _ChildButton extends StatelessWidget {
  const _ChildButton({
    required this.child,
    required this.selected,
    required this.detail,
    required this.onTap,
  });

  final Child child;
  final bool selected;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = selected ? AppColors.light.ink : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? Colors.white : AppColors.childFill,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? Colors.white : AppColors.childLine,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 18, 6),
              child: Row(
                children: [
                  ChildAvatar(child),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          child.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(
                            color: ink,
                            height: 1.15,
                          ),
                        ),
                        Text(
                          detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(
                            color: ink,
                            height: 1.15,
                          ),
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
