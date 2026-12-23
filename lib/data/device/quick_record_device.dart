// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'quick_record_queue.dart';

/// Какво може да се добави направо от приложението.
typedef QuickRecordSupport = ({bool addWidget, bool addTile});

/// Връзката с widget-а и бутона на телефона.
abstract interface class QuickRecordDevice {
  /// Папката на опашката; `null`, ако телефонът няма бърз запис.
  Future<Directory?> directory();

  Future<QuickRecordSupport> support();

  /// Прерисува widget-а след промяна в `state.json`.
  Future<void> refresh();

  /// Откъде е отворено приложението: `daily`, `episode:<дете>`,
  /// `setup` или `null`.
  /// Чете се веднъж.
  Future<String?> takeTarget();

  /// Часовникът от включването; `null`, ако телефонът не го дава.
  Future<QuickUptime?> uptime();

  Future<void> addWidget();

  Future<void> addTile();

  /// Вика се при докосване, докато приложението работи.
  void onAction(void Function()? listener);
}

final quickRecordDeviceProvider = Provider<QuickRecordDevice>(
  (ref) => Platform.isAndroid || Platform.isIOS
      ? const ChannelQuickRecordDevice()
      : const NoQuickRecordDevice(),
);

/// Без телефон, например в тестове: обръщение към липсващ код там увисва.
class NoQuickRecordDevice implements QuickRecordDevice {
  const NoQuickRecordDevice();

  @override
  Future<Directory?> directory() async => null;

  @override
  Future<QuickRecordSupport> support() async =>
      (addWidget: false, addTile: false);

  @override
  Future<void> refresh() async {}

  @override
  Future<String?> takeTarget() async => null;

  @override
  Future<QuickUptime?> uptime() async => null;

  @override
  Future<void> addWidget() async {}

  @override
  Future<void> addTile() async {}

  @override
  void onAction(void Function()? listener) {}
}

class ChannelQuickRecordDevice implements QuickRecordDevice {
  const ChannelQuickRecordDevice();

  static const _channel = MethodChannel('org.ahcbg.diary/quick_record');

  @override
  Future<Directory?> directory() async {
    final path = await _invoke<String>('directory');
    return path == null ? null : Directory(path);
  }

  @override
  Future<QuickRecordSupport> support() async => (
    addWidget: await _invoke<bool>('canAddWidget') ?? false,
    addTile: await _invoke<bool>('canAddTile') ?? false,
  );

  @override
  Future<void> refresh() => _invoke<void>('refresh');

  @override
  Future<String?> takeTarget() => _invoke<String>('takeTarget');

  @override
  Future<QuickUptime?> uptime() async =>
      switch (await _invoke<Map<Object?, Object?>>('uptime')) {
        {'up': final int up, 'boot': final int boot} => (up: up, boot: boot),
        _ => null,
      };

  @override
  Future<void> addWidget() => _invoke<void>('addWidget');

  @override
  Future<void> addTile() => _invoke<void>('addTile');

  @override
  void onAction(void Function()? listener) => _channel.setMethodCallHandler(
    listener == null ? null : (call) async => listener(),
  );

  /// Липсващ или отказал код на телефона не спира дневника.
  Future<T?> _invoke<T>(String method) async {
    try {
      return await _channel.invokeMethod<T>(method);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
