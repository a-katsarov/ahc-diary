// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/treatment/intake_slots.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/records.dart' as records;
import 'plan_support.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('bg'));

  test('числото: запетая и точка, без друго', () {
    for (final text in ['1', '2,5', '2.5', '0,25', '100000']) {
      expect(isNumber(text), isTrue, reason: text);
    }
    for (final text in ['', '2,', ',5', '1.2.3', '-1', '5 mg', '1e3', 'два']) {
      expect(isNumber(text), isFalse, reason: text);
    }
  });

  test('собствена мярка се дели от числото и обратно', () {
    expect(splitAmount('2,5'), (number: '2,5', unit: null));
    expect(splitAmount('2,5 мерителни лъжици'), (
      number: '2,5',
      unit: 'мерителни лъжици',
    ));
    expect(splitAmount('колкото каже лекарят').unit, isNull);
    expect(l10n.planDose(planItem(amount: '2,5')), '2,5 ml');
    expect(l10n.planDose(planItem(amount: '2 лъжици', unit: null)), '2 лъжици');
    expect(l10n.planDose(planItem(amount: null, unit: null)), isNull);
  });

  test('минал ден ползва дозата и часовете, важали тогава', () {
    final item = planItem(amount: '9', times: ['21:00']);
    final changes = [
      planChange(
        '2026-12-10',
        PlanChangeType.doseChanged,
        '3 ml, 08:00, 20:00',
        '6 ml, 21:00',
        id: '1',
      ),
      planChange(
        '2026-12-15',
        PlanChangeType.doseChanged,
        '6 ml, 21:00',
        '9 ml, 21:00',
        id: '2',
      ),
      planChange('2026-12-20', PlanChangeType.other, 'x', 'y', id: '3'),
    ];
    PlanVersion on(String day) => planOn(l10n, item, changes, Day.parse(day));
    expect(on('2026-12-09').dose, '3 ml');
    expect(joinTimes(on('2026-12-09').times), '08:00, 20:00');
    expect(on('2026-12-10').dose, '6 ml');
    expect(on('2026-12-15').dose, '9 ml');
    expect(joinTimes(on('2026-12-22').times), '21:00');
  });

  group('приеми за деня', () {
    List<IntakeSlot> slots(
      PlanItem item,
      String day, {
      List<Intake> intakes = const [],
      List<PlanChange> changes = const [],
    }) => intakeSlots(
      l10n,
      items: [item],
      changes: changes,
      intakes: intakes,
      day: Day.parse(day),
    );

    test('часовете важат само в периода на продукта', () {
      final item = planItem(
        times: ['20:00', '08:00'],
        from: '2026-12-05',
        to: '2026-12-10',
      );
      expect(slots(item, '2026-12-04'), isEmpty);
      expect(
        [for (final slot in slots(item, '2026-12-05')) '${slot.time}'],
        ['08:00', '20:00'],
      );
      expect(slots(item, '2026-12-09'), hasLength(2));
      expect(slots(item, '2026-12-10'), isEmpty);
    });

    test('без отметка е „няма запис“, а не статус', () {
      final slot = slots(planItem(times: ['08:00']), '2026-12-05').single;
      expect(slot.intake, isNull);
    });

    test('без час има един прием през деня', () {
      expect(slots(planItem(), '2026-12-05').single.time, isNull);
    });

    test('записаното остава видимо и извън плана', () {
      final item = planItem(times: ['08:00'], to: '2026-12-05');
      final marked = records.intake('2026-12-06', IntakeStatus.given);
      final slot = slots(item, '2026-12-06', intakes: [marked]).single;
      expect(slot.intake, marked);
      expect(
        slots(
          item,
          '2026-12-06',
          intakes: [
            records.intake('2026-12-06', IntakeStatus.given, deleted: true),
          ],
        ),
        isEmpty,
      );
    });

    test('средствата при пристъп нямат приеми', () {
      expect(
        slots(planItem(role: PlanRole.duringEpisode), '2026-12-05'),
        isEmpty,
      );
    });
  });

  test('режимът се чете обратно от историята на двата езика', () {
    for (final code in ['bg', 'en']) {
      final texts = lookupAppLocalizations(Locale(code));
      for (final (amount, times, amounts, days) in [
        ('3', '', '', ''),
        ('3', '08:00, 20:00', '', '14'),
        ('3', '', '', '7'),
        (null, '08:00', '', ''),
        (null, '08:00, 20:00', '2\n3,5', ''),
        (null, '08:00, 14:00, 20:00', '2\n3,5\n2', '1234567'),
        (null, '', '', ''),
      ]) {
        final draft = planDraft(
          amount: amount,
          times: times,
          amounts: amounts,
          weekdays: days,
        );
        final text = texts.draftSchedule(draft) ?? '';
        final version = PlanVersion.parse(text);
        expect(joinTimes(version.times), times, reason: text);
        expect(joinWeekdays(version.weekdays), days, reason: text);
        expect(version.amounts.length, draftAmounts(draft).length);
        if (amounts == '') {
          expect(version.dose, amount == null ? null : '3 ml', reason: text);
        } else {
          expect(version.doseAt(const ClockTime(20, 0)), isNotNull);
          expect(version.doseAt(const ClockTime(8, 0)), '2 ml');
        }
      }
    }
    expect(
      l10n.draftDose(planDraft(times: '08:00, 20:00', amounts: '2\n3')),
      '2 + 3 ml',
    );
  });

  test('минал ден помни различните количества и дните', () {
    final item = planItem(times: ['08:00']);
    final changes = [
      planChange(
        '2026-12-10',
        PlanChangeType.doseChanged,
        '08:00 2 ml, 20:00 3 ml, пн чт',
        '3 ml, 08:00',
      ),
    ];
    List<IntakeSlot> on(String day) => intakeSlots(
      l10n,
      items: [item],
      changes: changes,
      intakes: const [],
      day: Day.parse(day),
    );
    // 7.12.2026 е понеделник.
    final slots = on('2026-12-07');
    expect([for (final slot in slots) slot.dose], ['2 ml', '3 ml']);
    expect((slots.last.number, slots.last.total), (2, 2));
    expect(on('2026-12-08'), isEmpty);
    expect(on('2026-12-11').single.dose, '3 ml');
  });
}
