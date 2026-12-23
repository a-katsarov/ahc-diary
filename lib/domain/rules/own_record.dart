// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

/// Общото правило за „свой запис“, и при сливане. „Мама “ и „мама“ са едно.
bool isOwnSignature({
  required String? writer,
  required String device,
  required String myDeviceId,
  required Set<String> myNames,
}) {
  String plain(String name) => name.trim().toLowerCase();
  final name = plain(writer ?? '');
  return name.isEmpty
      ? device == myDeviceId
      : myNames.any((mine) => plain(mine) == name);
}
