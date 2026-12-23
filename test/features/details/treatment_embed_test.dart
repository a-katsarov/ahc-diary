// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/history_link.dart';
import 'package:ahc_diary/features/details/oxygen_details.dart';
import 'package:ahc_diary/features/details/photo_card.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/treatment/plan_actions.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';
import '../treatment/plan_support.dart';
import 'details_support.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<PlanItem> itemOf(TestDiary diary, String id) async =>
      (await diary.container.read(planItemsRepositoryProvider).byId(id))!;

  group('изтриване на продукт, добавен по грешка', () {
    Future<String> photo(TestDiary diary, String item, int number) async =>
        diary.container
            .read(attachmentsRepositoryProvider)
            .add(
              AttachmentsCompanion(
                childId: Value(await diary.childId()),
                planItemId: Value(item),
                kind: const Value(AttachmentKind.photo),
                fileName: Value(
                  '01900000-0000-7000-8000-00000000000$number.vid',
                ),
                byteSize: const Value(10),
                takenAt: Value(testNow),
                takenAtOffset: const Value(120),
              ),
            );

    testWidgets('снимките се махат с него и се връщат само те', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final photos = diary.container.read(attachmentsRepositoryProvider);
      final id = await diary.product('Продукт');
      final other = await diary.product('Друг');
      final kept = await photo(diary, id, 1);
      final earlier = await photo(diary, id, 2);
      final foreign = await photo(diary, other, 3);
      await photos.remove(earlier);

      final undo = await diary.container
          .read(planActionsProvider)
          .delete(await itemOf(diary, id));
      Future<List<String>> live() async => [
        for (final item in await photos.forChild(await diary.childId()))
          item.id,
      ];
      expect(await live(), [foreign]);
      await undo!();
      expect(await live(), unorderedEquals([kept, foreign]));
      expect((await itemOf(diary, id)).name, 'Продукт');
    });

    testWidgets('при записана проява остава само спирането', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final id = await diary.product('Продукт');
      final sign = await diary.observe(
        ObservationKind.symptom,
        text: 'Rash',
        planItemId: id,
      );
      final actions = diary.container.read(planActionsProvider);
      final item = await itemOf(diary, id);
      expect(await actions.delete(item), isNull);
      expect((await itemOf(diary, id)).name, 'Продукт');
      await diary.container.read(observationsRepositoryProvider).remove(sign);
      expect(await actions.delete(item), isNotNull);
    });
  });

  group('форма, капки и срок в плана', () {
    late TestDiary diary;
    late String child;

    PlanActions actions() => diary.container.read(planActionsProvider);
    Future<PlanItem> item() async =>
        (await diary.container
                .read(planItemsRepositoryProvider)
                .forChild(child))
            .last;
    Future<List<PlanChange>> history() async =>
        diary.container.read(planChangesRepositoryProvider).forChild(child);

    final full = planDraft(
      amount: '3',
      unit: DoseUnit.drops,
      form: 'drops',
      dropsPerMl: 20,
      expiresOn: Day(2027, 1, 31),
    );
    final other = planDraft(
      amount: '3',
      unit: DoseUnit.drops,
      form: 'solution',
      dropsPerMl: 25.5,
      expiresOn: Day(2027, 5, 31),
    );
    (String?, double?, Day?) fields(PlanItem item) =>
        (item.form, item.dropsPerMl, item.expiresOn);
    final old = ('drops', 20.0, Day(2027, 1, 31));

    Future<void> start(WidgetTester tester, PlanDraft draft) async {
      diary = await pumpDiary(tester, children: ['Първо']);
      child = await diary.childId();
      await actions().add(
        diary.l10n,
        childId: child,
        role: PlanRole.ongoing,
        category: PlanCategory.medicine,
        draft: draft,
        startedOn: Day(2026, 12, 1),
      );
    }

    Future<Undo> change(PlanDraft draft) async => actions().change(
      diary.l10n,
      await item(),
      draft,
      changedOn: Day(2026, 12, 10),
      startedOn: Day(2026, 12, 1),
    );

    testWidgets('смяната е в историята, без срока; „Отмени“ връща всичко', (
      tester,
    ) async {
      await start(tester, full);
      final undo = await change(other);
      final now = await item();
      expect(fields(now), ('solution', 25.5, Day(2027, 5, 31)));
      final all = await history();
      final row = all.singleWhere((c) => c.type == PlanChangeType.other);
      expect(row.before, allOf(contains('drops'), contains('20')));
      expect(row.after, allOf(contains('solution'), contains('25.5')));
      expect(row.after, isNot(contains('2027')));
      expect(fields(planItemOn(now, all, Day(2026, 12, 9))), old);
      await undo();
      expect(fields(await item()), old);
      expect(await history(), hasLength(1));
    });

    testWidgets('попълнено празно и нов срок не са промяна', (tester) async {
      final empty = planDraft(amount: '3', unit: DoseUnit.drops);
      await start(tester, empty);
      final l10n = diary.l10n;
      expect(l10n.changedDetails(empty, full), isEmpty);
      expect(
        l10n.changedDetails(
          full,
          planDraft(
            amount: '3',
            unit: DoseUnit.drops,
            form: 'drops',
            dropsPerMl: 20,
            expiresOn: Day(2028, 1, 1),
          ),
        ),
        isEmpty,
      );
      expect(l10n.changedDetails(full, other), hasLength(2));
      await actions().correct(
        await item(),
        full,
        startedOn: Day(2026, 12, 1),
        l10n: l10n,
      );
      expect(fields(await item()), old);
      expect(await history(), hasLength(1));
    });

    testWidgets('екранът записва попълнено празно без въпрос', (tester) async {
      await start(tester, planDraft(amount: '3', unit: DoseUnit.drops));
      await diary.turnOn([Detail.form]);
      final id = (await item()).id;
      await diary.push(TreatmentRoutes.edit(id));
      await diary.enter(diary.l10n.detailsForm, 'syrup');
      await diary.tapText(diary.l10n.commonSave);
      expect((await item()).form, 'syrup');
      expect(await history(), hasLength(1));
    });

    testWidgets('остават след спиране, отменено спиране и ново започване', (
      tester,
    ) async {
      await start(tester, full);
      final l10n = diary.l10n;
      final undo = await actions().stop(
        l10n,
        await item(),
        endedOn: Day(2026, 12, 15),
      );
      expect(fields(await item()), old);
      await undo();
      expect(fields(await item()), old);
      await actions().stop(l10n, await item(), endedOn: Day(2026, 12, 15));
      await actions().cancelStop(await item());
      expect(fields(await item()), old);
      await actions().stop(l10n, await item(), endedOn: Day(2026, 12, 15));
      final stopped = await item();
      await actions().resume(
        l10n,
        stopped,
        draftOf(stopped),
        Day(2026, 12, 20),
        doNotStopAbruptly: false,
      );
      final all = await diary.container
          .read(planItemsRepositoryProvider)
          .forChild(child);
      expect(all, hasLength(2));
      for (final one in all) {
        expect(fields(one), old);
      }
    });

    testWidgets('капките са граница на режима само при мярка капки', (
      tester,
    ) async {
      for (final unit in [DoseUnit.drops, DoseUnit.ml]) {
        PlanDraft of(double drops) =>
            planDraft(amount: '3', unit: unit, dropsPerMl: drops, form: 'a');
        await start(tester, of(20));
        await change(of(25));
        expect(
          lastRegimeChange(await item(), await history()) != null,
          unit == DoseUnit.drops,
          reason: unit.name,
        );
        await change(
          planDraft(amount: '3', unit: unit, dropsPerMl: 25, form: 'b'),
        );
        final last = lastRegimeChange(await item(), await history());
        // Формата сама не е граница.
        expect(last?.after?.contains('b') ?? false, isFalse);
      }
    });

    testWidgets('при промяна без снимка тогавашните не се знаят', (
      tester,
    ) async {
      await start(tester, full);
      final now = await item();
      final then = planItemOn(now, [
        PlanChange(
          id: 'c',
          childId: child,
          createdAt: testNow,
          updatedAt: testNow,
          revision: 1,
          deviceId: 'd',
          planItemId: now.id,
          changedOn: Day(2026, 12, 10),
          type: PlanChangeType.doseChanged,
          before: '2 drops, 08:00',
          after: '3 drops, 08:00',
        ),
      ], Day(2026, 12, 5));
      expect(fields(then), (null, null, null));
    });
  });

  testWidgets('снимката се вижда и след „започни отново“', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final first = await diary.product('Продукт');
    final plan = diary.container.read(planItemsRepositoryProvider);
    Future<String> next(String before) async => plan.add(
      PlanItemsCompanion(
        childId: Value(await diary.childId()),
        role: const Value(PlanRole.ongoing),
        category: const Value(PlanCategory.medicine),
        name: const Value('Продукт'),
        times: const Value([]),
        reminder: const Value(false),
        continuesId: Value(before),
      ),
    );
    final third = await next(await next(first));
    final foreign = await diary.product('Друг');
    await diary.container
        .read(attachmentsRepositoryProvider)
        .add(
          AttachmentsCompanion(
            childId: Value(await diary.childId()),
            planItemId: Value(first),
            kind: const Value(AttachmentKind.photo),
            fileName: const Value('01900000-0000-7000-8000-000000000001.vid'),
            byteSize: const Value(10),
            takenAt: Value(testNow),
            takenAtOffset: const Value(120),
          ),
        );
    await diary.show((c) => PlanItemPhotosCard(child: c, planItemId: third));
    expect(find.text('22 December 2026'), findsOneWidget);
    await diary.show((c) => PlanItemPhotosCard(child: c, planItemId: foreign));
    expect(find.text('22 December 2026'), findsNothing);
  });

  testWidgets('екранът на продукт: форма, снимка, история и спрян запис', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final l10n = diary.l10n;
    final id = await diary.product('Продукт');
    await diary.push(TreatmentRoutes.edit(id));
    expect(find.text(l10n.detailsForm), findsNothing);
    expect(find.text(l10n.detailsPhoto), findsNothing);
    expect(find.byType(HistoryLink), findsOneWidget);
    await diary.turnOn([Detail.form, Detail.dropsPerMl, Detail.photo]);
    expect(find.text(l10n.detailsPhoto), findsOneWidget);
    await diary.enter(l10n.detailsDropsPerMl, 'много');
    await diary.tapText(l10n.commonSave);
    expect(find.textContaining('from 1 to 200'), findsWidgets);
    expect((await itemOf(diary, id)).dropsPerMl, isNull);
  });

  testWidgets('кислородът показва списъка за безопасност', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final id = await diary.container
        .read(planItemsRepositoryProvider)
        .add(
          PlanItemsCompanion(
            childId: Value(await diary.childId()),
            role: const Value(PlanRole.duringEpisode),
            category: const Value(PlanCategory.oxygen),
            name: const Value('Oxygen'),
            times: const Value([]),
            reminder: const Value(false),
          ),
        );
    await diary.push(TreatmentRoutes.edit(id));
    expect(find.byType(OxygenSafetyCard), findsOneWidget);
  });

  group('прием', () {
    Future<(TestDiary, String)> start(WidgetTester tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      await diary.turnOn([Detail.missedReason, Detail.givenBy]);
      final id = await diary.container
          .read(planItemsRepositoryProvider)
          .add(
            PlanItemsCompanion(
              childId: Value(await diary.childId()),
              role: const Value(PlanRole.ongoing),
              category: const Value(PlanCategory.medicine),
              name: const Value('Продукт'),
              amount: const Value('1'),
              times: const Value([ClockTime(8, 0)]),
              reminder: const Value(false),
            ),
          );
      return (diary, id);
    }

    testWidgets('причината и кой е дал се пазят и се връщат', (tester) async {
      final (diary, id) = await start(tester);
      final l10n = diary.l10n;
      final child = await diary.childId();
      final intakes = diary.container.read(intakesRepositoryProvider);
      await intakes.mark(
        await itemOf(diary, id),
        today,
        const ClockTime(8, 0),
        IntakeStatus.given,
        givenBy: 'Баба',
      );
      await diary.push(TreatmentRoutes.intakes());
      await diary.tapText(l10n.enumIntakeGiven);
      expect(find.text(l10n.detailsGivenBy), findsOneWidget);
      await diary.tapText(l10n.enumIntakeMissed);
      final reason = l10n.detailsMissedReasonOptions.split('; ').first;
      await diary.tapText(reason);
      await diary.tapText(l10n.commonSave);
      var saved = (await intakes.forChild(child)).single;
      expect(saved.status, IntakeStatus.missed);
      expect(saved.missedReason, reason);
      expect(saved.givenBy, isNull);
      await diary.tapText(l10n.commonUndo);
      saved = (await intakes.forChild(child)).single;
      expect(saved.missedReason, isNull);
      expect(saved.givenBy, 'Баба');
    });

    testWidgets('двама с „пропуснато“, само единият с причина: вижда се', (
      tester,
    ) async {
      final (diary, id) = await start(tester);
      final l10n = diary.l10n;
      final item = await itemOf(diary, id);
      const at = ClockTime(8, 0);
      // По-късният запис, който се брои, е без причина.
      await IntakesRepository(
        diary.database,
        RecordStamp(
          deviceId: 'dad',
          author: 'Татко',
          clock: () => testNow.subtract(const Duration(hours: 1)),
        ),
      ).mark(item, today, at, IntakeStatus.missed, missedReason: 'ran out');
      final intakes = diary.container.read(intakesRepositoryProvider);
      await intakes.mark(item, today, at, IntakeStatus.missed);
      final marks = intakeMarks(await intakes.forChild(await diary.childId()));
      expect(marks.single.differs || marks.single.detailsDiffer, isFalse);

      await diary.push(TreatmentRoutes.intakes());
      expect(find.textContaining('ran out'), findsOneWidget);
      await diary.tapText(l10n.enumIntakeMissed);
      expect(find.text('Татко: ran out'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await diary.go(ReportsRoutes.day(today));
      expect(
        find.textContaining('ran out', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('кой е дал стои в реда и когато е само един запис', (
      tester,
    ) async {
      final (diary, id) = await start(tester);
      await diary.container
          .read(intakesRepositoryProvider)
          .mark(
            await itemOf(diary, id),
            today,
            const ClockTime(8, 0),
            IntakeStatus.given,
            givenBy: 'Баба',
          );
      await diary.push(TreatmentRoutes.intakes());
      expect(find.textContaining('given by Баба'), findsOneWidget);
    });

    testWidgets('причината на другия родител не става своя', (tester) async {
      final (diary, id) = await start(tester);
      final l10n = diary.l10n;
      final child = await diary.childId();
      await IntakesRepository(
        diary.database,
        RecordStamp(deviceId: 'dad', author: 'Татко', clock: () => testNow),
      ).mark(
        await itemOf(diary, id),
        today,
        const ClockTime(8, 0),
        IntakeStatus.missed,
        missedReason: 'тайна причина',
      );
      await diary.push(TreatmentRoutes.intakes());
      await diary.tapText(l10n.enumIntakeMissed);
      expect(find.text('тайна причина'), findsNothing);
      await diary.tapText(l10n.commonSave);
      final all = await diary.container
          .read(intakesRepositoryProvider)
          .forChild(child);
      expect(
        [
          for (final intake in all)
            if (intake.deviceId != 'dad') intake.missedReason,
        ],
        [null],
      );
    });
  });

  testWidgets('спешната карта: тегло до възрастта, другото накрая, „Отмени“', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final l10n = diary.l10n;
    await diary.push(EmergencyRoutes.card);
    // Празните не заемат място.
    expect(find.text(l10n.detailsCareSection), findsNothing);
    expect(find.textContaining(l10n.enumObservationWeight), findsNothing);
    await diary.observe(
      ObservationKind.weight,
      value: 18.4,
      day: Day(2026, 12, 12),
    );
    await tester.pumpAndSettle();
    final weight = find.textContaining('measured on 12 December 2026');
    expect(weight, findsOneWidget);
    await diary.push(EmergencyRoutes.edit);
    await diary.enter(l10n.detailsCalming, 'Dark room');
    await diary.enter(l10n.emergencyAllergies, 'Nuts');
    await diary.tapText(l10n.commonSave);
    final child = (await diary.children).single;
    expect((child.calming, child.allergies), ('Dark room', 'Nuts'));
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    expect(top(weight), lessThan(top(find.text(l10n.emergencyDoctorPlan))));
    expect(
      top(find.text('Dark room')),
      greaterThan(top(find.text(l10n.emergencyIntakes))),
    );
    expect(find.text(l10n.detailsFeeding), findsNothing);

    await diary.tapText(l10n.commonUndo);
    final back = (await diary.children).single;
    expect((back.calming, back.allergies), (null, null));
  });
}
