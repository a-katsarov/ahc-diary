// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../data/db/open_database.dart';
import '../features/feedback/feedback_page.dart';
import '../features/quick_record/quick_record_pending.dart';
import '../widgets/widgets.dart';
import 'l10n.dart';
import 'theme/app_colors.dart';

/// Екраните, които работят и без отворена база: причината и обратната връзка.
/// Стоят на мястото на общите маршрути, затова имат свой `Navigator`.
class DatabaseErrorScreens extends StatefulWidget {
  const DatabaseErrorScreens({
    super.key,
    required this.problem,
    required this.onRetry,
    this.onStartNew,
  });

  final DatabaseProblem problem;
  final VoidCallback onRetry;

  /// Празен дневник на мястото на липсващия; с `true` после се внася архив.
  final Future<bool> Function({required bool importArchive})? onStartNew;

  @override
  State<DatabaseErrorScreens> createState() => _DatabaseErrorScreensState();
}

class _DatabaseErrorScreensState extends State<DatabaseErrorScreens>
    with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Бутонът „Назад“ на телефона; общият маршрутизатор тук не участва.
  @override
  Future<bool> didPopRoute() async =>
      await _navigator.currentState?.maybePop() ?? false;

  @override
  Widget build(BuildContext context) => Navigator(
    key: _navigator,
    pages: [
      MaterialPage<void>(
        child: DatabaseErrorPage(
          problem: widget.problem,
          onRetry: widget.onRetry,
          onStartNew: widget.onStartNew,
        ),
      ),
    ],
    onDidRemovePage: (_) {},
  );
}

/// Базата не се отвори. Нищо не се трие, а нов дневник се предлага само когато
/// файлът на стария го няма.
class DatabaseErrorPage extends StatelessWidget {
  const DatabaseErrorPage({
    super.key,
    required this.problem,
    required this.onRetry,
    this.onStartNew,
  });

  final DatabaseProblem problem;
  final VoidCallback onRetry;

  /// Празен дневник на мястото на липсващия; с `true` после се внася архив.
  final Future<bool> Function({required bool importArchive})? onStartNew;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final missing = problem == DatabaseProblem.missing;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: IconBadge(
                    Icons.lock_outline,
                    BadgeTone.crimson,
                    size: 64,
                  ),
                ),
                const SizedBox(height: 20),
                Semantics(
                  header: true,
                  child: WholeWordTitle(
                    missing
                        ? l10n.databaseMissingTitle
                        : l10n.databaseErrorTitle,
                    textAlign: TextAlign.center,
                    style: text.headlineSmall!,
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!missing) ...[
                        Text(l10n.databaseErrorKept, style: text.titleSmall),
                        const SizedBox(height: 12),
                      ],
                      Text(switch (problem) {
                        DatabaseProblem.keyMissing =>
                          l10n.databaseErrorKeyMissing,
                        DatabaseProblem.keyUnavailable =>
                          l10n.databaseErrorKeyUnavailable,
                        DatabaseProblem.cannotRead =>
                          l10n.databaseErrorCannotRead,
                        DatabaseProblem.noEncryption =>
                          l10n.databaseErrorNoEncryption,
                        DatabaseProblem.missing => l10n.databaseMissingBody,
                        DatabaseProblem.storageFull => l10n.databaseErrorFull,
                        DatabaseProblem.readFailed => l10n.databaseErrorRead,
                        DatabaseProblem.other => l10n.databaseErrorOther,
                      }, style: text.bodyLarge),
                      const SizedBox(height: 12),
                      Text(
                        missing
                            ? l10n.databaseMissingAdvice
                            : l10n.databaseErrorAdvice,
                        style: text.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const QuickRecordPending.databaseClosed(),
                PrimaryButton(label: l10n.commonRetry, onPressed: onRetry),
                if (missing)
                  if (onStartNew case final start?) ...[
                    SecondaryButton(
                      label: l10n.databaseMissingImport,
                      onPressed: () async {
                        if (!await start(importArchive: true) &&
                            context.mounted) {
                          showMessage(context, l10n.commonSaveError);
                        }
                      },
                    ),
                    SecondaryButton(
                      label: l10n.databaseMissingNew,
                      onPressed: () async {
                        final sure = await confirm(
                          context,
                          title: l10n.databaseMissingNewTitle,
                          body: l10n.databaseMissingNewBody,
                          confirmLabel: l10n.databaseMissingNew,
                        );
                        if (sure &&
                            !await start(importArchive: false) &&
                            context.mounted) {
                          showMessage(context, l10n.commonSaveError);
                        }
                      },
                    ),
                  ],
                SecondaryButton(
                  label: l10n.databaseErrorFeedback,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const FeedbackPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
