// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/device/app_lock.dart';
import '../../widgets/widgets.dart';
import 'pin_page.dart';
import 'settings_page.dart';
import 'settings_routes.dart';

/// Отключването, собственият PIN и достъпът до спешната карта.
class LockCard extends ConsumerWidget {
  const LockCard({super.key, this.brief = false});

  /// Без въпроса за спешната карта: в началната настройка.
  final bool brief;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.settingsLock),
          AsyncContent(
            value: ref.watch(lockSettingsProvider),
            builder: (settings) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OnOffChoice(
                  label: l10n.settingsLock,
                  value: settings.isOn,
                  onChanged: (on) => _setEnabled(context, ref, settings, on),
                ),
                const SizedBox(height: 10),
                Hint(
                  settings.hasPin
                      ? l10n.settingsLockPinHint
                      : l10n.settingsLockHint,
                ),
                if (!settings.deviceAvailable && !settings.hasPin) ...[
                  const SizedBox(height: 12),
                  NoticeBox(
                    title: l10n.settingsLockNone,
                    body: l10n.settingsLockNoneBody,
                  ),
                  SecondaryButton(
                    label: l10n.settingsPinChoose,
                    onPressed: () => context.push(SettingsRoutes.pin),
                  ),
                ],
                if (settings.hasPin) ...[
                  const SizedBox(height: 12),
                  SecondaryButton(
                    label: l10n.settingsPinChange,
                    onPressed: () => context.push(SettingsRoutes.pin),
                  ),
                  SecondaryButton(
                    label: settings.deviceAvailable
                        ? l10n.settingsPinToDevice
                        : l10n.settingsPinRemove,
                    onPressed: () async {
                      if (!await confirmPin(context) || !context.mounted) {
                        return;
                      }
                      await _change(
                        context,
                        ref.read(lockSettingsProvider.notifier).removePin,
                      );
                    },
                  ),
                ],
                if (settings.isOn && !brief) ...[
                  const SizedBox(height: 10),
                  Text(l10n.settingsLockEmergency),
                  const SizedBox(height: 6),
                  SegmentedChoice<bool>(
                    label: l10n.settingsLockEmergency,
                    values: const [true, false],
                    labelOf: (yes) => yes ? l10n.commonYes : l10n.commonNo,
                    selected: settings.emergency,
                    onChanged: (yes) =>
                        _setEmergency(context, ref, settings, yes),
                  ),
                  const SizedBox(height: 10),
                  Hint(l10n.settingsLockEmergencyHint),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _setEnabled(
    BuildContext context,
    WidgetRef ref,
    LockSettings settings,
    bool on,
  ) async {
    if (on && !settings.hasPin && !settings.deviceAvailable) {
      return context.push<void>(SettingsRoutes.pin);
    }
    // Изключва го само този, който може да го отключи.
    if (!on && settings.enabled) {
      final confirmed = await _confirm(context, ref, settings);
      if (!confirmed || !context.mounted) return;
    }
    await _change(
      context,
      () => ref.read(lockSettingsProvider.notifier).setEnabled(on),
    );
  }

  /// Включването показва картите на всички деца без отключване, затова иска
  /// същото потвърждение. Изключването само пази повече.
  Future<void> _setEmergency(
    BuildContext context,
    WidgetRef ref,
    LockSettings settings,
    bool on,
  ) async {
    if (on == settings.emergency) return;
    if (on) {
      final confirmed = await _confirm(context, ref, settings);
      if (!confirmed || !context.mounted) return;
    }
    await _change(
      context,
      () => ref.read(lockSettingsProvider.notifier).setEmergency(on),
    );
  }

  Future<bool> _confirm(
    BuildContext context,
    WidgetRef ref,
    LockSettings settings,
  ) async => settings.hasPin
      ? await confirmPin(context)
      : await ref.read(appLockProvider.notifier).confirmWithDevice();

  Future<void> _change(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Object {
      if (context.mounted) {
        showMessage(context, context.l10n.commonSaveError);
      }
    }
  }
}
