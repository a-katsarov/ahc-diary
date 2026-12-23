// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/pin_store.dart';
import '../../data/providers.dart';
import '../../domain/time.dart';

/// Цифри за PIN. Собствена клавиатура: тази на телефона може да запомня
/// въведеното.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onComplete,
    this.enabled = true,
    this.color,
  });

  /// Вика се при последната цифра; после полето се изчиства.
  final Future<void> Function(String pin) onComplete;
  final bool enabled;
  final Color? color;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  bool _busy = false;

  bool get _enabled => widget.enabled && !_busy;

  Future<void> _add(String digit) async {
    if (_pin.length >= pinLength) return;
    HapticFeedback.selectionClick();
    setState(() => _pin += digit);
    if (_pin.length < pinLength) return;
    setState(() => _busy = true);
    try {
      await widget.onComplete(_pin);
    } finally {
      if (mounted) {
        setState(() {
          _pin = '';
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = widget.color ?? AppColors.of(context).ink;
    final text = Theme.of(context).textTheme.headlineSmall;
    Widget key({
      required Widget child,
      required String? label,
      VoidCallback? onTap,
    }) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 60),
            foregroundColor: color,
            disabledForegroundColor: color.withValues(alpha: 0.4),
            side: BorderSide(color: color.withValues(alpha: 0.4)),
          ),
          child: Semantics(label: label, child: child),
        ),
      ),
    );
    Widget digit(String value) => key(
      label: null,
      onTap: _enabled ? () => _add(value) : null,
      child: Text(
        value,
        style: text?.copyWith(
          color: _enabled ? color : color.withValues(alpha: 0.4),
        ),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              label: l10n.settingsPinEntered(_pin.length, pinLength),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pinLength; i++)
                    Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _pin.length ? color : null,
                        border: Border.all(color: color, width: 2),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final row in const ['123', '456', '789'])
              Row(children: [for (final value in row.split('')) digit(value)]),
            Row(
              children: [
                const Expanded(child: SizedBox.shrink()),
                digit('0'),
                key(
                  label: l10n.settingsPinErase,
                  onTap: _enabled && _pin.isNotEmpty
                      ? () => setState(
                          () => _pin = _pin.substring(0, _pin.length - 1),
                        )
                      : null,
                  child: const Icon(Icons.backspace_outlined, size: 26),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Проверка на избрания PIN, с обяснение при грешка и при пауза.
class PinCheckPad extends ConsumerStatefulWidget {
  const PinCheckPad({
    super.key,
    required this.check,
    required this.onCorrect,
    this.color,
  });

  final Future<PinCheck> Function(String pin) check;
  final VoidCallback onCorrect;
  final Color? color;

  @override
  ConsumerState<PinCheckPad> createState() => _PinCheckPadState();
}

class _PinCheckPadState extends ConsumerState<PinCheckPad> {
  DateTime? _until;
  Timer? _timer;
  bool _wrong = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _waitFor(DateTime? until) {
    _timer?.cancel();
    _until = until;
    if (until == null) return;
    final left = until.difference(ref.read(clockProvider)().toUtc());
    _timer = Timer(left + const Duration(seconds: 1), () {
      if (mounted) setState(() => _until = null);
    });
  }

  Future<void> _load() async {
    try {
      final until = await ref.read(pinStoreProvider).waitUntil();
      if (mounted && until != null) setState(() => _waitFor(until));
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _check(String pin) async {
    final PinCheck result;
    try {
      result = await widget.check(pin);
    } on Object {
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (result is PinCorrect) return widget.onCorrect();
    if (!mounted) return;
    setState(() {
      _failed = false;
      _wrong = true;
      _waitFor(result is PinWait ? result.until : null);
    });
  }

  /// Закръглено нагоре, за да не е паузата още в ход в показания час.
  String _clockTime(DateTime until) => context.formats.time(
    ref
        .read(dayZoneProvider)
        .momentAt(until.add(const Duration(seconds: 59)))
        .time,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = widget.color ?? AppColors.of(context).danger;
    final until = _until;
    final message = _failed
        ? l10n.settingsLockStorage
        : until != null
        ? l10n.settingsPinWait(_clockTime(until))
        : _wrong
        ? l10n.settingsPinWrong
        : null;
    return Column(
      children: [
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        PinPad(enabled: until == null, onComplete: _check, color: widget.color),
      ],
    );
  }
}
