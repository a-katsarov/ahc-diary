// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import 'given_dose.dart';
import 'plan_text.dart';

/// Един прием за деня: по плана или вече отбелязан.
class IntakeSlot {
  const IntakeSlot({
    required this.item,
    required this.time,
    required this.dose,
    required this.planDose,
    required this.intake,
    this.marks = const [],
    this.differs = false,
    this.detailsDiffer = false,
    this.number = 1,
    this.total = 1,
  });

  final PlanItem item;

  /// `null` значи „през деня“.
  final ClockTime? time;

  /// Даденото по самата отметка; без отметка е [planDose].
  final String? dose;

  /// Количеството по плана, който е важал в този ден.
  final String? planDose;

  /// `null` значи „няма запис“. Не е пропуснат прием.
  final Intake? intake;

  /// Всички записи за приема. След сливане са два, ако и двамата родители са
  /// го отбелязали; даден е веднъж.
  final List<Intake> marks;

  /// Двамата са отбелязали различно.
  final bool differs;

  /// Един и същ отговор с различна доза, количество или час.
  final bool detailsDiffer;

  /// Кой поред е приемът от [total] за деня; извън плана са 1 от 1.
  final int number;
  final int total;
}

/// Приемите за [day]: дължимите по плана, който е важал тогава, и всичко
/// отбелязано, дори часът или денят вече да не е в плана.
List<IntakeSlot> intakeSlots(
  AppLocalizations l10n, {
  required Iterable<PlanItem> items,
  required Iterable<PlanChange> changes,
  required Iterable<Intake> intakes,
  required Day day,
}) {
  final slots = <IntakeSlot>[];
  for (final item in items) {
    if (item.isDeleted || item.role != PlanRole.ongoing) continue;
    final marked = [
      for (final intake in intakes)
        if (!intake.isDeleted &&
            intake.planItemId == item.id &&
            intake.day == day)
          intake,
    ];
    // Мярката и концентрацията са от същия ден като дозата.
    final then = planItemOn(item, changes, day);
    final plan = planOn(l10n, item, changes, day);
    final times = <ClockTime?>{
      if (item.isActiveOn(day) && plan.isDueOn(day))
        ...(plan.times.isEmpty ? [null] : plan.times),
      for (final intake in marked) intake.plannedTime,
    };
    final byTime = {
      for (final mark in intakeMarks(marked, amountKey: amountKey))
        mark.intake.plannedTime: mark,
    };
    for (final time in times) {
      final mark = byTime[time];
      final position = time == null ? -1 : plan.times.indexOf(time);
      final planDose = l10n.doseText(GivenDose.of(then, time));
      slots.add(
        IntakeSlot(
          item: then,
          time: time,
          dose: mark == null
              ? planDose
              : l10n.doseText(intakeDoseOn(mark.intake, item, changes)),
          planDose: planDose,
          number: position < 0 ? 1 : position + 1,
          total: position < 0 ? 1 : plan.times.length,
          intake: mark?.intake,
          marks: [
            for (final intake in marked)
              if (intake.plannedTime == time) intake,
          ],
          differs: mark?.differs ?? false,
          detailsDiffer: mark?.detailsDiffer ?? false,
        ),
      );
    }
  }
  // Подредбата по час е устойчива: в един час остава редът от плана.
  final order = {for (final (index, slot) in slots.indexed) slot: index};
  int minutes(IntakeSlot slot) => slot.time?.minutesOfDay ?? 24 * 60;
  return slots..sort((a, b) {
    final byTime = minutes(a).compareTo(minutes(b));
    return byTime != 0 ? byTime : order[a]!.compareTo(order[b]!);
  });
}
