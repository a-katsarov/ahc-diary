// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/day_data.dart';
import '../../domain/time.dart';
import '../db/database.dart';
import 'record_repository.dart';

/// Количествата по часове не съвпадат с часовете на приема.
class PlanTimesMismatchException implements Exception {
  const PlanTimesMismatchException();

  @override
  String toString() => 'PlanTimesMismatchException';
}

class PlanItemsRepository
    extends ChildRecordRepository<$PlanItemsTable, PlanItem> {
  PlanItemsRepository(super.db, super.stamp);

  @override
  TableInfo<$PlanItemsTable, PlanItem> get table => db.planItems;

  @override
  get order => [
    (t) => OrderingTerm(expression: t.createdAt),
    (t) => OrderingTerm(expression: t.id),
  ];

  /// Ако има `amountsByTime`, часовете в него трябва да са точно `times`:
  /// иначе [PlanTimesMismatchException] и нищо не се записва.
  @override
  Future<String> add(Insertable<PlanItem> values) => db.transaction(() async {
    final id = await super.add(values);
    await _checkTimes(id);
    return id;
  });

  @override
  Future<void> patch(String id, Insertable<PlanItem> values) =>
      db.transaction(() async {
        await super.patch(id, values);
        await _checkTimes(id);
      });

  Future<void> _checkTimes(String id) async {
    final item = (await byId(id))!;
    final byTime = item.amountsByTime?.keys.toSet();
    if (byTime == null) return;
    final times = item.times.toSet();
    if (byTime.length != times.length || !byTime.containsAll(times)) {
      throw const PlanTimesMismatchException();
    }
  }

  /// Променя продукта и записва промяната в историята, или нито едното.
  Future<void> change(
    PlanItem item,
    PlanItemsCompanion values, {
    required PlanChangeType type,
    required Day changedOn,
    String? before,
    String? after,
    String? reason,
  }) => db.transaction(() async {
    await patch(item.id, values);
    await PlanChangesRepository(db, stamp).add(
      PlanChangesCompanion(
        childId: Value(item.childId),
        planItemId: Value(item.id),
        changedOn: Value(changedOn),
        type: Value(type),
        before: Value(before),
        after: Value(after),
        reason: Value(reason),
      ),
    );
  });
}

class PlanChangesRepository
    extends ChildRecordRepository<$PlanChangesTable, PlanChange> {
  PlanChangesRepository(super.db, super.stamp);

  @override
  TableInfo<$PlanChangesTable, PlanChange> get table => db.planChanges;

  @override
  get order => [
    (t) => OrderingTerm(expression: t.changedOn),
    (t) => OrderingTerm(expression: t.id),
  ];
}

class IntakesRepository extends ChildRecordRepository<$IntakesTable, Intake> {
  IntakesRepository(super.db, super.stamp);

  @override
  TableInfo<$IntakesTable, Intake> get table => db.intakes;

  @override
  get order => [
    (t) => OrderingTerm(expression: t.day),
    (t) => OrderingTerm(expression: t.plannedTime),
    (t) => OrderingTerm(expression: t.id),
  ];

  Stream<List<Intake>> watchDay(String childId, Day day) => live(
    (t) => t.childId.equals(childId) & t.day.equalsValue(day),
    order: order,
  ).watch();

  /// Отбелязва приема в [plannedTime]. `null` за [status] маха отметката:
  /// остава „няма запис“, а не „пропуснато“.
  Future<void> mark(
    PlanItem item,
    Day day,
    ClockTime? plannedTime,
    IntakeStatus? status, {
    Moment? takenAt,
    String? actualAmount,
    String? missedReason,
    String? givenBy,
  }) => db.transaction(() async {
    final same =
        columns.planItemId.equals(item.id) &
        columns.day.equalsValue(day) &
        (plannedTime == null
            ? columns.plannedTime.isNull()
            : columns.plannedTime.equalsValue(plannedTime));
    if (status == null) return removeOwnWhere(same);
    final values = IntakesCompanion(
      status: Value(status),
      takenAt: Value(takenAt?.utc),
      takenAtOffset: Value(takenAt?.offsetMinutes),
      actualAmount: Value(actualAmount),
      missedReason: Value(missedReason),
      givenBy: Value(givenBy),
    );
    // Отметката на другия родител си остава негова; брои се последната.
    final current = latestRecord(
      (await live((_) => same).get()).where(stamp.signs),
    );
    final dose = GivenDose.of(item, plannedTime);
    final withDose = values.copyWith(
      doseAmount: Value(dose.amount),
      doseUnit: Value(dose.unit),
      doseConcentration: Value(dose.concentration),
      doseFlow: Value(dose.flow),
      doseMinutes: Value(dose.minutes),
      doseDropsPerMl: Value(dose.dropsPerMl),
    );
    // Смяна на отговора не сменя вече дадената доза. При „пропуснато“ и „не
    // знам“ няма дадена: сега се взима тази от плана за деня.
    if (current != null) {
      final wasGiven =
          current.status != IntakeStatus.missed &&
          current.status != IntakeStatus.unknown;
      return patch(
        current.id,
        wasGiven && !current.dose.isEmpty ? values : withDose,
      );
    }
    await add(
      withDose.copyWith(
        childId: Value(item.childId),
        planItemId: Value(item.id),
        day: Value(day),
        plannedTime: Value(plannedTime),
      ),
    );
  });
}
