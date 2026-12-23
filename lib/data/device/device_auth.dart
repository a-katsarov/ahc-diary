// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';

import '../../l10n/app_localizations.dart';

enum DeviceAuthResult {
  passed,
  cancelled,

  /// Телефонът вече няма заключване.
  unavailable,

  /// Твърде много грешни опити или друга пречка.
  failed,
}

/// Заключването на телефона: пръст, лице или кодът му.
abstract interface class DeviceAuth {
  Future<bool> isAvailable();

  Future<DeviceAuthResult> authenticate(AppLocalizations texts);
}

final deviceAuthProvider = Provider<DeviceAuth>(
  (ref) => Platform.isAndroid || Platform.isIOS
      ? LocalDeviceAuth()
      : const NoDeviceAuth(),
);

class NoDeviceAuth implements DeviceAuth {
  const NoDeviceAuth();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<DeviceAuthResult> authenticate(AppLocalizations texts) async =>
      DeviceAuthResult.unavailable;
}

/// Само пита телефона. Ключът на базата не зависи от това: нов пръстов
/// отпечатък иначе би направил записите нечетими.
class LocalDeviceAuth implements DeviceAuth {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() => _auth.isDeviceSupported();

  @override
  Future<DeviceAuthResult> authenticate(AppLocalizations texts) async {
    try {
      final passed = await _auth.authenticate(
        localizedReason: texts.settingsUnlockReason,
        authMessages: [
          AndroidAuthMessages(
            signInTitle: texts.settingsUnlockTitle,
            signInHint: '',
            cancelButton: texts.commonCancel,
          ),
        ],
      );
      return passed ? DeviceAuthResult.passed : DeviceAuthResult.cancelled;
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        LocalAuthExceptionCode.noCredentialsSet => DeviceAuthResult.unavailable,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.authInProgress => DeviceAuthResult.cancelled,
        _ => DeviceAuthResult.failed,
      };
    } on Object {
      return DeviceAuthResult.failed;
    }
  }
}
