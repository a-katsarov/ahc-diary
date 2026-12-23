// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';

/// Номерът, който се набира от спешната карта. 112, докато родителят не го
/// смени. Стои в настройките на приложението: не е лична данна.
class EmergencyNumberNotifier extends Notifier<String> {
  static const standard = '112';
  static const _key = 'emergency.number';

  @override
  String build() =>
      ref.watch(settingsStoreProvider).get<String>(_key) ?? standard;

  Future<void> set(String number) async {
    await ref
        .read(settingsStoreProvider)
        .set(_key, number == standard ? null : number);
    state = number;
  }
}

final emergencyNumberProvider =
    NotifierProvider<EmergencyNumberNotifier, String>(
      EmergencyNumberNotifier.new,
    );

final _phone = RegExp(r'^\+?\d{2,15}$');

final _trunkZero = RegExp(r'^\s*((?:\+|00)[\d\s.-]{1,6}?)\(0\)');
final _extension = RegExp(r'[\p{L}#*;,]', unicode: true);

/// Има вътрешен номер: телефонът не може да го набере сам.
bool hasExtension(String text) => _extension.hasMatch(text);

/// Номерът без интервали и тирета; `null`, ако не е телефон. „(0)“ след
/// международния код се набира само вътре в страната и отпада.
String? dialable(String text) {
  final number = text
      .replaceFirstMapped(_trunkZero, (match) => match[1]!)
      .replaceAll(RegExp(r'[\s()/.-]'), '');
  return _phone.hasMatch(number) ? number : null;
}
