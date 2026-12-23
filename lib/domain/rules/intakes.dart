// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../enums.dart';
import '../models.dart';
import '../time.dart';
import 'day_data.dart';

/// Един прием след сливане: двамата родители може да са го отбелязали
/// поотделно, но е даден веднъж. Важи последният по време запис.
typedef IntakeMark = ({
  Intake intake,

  /// Има повече от един запис за същия прием.
  bool byTwo,

  /// Записите казват различно.
  bool differs,

  /// Отговорът е един и същ, но дозата, реалното количество или реалният час
  /// са различни. За броенето е без значение; показват се и двата записа.
  bool detailsDiffer,
});

/// По един за всеки (продукт, ден, час). Единственото място, където се избира
/// между два записа за един прием. [amountKey] прави еднакви количествата,
/// записани на различен език; без него се сравняват дословно.
List<IntakeMark> intakeMarks(
  Iterable<Intake> intakes, {
  String Function(String stored)? amountKey,
}) {
  final slots = <(String, Day, ClockTime?), List<Intake>>{};
  for (final intake in intakes) {
    if (intake.isDeleted) continue;
    (slots[(intake.planItemId, intake.day, intake.plannedTime)] ??= []).add(
      intake,
    );
  }
  return [
    for (final records in slots.values)
      (
        intake: _shown(records, amountKey),
        byTwo: records.length > 1,
        differs: {for (final record in records) record.status}.length > 1,
        detailsDiffer:
            {for (final record in records) record.status}.length == 1 &&
            _detailsDiffer(records, amountKey),
      ),
  ];
}

/// Последният запис. Ако той е без реален час, а другият със същия отговор го
/// е записал, важи другият: известният час не се крие.
Intake _shown(List<Intake> records, String Function(String stored)? amountKey) {
  final latest = latestRecord(records)!;
  if (latest.takenAt != null ||
      _detailsDiffer(records, amountKey) ||
      records.any((record) => record.status != latest.status)) {
    return latest;
  }
  return latestRecord(records.where((record) => record.takenAt != null)) ??
      latest;
}

bool _detailsDiffer(
  List<Intake> records,
  String Function(String stored)? amountKey,
) {
  // Когато не е дадено, няма доза, която да е различна.
  if (records.every((record) => record.status == IntakeStatus.missed)) {
    return false;
  }
  bool several(Iterable<Object?> values) => values.toSet().length > 1;
  String? key(String? amount) =>
      amount == null ? null : amountKey?.call(amount) ?? amount;
  return several(records.map((record) => key(record.actualAmount))) ||
      // Липсващ час или доза е незаписано, а не различно.
      several(records.map((record) => record.takenAt).nonNulls) ||
      several([
        for (final record in records)
          if (!record.dose.isEmpty)
            (
              key(record.doseAmount),
              record.doseUnit,
              record.doseConcentration,
              record.doseFlow,
              record.doseMinutes,
            ),
      ]) ||
      several(records.map((record) => record.doseDropsPerMl).nonNulls);
}

/// Правило 9: броят се приеми, а не дни. [due] са дължимите по плана; всеки е
/// или [given], или [missed], или [other], или [unmarked]. Без отметка не е
/// пропуснат.
typedef DoseCounts = ({
  int due,
  int given,
  int missed,

  /// Частично, повърнато или „не знам“.
  int other,
  int unmarked,

  /// Отбелязани в час или ден, в който по плана не се дължи.
  int offPlan,

  /// Приеми, за които двамата родители са отбелязали различно.
  int differing,
});

/// „Дадено“ и „по-късно“ (дадено в друг час) се броят за приети.
bool countsAsTaken(IntakeStatus status) =>
    status == IntakeStatus.given || status == IntakeStatus.later;

/// Приемите на [planItemId] през [days]. [dueAt] дава часовете, в които
/// продуктът се е дължал в деня по тогавашния план; `null` е „през деня“.
DoseCounts countDoses(
  Iterable<Intake> intakes,
  String planItemId,
  Iterable<Day> days, {
  required Iterable<ClockTime?> Function(Day day) dueAt,
}) {
  final wanted = days.toSet();
  final marks = {
    for (final mark in intakeMarks(
      intakes.where(
        (i) => i.planItemId == planItemId && wanted.contains(i.day),
      ),
    ))
      (mark.intake.day, mark.intake.plannedTime): mark,
  };
  var due = 0, given = 0, missed = 0, other = 0, unmarked = 0;
  final differing = marks.values.where((mark) => mark.differs).length;
  for (final day in wanted) {
    for (final time in dueAt(day).toSet()) {
      due++;
      final mark = marks.remove((day, time));
      if (mark == null) {
        unmarked++;
      } else if (countsAsTaken(mark.intake.status)) {
        given++;
      } else if (mark.intake.status == IntakeStatus.missed) {
        missed++;
      } else {
        other++;
      }
    }
  }
  return (
    due: due,
    given: given,
    missed: missed,
    other: other,
    unmarked: unmarked,
    offPlan: marks.length,
    differing: differing,
  );
}

/// Дните с поне един пропуснат прием и знаменателят им: дните, в които
/// изобщо е отбелязан прием.
({int missed, int marked}) countMissedDays(
  Iterable<Intake> intakes,
  Iterable<Day> days,
) {
  final wanted = days.toSet();
  final marks = intakeMarks(intakes.where((i) => wanted.contains(i.day)));
  return (
    missed: {
      for (final mark in marks)
        if (mark.intake.status == IntakeStatus.missed) mark.intake.day,
    }.length,
    marked: {for (final mark in marks) mark.intake.day}.length,
  );
}
