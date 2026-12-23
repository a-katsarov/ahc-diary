// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/labels.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/treatment/given_dose.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/stored_text.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import 'plan_support.dart';

/// Замразените надписи, по номер: всичко, което някога е записвано. В базата и
/// архива стои самият текст, затова оттук не се трие и нищо не се поправя, само
/// се добавя.
///
/// Сменена дума: новият текст се добавя тук до стария, а старият и в ключа,
/// който чете `StoredText._former`.
const _frozen = <StoredText, List<Set<String>>>{
  StoredText.units: [
    {'mg'},
    {'ml'},
    {'µg'},
    {'g'},
    {'IU'},
    {'капки', 'drops'},
    {'табл.', 'tabs.'},
    {'капс.', 'caps.'},
    {'л/мин', 'L/min'},
    {'мин', 'min'},
  ],
  StoredText.weekdays: [
    {'пн', 'Mon'},
    {'вт', 'Tue'},
    {'ср', 'Wed'},
    {'чт', 'Thu'},
    {'пт', 'Fri'},
    {'сб', 'Sat'},
    {'нд', 'Sun'},
  ],
  StoredText.fields: [
    {'Име', 'Name'},
    {'Концентрация или сила', 'Strength'},
    {'Лекарствена форма', 'Form'},
    {'Капки в 1 ml, от опаковката', 'Drops in 1 ml, from the pack'},
    {'Как се дава', 'Route'},
    {'Марка и партида', 'Brand and batch'},
    {'Вид на маслото', 'Type of oil'},
    {'Храна', 'Food'},
    {'Маска или канюли', 'Mask or cannula'},
    {'Откъде е кислородът', 'Oxygen source'},
    {'Кога се дава', 'When to give it'},
    {'Повторно даване', 'Repeat dose'},
  ],
  StoredText.routes: [
    {'през устата', 'by mouth'},
    {'в бузата', 'in the cheek (buccal)'},
    {'в носа', 'in the nose (nasal)'},
    {'ректално', 'rectal'},
    {'през сонда', 'by feeding tube'},
    {'инхалация', 'inhaled'},
    {'друго', 'other'},
  ],
  StoredText.cbdTypes: [
    {'лекарствен CBD', 'pharmaceutical CBD'},
    {'изолат', 'isolate'},
    {'без THC (broad-spectrum)', 'no THC (broad-spectrum)'},
    {'с THC (full-spectrum)', 'with THC (full-spectrum)'},
    {'не знам', 'not sure'},
  ],
  StoredText.foods: [
    {'винаги с храна', 'always with food'},
    {'винаги на гладно', 'always without food'},
    {'различно', 'varies'},
    {'не знам', 'not sure'},
  ],
  StoredText.devices: [
    {'маска с резервоар', 'reservoir mask'},
    {'обикновена маска', 'simple mask'},
    {'назални канюли', 'nasal cannula'},
    {'друго', 'other'},
  ],
  StoredText.sources: [
    {'голяма бутилка', 'large cylinder'},
    {'малка бутилка', 'small cylinder'},
    {'концентратор', 'concentrator'},
    {'друго', 'other'},
  ],
  StoredText.nothing: [
    {'няма', 'none'},
  ],
  StoredText.oxygen: [
    {'Кислород', 'Oxygen'},
  ],
};

