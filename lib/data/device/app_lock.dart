// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../providers.dart';
import 'device_auth.dart';
import 'pin_store.dart';

enum LockPhase {
  /// Още не се знае трябва ли отключване; съдържанието е покрито.
  checking,
  locked,
  open,
}

enum LockMethod { device, pin }

/// Защо отключването не стана.
enum LockProblem {
  /// Телефонът отказа, например след много грешни опити.
  deviceRefused,

  /// Защитеното хранилище не отговаря.
  storage,
}

class AppLockState {
  const AppLockState(
    this.phase, {
    this.method,
    this.problem,
    this.emergency = false,
  });

  final LockPhase phase;

  /// С какво се отключва; `null`, докато не се знае.
  final LockMethod? method;
  final LockProblem? problem;

  /// Върху заключения дневник е отворена само спешната карта.
  final bool emergency;

  bool get isOpen => phase == LockPhase.open;
}

final appLockProvider = NotifierProvider<AppLock, AppLockState>(AppLock.new);

/// Заключването на приложението. Това е преграда пред екрана, не шифроване:
/// базата е отворена отдолу и започнатият пристъп продължава да се записва.
class AppLock extends Notifier<AppLockState> {
  static const enabledKey = 'lock.enabled';
  static const emergencyKey = 'lock.emergency';

  /// Докато телефонът пита за пръст или код, приложението минава на заден
  /// план. Това не е излизане.
  bool _asking = false;
  bool _leftWhileAsking = false;

  @override
  AppLockState build() {
    // Без слушател Riverpod спира потока и отговорът не идва.
    ref
      ..listen(childrenProvider, (_, _) {})
      ..listen(patientsProvider, (_, _) {});
    unawaited(Future.microtask(_evaluate));
    return const AppLockState(LockPhase.checking);
  }

  /// Включено по подразбиране, но не и докато дневникът е празен: при първото
  /// отваряне още няма какво да се пази. Записите на пациент се пазят като
  /// тези на собствено дете.
  Future<bool> _isNeeded() async =>
      ref.read(settingsStoreProvider).get<bool>(enabledKey) ??
      ((await ref.read(childrenProvider.future)).isNotEmpty ||
          (await ref.read(patientsProvider.future)).isNotEmpty);

  Future<void> _evaluate() async {
    try {
      if (!await _isNeeded()) return _set(const AppLockState(LockPhase.open));
      final method = await _method();
      if (method == null) {
        // Телефонът е без заключване и PIN не е избран: няма с какво.
        return _set(const AppLockState(LockPhase.open));
      }
      _set(AppLockState(LockPhase.locked, method: method));
      if (method == LockMethod.device) await unlockWithDevice();
    } on Object {
      _set(const AppLockState(LockPhase.locked, problem: LockProblem.storage));
    }
  }

  /// Избраният PIN важи и ако телефонът по-късно получи заключване: иначе
  /// който държи телефона, би сложил свой код и би влязъл.
  Future<LockMethod?> _method() async {
    if (await ref.read(pinStoreProvider).exists()) return LockMethod.pin;
    return await ref.read(deviceAuthProvider).isAvailable()
        ? LockMethod.device
        : null;
  }

  void _set(AppLockState next) {
    if (ref.mounted) state = next;
  }

  /// Нов опит след грешка в хранилището.
  Future<void> retry() {
    state = const AppLockState(LockPhase.checking);
    return _evaluate();
  }

  /// Приложението вече не се вижда.
  void hidden() {
    if (_asking) {
      _leftWhileAsking = true;
      return;
    }
    final own = ref.read(childrenProvider).value;
    final patients = ref.read(patientsProvider).value;
    final needed =
        ref.read(settingsStoreProvider).get<bool>(enabledKey) ??
        // Докато не се знае, се покрива.
        (own == null ||
            patients == null ||
            own.isNotEmpty ||
            patients.isNotEmpty);
    if (needed) state = const AppLockState(LockPhase.checking);
  }

