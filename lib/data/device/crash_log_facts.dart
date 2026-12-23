// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

/// Техническите данни за телефона. Името на телефона не влиза: в него често
/// има име на човек.
class DeviceFacts {
  const DeviceFacts({
    required this.version,
    this.system,
    this.model,
    required this.language,
    required this.textPercent,
  });

  /// Чете само познатите полета и ги проверява пак.
  DeviceFacts.fromJson(Map<String, Object?> json)
    : this(
        version: _plain(json['version'])!,
        system: _plain(json['system']),
        model: _plain(json['model']),
        language: _plain(json['language'])!,
        textPercent: json['textPercent']! as int,
      );

  /// Версията на приложението.
  final String version;

  /// Например „Android 16“; `null`, когато телефонът не я казва.
  final String? system;
  final String? model;

  /// Код на езика на приложението.
  final String language;
  final int textPercent;

  Map<String, Object?> toJson() => {
    'version': version,
    'system': system,
    'model': model,
    'language': language,
    'textPercent': textPercent,
  };

  @override
  bool operator ==(Object other) =>
      other is DeviceFacts &&
      other.version == version &&
      other.system == system &&
      other.model == model &&
      other.language == language &&
      other.textPercent == textPercent;

  @override
  int get hashCode =>
      Object.hash(version, system, model, language, textPercent);
}

/// Кратък текст от латински букви, цифри и няколко знака; друго не минава.
String? _plain(Object? value) =>
    value is String && RegExp(r'^[\w .,+()/-]{1,40}$').hasMatch(value)
    ? value
    : null;

/// Версията на системата и моделът. Четат се направо от системата, за да не
/// се добавя пакет само за два реда.
({String? system, String? model}) readPhone() {
  try {
    if (Platform.isAndroid) {
      final release = _plain(_androidProperty('ro.build.version.release'));
      return (
        system: release == null ? 'Android' : 'Android $release',
        model: _plain(_androidProperty('ro.product.model')),
      );
    }
    if (Platform.isIOS) {
      final release = RegExp(r'\d+(\.\d+)*')
          .firstMatch(Platform.operatingSystemVersion)?[0];
      return (
        system: release == null ? 'iOS' : 'iOS $release',
        model: _plain(_iosMachine()),
      );
    }
  } on Object {
    // Без тези два реда описанието пак върши работа.
  }
  return (system: null, model: null);
}

@Native<Int32 Function(Pointer<Uint8>, Pointer<Uint8>)>(
  symbol: '__system_property_get',
  isLeaf: true,
)
external int _systemPropertyGet(Pointer<Uint8> name, Pointer<Uint8> value);

@Native<
  Int32 Function(
    Pointer<Uint8>,
    Pointer<Uint8>,
    Pointer<Uint64>,
    Pointer<Void>,
    Size,
  )
>(symbol: 'sysctlbyname', isLeaf: true)
external int _sysctlByName(
  Pointer<Uint8> name,
  Pointer<Uint8> value,
  Pointer<Uint64> length,
  Pointer<Void> newValue,
  int newLength,
);

Uint8List _cString(String text) => ascii.encode('$text\x00');

String _untilZero(Uint8List bytes) =>
    ascii.decode(bytes.takeWhile((byte) => byte != 0).toList());

String _androidProperty(String name) {
  // PROP_VALUE_MAX е 92.
  final value = Uint8List(128);
  _systemPropertyGet(_cString(name).address, value.address);
  return _untilZero(value);
}

/// „iPhone15,2“: iOS не дава търговското име.
String _iosMachine() {
  final value = Uint8List(128);
  final length = Uint64List(1)..[0] = value.length - 1;
  final failed = _sysctlByName(
    _cString('hw.machine').address,
    value.address,
    length.address,
    nullptr,
    0,
  );
  return failed == 0 ? _untilZero(value) : '';
}
