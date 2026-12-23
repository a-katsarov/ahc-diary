// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../widgets/widgets.dart';
import 'about_page.dart';

/// Политиката за поверителност. Всяко твърдение тук отговаря на кода; нова
/// функция, която пипа данни или разрешения, сменя и този текст.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPage(
      title: l10n.settingsPrivacy,
      children: [
        TextCard(l10n.settingsPrivacyShort, [l10n.settingsPrivacyShortBody]),
        TextCard(l10n.settingsPrivacyWhat, [l10n.settingsPrivacyWhatBody]),
        TextCard(l10n.settingsPrivacyWhere, [
          l10n.settingsPrivacyWhereBody,
          l10n.settingsPrivacyPin,
          l10n.settingsPrivacyVideo,
          l10n.settingsPrivacyUndo,
          l10n.settingsPrivacySettingsFile,
          l10n.settingsPrivacyTemporary,
          l10n.settingsPrivacyCloud,
        ]),
        TextCard(l10n.settingsPrivacyLeaves, [
          l10n.settingsPrivacyLeavesBody,
          l10n.settingsPrivacyPlainFiles,
          l10n.settingsPrivacyFeedback,
        ]),
        TextCard(l10n.settingsPrivacyNotices, [
          l10n.settingsPrivacyNoticesBody,
        ]),
        TextCard(l10n.settingsPrivacyErrors, [l10n.settingsPrivacyErrorsBody]),
        TextCard(l10n.settingsPrivacyAccess, [
          l10n.settingsPrivacyAccessNotices,
          l10n.settingsPrivacyAccessAlarms,
          l10n.settingsPrivacyAccessRestart,
          l10n.settingsPrivacyAccessVibration,
          l10n.settingsPrivacyAccessCamera,
          l10n.settingsPrivacyAccessUnlock,
        ]),
        TextCard(l10n.settingsPrivacyDelete, [l10n.settingsPrivacyDeleteBody]),
        TextCard(l10n.settingsPrivacyLimits, [l10n.settingsPrivacyLimitsBody]),
        Hint(l10n.settingsPrivacyDate),
      ],
    );
  }
}
