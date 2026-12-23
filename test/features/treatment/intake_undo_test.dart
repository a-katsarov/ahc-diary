// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/treatment/intake_actions.dart';
import 'package:ahc_diary/features/treatment/intake_slots.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('„Отмени“ връща и дозата на отметката', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final stamp = RecordStamp(
      deviceId: 'phone',
      clock: () => DateTime.utc(2026, 12, 1, 9),
    );
    final child = await ChildrenRepository(db, stamp).add(
      ChildrenCompanion(
        name: const Value('Първо'),
        birthDate: Value(Day(2020, 1, 1)),
        avatarColor: const Value(0),
      ),
    );
    const time = ClockTime(8, 0);
    final day = Day(2026, 12, 1);
    final items = PlanItemsRepository(db, stamp);
    final id = await items.add(
      PlanItemsCompanion(
        childId: Value(child),
        role: const Value(PlanRole.ongoing),
        category: const Value(PlanCategory.other),
        name: const Value('Примерен продукт'),
        amount: const Value('2'),
        unit: const Value(DoseUnit.ml),
        concentration: const Value('5 mg/ml'),
        times: const Value([time]),
        reminder: const Value(false),
      ),
    );
    final intakes = IntakesRepository(db, stamp);
    // Отметка без записана доза: повторната я попълва от плана.
    final mark = await intakes.add(
      IntakesCompanion(
        childId: Value(child),
        planItemId: Value(id),
        day: Value(day),
        plannedTime: const Value(time),
        status: const Value(IntakeStatus.later),
      ),
    );
    final slot = IntakeSlot(
      item: (await items.byId(id))!,
      time: time,
      dose: null,
      planDose: null,
      intake: null,
    );
    final undo = await IntakeActions(
      db,
      intakes,
    ).mark([slot], day, IntakeStatus.given);
    expect((await intakes.byId(mark))!.doseAmount, '2');
    await undo();
    final back = (await intakes.byId(mark))!;
    expect(back.status, IntakeStatus.later);
    expect(back.dose.isEmpty, isTrue);
  });
}
