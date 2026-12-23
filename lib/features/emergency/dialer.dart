// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:url_launcher/url_launcher.dart';

/// Отваря набирането с попълнен [number]; обаждането потвърждава човекът,
/// затова не иска разрешение. `false`, когато устройството не може, например
/// таблет без телефон. Не се пита предварително с `canLaunchUrl`: то иска
/// запис в манифеста и иначе отказва и там, където става.
Future<bool> openDialer(String number) async {
  try {
    return await launchUrl(
      Uri(scheme: 'tel', path: number),
      mode: LaunchMode.externalApplication,
    );
  } on Object {
    return false;
  }
}
