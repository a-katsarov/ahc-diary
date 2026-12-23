// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';

/// Спиране, което е видял телефонът: само причината и кога.
class PhoneExit {
  const PhoneExit(this.type, this.at);

  final String type;
  final DateTime at;
}

const phoneExitsChannel = MethodChannel('org.ahcbg.diary/exits');

const _types = {
  'crash': 'AndroidCrash',
  'native': 'AndroidNativeCrash',
  'notResponding': 'AndroidNotResponding',
};

/// Кодът за Android е в PhoneExitsPlugin.kt. На по-стар Android и на iOS
/// списъкът е празен. Не хвърля и не бави отварянето.
Future<List<PhoneExit>> readPhoneExits() async {
  try {
    final saved = await phoneExitsChannel
        .invokeListMethod<Object?>('read')
        .timeout(const Duration(seconds: 1));
    return [
      for (final exit in saved ?? const <Object?>[])
        if (exit case {'reason': final String reason, 'at': final int at})
          if (_types[reason] case final type?)
            PhoneExit(
              type,
              DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
            ),
    ];
  } on Object {
    return const [];
  }
}
