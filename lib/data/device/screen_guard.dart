// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:no_screenshot/no_screenshot.dart';

import '../providers.dart';

/// Разрешава или спира екранните снимки. Покриването в превключвателя на
/// приложения не зависи от това: то е в MainActivity.kt и SceneDelegate.swift.
abstract interface class ScreenGuard {
  /// `false`, ако телефонът не е приел избора.
  Future<bool> allowScreenshots(bool allowed);
}

class NoScreenGuard implements ScreenGuard {
  const NoScreenGuard();

  @override
  Future<bool> allowScreenshots(bool allowed) async => true;
}

class DeviceScreenGuard implements ScreenGuard {
  const DeviceScreenGuard();

  @override
  Future<bool> allowScreenshots(bool allowed) => allowed
      ? NoScreenshot.instance.screenshotOn()
      : NoScreenshot.instance.screenshotOff();
}

final screenGuardProvider = Provider<ScreenGuard>(
  (ref) => Platform.isAndroid || Platform.isIOS
      ? const DeviceScreenGuard()
      : const NoScreenGuard(),
);

/// Изборът за екранните снимки и дали телефонът го е приел.
typedef ScreenshotChoice = ({bool allowed, bool refused});

/// По подразбиране снимките са забранени.
final screenshotsProvider = NotifierProvider<Screenshots, ScreenshotChoice>(
  Screenshots.new,
);

class Screenshots extends Notifier<ScreenshotChoice> {
  static const _key = 'screen.screenshots';

  @override
  ScreenshotChoice build() {
    final allowed = ref.watch(settingsStoreProvider).get<bool>(_key) ?? false;
    Future.microtask(apply);
    return (allowed: allowed, refused: false);
  }

  Future<void> set(bool allowed) async {
    state = (allowed: allowed, refused: false);
    await ref.read(settingsStoreProvider).set(_key, allowed);
    await apply();
  }

  /// Повтаря се при връщане: iOS отказва, докато прозорецът не е готов.
  Future<void> apply() async {
    if (!ref.mounted) return;
    final allowed = state.allowed;
    bool accepted;
    try {
      accepted = await ref.read(screenGuardProvider).allowScreenshots(allowed);
    } on Object {
      accepted = false;
    }
    if (ref.mounted && state.allowed == allowed) {
      state = (allowed: allowed, refused: !accepted);
    }
  }
}
