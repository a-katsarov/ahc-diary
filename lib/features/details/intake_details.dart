// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../treatment/form_fields.dart';
import 'detail.dart';
import 'quick_text.dart';
import 'ready_answers.dart';

/// Защо е пропуснат приемът и кой е дал дозата, преди да е записано.
class IntakeDetailsDraft {
  /// [own] е своят запис за приема: отговорът на другия родител не се
  /// преписва като свой.
  IntakeDetailsDraft(Intake? own, AppLocalizations l10n)
    : _own = own,
      _reason = TextEditingController(
        text: ReadyAnswers.missedReason.translated(l10n, own?.missedReason),
      ),
      _giver = TextEditingController(text: own?.givenBy) {
    _firstReason = _reason.text;
  }

  final Intake? _own;
  late final String _firstReason;

  final TextEditingController _reason;
  final TextEditingController _giver;

  void dispose() {
    _reason.dispose();
    _giver.dispose();
  }

  /// Причина има само приемът, който не е даден или не е даден цял.
  String? missedReasonFor(IntakeStatus? status) => !_hasReason(status)
      ? null
      : _reason.text == _firstReason
      ? _own?.missedReason
      : textOrNull(_reason);

  String? givenByFor(IntakeStatus? status) =>
      _hasGiver(status) ? textOrNull(_giver) : null;
}

bool _hasReason(IntakeStatus? status) =>
    status == IntakeStatus.missed || status == IntakeStatus.partly;

bool _hasGiver(IntakeStatus? status) =>
    status != null &&
    status != IntakeStatus.missed &&
    status != IntakeStatus.unknown;

/// Дали в [other] има причина или даващ, които в [shown] липсват или са
/// различни. За броенето е без значение: показват се и двата отговора.
bool addsIntakeDetails(Intake shown, Intake other) {
  bool differs(String? a, String? b) =>
      b != null && b.trim().isNotEmpty && b.trim() != a?.trim();
  return differs(shown.missedReason, other.missedReason) ||
      differs(shown.givenBy, other.givenBy);
}

extension IntakeDetailsText on AppLocalizations {
  /// „свърши, даде Баба“ за реда на приема; `null` без двете.
  String? intakeDetails(Intake intake) {
    final reason = ReadyAnswers.missedReason
        .translated(this, intake.missedReason)
        ?.trim();
    final giver = intake.givenBy?.trim() ?? '';
    final parts = [
      if (reason != null && reason.isNotEmpty) reason,
      if (giver.isNotEmpty) detailsGivenByShort(giver),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }
}

/// Полетата в листа за един прием. Вижда се включеното за детето и това,
/// което вече е записано.
class IntakeDetailsFields extends ConsumerWidget {
  const IntakeDetailsFields({
    super.key,
    required this.child,
    required this.draft,
    required this.status,
    required this.onChanged,
    this.others = const [],
  });

  final Child child;

  /// Отметките на другия родител с името му: четат се, не се преписват.
  final List<({String who, Intake intake})> others;
  final IntakeDetailsDraft draft;
  final IntakeStatus? status;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final showReason =
        _hasReason(status) &&
        (child.shows(Detail.missedReason) || textOrNull(draft._reason) != null);
    final showGiver =
        _hasGiver(status) &&
        (child.shows(Detail.givenBy) || textOrNull(draft._giver) != null);
    // Имената, които вече са писани за това дете, последното първо.
    final names = {
      if (showGiver)
        for (final intake
            in (ref.watch(intakesProvider(child.id)).value ?? const <Intake>[])
                .toList()
                .reversed)
          if (intake.givenBy?.trim() case final name? when name.isNotEmpty)
            name,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showReason)
          QuickTextField(
            label: l10n.detailsMissedReason,
            controller: draft._reason,
            answers: ReadyAnswers.missedReason,
            onChanged: onChanged,
          ),
        ..._othersOf(
          l10n,
          l10n.detailsMissedReason,
          textOrNull(draft._reason),
          (intake) =>
              ReadyAnswers.missedReason.translated(l10n, intake.missedReason),
          hasField: showReason,
        ),
        if (showGiver)
          QuickTextField(
            label: l10n.detailsGivenBy,
            controller: draft._giver,
            names: names.take(4).toList(),
            maxLength: 60,
            onChanged: onChanged,
          ),
        ..._othersOf(
          l10n,
          l10n.detailsGivenBy,
          textOrNull(draft._giver),
          (intake) => intake.givenBy,
          hasField: showGiver,
        ),
      ],
    );
  }

  /// „Татко: свърши“ под полето, а без него с надписа му.
  List<Widget> _othersOf(
    AppLocalizations l10n,
    String label,
    String? own,
    String? Function(Intake) read, {
    required bool hasField,
  }) => [
    for (final (:who, :intake) in others)
      if (read(intake)?.trim() case final value?
          when value.isNotEmpty && value != own)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Hint(
            hasField
                ? l10n.dayStatusWho(who, value)
                : l10n.detailsLine(label, '$value ($who)'),
          ),
        ),
  ];
}
