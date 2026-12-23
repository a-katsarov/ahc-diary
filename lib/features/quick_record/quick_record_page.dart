// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'quick_record_controller.dart';
import 'quick_record_pending.dart';
import 'quick_record_question.dart';

/// „Заключен екран“: как се добавя бързият запис и какво се вижда на него.
class QuickRecordPage extends ConsumerWidget {
  const QuickRecordPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(quickRecordProvider);
    final children = ref.watch(childrenProvider).value ?? const [];
    final controller = ref.read(quickRecordProvider.notifier);
    return AppPage(
      title: l10n.quickRecordTitle,
      children: [
        for (final question in status.waiting)
          QuickQuestionCard(question, children: children),
        const QuickRecordPending(),
        if (status.ready && !status.available)
          NoticeBox(title: l10n.quickRecordUnavailable),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(
                l10n.quickRecordIntroTitle,
                icon: Icons.touch_app_outlined,
              ),
              Text(l10n.quickRecordIntro),
              const SizedBox(height: 12),
              _Preview(
                // При едно дете надпис няма: нищо не се избира.
                labels: [
                  if (children.length > 1)
                    for (final child in children.take(2))
                      status.showNames
                          ? child.name
                          : l10n.quickRecordChildNumber(
                              status.numbers[child.id] ?? 1,
                            ),
                ],
              ),
              const SizedBox(height: 12),
              Text(l10n.quickRecordCheckHint),
              const SizedBox(height: 12),
              Hint(l10n.quickRecordUndoHint),
              const SizedBox(height: 6),
              Hint(l10n.quickRecordAgainHint),
              const SizedBox(height: 6),
              Hint(l10n.quickRecordRestartHint),
              const SizedBox(height: 6),
              Hint(l10n.quickRecordPrivacy),
            ],
          ),
        ),
        if (children.length > 1) _ButtonChildCard(children: children),
        if (children.length > 1)
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SwitchListTile(
              title: Text(
                l10n.quickRecordShowNames,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              subtitle: Hint(l10n.quickRecordShowNamesHint),
              value: status.showNames,
              onChanged: controller.setShowNames,
            ),
          ),
        const QuickRecordHowTo(),
      ],
    );
  }
}

/// Как се добавят бутонът и widget-ът на този телефон.
class QuickRecordHowTo extends ConsumerWidget {
  const QuickRecordHowTo({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final support = ref.watch(quickRecordProvider.select((s) => s.support));
    final controller = ref.read(quickRecordProvider.notifier);
    final apple = defaultTargetPlatform == TargetPlatform.iOS;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (apple) ...[
          _HowTo(
            icon: Icons.lock_outline,
            title: l10n.quickRecordAppleControlTitle,
            steps: l10n.quickRecordAppleControlSteps,
            hint: l10n.quickRecordAppleControlHint,
          ),
          _HowTo(
            icon: Icons.widgets_outlined,
            title: l10n.quickRecordAppleWidgetTitle,
            steps: l10n.quickRecordAppleWidgetSteps,
            hint: l10n.quickRecordAppleWidgetHint,
          ),
        ] else ...[
          _HowTo(
            icon: Icons.lock_outline,
            title: l10n.quickRecordTileTitle,
            steps: l10n.quickRecordTileSteps,
            hint: '${l10n.quickRecordTileHint}\n\n${l10n.quickRecordTileLate}',
            actionLabel: l10n.quickRecordTileAdd,
            onAction: support.addTile ? controller.addTile : null,
          ),
          _HowTo(
            icon: Icons.widgets_outlined,
            title: l10n.quickRecordWidgetTitle,
            steps: l10n.quickRecordWidgetSteps,
            hint: l10n.quickRecordWidgetHint,
            actionLabel: l10n.quickRecordWidgetAdd,
            onAction: support.addWidget ? controller.addWidget : null,
          ),
        ],
      ],
    );
  }
}

/// Стъпките са по една на ред в превода.
class _HowTo extends StatelessWidget {
  const _HowTo({
    required this.icon,
    required this.title,
    required this.steps,
    required this.hint,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String steps;
  final String hint;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardTitle(title, icon: icon),
        for (final (index, step) in steps.split('\n').indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            // При едър текст номерът е на реда: отделна колона не се събира.
            child: isLargeText(context)
                ? Text('${index + 1}. $step')
                : MergeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${index + 1}. '),
                        Expanded(child: Text(step)),
                      ],
                    ),
                  ),
          ),
        Hint(hint),
        if (onAction case final action?) ...[
          const SizedBox(height: 12),
          SecondaryButton(
            label: actionLabel!,
            icon: Icons.add,
            onPressed: action,
          ),
        ],
      ],
    ),
  );
}

/// Как изглежда widget-ът. Картинка, а не бутони.
class _Preview extends StatelessWidget {
  const _Preview({required this.labels});

  final List<String> labels;

  static const _ink = Color(0xFF0B3447);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final large = isLargeText(context);
    final starts = [
      for (final label in labels.isEmpty ? [''] : labels)
        _box(
          color: Colors.white,
          children: [
            Text(
              l10n.todayEpisodeNow,
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(color: _ink),
            ),
            if (label.isNotEmpty)
              Text(
                label,
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: _ink),
              ),
          ],
        ),
    ];
    return Semantics(
      image: true,
      label: l10n.quickRecordPreviewLabel,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _ink,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (large)
              ...starts
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    for (final start in starts) Expanded(child: start),
                  ],
                ),
              ),
            _box(
              color: const Color(0x30FFFFFF),
              children: [
                Text(
                  l10n.todayDailyTitle,
                  textAlign: TextAlign.center,
                  style: text.titleSmall?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _box({required Color color, required List<Widget> children}) =>
      Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
}

/// Кой бутон на кое дете е и за кое записва единичният бутон.
class _ButtonChildCard extends ConsumerWidget {
  const _ButtonChildCard({required this.children});

  final List<Child> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(quickRecordProvider);
    final colors = AppColors.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.quickRecordButtonChildTitle),
          if (status.available && status.buttonChild == null)
            NoticeBox(title: l10n.quickRecordButtonChildMissing),
          for (final child in children)
            Semantics(
              button: true,
              checked: child.id == status.buttonChild,
              inMutuallyExclusiveGroup: true,
              child: InkWell(
                onTap: () => ref
                    .read(quickRecordProvider.notifier)
                    .setButtonChild(child.id),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Icon(
                        child.id == status.buttonChild
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: colors.primaryText,
                      ),
                      const SizedBox(width: 10),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              AppColors.avatars[child.avatarColor %
                                  AppColors.avatars.length],
                          border: Border.all(color: colors.outline),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.quickRecordButtonChildItem(
                            l10n.quickRecordChildNumber(
                              status.numbers[child.id] ?? 1,
                            ),
                            child.name,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 6),
          Hint(l10n.quickRecordButtonChildHint),
        ],
      ),
    );
  }
}
