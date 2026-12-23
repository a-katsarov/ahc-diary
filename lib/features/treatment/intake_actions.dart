// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/plan_repository.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import 'intake_slots.dart';
import 'plan_actions.dart' show Undo;

final intakeActionsProvider = Provider(
  (ref) => IntakeActions(
    ref.watch(databaseProvider),
    ref.watch(intakesRepositoryProvider),
  ),
);

/// Часът на приема още не е дошъл.
bool isIntakeAhead(WidgetRef ref, Day day, ClockTime? time) =>
    time != null &&
    ref
        .read(dayZoneProvider)
        .momentOf(day, time)
        .utc
        .isAfter(ref.read(clockProvider)().toUtc());

/// Отбелязване на приеми. Всяко действие връща „Отмени“, което възстановява
/// точно записите отпреди, и когато са два за един прием.
class IntakeActions {
  IntakeActions(this._db, this._intakes);

  final AppDatabase _db;
  final IntakesRepository _intakes;

  /// Прякото отбелязване от картата: само приемите от [slots], за които и сега
  /// няма запис. Гледа се в самата транзакция, защото екранът може да изостава:
  /// второ докосване или отговор от известието не бива да сменят „дадено“ на
  /// „пропуснато“. `found` са заварените записи.
  Future<({List<IntakeSlot> marked, List<Intake> found, Undo undo})> markEmpty(
    List<IntakeSlot> slots,
    Day day,
    IntakeStatus status,
  ) => _db.transaction(() async {
    final found = await _of(slots, day);
    final taken = {
      for (final intake in found) (intake.planItemId, intake.plannedTime),
    };
    final empty = [
      for (final slot in slots)
        if (!taken.contains((slot.item.id, slot.time))) slot,
    ];
    return (marked: empty, found: found, undo: await mark(empty, day, status));
  });

  /// Записва и върху своя отметка: само от листа, където отговорът се вижда.
  /// `null` за [status] маха отметката.
  Future<Undo> mark(
    List<IntakeSlot> slots,
    Day day,
    IntakeStatus? status, {
    Moment? takenAt,
    String? actualAmount,
    String? missedReason,
    String? givenBy,
  }) => _db.transaction(() async {
    final before = await _of(slots, day);
    for (final slot in slots) {
      await _intakes.mark(
        slot.item,
        day,
        slot.time,
        status,
        takenAt: takenAt,
        actualAmount: actualAmount,
        missedReason: missedReason,
        givenBy: givenBy,
      );
    }
    final known = {for (final intake in before) intake.id};
    final after = {
      for (final intake in await _of(slots, day)) intake.id: intake,
    };
    final added = after.keys.where((id) => !known.contains(id)).toList();
    // Записът на другия родител не е пипнат и не се преподписва.
    final touched = [
      for (final intake in before)
        if (after[intake.id]?.revision != intake.revision) intake,
    ];
    return () => _db.transaction(() async {
      for (final id in added) {
        await _intakes.remove(id);
      }
      for (final intake in touched) {
        if (after[intake.id] == null) await _intakes.restore(intake.id);
        await _intakes.patch(
          intake.id,
          IntakesCompanion(
            status: Value(intake.status),
            takenAt: Value(intake.takenAt),
            takenAtOffset: Value(intake.takenAtOffset),
            actualAmount: Value(intake.actualAmount),
            missedReason: Value(intake.missedReason),
            givenBy: Value(intake.givenBy),
            doseAmount: Value(intake.doseAmount),
            doseUnit: Value(intake.doseUnit),
            doseConcentration: Value(intake.doseConcentration),
            doseFlow: Value(intake.doseFlow),
            doseMinutes: Value(intake.doseMinutes),
            doseDropsPerMl: Value(intake.doseDropsPerMl),
          ),
        );
      }
    });
  });

  Future<List<Intake>> _of(List<IntakeSlot> slots, Day day) async {
    final wanted = {for (final slot in slots) (slot.item.id, slot.time)};
    return [
      if (slots.isNotEmpty)
        for (final intake in await _intakes.forChild(slots.first.item.childId))
          if (intake.day == day &&
              wanted.contains((intake.planItemId, intake.plannedTime)))
            intake,
    ];
  }
}