  void resumed() {
    if (!_asking && state.phase == LockPhase.checking) unawaited(_evaluate());
  }

  Future<void> unlockWithDevice() async {
    if (_asking) return;
    final result = await _askDevice();
    if (!ref.mounted || state.phase == LockPhase.open) return;
    _set(switch (result) {
      DeviceAuthResult.passed => const AppLockState(LockPhase.open),
      DeviceAuthResult.cancelled => AppLockState(
        LockPhase.locked,
        method: LockMethod.device,
        emergency: state.emergency,
      ),
      DeviceAuthResult.failed => const AppLockState(
        LockPhase.locked,
        method: LockMethod.device,
        problem: LockProblem.deviceRefused,
      ),
      // Заключването на телефона е махнато; за това се иска кодът му.
      DeviceAuthResult.unavailable => const AppLockState(LockPhase.open),
    });
  }

  Future<DeviceAuthResult> _askDevice() async {
    _asking = true;
    _leftWhileAsking = false;
    try {
      return await ref
          .read(deviceAuthProvider)
          .authenticate(
            lookupAppLocalizations(
              Locale(ref.read(settingsProvider).language.code),
            ),
          );
    } finally {
      _asking = false;
    }
  }

  Future<PinCheck> unlockWithPin(String pin) async {
    final result = await ref.read(pinStoreProvider).check(pin);
    if (result is PinCorrect) _set(const AppLockState(LockPhase.open));
    return result;
  }

  void showEmergency(bool value) {
    if (state.phase != LockPhase.locked) return;
    state = AppLockState(
      LockPhase.locked,
      method: state.method,
      emergency: value,
    );
  }

  /// Потвърждение от човека преди промяна на заключването от настройките.
  /// С PIN потвърждава екранът за PIN.
  Future<bool> confirmWithDevice() async {
    if (!await ref.read(deviceAuthProvider).isAvailable()) return true;
    final passed = await _askDevice() == DeviceAuthResult.passed;
    // Излязъл е, вместо да потвърди: дневникът се заключва.
    if (!passed && _leftWhileAsking && ref.mounted) {
      hidden();
      resumed();
    }
    return passed;
  }
}

/// Изборът за заключването на това устройство.
class LockSettings {
  const LockSettings({
    required this.enabled,
    required this.emergency,
    required this.hasPin,
    required this.deviceAvailable,
  });

  final bool enabled;

  /// Спешната карта се отваря и без отключване.
  final bool emergency;
  final bool hasPin;
  final bool deviceAvailable;

  /// Избрано е и има с какво да се отключва.
  bool get isOn => enabled && (hasPin || deviceAvailable);
}

final lockSettingsProvider =
    AsyncNotifierProvider<LockSettingsNotifier, LockSettings>(
      LockSettingsNotifier.new,
      // Нов опит прави човекът, от екрана.
      retry: (_, _) => null,
    );

class LockSettingsNotifier extends AsyncNotifier<LockSettings> {
  @override
  Future<LockSettings> build() async {
    final store = ref.watch(settingsStoreProvider);
    return LockSettings(
      enabled: store.get<bool>(AppLock.enabledKey) ?? true,
      emergency: store.get<bool>(AppLock.emergencyKey) ?? false,
      hasPin: await ref.watch(pinStoreProvider).exists(),
      deviceAvailable: await ref.watch(deviceAuthProvider).isAvailable(),
    );
  }

  Future<void> setEnabled(bool value) => _set(AppLock.enabledKey, value);

  Future<void> setEmergency(bool value) => _set(AppLock.emergencyKey, value);

  Future<void> savePin(String pin) async {
    await ref.read(pinStoreProvider).save(pin);
    await _set(AppLock.enabledKey, true);
  }

  Future<void> removePin() async {
    await ref.read(pinStoreProvider).remove();
    ref.invalidateSelf();
  }

  Future<void> _set(String key, bool value) async {
    await ref.read(settingsStoreProvider).set(key, value);
    ref.invalidateSelf();
  }
}
