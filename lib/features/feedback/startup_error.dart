// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../data/device/crash_log.dart';
import '../../data/settings.dart';
import '../../widgets/widgets.dart';
import 'feedback_config.dart';
import 'feedback_letter.dart';

/// Отваря приложението с [open]. Ако то не успее, вместо празен екран показва
/// [StartupErrorApp]. Нищо не се трие и не се поправя само.
Future<void> openOrExplain({
  required CrashLog log,
  required Future<Widget> Function() open,
  void Function(Widget app) run = runApp,
}) async {
  try {
    run(await open());
  } on Object catch (error, stack) {
    log.record(error, stack);
    run(
      StartupErrorApp(
        key: UniqueKey(),
        log: log,
        onRetry: () => openOrExplain(log: log, open: open, run: run),
      ),
    );
    return;
  }
  WidgetsBinding.instance.addPostFrameCallback((_) => log.started());
}

/// Без настройки и без база: езикът и темата са тези на телефона.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.log, required this.onRetry});

  final CrashLog log;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    onGenerateTitle: (context) => context.l10n.appTaskName,
    theme: buildAppTheme(Brightness.light),
    darkTheme: buildAppTheme(Brightness.dark),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    // Непознат език значи английски, а не първия по азбучен ред.
    localeListResolutionCallback: (locales, _) =>
        Locale(AppLanguage.of(locales ?? const []).code),
    home: _StartupErrorPage(log: log, onRetry: onRetry),
  );
}

class _StartupErrorPage extends StatelessWidget {
  const _StartupErrorPage({required this.log, required this.onRetry});

  final CrashLog log;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: IconBadge(
                    Icons.error_outline,
                    BadgeTone.crimson,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.feedbackStartupTitle,
                    textAlign: TextAlign.center,
                    // Дългата дума да се събира и при 200 %.
                    style: isLargeText(context)
                        ? text.titleMedium
                        : text.headlineSmall,
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.feedbackStartupKept, style: text.titleSmall),
                      const SizedBox(height: 12),
                      Text(
                        feedbackAddress.isEmpty
                            ? l10n.feedbackStartupAdvice
                            : l10n.feedbackStartupAdviceAddress(
                                feedbackAddress,
                              ),
                        style: text.bodyLarge,
                      ),
                    ],
                  ),
                ),
                PrimaryButton(label: l10n.commonRetry, onPressed: onRetry),
                SecondaryButton(
                  label: l10n.feedbackCopyDetails,
                  onPressed: () => _copy(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _copy(BuildContext context) async {
    final l10n = context.l10n;
    final letter = FeedbackLetter(
      l10n,
      draft: const FeedbackDraft(),
      facts: log.facts,
      reports: log.reports,
    );
    await Clipboard.setData(ClipboardData(text: letter.body));
    if (context.mounted) showMessage(context, l10n.feedbackCopied);
  }
}
