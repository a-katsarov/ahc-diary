// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/local_values.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/treatment/plan_actions.dart';
import 'package:ahc_diary/features/treatment/plan_periods.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';
import 'plan_support.dart';

void main() {
  final bg = lookupAppLocalizations(const Locale('bg'));
  final en = lookupAppLocalizations(const Locale('en'));
  late AppDatabase db;
  late PlanItemsRepository items;
  late PlanChangesRepository changes;
  late IntakesRepository intakes;
  late PlanActions actions;
  late String childId;

  setUp(() async {
    db = memoryDatabase();
    addTearDown(db.close);
    var tick = 0;
    final stamp = RecordStamp(
      deviceId: 'device',
      clock: () => testNow.add(Duration(seconds: tick++)),
    );
    items = PlanItemsRepository(db, stamp);
    changes = PlanChangesRepository(db, stamp);
    intakes = IntakesRepository(db, stamp);
    actions = PlanActions(
      db,
      items,
      changes,
      intakes,
      EpisodesRepository(db, stamp).aid,
    );
    childId = await ChildrenRepository(db, stamp).add(
      ChildrenCompanion(
        name: const Value('child-1'),
        birthDate: Value(Day(2020, 1, 1)),
        avatarColor: const Value(0),
      ),
    );
  });

  PlanDraft draft({
    String amount = '3',
    String times = '08:00',
    String? form,
  }) => planDraft(amount: amount, times: times, concentration: form);

  test(
    '„Не приема нищо“ отпада с редовно лечение и се връща с отмяната',
    () async {
      final local = LocalValuesStore(db);
      await local.setTakesNothing(childId, value: true);
      Future<Undo> add(PlanRole role) => actions.add(
        bg,
        childId: childId,
        role: role,
        category: PlanCategory.medicine,
        draft: draft(),
        startedOn: null,
      );
      await add(PlanRole.duringEpisode);
      expect(await local.takesNothing(childId), isTrue);
      final undo = await add(PlanRole.ongoing);
      expect(await local.takesNothing(childId), isFalse);
      await undo();
      expect(await local.takesNothing(childId), isTrue);
    },
  );

  Future<PlanItem> added({Day? startedOn}) async {
    await actions.add(
      bg,
      childId: childId,
      role: PlanRole.ongoing,
      category: PlanCategory.medicine,
      draft: draft(),
      startedOn: startedOn,
    );
    return (await items.forChild(childId)).single;
  }

  Future<List<String>> history() async => [
    for (final change in await changes.forChild(childId))
      '${change.changedOn} ${change.type.name}: '
          '${change.before} > ${change.after}',
  ];

  test('ново с дата има ред в историята, без дата няма', () async {
    await added(startedOn: Day(2026, 12, 1));
    expect(await history(), ['2026-12-01 started: null > 3 ml, 08:00']);
    await changes.removeWhere(changes.columns.id.isNotNull());
    await items.removeWhere(items.columns.id.isNotNull());
    await added();
    expect(await history(), isEmpty);
  });

  test('истинска промяна: беше и става, с връщане', () async {
    final item = await added(startedOn: Day(2026, 12, 1));
    final undo = await actions.change(
      bg,
      item,
      draft(amount: '4,5', times: '08:00, 20:00', form: '1 mg/ml'),
      changedOn: Day(2026, 12, 10),
      startedOn: item.startedOn,
      reason: 'по указание',
    );
    expect(await history(), [
      '2026-12-01 started: null > 3 ml, 08:00',
      '2026-12-10 doseChanged: 3 ml, 08:00 > 4,5 ml, 08:00, 20:00',
      '2026-12-10 other: Концентрация или сила: няма > '
          'Концентрация или сила: 1 mg/ml',
    ]);
    expect((await items.byId(item.id))!.amount, '4,5');
    expect((await changes.forChild(childId)).last.reason, 'по указание');
    await undo();
    expect(await history(), ['2026-12-01 started: null > 3 ml, 08:00']);
    expect((await items.byId(item.id))!.amount, '3');
  });

  test('само нов час е „друг час“', () async {
    final item = await added();
    await actions.change(
      bg,
      item,
      draft(times: '09:00'),
      changedOn: Day(2026, 12, 10),
      startedOn: null,
    );
    expect(await history(), [
      '2026-12-10 timeChanged: 3 ml, 08:00 > 3 ml, 09:00',
    ]);
  });

  test('поправката не прави нов ред и оправя сгрешеното „става“', () async {
    final item = await added(startedOn: Day(2026, 12, 1));
    final undo = await actions.correct(
      item,
      draft(amount: '0,3'),
      startedOn: Day(2026, 12, 2),
    );
    expect(await history(), ['2026-12-02 started: null > 0,3 ml, 08:00']);
    await undo();
    expect(await history(), ['2026-12-01 started: null > 3 ml, 08:00']);
    expect((await items.byId(item.id))!.startedOn, Day(2026, 12, 1));
  });

  test('поправката намира записаното и на другия език', () async {
    await actions.add(
      en,
      childId: childId,
      role: PlanRole.duringEpisode,
      category: PlanCategory.oxygen,
      draft: draftOf(planItem()),
      startedOn: Day(2026, 12, 1),
    );
    final item = (await items.forChild(childId)).single;
    await items.patch(
      item.id,
      const PlanItemsCompanion(unit: Value(DoseUnit.drops)),
    );
    final row = (await changes.forChild(childId)).single;
    await changes.patch(
      row.id,
      const PlanChangesCompanion(after: Value('3 drops')),
    );
    final fresh = (await items.byId(item.id))!;
    await actions.correct(
      fresh,
      draftOf(planItem(amount: '5', unit: DoseUnit.drops)),
      startedOn: fresh.startedOn,
    );
    expect((await changes.forChild(childId)).single.after, '5 drops');
  });

  test('спиране, връщане и „не е спирано“', () async {
    final item = await added();
    final undo = await actions.stop(bg, item, endedOn: Day(2026, 12, 20));
    var saved = (await items.byId(item.id))!;
    expect(saved.isActiveOn(Day(2026, 12, 19)), isTrue);
    expect(saved.isActiveOn(Day(2026, 12, 20)), isFalse);
    expect(await history(), ['2026-12-20 stopped: 3 ml, 08:00 > null']);
    await undo();
    expect((await items.byId(item.id))!.endedOn, isNull);
    expect(await history(), isEmpty);

    await actions.stop(bg, item, endedOn: Day(2026, 12, 20));
    saved = (await items.byId(item.id))!;
    await actions.cancelStop(saved);
    expect((await items.byId(item.id))!.endedOn, isNull);
    expect(await history(), isEmpty);
  });

  for (final (writes, fixes) in [(en, bg), (bg, en)]) {
    test('история на ${writes.localeName}, поправка на '
        '${fixes.localeName}', () async {
      final item = await added(startedOn: Day(2026, 12, 1));
      await actions.change(
        writes,
        item,
        draft(amount: '4', form: '2 mg/ml'),
        changedOn: Day(2026, 12, 10),
        startedOn: item.startedOn,
      );
      final changed = (await items.byId(item.id))!;
      await actions.correct(
        changed,
        draft(amount: '5', form: '3 mg/ml'),
        startedOn: item.startedOn,
        l10n: fixes,
      );
      final rows = [
        for (final change in await changes.forChild(childId))
          if (change.type != PlanChangeType.started) change,
      ];
      // Същите два реда, без дописан трети.
      expect(rows, hasLength(2));
      expect(
        [for (final row in rows) fixes.historyText(row, row.after)]..sort(),
        ['5 ml, 08:00', '${fixes.treatmentStrength}: 3 mg/ml'],
      );
    });
  }

  test('продукт, история и снимки се изтриват с един и същи час', () async {
    // Сливането връща с продукта само изтритото в неговия час.
    final item = await added(startedOn: Day(2026, 12, 1));
    final photos = AttachmentsRepository(db, items.stamp);
    await photos.add(
      AttachmentsCompanion(
        childId: Value(childId),
        planItemId: Value(item.id),
        kind: const Value(AttachmentKind.photo),
        fileName: const Value('01900000-0000-7000-8000-000000000001.img'),
        byteSize: const Value(10),
        takenAt: Value(testNow),
        takenAtOffset: const Value(120),
      ),
    );
    final undo = await actions.delete(item);
    final removed = (await items.allWithDeleted()).single.deletedAt;
    expect(removed, isNotNull);
    expect((await changes.allWithDeleted()).single.deletedAt, removed);
    expect((await photos.allWithDeleted()).single.deletedAt, removed);
    await undo!();
    expect(await history(), hasLength(1));
    expect((await photos.allWithDeleted()).single.deletedAt, isNull);
  });

  for (final (now, count) in [('tablets', 1), ('capsules', 2)]) {
    test('форма „таблетки“, после „$now“: периоди $count', () async {
      final item = await added(startedOn: Day(2026, 12, 1));
      await items.patch(
        item.id,
        const PlanItemsCompanion(form: Value('таблетки')),
      );
      final before = (await items.byId(item.id))!;
      await changes.add(
        PlanChangesCompanion(
          childId: Value(childId),
          planItemId: Value(item.id),
          changedOn: Value(Day(2026, 12, 10)),
          type: const Value(PlanChangeType.other),
          previous: Value(takeSnapshot(before)),
        ),
      );
      await items.patch(item.id, PlanItemsCompanion(form: Value(now)));
      final fresh = (await items.byId(item.id))!;
      final days = [for (var day = 5; day <= 15; day++) Day(2026, 12, day)];
      for (final l10n in [bg, en]) {
        expect(
          planPeriods(l10n, fresh, await changes.forChild(childId), days),
          hasLength(count),
        );
      }
    });
  }

  test('изтрива се само продукт без приеми', () async {
    final item = await added(startedOn: Day(2026, 12, 1));
    final undo = await actions.delete(item);
    expect(await items.forChild(childId), isEmpty);
    expect(await history(), isEmpty);
    await undo!();
    expect(await items.forChild(childId), hasLength(1));
    expect(await history(), hasLength(1));

    await intakes.mark(
      item,
      Day(2026, 12, 5),
      const ClockTime(8, 0),
      IntakeStatus.given,
    );
    expect(await actions.delete(item), isNull);
    expect(await items.forChild(childId), hasLength(1));
  });
}
