// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/app_lock.dart';
import '../../data/device/pin_store.dart';
import '../../widgets/widgets.dart';
import '../backup/backup_routes.dart';
import 'pin_pad.dart';

/// Пита за сегашния PIN; `true`, ако е верен.
Future<bool> confirmPin(BuildContext context) async =>
    await Navigator.of(
      context,
      rootNavigator: true,
    ).push<bool>(MaterialPageRoute(builder: (_) => const _ConfirmPinPage())) ??
    false;

class _ConfirmPinPage extends ConsumerWidget {
  const _ConfirmPinPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    title: context.l10n.settingsPinCurrent,
    children: [
      const SizedBox(height: 12),
      PinCheckPad(
        check: ref.read(pinStoreProvider).check,
        onCorrect: () => Navigator.pop(context, true),
      ),
    ],
  );
}

/// Избор на собствен PIN: предупреждение, два пъти кодът.
class PinPage extends ConsumerStatefulWidget {
  const PinPage({super.key});

  @override
  ConsumerState<PinPage> createState() => _PinPageState();
}

class _PinPageState extends ConsumerState<PinPage> {
  /// Старият PIN е потвърден; без стар няма какво да се потвърждава.
  bool _confirmed = false;
  bool _accepted = false;
  bool _different = false;
  String? _first;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPage(
      title: l10n.settingsPinTitle,
      children: [
        AsyncContent(
          value: ref.watch(lockSettingsProvider),
          builder: (settings) => settings.hasPin && !_confirmed
              ? _step(
                  l10n.settingsPinCurrent,
                  PinCheckPad(
                    key: const ValueKey('current'),
                    check: ref.read(pinStoreProvider).check,
                    onCorrect: () => setState(() => _confirmed = true),
                  ),
                )
              : _accepted
              ? _choose(l10n)
              : _warning(l10n),
        ),
      ],
    );
  }

  Widget _warning(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NoticeBox(
        title: l10n.settingsPinForgot,
        body: l10n.settingsPinForgotBody,
      ),
      Text(l10n.settingsPinBetter),
      const SizedBox(height: 16),
      SecondaryButton(
        label: l10n.settingsPinBackup,
        icon: isLargeText(context) ? null : Icons.backup_outlined,
        onPressed: () => context.push(BackupRoutes.backup),
      ),
      PrimaryButton(
        label: l10n.settingsPinContinue,
        onPressed: () => setState(() => _accepted = true),
      ),
    ],
  );

  Widget _choose(AppLocalizations l10n) => _step(
    _first == null ? l10n.settingsPinNew : l10n.settingsPinRepeat,
    PinPad(key: ValueKey(_first == null), onComplete: _entered),
  );

  Widget _step(String title, Widget pad) => Column(
    children: [
      Semantics(
        header: true,
        liveRegion: true,
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      if (_different)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            context.l10n.settingsPinDifferent,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.of(context).danger,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      const SizedBox(height: 20),
      pad,
    ],
  );

  Future<void> _entered(String pin) async {
    final first = _first;
    if (first == null) {
      setState(() {
        _first = pin;
        _different = false;
      });
      return;
    }
    if (first != pin) {
      setState(() {
        _first = null;
        _different = true;
      });
      return;
    }
    final l10n = context.l10n;
    try {
      await ref.read(lockSettingsProvider.notifier).savePin(pin);
    } on Object {
      if (mounted) {
        setState(() => _first = null);
        showMessage(context, l10n.commonSaveError);
      }
      return;
    }
    if (!mounted) return;
    showMessage(context, l10n.settingsPinSaved);
    Navigator.of(context).pop();
  }
}
