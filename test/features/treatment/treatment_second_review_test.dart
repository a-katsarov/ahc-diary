// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'plan_support.dart';

// Находките от повторния преглед на етап C (Н1–Н10).

final _today = Day(2026, 12, 22);
const _eight = ClockTime(8, 0);
const _nine = ClockTime(9, 0);
const _ten = ClockTime(10, 0);
const _evening = ClockTime(20, 0);

PlanItemsCompanion _example({
  PlanRole role = PlanRole.ongoing,
  List<ClockTime> times = const [_eight],
}) => PlanItemsCompanion(
  role: Value(role),
  name: const Value('Example'),
  amount: const Value('5'),
  unit: const Value(DoseUnit.ml),
  concentration: const Value('1 mg/ml'),
  route: const Value(GivingRoute.mouth),
  times: Value(times),
  startedOn: Value(Day(2026, 12, 1)),
);

void main() {
  setUpAll(loadAppFonts);

  Future<List<Intake>> intakes(TestDiary diary) async => diary.container
      .read(intakesRepositoryProvider)
      .forChild((await diary.child()).id);

  Future<List<PlanChange>> changes(TestDiary diary) async => diary.container
      .read(planChangesRepositoryProvider)
      .forChild((await diary.child()).id);

  Future<Set<(int, ClockTime?)>> marks(TestDiary diary) async => {
    for (final intake in await intakes(diary))
      (intake.day.day, intake.plannedTime),
  };

  /// Нова доза и концентрация от утре, през формата.
  Future<PlanItem> changeFromTomorrow(
    WidgetTester tester,
    TestDiary diary, {
    PlanRole role = PlanRole.ongoing,
  }) async {
    final item = await diary.addItem(
      _example(
        role: role,
        times: role == PlanRole.ongoing ? const [_eight] : const [],
      ),
    );
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.enterText(fieldOf('Amount per dose'), '2,5');
    await tester.enterText(fieldOf('Strength'), '2 mg/ml');
    await tester.pumpAndSettle();
    await tester.choose('route', 'by feeding tube');
    await tester.tapOn(find.text('The treatment changed'));
    await tester.setDate('Change applies from', Day(2026, 12, 23));
    await tester.tapOn(find.text('Save'));
    return (await diary.items.byId(item.id))!;
  }

  group('Н1. всички полета са от един и същи ден', () {
    testWidgets('план, спешна карта и лист за прием', (tester) async {
      final diary = await pumpDiary(
        tester,
        size: const Size(390, 3000),
        children: ['Първо'],
      );
      final item = await changeFromTomorrow(tester, diary);
      expect(item.concentration, '2 mg/ml');
      final history = await changes(diary);
      final now = planItemOn(item, history, _today);
      expect(
        (now.amount, now.unit, now.concentration, now.route),
        ('5', DoseUnit.ml, '1 mg/ml', GivingRoute.mouth),
      );
      expect(
        planItemOn(item, history, Day(2026, 12, 23)).concentration,
        '2 mg/ml',
      );
      // Списъкът: днешното, а насроченото е отделно.
      expect(find.text('5 ml'), findsOneWidget);
      expect(
        find.textContaining('from 23 December 2026: 2.5 ml, 08:00'),
        findsOneWidget,
      );
      await diary.push(EmergencyRoutes.card);
      expect(find.text('5 ml, 08:00, by mouth'), findsOneWidget);
      expect(find.text('Strength: 1 mg/ml'), findsOneWidget);
      expect(find.textContaining('2 mg/ml'), findsNothing);
      await diary.go(TreatmentRoutes.treatment);
      await diary.push(TreatmentRoutes.intakes());
      await tester.tapOn(find.text('Example'));
      expect(find.text('Per the plan: 08:00, 5 ml'), findsOneWidget);
    });

    testWidgets('помощ при пристъп днес', (tester) async {
      final diary = await pumpDiary(
        tester,
        size: const Size(390, 3000),
        children: ['Първо'],
      );
      final item = await changeFromTomorrow(
        tester,
        diary,
        role: PlanRole.duringEpisode,
      );
      final start = at('2026-12-22', '14:00');
      final episodes = diary.container.read(episodesRepositoryProvider);
      final episode = await episodes.add(
        EpisodesCompanion(
          childId: Value(item.childId),
          startedAt: Value(start.utc),
          startedAtOffset: Value(start.offsetMinutes),
          startPrecision: const Value(StartPrecision.seen),
          type: const Value(EpisodeType.plegia),
          endedAt: Value(start.utc.add(const Duration(minutes: 10))),
        ),
      );
      await episodes.aid.add(
        AidGivenTableCompanion(
          childId: Value(item.childId),
          episodeId: Value(episode),
          planItemId: Value(item.id),
          // Както ги записва екранът: дозата от деня на даването.
          doseAmount: const Value('5'),
          doseUnit: const Value(DoseUnit.ml),
          doseConcentration: const Value('1 mg/ml'),
          doseFlow: const Value(null),
          doseMinutes: const Value(null),
          givenAt: Value(start.utc),
          givenAtOffset: Value(start.offsetMinutes),
        ),
      );
      await diary.go(TodayRoutes.today);
      await diary.push(EpisodeRoutes.details(episode));
      expect(find.textContaining('5 ml'), findsWidgets);
      expect(find.textContaining('2.5 ml'), findsNothing);
      // И реално даденото: двусмисленото число първо се изяснява.
      Future<AidGiven> given() async =>
          (await episodes.aid.forChild(item.childId)).single;
      await tester.tapOn(find.text('I gave a different amount'));
      final amount = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.labelText == 'What and how much you actually gave',
      );
      await tester.enterText(amount, '1,000 ml');
      await tester.pumpAndSettle();
      await tester.tapOn(find.text('Save').first);
      expect((await given()).actualAmount, isNull);
      await tester.tapOn(find.widgetWithText(ChoicePill, '1000'));
      await tester.tapOn(find.text('Save').first);
      expect((await given()).actualAmount, '1000 ml');
    });

    test('запис без снимка пада към „беше“', () {
      final item = planItem(amount: '9', times: ['09:00']);
      final then = planItemOn(item, [
        planChange(
          '2026-12-23',
          PlanChangeType.doseChanged,
          '3 ml, 08:00, пн чт',
          '9 ml, 09:00',
        ),
      ], _today);
      expect(then.amount, '3 ml');
      expect(then.times, [_eight]);
      expect(then.weekdays, {1, 4});
    });

    testWidgets(
      'поправка: дозата не минава през насрочената промяна, името да',
      (tester) async {
        final diary = await pumpDiary(tester, children: ['Първо']);
        final item = await changeFromTomorrow(tester, diary);
        await tester.tapOn(find.text('Example'));
        await tester.enterText(fieldOf('Name'), 'Correct');
        await tester.pumpAndSettle();
        await tester.tapOn(find.text('I am fixing a typing mistake'));
        await tester.tapOn(find.text('Save'));
        final fresh = (await diary.items.byId(item.id))!;
        final then = planItemOn(fresh, await changes(diary), _today);
        expect(fresh.name, 'Correct');
        expect((then.name, then.amount), ('Correct', '5'));
        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        final back = (await diary.items.byId(item.id))!;
        expect(planItemOn(back, await changes(diary), _today).name, 'Example');
      },
    );
  });

  group('Н2. двусмислено число', () {
    test('двата прочита', () {
      expect(ambiguousNumber('1,000'), (
        found: '1,000',
        whole: '1000',
        fraction: '1',
      ));
      expect(ambiguousNumber('1.250 mg/ml')?.fraction, '1.25');
      expect(ambiguousNumber('10–1,500')?.found, '1,500');
      for (final text in [
        '0,125',
        '2,5',
        '1000',
        '1,25',
        '1234,567',
        '08:00',
      ]) {
        expect(ambiguousNumber(text), isNull, reason: text);
      }
    });

    test('записаното се показва дословно', () {
      for (final code in ['bg', 'en']) {
        final l10n = lookupAppLocalizations(Locale(code));
        expect(l10n.amountText('1,000 mg'), '1,000 mg');
        expect(l10n.amountText('1.000 mg'), '1.000 mg');
      }
    });

    testWidgets('формата пита за доза и концентрация', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final item = await diary.addItem(_example());
      await diary.go(TreatmentRoutes.treatment);
      await tester.tapOn(find.text('Example'));
      await tester.enterText(fieldOf('Amount per dose'), '1,000');
      await tester.pumpAndSettle();
      await tester.tapOn(find.text('I am fixing a typing mistake'));
      await tester.tapOn(find.text('Save'));
      expect((await diary.items.byId(item.id))!.amount, '5');
      await tester.tapOn(find.widgetWithText(ChoicePill, '1000'));
      await tester.enterText(fieldOf('Strength'), '1,500 IU/ml');
      await tester.pumpAndSettle();
      await tester.tapOn(find.text('Save'));
      expect((await diary.items.byId(item.id))!.amount, '5');
      await tester.tapOn(find.widgetWithText(ChoicePill, '1,5'));
      await tester.tapOn(find.text('Save'));
      final saved = (await diary.items.byId(item.id))!;
      expect((saved.amount, saved.concentration), ('1000', '1,5 IU/ml'));
    });

    testWidgets('листът за прием пита за реалното количество', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      await diary.addItem(_example());
      await diary.push(TreatmentRoutes.intakes());
      await tester.tapOn(find.text('Example'));
      await tester.tapOn(find.text('Partly'));
      await tester.enterText(
        fieldOf('Amount actually given, optional'),
        '1,000',
      );
      await tester.pumpAndSettle();
      await tester.tapOn(find.text('Save'));
      expect(await intakes(diary), isEmpty);
      await tester.tapOn(find.widgetWithText(ChoicePill, '1'));
      await tester.tapOn(find.text('Save'));
      expect((await intakes(diary)).single.actualAmount, '1 ml');
    });
  });

  group('Н3. отметките следват приема', () {
    Future<TestDiary> open(
      WidgetTester tester,
      List<ClockTime> times, {
      List<ClockTime?> marked = const [_eight],
      Map<ClockTime, String>? amounts,
    }) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final item = await diary.addItem(
        _example(times: times).copyWith(
          amount: amounts == null ? null : const Value(null),
          amountsByTime: Value(amounts),
        ),
      );
      for (final time in marked) {
        await diary.container
            .read(intakesRepositoryProvider)
            .mark(item, _today, time, IntakeStatus.given);
      }
      await diary.go(TreatmentRoutes.treatment);
      await tester.tapOn(find.text('Example'));
      return diary;
    }

    Future<void> fix(WidgetTester tester) async {
      await tester.tapOn(find.text('I am fixing a typing mistake'));
      await tester.tapOn(find.text('Save'));
    }

    testWidgets('08:00 ↔ 20:00 с еднакво количество: нищо не се сменя', (
      tester,
    ) async {
      final diary = await open(tester, const [_eight, _evening]);
      await tester.setTime('Dose 1, time', _evening);
      await tester.setTime('Dose 2, time', _eight);
      expect(find.text('What happened?'), findsNothing);
      await tester.tapOn(find.text('Save'));
      expect(await marks(diary), {(22, _eight)});
    });

    testWidgets('08:00 ↔ 20:00 с различни количества: отметката остава', (
      tester,
    ) async {
      final diary = await open(
        tester,
        const [_eight, _evening],
        amounts: {_eight: '1', _evening: '2'},
      );
      await tester.setTime('Dose 1, time', _evening);
      await tester.setTime('Dose 2, time', _eight);
      await fix(tester);
      // Отметката е със старото количество за 08:00: пита се отделно.
      await tester.tap(find.text('Leave them as recorded'));
      await tester.pumpAndSettle();
      expect(await marks(diary), {(22, _eight)});
      final item = (await diary.items.forChild((await diary.child()).id))
          .single;
      expect(item.amountsByTime, {_eight: '2', _evening: '1'});
    });

    testWidgets('3 → 2 приема: отметката на махнатия час остава', (
      tester,
    ) async {
      final diary = await open(
        tester,
        const [_eight, _ten, _evening],
        marked: const [_evening],
      );
      await tester.tapOn(find.widgetWithText(ChoicePill, '2'));
      await fix(tester);
      expect(await marks(diary), {(22, _evening)});
    });

    testWidgets('два сменени часа: пита с изписани часове', (tester) async {
      final diary = await open(tester, const [_eight, _evening]);
      await tester.setTime('Dose 1, time', _nine);
      await tester.setTime('Dose 2, time', _ten);
      await fix(tester);
      expect(find.text('Marks at 08:00'), findsOneWidget);
      expect(find.text('It is now 09:00'), findsOneWidget);
      await tester.tap(find.text('It is now 10:00'));
      await tester.pumpAndSettle();
      expect(await marks(diary), {(22, _ten)});
    });

    testWidgets('отказ на въпроса не записва нищо', (tester) async {
      final diary = await open(tester, const [_eight, _evening]);
      await tester.setTime('Dose 1, time', _nine);
      await tester.setTime('Dose 2, time', _ten);
      await fix(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await marks(diary), {(22, _eight)});
      final item = (await diary.items.forChild((await diary.child()).id))
          .single;
      expect(item.times, [_eight, _evening]);
    });

    testWidgets('зает час: нищо не се застъпва', (tester) async {
      final diary = await open(
        tester,
        const [_eight],
        marked: const [_eight, _nine],
      );
      await tester.setTime('Time', _nine);
      await fix(tester);
      expect(await marks(diary), {(22, _eight), (22, _nine)});
    });
  });

  testWidgets('Н4. местенето пази автора, часа и устройството', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(_example());
    await IntakesRepository(
      diary.database,
      RecordStamp(
        deviceId: 'other-phone',
        author: 'Татко',
        clock: () => testNow.subtract(const Duration(hours: 5)),
      ),
    ).mark(item, _today, _eight, IntakeStatus.given);
    final before = (await intakes(diary)).single;
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.setTime('Time', _nine);
    await tester.tapOn(find.text('I am fixing a typing mistake'));
    await tester.tapOn(find.text('Save'));
    final after = (await intakes(diary)).single;
    expect(after.plannedTime, _nine);
    expect(
      (after.id, after.author, after.deviceId, after.createdAt),
      (before.id, 'Татко', 'other-phone', before.createdAt),
    );
    expect(after.revision, greaterThan(before.revision));
    expect(after.updatedAt.difference(before.updatedAt).inSeconds, 0);
  });

  group('Н7. започнат отново', () {
    Future<(TestDiary, PlanItem)> open(WidgetTester tester) async {
      final diary = await pumpDiary(
        tester,
        size: const Size(390, 3000),
        children: ['Първо'],
      );
      final item = await diary.addItem(
        _example().copyWith(endedOn: Value(Day(2026, 12, 10))),
      );
      await diary.go(TreatmentRoutes.treatment);
      await tester.tapOn(find.text('Example'));
      return (diary, item);
    }

    testWidgets('сменената доза отива в новия ред', (tester) async {
      final (diary, item) = await open(tester);
      await tester.enterText(fieldOf('Amount per dose'), '4');
      await tester.pumpAndSettle();
      await tester.setDate('Starts again from', Day(2026, 12, 20));
      await tester.tapOn(find.text('Start again from this date'));
      final items = await diary.items.forChild(item.childId);
      final next = items.singleWhere((i) => i.id != item.id);
      expect((next.amount, next.continuesId), ('4', item.id));
      expect(items.singleWhere((i) => i.id == item.id).amount, '5');
      // На едно място в плана и в картата.
      expect(find.text('Stopped'), findsNothing);
      await diary.push(EmergencyRoutes.card);
      expect(find.text('Stopped in the last 30 days'), findsNothing);
      // Спреният вече не може да се пусне втори път.
      await diary.go(TreatmentRoutes.treatment);
      await diary.push(TreatmentRoutes.edit(item.id));
      expect(find.text('Started again from 20 December 2026.'), findsOneWidget);
      expect(find.text('Start again from this date'), findsNothing);
      expect(find.text('It was not stopped'), findsNothing);
    });

    testWidgets('бъдещо начало: днес още е спрян в картата', (tester) async {
      final (diary, _) = await open(tester);
      await tester.setDate('Starts again from', Day(2026, 12, 28));
      await tester.tapOn(find.text('Start again from this date'));
      await diary.push(EmergencyRoutes.card);
      expect(find.text('Stopped in the last 30 days'), findsOneWidget);
    });
  });

  testWidgets('Н9. „Спряно е“ пита за незапазената отметка', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(_example());
    await diary.go(TreatmentRoutes.treatment);
    await tester.tapOn(find.text('Example'));
    await tester.tapOn(find.text('The doctor said not to stop it suddenly'));
    await tester.setDate('First day without it', _today);
    await tester.tapOn(find.text('Stopped from this date'));
    expect(find.text('Leave without saving?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect((await diary.items.byId(item.id))!.endedOn, isNull);
  });

  testWidgets('Н10. спиране от днес при насрочена промяна', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await changeFromTomorrow(tester, diary);
    await tester.tapOn(find.text('Example'));
    expect(
      find.textContaining('applies from 23 December', findRichText: true),
      findsOneWidget,
    );
    final field = tester.widget<DateField>(
      find.byWidgetPredicate(
        (w) => w is DateField && w.label == 'First day without it',
      ),
    );
    expect(field.first <= _today, isTrue);
    await tester.setDate('First day without it', _today);
    await tester.tapOn(find.text('Stopped from this date'));
    final stopped = (await diary.items.byId(item.id))!;
    expect((stopped.amount, stopped.concentration), ('5', '1 mg/ml'));
    expect(stopped.endedOn, _today);
    expect(
      [for (final c in await changes(diary)) (c.type, c.before)],
      [(PlanChangeType.stopped, '5 ml, 08:00')],
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final back = (await diary.items.byId(item.id))!;
    expect((back.concentration, back.endedOn), ('2 mg/ml', null));
    expect(await changes(diary), hasLength(2));
  });

  group('реален час много преди планирания', () {
    // 00:30 на 23.12 по софийско време.
    DateTime night() => DateTime.utc(2026, 12, 22, 22, 30);

    for (final (answer, day) in [
      ('Next day, 23.12', '2026-12-23'),
      ('Same day, 22.12', '2026-12-22'),
    ]) {
      testWidgets('пита за деня: $answer', (tester) async {
        final diary = await pumpDiary(
          tester,
          children: ['Първо'],
          clock: night,
        );
        await diary.addItem(_example(times: const [ClockTime(23, 30)]));
        await diary.push(TreatmentRoutes.intakes(_today));
        await tester.tapOn(find.text('Example'));
        await tester.tapOn(find.text('Given').last);
        await tester.setTime('Actual time, optional', const ClockTime(0, 20));
        await tester.tapOn(find.text('Save'));
        expect(find.text('Which day was 00:20?'), findsOneWidget);
        await tester.tap(find.text(answer).last);
        await tester.pumpAndSettle();
        expect((await intakes(diary)).single.takenAt, at(day, '00:20').utc);
      });
    }
  });

  testWidgets('14. броят се приемите до вчера, и текстът го казва', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(
      _example(times: const [_eight, _evening])
          .copyWith(startedOn: Value(Day(2026, 12, 20))),
    );
    final repository = diary.container.read(intakesRepositoryProvider);
    await repository.mark(item, Day(2026, 12, 21), _eight, IntakeStatus.given);
    await repository.mark(item, _today, _eight, IntakeStatus.given);
    await diary.go(TreatmentRoutes.treatment);
    // Два дни по два приема; днешният не влиза.
    expect(
      find.textContaining('given 1, missed 0, no record 3 of 4 due'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Counts are of single doses due in the last 30 days, up to yesterday.',
      ),
      findsOneWidget,
    );
  });
}
