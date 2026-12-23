// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../data/device/app_lock.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'pin_pad.dart';

/// Заключеният дневник. Без име, диагноза и брой записи.
class LockPage extends ConsumerWidget {
  const LockPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lock = ref.watch(appLockProvider);
    final notifier = ref.read(appLockProvider.notifier);
    final text = Theme.of(context).textTheme;
    final emergency =
        (ref.watch(lockSettingsProvider).value?.emergency ?? false) &&
        ref.watch(activeChildProvider).value != null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: headerOverlayStyle,
      child: Scaffold(
        backgroundColor: AppColors.of(context).headerBottom,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.lock_outline,
                        size: 52,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.settingsLockedTitle,
                        textAlign: TextAlign.center,
                        // Дългата дума не се събира при едър текст.
                        style:
                            (isLargeText(context)
                                    ? text.titleLarge
                                    : text.headlineSmall)
                                ?.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      switch (lock.problem) {
                        LockProblem.storage => l10n.settingsLockStorage,
                        LockProblem.deviceRefused => l10n.settingsLockRefused,
                        null when lock.method == LockMethod.pin =>
                          l10n.settingsPinEnter,
                        null => l10n.settingsLockedBody,
                      },
                      textAlign: TextAlign.center,
                      style: text.bodyLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 24),
                    if (lock.method == LockMethod.pin)
                      PinCheckPad(
                        color: Colors.white,
                        check: notifier.unlockWithPin,
                        onCorrect: () {},
                      )
                    else
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.light.ink,
                        ),
                        icon: const Icon(Icons.lock_open),
                        label: Text(
                          lock.method == null
                              ? l10n.commonRetry
                              : l10n.settingsUnlock,
                        ),
                        onPressed: lock.method == null
                            ? notifier.retry
                            : notifier.unlockWithDevice,
                      ),
                    if (lock.method == LockMethod.pin) const _ForgottenPin(),
                    if (emergency) ...[
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: AppColors.of(context)
                              .strongBadge(BadgeTone.crimson),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.emergency),
                        label: Text(l10n.emergencyTitle),
                        onPressed: () => notifier.showEmergency(true),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// „Забравих PIN кода“: какво е станало със записите и какво може да се
/// направи. Нищо не се изтрива оттук.
class _ForgottenPin extends StatefulWidget {
  const _ForgottenPin();

  @override
  State<_ForgottenPin> createState() => _ForgottenPinState();
}

class _ForgottenPinState extends State<_ForgottenPin> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: Colors.white,
            ),
            onPressed: () => setState(() => _open = !_open),
            child: Text(l10n.settingsPinForgotten, textAlign: TextAlign.center),
          ),
        ),
        if (_open)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(l10n.settingsPinForgottenTitle),
                for (final (index, step) in [
                  l10n.settingsPinForgottenIntact,
                  l10n.settingsPinForgottenBackup,
                  l10n.settingsPinForgottenReinstall,
                  l10n.settingsPinForgottenNoBackup,
                ].indexed) ...[
                  if (index > 0) const SizedBox(height: 10),
                  Text(step),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
