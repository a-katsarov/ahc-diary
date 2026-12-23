// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/treatment/given_dose.dart';
import 'package:ahc_diary/features/treatment/plan_actions.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';
import '../treatment/plan_support.dart';
import 'details_support.dart';

const _eight = ClockTime(8, 0);

void main() {
  setUpAll(loadAppFonts);

  late TestDiary diary;
  late String child;

  PlanActions actions() => diary.container.read(planActionsProvider);
  Future<PlanItem> item() async =>
      (await diary.container.read(planItemsRepositoryProvider).forChild(child))
          .single;
  Future<List<Intake>> marks() async =>
      diary.container.read(intakesRepositoryProvider).forChild(child);

  PlanDraft draft({
    double? drops,
    String? strength = '1 mg/ml',
    DoseUnit unit = DoseUnit.drops,
  }) => planDraft(
    amount: '3',
    unit: unit,
    times: '08:00',
    concentration: strength,
    dropsPerMl: drops,
  );

  Future<void> start(
    WidgetTester tester, {
    double? drops,
    DoseUnit unit = DoseUnit.drops,
  }) async {
    diary = await pumpDiary(tester, children: ['Първо']);
    child = await diary.childId();
    await actions().add(
      diary.l10n,
      childId: child,
      role: PlanRole.ongoing,
      category: PlanCategory.medicine,
      draft: draft(drops: drops, unit: unit),
      startedOn: Day(2026, 12, 1),
    );
  }

  /// Три дни: по плана, въведено в капки и въведено в милилитри.
  Future<void> markThree() async {
    final intakes = diary.container.read(intakesRepositoryProvider);
    for (final (day, actual) in [(18, null), (19, '2 drops'), (20, '1 ml')]) {
      await intakes.mark(
        await item(),
        Day(2026, 12, day),
        _eight,
        IntakeStatus.given,
        actualAmount: actual,
      );
    }
  }

  Future<List<int>> asked(PlanDraft next) async => [
    for (final mark in await actions().marksWithOldDose(
      await item(),
      next,
      const {},
    ))
      mark.day.day,
  ];

  Future<void> correct(PlanDraft next, {bool fix = false}) async =>
      actions().correct(
        await item(),
        next,
        startedOn: Day(2026, 12, 1),
        fixMarks: fix,
        l10n: diary.l10n,
        today: today,
      );

  group('приемите', () {
    testWidgets('попълване, „остави ги“ и после поправка на концентрацията', (
      tester,
    ) async {
      await start(tester);
      await markThree();
      // Капките не засягат въведеното в милилитри.
      expect(await asked(draft(drops: 20)), [18, 19]);
      await correct(draft(drops: 20));
      expect((await marks()).map((m) => m.doseDropsPerMl), [null, null, null]);
      // Заварените не отпадат от следващата поправка.
      final next = draft(drops: 20, strength: '2 mg/ml');
      expect(await asked(next), [18, 19, 20]);
      await correct(next, fix: true);
      for (final mark in await marks()) {
        expect(mark.doseConcentration, '2 mg/ml');
        // Оставеното незаписано не се дописва мълчаливо.
        expect(mark.doseDropsPerMl, isNull);
      }
      expect((await marks()).map((m) => m.actualAmount), [
        null,
        '2 drops',
        '1 ml',
      ]);
    });

    testWidgets('промяна само на капките пита; без мярка капки не', (
      tester,
    ) async {
      await start(tester, drops: 20);
      await markThree();
      expect(await asked(draft(drops: 25)), [18, 19]);
      expect(await asked(draft(drops: 20)), isEmpty);
      await correct(draft(drops: 25), fix: true);
      expect((await marks()).map((m) => m.doseDropsPerMl), [25, 25, 20]);

      await start(tester, drops: 20, unit: DoseUnit.ml);
      await markThree();
      expect(await asked(draft(drops: 25, unit: DoseUnit.ml)), isEmpty);
    });

    testWidgets('екранът пита с колко капки са дадени; „Да“ и „Отмени“', (
      tester,
    ) async {
      await start(tester);
      await markThree();
      await diary.turnOn([Detail.dropsPerMl]);
      final l10n = diary.l10n;
      await diary.push(TreatmentRoutes.edit((await item()).id));
      await diary.enter(l10n.detailsDropsPerMl, '20');
      await diary.tapText(l10n.commonSave);
      expect(
        find.text('2 doses have no drops in 1 ml recorded'),
        findsOneWidget,
      );
      expect(
        find.text('Were they given with 20 drops in 1 ml?'),
        findsOneWidget,
      );
      await diary.tapText(l10n.commonYes);
      expect((await marks()).map((m) => m.doseDropsPerMl), [20, 20, null]);
      await diary.tapText(l10n.commonUndo);
      expect((await marks()).map((m) => m.doseDropsPerMl), [null, null, null]);
      expect((await item()).dropsPerMl, isNull);
    });

    testWidgets('при поправка двете дози са с капките си', (tester) async {
      await start(tester, drops: 20);
      await markThree();
      final l10n = diary.l10n;
      await diary.push(TreatmentRoutes.edit((await item()).id));
      await diary.enter(l10n.detailsDropsPerMl, '25');
      await diary.tapText(l10n.treatmentChangeFix);
      await diary.tapText(l10n.commonSave);
      expect(
        find.textContaining(
          'Was: 3 drops (1 mg/ml, 20 drops in 1 ml). '
          'Now: 3 drops (1 mg/ml, 25 drops in 1 ml).',
        ),
        findsOneWidget,
      );
      await diary.tapText(l10n.treatmentFixMarksNo);
      expect((await marks()).map((m) => m.doseDropsPerMl), [20, 20, 20]);
    });
  });

  testWidgets('помощта при пристъп: същото', (tester) async {
    await start(tester);
    final episodes = diary.container.read(episodesRepositoryProvider);
    final plan = await item();
    for (final actual in [null, '2 drops', '1 ml']) {
      final id = await episodes.add(
        EpisodesCompanion(
          childId: Value(child),
          startedAt: Value(testNow),
          startedAtOffset: const Value(120),
          startPrecision: const Value(StartPrecision.seen),
          type: const Value(EpisodeType.unknown),
        ),
      );
      await episodes.aid.add(
        AidGivenTableCompanion(
          childId: Value(child),
          episodeId: Value(id),
          planItemId: Value(plan.id),
          actualAmount: Value(actual),
          givenAt: Value(testNow),
          givenAtOffset: const Value(120),
          doseAmount: const Value('3'),
          doseUnit: const Value(DoseUnit.drops),
          doseConcentration: const Value('1 mg/ml'),
        ),
      );
    }
    Future<List<String?>> asked(PlanDraft next) async => [
      for (final given in await actions().aidWithOldDose(await item(), next))
        given.actualAmount,
    ];
    expect(await asked(draft(drops: 20)), unorderedEquals([null, '2 drops']));
    await correct(draft(drops: 20));
    final next = draft(drops: 20, strength: '2 mg/ml');
    expect(await asked(next), hasLength(3));
    final all = await episodes.aid.forChild(child);
    await actions().correct(
      await item(),
      next,
      startedOn: Day(2026, 12, 1),
      fixAid: {for (final given in all) given.id},
      l10n: diary.l10n,
    );
    for (final given in await episodes.aid.forChild(child)) {
      expect(given.doseConcentration, '2 mg/ml');
      expect(given.doseDropsPerMl, isNull);
    }
  });

  testWidgets('липсващи капки не са разлика между двамата', (tester) async {
    await start(tester);
    Intake of(String id, double? drops) => Intake(
      id: id,
      childId: child,
      createdAt: testNow,
      updatedAt: testNow,
      revision: 1,
      deviceId: id,
      planItemId: 'i',
      day: today,
      plannedTime: _eight,
      status: IntakeStatus.given,
      doseAmount: '3',
      doseUnit: DoseUnit.drops,
      doseDropsPerMl: drops,
    );
    bool differ(double? a, double? b) =>
        intakeMarks([of('a', a), of('b', b)]).single.detailsDiffer;
    expect(differ(null, 20), isFalse);
    expect(differ(20, 20), isFalse);
    expect(differ(20, 25), isTrue);
  });

  testWidgets('попълнено при насрочена промяна важи и за днес', (tester) async {
    await start(tester);
    await actions().change(
      diary.l10n,
      await item(),
      draft(strength: '2 mg/ml'),
      changedOn: today.addDays(5),
      startedOn: Day(2026, 12, 1),
    );
    await correct(
      planDraft(
        amount: '3',
        unit: DoseUnit.drops,
        times: '08:00',
        concentration: '2 mg/ml',
        dropsPerMl: 20,
        form: 'drops',
        expiresOn: Day(2027, 5, 31),
      ),
    );
    final changes = await diary.container
        .read(planChangesRepositoryProvider)
        .forChild(child);
    final now = planItemOn(await item(), changes, today);
    expect(now.concentration, '1 mg/ml');
    expect(
      (now.form, now.dropsPerMl, now.expiresOn),
      ('drops', 20.0, Day(2027, 5, 31)),
    );
  });

  test('„20 капки (20 капки в 1 ml)“ само при мярка капки', () {
    final bg = lookupAppLocalizations(const Locale('bg'));
    final en = lookupAppLocalizations(const Locale('en'));
    String? text(AppLocalizations l10n, DoseUnit unit, double? drops) =>
        l10n.doseText(GivenDose(amount: '20', unit: unit, dropsPerMl: drops));
    expect(text(bg, DoseUnit.drops, 20), '20 капки (20 капки в 1 ml)');
    expect(text(en, DoseUnit.drops, 20.5), '20 drops (20.5 drops in 1 ml)');
    expect(text(bg, DoseUnit.drops, null), '20 капки');
    expect(text(bg, DoseUnit.ml, 20), '20 ml');
  });
}
