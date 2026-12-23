// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Малкото, което телефонът трябва да направи за видеата: да не гаси екрана,
/// докато се снима и гледа, и да даде време на записа, ако приложението мине
/// на заден план. Пакет за това не е нужен.
abstract interface class VideoDevice {
  Future<void> keepScreenOn(bool on);

  /// Пази приложението будно, докато трае [save].
  Future<void> whileSaving(Future<void> Function() save);
}

final videoDeviceProvider = Provider<VideoDevice>(
  (ref) => Platform.isAndroid || Platform.isIOS
      ? const ChannelVideoDevice()
      : const NoVideoDevice(),
);

class NoVideoDevice implements VideoDevice {
  const NoVideoDevice();

  @override
  Future<void> keepScreenOn(bool on) async {}

  @override
  Future<void> whileSaving(Future<void> Function() save) => save();
}

/// VideoPlugin.kt и VideoPlugin.swift.
class ChannelVideoDevice implements VideoDevice {
  const ChannelVideoDevice();

  static const _channel = MethodChannel('org.ahcbg.diary/video');

  @override
  Future<void> keepScreenOn(bool on) => _call('keepScreenOn', on);

  @override
  Future<void> whileSaving(Future<void> Function() save) async {
    await _call('beginSaving');
    try {
      await save();
    } finally {
      await _call('endSaving');
    }
  }

  /// Без отговор от телефона видеото пак се снима и пази.
  Future<void> _call(String method, [Object? argument]) async {
    try {
      await _channel.invokeMethod<void>(method, argument);
    } on PlatformException {
      // Виж горе.
    } on MissingPluginException {
      // Виж горе.
    }
  }
}
