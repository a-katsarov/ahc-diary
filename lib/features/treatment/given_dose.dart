// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/repositories/record_repository.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../details/observation_text.dart' show ObservationText;
import 'plan_text.dart';
import 'stored_text.dart';

// Даденото се чете от самата отметка (`intake.dose`, `aid.dose`): промяна или
// поправка на плана не го сменя. Планът се ползва само за стара отметка без
// записана доза.

/// Какво е дадено с [intake].
GivenDose intakeDoseOn(
  Intake intake,
  PlanItem item,
  Iterable<PlanChange> changes,
) => intake.dose.isEmpty
    ? GivenDose.of(planItemOn(item, changes, intake.day), intake.plannedTime)
    : intake.dose;

/// Каква е била дозата по плана при тази помощ. Реално даденото е в
/// `actualAmount`.
GivenDose aidDoseOn(
  AidGiven given,
  PlanItem? item,
  Iterable<PlanChange> changes,
) => given.dose.isEmpty && item != null
    ? GivenDose.of(planItemOn(item, changes, given.start.day), null)
    : given.dose;

bool isSameDose(GivenDose a, GivenDose b) =>
    a.amount == b.amount &&
    a.unit == b.unit &&
    a.concentration == b.concentration &&
    a.flow == b.flow &&
    a.minutes == b.minutes &&
    a.dropsPerMl == b.dropsPerMl;

/// Дали [recorded] е записано със същата доза като [plan]. Липсващи капки в 1 ml
/// значат „не е записано“, а не „различно“.
bool isRecordedWith(GivenDose recorded, GivenDose plan) =>
    isSameDose(recorded, plan) ||
    (recorded.dropsPerMl == null && isSameDose(recorded, _noDrops(plan)));

GivenDose _noDrops(GivenDose dose) => GivenDose(
  amount: dose.amount,
  unit: dose.unit,
  concentration: dose.concentration,
  flow: dose.flow,
  minutes: dose.minutes,
);

/// Новата доза [now] за запис [recorded] с въведено количество [actual]; `null`,
/// ако не е бил със старата [old] или промяната не го засяга.
///
/// Въведеното количество е точно, затова при него тежи само какво има в него:
/// концентрацията, а когато е в капки, и колко от тях са 1 ml.
GivenDose? correctedDose({
  required GivenDose recorded,
  required GivenDose old,
  required GivenDose now,
  required String? actual,
}) {
  if (!isRecordedWith(recorded, old) || isSameDose(now, old)) return null;
  if (actual != null &&
      now.concentration == old.concentration &&
      !(now.dropsPerMl != old.dropsPerMl && _isInDrops(actual, old.unit))) {
    return null;
  }
  // Родителят вече е оставил капките незаписани: друга поправка не ги дописва.
  final leftOut = recorded.dropsPerMl == null && old.dropsPerMl != null;
  return leftOut && now.dropsPerMl == old.dropsPerMl ? _noDrops(now) : now;
}

/// Числото отпред, с интервал след него или без: „1 капка“, „1-2капки“.
final _numberFirst = RegExp(r'^[\d.,½¼¾+–\-\s]*');

/// Без своя мярка важи тази от плана.
bool _isInDrops(String amount, DoseUnit? planned) =>
    switch (unitIn(amount.replaceFirst(_numberFirst, ''))) {
      final unit? => unit == DoseUnit.drops,
      null => planned == DoseUnit.drops && splitAmount(amount).unit == null,
    };

/// Попълнени са само капките в 1 ml, които досега не са били записани.
bool isDropsFilled(PlanItem was, PlanItem now) {
  final old = GivenDose.of(was), fresh = GivenDose.of(now);
  return old.dropsPerMl == null &&
      fresh.dropsPerMl != null &&
      isSameDose(old, _noDrops(fresh)) &&
      now.times.every((time) => was.amountAt(time) == now.amountAt(time));
}

/// Чия е отметката: името, а без него кой телефон.
String markOwner(AppLocalizations l10n, RecordStamp stamp, DiaryRecord mark) {
  final author = mark.author?.trim() ?? '';
  if (author.isNotEmpty) return author;
  return stamp.signs(mark) ? l10n.treatmentThisPhone : l10n.treatmentOtherPhone;
}

extension GivenDoseTexts on AppLocalizations {
  /// „5 ml (1 mg/ml)“ за продукт, какъвто е по плана.
  String? doseWithStrength(PlanItem item) => switch (planDose(item)) {
    final dose? => [
      dose,
      if (contentOf(item) case final content?) '($content)',
    ].join(' '),
    null => item.concentration,
  };

  /// „1 mg/ml, 20 капки в 1 ml“: какво има в количеството; `null`, ако не е
  /// въведено.
  String? contentOf(PlanItem item) {
    final parts = [
      ?item.concentration,
      if (item.unit == DoseUnit.drops) ?dropsText(item.dropsPerMl),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// „20 капки в 1 ml“.
  String? dropsText(double? dropsPerMl) =>
      dropsPerMl == null ? null : detailsDropsIn(measureNumber(dropsPerMl));

  /// „5 mg“ на езика на екрана, без концентрацията; `null` без количество.
  /// При мярка капки: „20 капки (20 капки в 1 ml)“.
  String? doseText(GivenDose dose) {
    final parts = [
      if (dose.amount case final amount?)
        dose.unit == null ? amount : '$amount ${doseUnit(dose.unit!)}',
      if (dose.flow case final flow?) treatmentFlowValue(flow),
      if (dose.minutes case final minutes?) treatmentMinutesValue(minutes),
    ];
    if (parts.isEmpty) return null;
    final text = amountText(parts.join(', '));
    final drops = dose.unit == DoseUnit.drops
        ? dropsText(dose.dropsPerMl)
        : null;
    return drops == null ? text : '$text ($drops)';
  }
}
