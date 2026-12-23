// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/device/quick_record_queue.dart';
import '../../data/providers.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'quick_record_controller.dart';
import 'quick_record_routes.dart';

/// „14:20“ за днес, иначе и с деня.
String quickWhen(BuildContext context, WidgetRef ref, Moment at) {
  final time = context.formats.time(at.time);
  return at.day == ref.watch(todayProvider)
      ? time
      : context.l10n.quickRecordWhen(context.formats.dayMonth(at.day), time);
}

/// „1 бърз запис от 14:20 чака“: записан е на телефона, но не е влязъл в
/// базата. Без такъв не заема място.
class QuickRecordPending extends ConsumerWidget {
  const QuickRecordPending({super.key}) : _databaseClosed = false;

  /// За екрана за грешка: чете само папката, без база.
  const QuickRecordPending.databaseClosed({super.key}) : _databaseClosed = true;

  final bool _databaseClosed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<QuickAction> waiting = _databaseClosed
        ? ref.watch(unsavedQuickRecordsProvider).value ?? const []
        : ref.watch(quickRecordProvider.select((s) => s.failed));
    if (waiting.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final first = waiting.first.at;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            first == null
                ? l10n.quickRecordPendingUnknown(waiting.length)
                : l10n.quickRecordPendingTitle(
                    waiting.length,
                    quickWhen(context, ref, first),
                  ),
          ),
          Text(l10n.quickRecordPendingBody),
          if (!_databaseClosed) ...[
            const SizedBox(height: 12),
            SecondaryButton(
              label: l10n.commonRetry,
              onPressed: () => ref.read(quickRecordProvider.notifier).sync(),
            ),
          ],
        ],
      ),
    );
  }
}

/// „1 бърз запис чака отговор“: въпросът остава и след „Назад“.
class QuickRecordQuestions extends ConsumerWidget {
  const QuickRecordQuestions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(quickRecordProvider.select((s) => s.waiting));
    if (waiting.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final at = waiting.first.action.at;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.quickRecordQuestionsTitle(waiting.length)),
          if (at != null) ...[
            Text(
              l10n.quickRecordQuestionsBody(
                waiting.length,
                quickWhen(context, ref, at),
              ),
            ),
            const SizedBox(height: 12),
          ],
          SecondaryButton(
            label: l10n.quickRecordQuestionsOpen,
            onPressed: () => context.push(QuickRecordRoutes.lockScreen),
          ),
        ],
      ),
    );
  }
}
