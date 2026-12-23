// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/app_lock.dart';
import '../../data/device/crash_log.dart';
import '../../widgets/widgets.dart';
import 'feedback_letter.dart';
import 'feedback_providers.dart';
import 'feedback_routes.dart';

/// На „Днес“: приложението е спряло или екран не се е показал. Веднъж за всяко.
class CrashCard extends ConsumerWidget {
  const CrashCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      // Под заключването картата не се вижда и не се брои за показана.
      ref.watch(crashOfferProvider).isNotEmpty &&
          ref.watch(appLockProvider).isOpen
      ? const _Offer()
      : const SizedBox.shrink();
}

class _Offer extends ConsumerStatefulWidget {
  const _Offer();

  @override
  ConsumerState<_Offer> createState() => _OfferState();
}

class _OfferState extends ConsumerState<_Offer> {
  @override
  void initState() {
    super.initState();
    ref.read(crashLogProvider).markOffered();
  }

  void _review() {
    ref
        .read(feedbackDraftProvider.notifier)
        .change(
          (draft) => draft.copyWith(
            kind: FeedbackKind.bug,
            technical: true,
            preview: true,
          ),
        );
    ref.read(crashOfferProvider.notifier).close();
    context.push(FeedbackRoutes.feedback);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = whatHappened(l10n, ref.watch(crashOfferProvider));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // При едър текст думите не се събират до иконата.
          if (isLargeText(context))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            )
          else
            CardTitle(title, icon: Icons.info_outline, tone: BadgeTone.slate),
          Text(
            [
              if (ref.watch(recordsAreSafeProvider)) l10n.feedbackRecordsSafe,
              l10n.feedbackDetailsLocal,
              l10n.feedbackReviewQuestion,
            ].join(' '),
          ),
          const SizedBox(height: 12),
          SecondaryButton(label: l10n.feedbackReview, onPressed: _review),
          SecondaryButton(
            label: l10n.feedbackDecline,
            onPressed: ref.read(crashOfferProvider.notifier).decline,
          ),
        ],
      ),
    );
  }
}
