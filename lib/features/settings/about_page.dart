// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/l10n.dart';
import '../../widgets/widgets.dart';
import '../feedback/feedback_routes.dart';
import 'app_version.dart';
import 'settings_routes.dart';

/// Публичното хранилище. Приложението няма достъп до интернет: адресът се
/// отваря от браузъра на телефона, и то само при докосване.
const sourceCodeAddress = 'https://github.com/a-katsarov/ahc-diary';

/// `false`, ако на телефона няма браузър.
final browserOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  },
);

/// Какво е приложението, какво не е, кой го е направил и под какъв лиценз.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Редове, а не бутони: дългите думи не се събират в бутон при едър текст.
    final links = [
      (l10n.feedbackTitle, () => context.push(FeedbackRoutes.feedback)),
      (l10n.settingsPrivacy, () => context.push(SettingsRoutes.privacy)),
      (
        l10n.moreLicenses,
        () => showLicensePage(
          context: context,
          applicationName: l10n.appName,
          applicationVersion: appVersion,
          useRootNavigator: true,
        ),
      ),
    ];
    return AppPage(
      title: l10n.settingsAbout,
      children: [
        TextCard(l10n.appName, [
          l10n.settingsAboutVersion(appVersion),
          l10n.settingsAboutWhat,
        ]),
        TextCard(l10n.settingsAboutNotDevice, [
          l10n.settingsAboutNotDeviceBody,
          l10n.settingsAboutDoctor,
        ]),
        TextCard(l10n.settingsAboutData, [l10n.settingsAboutDataBody]),
        TextCard(l10n.settingsAboutQuestions, [
          l10n.settingsAboutQuestionsBody,
        ]),
        TextCard(l10n.settingsAboutAuthor, [
          l10n.settingsAboutAuthorName,
          l10n.settingsAboutLicense,
          l10n.settingsAboutWarranty,
        ]),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              for (final (index, (title, open)) in links.indexed)
                AppListRow(divider: index > 0, title: title, onTap: open),
              AppListRow(
                divider: true,
                title: l10n.settingsAboutSource,
                subtitle: l10n.settingsAboutSourceHint,
                trailing: const Icon(Icons.open_in_new),
                onTap: () => _openSource(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openSource(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    if (await ref.read(browserOpenerProvider)(Uri.parse(sourceCodeAddress))) {
      return;
    }
    if (!context.mounted) return;
    final copy = await confirm(
      context,
      title: l10n.settingsNoBrowserTitle,
      body: l10n.settingsNoBrowserBody(sourceCodeAddress),
      confirmLabel: l10n.settingsCopyAddress,
      cancelLabel: l10n.commonClose,
    );
    if (!copy) return;
    await Clipboard.setData(const ClipboardData(text: sourceCodeAddress));
    if (context.mounted) showMessage(context, l10n.feedbackAddressCopied);
  }
}

/// Карта с един или няколко абзаца.
class TextCard extends StatelessWidget {
  const TextCard(this.title, this.paragraphs, {super.key});

  final String title;
  final List<String> paragraphs;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardTitle(title),
        for (final (index, text) in paragraphs.indexed) ...[
          if (index > 0) const SizedBox(height: 10),
          Text(text),
        ],
      ],
    ),
  );
}
