// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../details/ready_answers.dart';
import 'plan_text.dart';

/// Поредни дни, в които продуктът е бил един и същ. [item] е с полетата от
/// тогава: концентрацията сменя смисъла на „1 ml“, затова не се взима днешната.
typedef PlanPeriod = ({List<Day> days, PlanItem item, PlanVersion plan});

/// Как е давано [item] през [days]: нов отрязък при всяка смяна на доза, мярка,
/// концентрация, начин, форма, часове или дни. Дните, в които не се е давало,
/// не влизат.
List<PlanPeriod> planPeriods(
  AppLocalizations l10n,
  PlanItem item,
  Iterable<PlanChange> changes,
  Iterable<Day> days,
) {
  final turns = {
    for (final change in changes)
      if (!change.isDeleted && change.planItemId == item.id) change.changedOn,
  };
  final periods = <PlanPeriod>[];
  for (final day in days) {
    if (!item.isActiveOn(day)) continue;
    final last = periods.lastOrNull;
    final follows = last != null && last.days.last.addDays(1) == day;
    if (follows && !turns.contains(day)) {
      last.days.add(day);
      continue;
    }
    final then = planItemOn(item, changes, day);
    if (follows && _sameDosing(l10n, last.item, then)) {
      last.days.add(day);
    } else {
      periods.add((
        days: [day],
        item: then,
        plan: planOn(l10n, item, changes, day),
      ));
    }
  }
  return periods;
}

bool _sameDosing(AppLocalizations l10n, PlanItem a, PlanItem b) =>
    l10n.draftSchedule(draftOf(a)) == l10n.draftSchedule(draftOf(b)) &&
    a.unit == b.unit &&
    a.concentration == b.concentration &&
    a.route == b.route &&
    // Двамата родители може да са я избрали на различен език.
    ReadyAnswers.form.translated(l10n, a.form) ==
        ReadyAnswers.form.translated(l10n, b.form) &&
    (a.dropsPerMl == b.dropsPerMl || a.unit != DoseUnit.drops);

/// От кой ден се броят приемите: от началото на продукта, а когато то не е
/// посочено, от първата отметка за него. `null` значи, че няма откъде.
Day? countedFrom(PlanItem item, Iterable<Intake> intakes) {
  if (item.startedOn case final started?) return started;
  Day? first;
  for (final intake in intakes) {
    if (intake.isDeleted || intake.planItemId != item.id) continue;
    if (first == null || intake.day < first) first = intake.day;
  }
  return first;
}

/// Правило 9 за продукт от плана: колко приема са се дължали по тогавашния
/// режим и какво е отбелязано за тях.
DoseCounts planDoses(
  AppLocalizations l10n,
  PlanItem item, {
  required Iterable<PlanChange> changes,
  required Iterable<Intake> intakes,
  required List<Day> days,
}) {
  final from = countedFrom(item, intakes);
  final counted = [
    for (final day in days)
      if (from != null && day >= from) day,
  ];
  final plans = {
    for (final period in planPeriods(l10n, item, changes, counted))
      for (final day in period.days) day: period.plan,
  };
  return countDoses(
    intakes,
    item.id,
    days,
    dueAt: (day) => switch (plans[day]) {
      final plan? when plan.isDueOn(day) =>
        plan.times.isEmpty ? const [null] : plan.times,
      _ => const [],
    },
  );
}

/// „08:00 2 ml, 20:00 3 ml, пн чт“ на езика на приложението.
String planVersionText(AppLocalizations l10n, PlanVersion plan) =>
    l10n.versionText(plan);

/// „дадени 60, пропуснати 4, без запис 20 от 84 дължими“; `null`, ако няма
/// нито един отбелязан прием.
String? dosesText(AppLocalizations l10n, DoseCounts doses) =>
    doses.due == doses.unmarked && doses.offPlan == 0
    ? null
    : [
        l10n.reportsDoses(doses.given, doses.missed, doses.unmarked, doses.due),
        if (doses.other > 0) l10n.reportsDosesOther(doses.other),
        if (doses.offPlan > 0) l10n.reportsDosesOffPlan(doses.offPlan),
        if (doses.differing > 0) l10n.reportsDosesDiffer(doses.differing),
      ].join('; ');
