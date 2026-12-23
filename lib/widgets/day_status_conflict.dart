// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../app/l10n.dart';
import '../app/labels.dart';
import '../data/providers.dart';
import '../domain/enums.dart';
import '../domain/models.dart';
import '../domain/rules/day_data.dart';
import '../domain/time.dart';
import 'app_card.dart';
import 'buttons.dart';
import 'feedback.dart';

/// Кой какво е отговорил за пристъпите през деня, когато двамата родители са
/// отговорили различно, и изборът кое да остане. Иначе не заема място.
/// Слага се под избора на статус в дневния запис.
class DayStatusConflict extends ConsumerWidget {
  const DayStatusConflict({
    super.key,
    required this.childId,
    required this.day,
  });

  final String childId;
  final Day day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(dayEntriesProvider(childId)).value ?? const [];
    final answers = statusAnswers(entries.where((e) => e.day == day));
    final choices = {for (final a in answers) a.episodeStatus!};
    if (choices.length < 2) return const SizedBox.shrink();
    final l10n = context.l10n;
    final decided = decidedStatus(answers);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(l10n.dayStatusDiffers),
            for (final answer in answers)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  l10n.dayStatusWho(
                    _who(l10n, ref, answer),
                    l10n.episodeDayStatus(answer.episodeStatus!),
                  ),
                  style: text.bodyLarge,
                ),
              ),
            const SizedBox(height: 6),
            Hint(
              decided == null
                  ? l10n.dayStatusChoose
                  : l10n.dayStatusDecided(l10n.episodeDayStatus(decided)),
            ),
            const SizedBox(height: 12),
            for (final choice in EpisodeDayStatus.values)
              if (choices.contains(choice) && choice != decided)
                SecondaryButton(
                  label: l10n.dayStatusKeep(l10n.episodeDayStatus(choice)),
                  onPressed: () => unawaited(_decide(context, ref, choice)),
                ),
          ],
        ),
      ),
    );
  }

  String _who(AppLocalizations l10n, WidgetRef ref, DayEntry answer) {
    if (ref.watch(recordStampProvider).signs(answer)) return l10n.dayStatusYou;
    final author = answer.author?.trim() ?? '';
    return author.isEmpty ? l10n.dayStatusOther : author;
  }

  Future<void> _decide(
    BuildContext context,
    WidgetRef ref,
    EpisodeDayStatus choice,
  ) async {
    try {
      await ref
          .read(dayEntriesRepositoryProvider)
          .decideStatus(childId, day, choice);
    } on Object {
      if (context.mounted) showMessage(context, context.l10n.commonSaveError);
    }
  }
}