void main() {
  final bg = lookupAppLocalizations(const Locale('bg'));
  final en = lookupAppLocalizations(const Locale('en'));
  final languages = [
    for (final locale in AppLocalizations.supportedLocales)
      lookupAppLocalizations(locale),
  ];

  for (final stored in StoredText.values) {
    test('${stored.name}: всеки записван някога текст се познава', () {
      for (final (index, texts) in _frozen[stored]!.indexed) {
        for (final text in texts) {
          for (final l10n in languages) {
            expect(
              stored.translated(l10n, text),
              stored.on(l10n)[index],
              reason:
                  '„$text“ е в стари записи. Ако думата е сменена, старият '
                  'текст се добавя в StoredText._former.',
            );
          }
        }
      }
    });

    test('${stored.name}: сегашните текстове са замразени', () {
      for (final l10n in languages) {
        final now = stored.on(l10n);
        expect(now, hasLength(_frozen[stored]!.length));
        for (final (index, text) in now.indexed) {
          expect(
            _frozen[stored]![index],
            contains(text),
            reason: 'Новият текст се добавя в _frozen, без да се трие старият.',
          );
        }
      }
    });

    test('${stored.name}: един текст значи само едно', () {
      final all = [for (final texts in _frozen[stored]!) ...texts];
      expect(all.toSet(), hasLength(all.length));
    });
  }

  test('дебитът на помощта при пристъп е със същата мярка', () {
    final flow = DoseUnit.values.length;
    for (final l10n in languages) {
      expect(
        _frozen[StoredText.units]![flow],
        contains(l10n.episodeAidFlow('').trim()),
      );
      expect(bg.amountText(l10n.episodeAidFlow('1.5')), '1,5 л/мин');
      expect(en.amountText(l10n.episodeAidFlow('1,5')), '1.5 L/min');
    }
  });

  for (final (from, to) in [(en, bg), (bg, en)]) {
    group('записано на ${from.localeName}, прочетено на ${to.localeName}:', () {
      test('количество с всяка мярка', () {
        for (final unit in DoseUnit.values) {
          expect(
            to.amountText('2 ${from.doseUnit(unit)}'),
            '2 ${to.doseUnit(unit)}',
          );
        }
        final given = [
          from.treatmentFlowValue('2'),
          from.treatmentMinutesValue('15'),
        ].join(', ');
        expect(
          to.amountText(given),
          [
            to.treatmentFlowValue('2'),
            to.treatmentMinutesValue('15'),
          ].join(', '),
        );
      });

      test('режимът: доза, часове и всеки ден от седмицата', () {
        for (var day = 1; day <= 7; day++) {
          final draft = planDraft(
            amount: '2',
            unit: DoseUnit.drops,
            times: '08:00, 20:00',
            weekdays: '$day',
          );
          final plan = PlanVersion.parse(from.draftSchedule(draft)!);
          expect(plan.weekdays, {day});
          expect(plan.times, const [ClockTime(8, 0), ClockTime(20, 0)]);
          expect(to.versionText(plan), to.draftSchedule(draft));
        }
        final mixed = planDraft(
          unit: DoseUnit.tablets,
          times: '08:00, 20:00',
          amounts: '1\n2',
          weekdays: '135',
        );
        expect(
          to.versionText(PlanVersion.parse(from.draftSchedule(mixed)!)),
          to.draftSchedule(mixed),
        );
      });

      test('всеки надпис и избор в историята', () {
        final values = {
          StoredText.routes: (AppLocalizations l) => l.treatmentRoute,
          StoredText.cbdTypes: (AppLocalizations l) => l.treatmentCbdType,
          StoredText.foods: (AppLocalizations l) => l.treatmentFood,
          StoredText.devices: (AppLocalizations l) => l.treatmentDevice,
          StoredText.sources: (AppLocalizations l) => l.treatmentSource,
        };
        for (final MapEntry(key: choices, value: label) in values.entries) {
          for (final (index, text) in choices.on(from).indexed) {
            expect(
              to.detailLine('${label(from)}: $text'),
              '${label(to)}: ${choices.on(to)[index]}',
            );
          }
        }
        for (final (index, label) in StoredText.fields.on(from).indexed) {
          final now = StoredText.fields.on(to)[index];
          expect(
            to.detailLine('$label: ${from.treatmentNothing}'),
            '$now: ${to.treatmentNothing}',
          );
          expect(to.detailLine('$label: 1 mg/ml'), '$now: 1 mg/ml');
        }
        final forms = from.detailsFormOptions.split('; ');
        expect(
          to.detailLine('${from.detailsForm}: ${forms.first}'),
          '${to.detailsForm}: ${to.detailsFormOptions.split('; ').first}',
        );
        // Написаното от човека остава, дори да прилича на надпис.
        expect(to.detailLine('бележка: нещо'), 'бележка: нещо');
        expect(to.detailLine('без двоеточие'), 'без двоеточие');
      });

      test('капките при въпроса за капки в 1 ml', () {
        GivenDose dose(double drops) =>
            GivenDose(amount: '5', unit: DoseUnit.drops, dropsPerMl: drops);
        GivenDose? corrected(String actual) => correctedDose(
          recorded: dose(20),
          old: dose(20),
          now: dose(40),
          actual: actual,
        );
        expect(corrected('4 ${from.doseUnit(DoseUnit.drops)}')?.dropsPerMl, 40);
        expect(corrected('4 ${from.doseUnit(DoseUnit.ml)}'), isNull);
      });

      test('кислород без име', () {
        final name = from.enumCategoryOxygen;
        expect(isOxygenName(name), isTrue);
        final old = planDraft(amount: '1').withName(name);
        final now = planDraft(amount: '1').withName(to.enumCategoryOxygen);
        expect(to.changedDetails(old, now), isEmpty);
        expect(to.changedDetails(old, now.withName('Друг')), [
          to.treatmentName,
        ]);
      });
    });
  }

  group('написано на ръка', () {
    const same = {
      DoseUnit.drops: ['1 капка', 'капка', '1 drop', '5капки', '½ Капка'],
      DoseUnit.tablets: ['1 табл', '1 таблетка', '1 tablet', '2 tabs'],
      DoseUnit.capsules: ['1 капс', '1 капсула', '1 capsule', '2 caps'],
      DoseUnit.ml: ['1 мл', '1 милилитър', '1 mL', '1 millilitre'],
      DoseUnit.mg: ['1 мг', '1 милиграм', '1 milligram'],
      DoseUnit.mcg: ['1 мкг', '1 mcg', '1 \u03bcg', '1 \u00b5g'],
      DoseUnit.g: ['1 г', '1 грам', '1 gram'],
      DoseUnit.iu: ['1 IU', '1 МЕ'],
    };
    final number = RegExp(r'^[\d½\s]*');

    test('точните форми са същата мярка, останалото е непознато', () {
      for (final MapEntry(key: unit, value: texts) in same.entries) {
        for (final text in texts) {
          expect(unitIn(text.replaceFirst(number, '')), unit, reason: text);
        }
      }
      for (final text in ['капкомер', 'капачка', 'droplet', 'табло', 'л', '']) {
        expect(unitIn(text), isNull, reason: text);
      }
    });

    test('въпросът за капките в 1 ml идва само при капки', () {
      GivenDose dose(double drops, DoseUnit unit) =>
          GivenDose(amount: '5', unit: unit, dropsPerMl: drops);
      bool asks(String actual, {DoseUnit planned = DoseUnit.drops}) =>
          correctedDose(
            recorded: dose(20, planned),
            old: dose(20, planned),
            now: dose(40, planned),
            actual: actual,
          ) !=
          null;
      for (final MapEntry(key: unit, value: texts) in same.entries) {
        for (final text in texts) {
          expect(asks(text), unit == DoseUnit.drops, reason: text);
        }
      }
      // Само число е в мярката от плана.
      expect(asks('4'), isTrue);
      expect(asks('4 капачки'), isFalse);
    });

    test('показва се каквото е написано', () {
      for (final l10n in languages) {
        for (final text in ['1 капка', 'капка', '1 drop', '1 табл', '1 мл']) {
          expect(l10n.amountText(text), text);
        }
      }
    });
  });

  test('еднакво количество на два езика не е различна отметка', () {
    Intake mark(String id, String amount) => Intake(
      id: id,
      childId: 'child',
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      revision: 1,
      deviceId: id,
      planItemId: 'item',
      day: Day(2026, 12, 22),
      plannedTime: const ClockTime(8, 0),
      status: IntakeStatus.partly,
      actualAmount: amount,
    );
    bool differ(String a, String b) => intakeMarks([
      mark('a', a),
      mark('b', b),
    ], amountKey: amountKey).single.detailsDiffer;
    expect(differ('5 капки', '5 drops'), isFalse);
    expect(differ('2,5 ml', '2.5 ml'), isFalse);
    expect(differ('1 капка', '1 drop'), isFalse);
    expect(differ('1 табл', '1 tabs.'), isFalse);
    expect(differ('5 капки', '6 drops'), isTrue);
    expect(differ('5 капки', '5 ml'), isTrue);
  });
}

extension on PlanDraft {
  PlanDraft withName(String name) => (
    name: name,
    amount: amount,
    unit: unit,
    concentration: concentration,
    route: route,
    times: times,
    amounts: amounts,
    weekdays: weekdays,
    whenToGive: whenToGive,
    repeatRule: repeatRule,
    prescribedBy: prescribedBy,
    brandAndBatch: brandAndBatch,
    cbdType: cbdType,
    food: food,
    flow: flow,
    minutes: minutes,
    device: device,
    source: source,
    form: form,
    dropsPerMl: dropsPerMl,
    expiresOn: expiresOn,
    reminder: reminder,
  );
}
