// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/treatment/form_fields.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart';

// Измислени продукти: без истински имена и дози.

final _stamp = DateTime.utc(2026);

PlanItem planItem({
  String id = 'item',
  PlanRole role = PlanRole.ongoing,
  String? amount = '3',
  DoseUnit? unit = DoseUnit.ml,
  List<String> times = const [],
  String? from,
  String? to,
}) => PlanItem(
  id: id,
  childId: 'child',
  createdAt: _stamp,
  updatedAt: _stamp,
  revision: 1,
  deviceId: 'device',
  role: role,
  category: PlanCategory.medicine,
  name: 'Примерен продукт',
  amount: amount,
  unit: unit,
  times: [for (final time in times) ClockTime.parse(time)],
  reminder: false,
  startedOn: from == null ? null : Day.parse(from),
  endedOn: to == null ? null : Day.parse(to),
);

PlanDraft planDraft({
  String? amount,
  DoseUnit? unit = DoseUnit.ml,
  String times = '',
  String amounts = '',
  String weekdays = '',
  String? concentration,
  String? form,
  double? dropsPerMl,
  Day? expiresOn,
}) => (
  name: 'Примерен продукт',
  amount: amount,
  unit: unit,
  concentration: concentration,
  route: null,
  times: times,
  amounts: amounts,
  weekdays: weekdays,
  whenToGive: null,
  repeatRule: null,
  prescribedBy: null,
  brandAndBatch: null,
  cbdType: null,
  food: null,
  flow: null,
  minutes: null,
  device: null,
  source: null,
  form: form,
  dropsPerMl: dropsPerMl,
  expiresOn: expiresOn,
  reminder: false,
);

PlanChange planChange(
  String day,
  PlanChangeType type,
  String? before,
  String? after, {
  String id = 'change',
}) => PlanChange(
  id: id,
  childId: 'child',
  createdAt: _stamp,
  updatedAt: _stamp,
  revision: 1,
  deviceId: 'device',
  planItemId: 'item',
  changedOn: Day.parse(day),
  type: type,
  before: before,
  after: after,
);

/// Изчаква краткото съобщение долу, за да не закрива бутоните.
Future<void> waitForMessage(WidgetTester tester) async {
  if (find.byType(SnackBar).evaluate().isEmpty ||
      find.byType(SnackBarAction).evaluate().isNotEmpty) {
    return;
  }
  await tester.pump(const Duration(seconds: 7));
  await tester.pumpAndSettle();
}

/// Текстовото поле с този надпис.
Finder fieldOf(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is FormTextField && w.label == label),
  matching: find.byType(TextField),
);

/// Редовете без отметка, а не обяснението под картата.
final noRecord = find.text('No record');

extension FormTester on WidgetTester {
  Future<void> tapOn(Finder finder) async {
    await waitForMessage(this);
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }

  Future<void> choose(String key, String option) async {
    await tapOn(find.byKey(ValueKey(key)));
    await tap(find.text(option).last);
    await pumpAndSettle();
  }

  /// Избира стойност в поле за час или дата, без да отваря прозореца му.
  Future<void> setTime(String label, ClockTime time) async {
    widget<TimeField>(
      find.byWidgetPredicate((w) => w is TimeField && w.label == label),
    ).onChanged(time);
    await pumpAndSettle();
  }

  Future<void> setDate(String label, Day day) async {
    widget<DateField>(
      find.byWidgetPredicate((w) => w is DateField && w.label == label),
    ).onChanged(day);
    await pumpAndSettle();
  }
}

extension PlanDiary on TestDiary {
  /// Оттук нататък базата отказва всеки запис в [table].
  Future<void> failWrites(String table) async {
    for (final action in ['INSERT', 'UPDATE']) {
      await database.customStatement(
        'CREATE TRIGGER fail_${table}_$action BEFORE $action ON $table '
        "BEGIN SELECT RAISE(ABORT, 'test'); END",
      );
    }
  }

  PlanItemsRepository get items => container.read(planItemsRepositoryProvider);

  Future<Child> child() async =>
      (await container.read(childrenProvider.future)).first;

  Future<PlanItem> addItem(PlanItemsCompanion values) async {
    final id = await items.add(
      PlanItemsCompanion(
        childId: Value((await child()).id),
        role: const Value(PlanRole.ongoing),
        category: const Value(PlanCategory.medicine),
        name: const Value('Примерен продукт'),
        times: const Value([]),
        reminder: const Value(false),
      ).copyWith(
        role: values.role.present ? values.role : null,
        category: values.category.present ? values.category : null,
        name: values.name.present ? values.name : null,
        amount: values.amount,
        unit: values.unit,
        concentration: values.concentration,
        route: values.route,
        times: values.times.present ? values.times : null,
        whenToGive: values.whenToGive,
        repeatRule: values.repeatRule,
        prescribedBy: values.prescribedBy,
        brandAndBatch: values.brandAndBatch,
        amountsByTime: values.amountsByTime,
        weekdays: values.weekdays,
        cbdType: values.cbdType,
        food: values.food,
        flow: values.flow,
        minutes: values.minutes,
        oxygenDevice: values.oxygenDevice,
        oxygenSource: values.oxygenSource,
        reminder: values.reminder.present ? values.reminder : null,
        startedOn: values.startedOn,
        endedOn: values.endedOn,
      ),
    );
    return (await items.byId(id))!;
  }

  /// По един продукт от всеки вид, с история, приеми и помощ при пристъп.
  Future<void> seedPlan({bool bulgarian = true}) async {
    String t(String bg, String en) => bulgarian ? bg : en;
    final childId = (await child()).id;
    final medicine = await addItem(
      PlanItemsCompanion(
        name: Value(t('Примерно лекарство', 'Example medicine')),
        amount: const Value('2,5'),
        unit: const Value(DoseUnit.ml),
        concentration: const Value('1 mg/ml'),
        route: const Value(GivingRoute.mouth),
        times: const Value([ClockTime(8, 0), ClockTime(20, 0)]),
        reminder: const Value(true),
        startedOn: Value(Day(2026, 10, 1)),
      ),
    );
    await addItem(
      PlanItemsCompanion(
        category: const Value(PlanCategory.cbd),
        name: Value(t('Примерно масло', 'Example oil')),
        amount: Value(t('2 мерителни лъжички', '2 measuring spoons')),
        cbdType: const Value(CbdType.fullSpectrum),
        food: const Value(FoodRule.withFood),
        brandAndBatch: const Value('A-1'),
        times: const Value([ClockTime(20, 0)]),
      ),
    );
    await addItem(
      PlanItemsCompanion(
        category: const Value(PlanCategory.supplement),
        name: Value(t('Примерна добавка', 'Example supplement')),
        unit: const Value(DoseUnit.tablets),
        times: const Value([
          ClockTime(8, 0),
          ClockTime(14, 0),
          ClockTime(20, 0),
        ]),
        amountsByTime: Value({
          ClockTime(8, 0): '1',
          ClockTime(14, 0): '0,5',
          ClockTime(20, 0): '2',
        }),
        weekdays: const Value({2, 5}),
      ),
    );
    await addItem(
      PlanItemsCompanion(
        name: Value(t('Старо лекарство', 'Old medicine')),
        amount: const Value('1'),
        unit: const Value(DoseUnit.ml),
        endedOn: Value(Day(2026, 11, 3)),
      ),
    );
    final oxygen = await addItem(
      PlanItemsCompanion(
        role: const Value(PlanRole.duringEpisode),
        category: const Value(PlanCategory.oxygen),
        name: Value(t('Кислород', 'Oxygen')),
        flow: const Value('1,5'),
        minutes: const Value('2'),
        oxygenDevice: const Value(OxygenDevice.reservoirMask),
        oxygenSource: const Value(OxygenSource.smallCylinder),
        whenToGive: Value(t('По указание', 'As told')),
        prescribedBy: Value(t('д-р Пример', 'Dr Example')),
      ),
    );
    await addItem(
      PlanItemsCompanion(
        role: const Value(PlanRole.duringEpisode),
        category: const Value(PlanCategory.measure),
        name: Value(t('Тиха стая', 'Quiet room')),
      ),
    );
    await container
        .read(planChangesRepositoryProvider)
        .add(
          PlanChangesCompanion(
            childId: Value(childId),
            planItemId: Value(medicine.id),
            changedOn: Value(Day(2026, 12, 10)),
            type: const Value(PlanChangeType.doseChanged),
            before: const Value('1 ml, 09:00'),
            after: const Value('2,5 ml, 08:00, 20:00'),
            reason: Value(t('Нова преценка', 'New assessment')),
          ),
        );
    final intakes = container.read(intakesRepositoryProvider);
    await intakes.mark(
      medicine,
      Day(2026, 12, 22),
      const ClockTime(8, 0),
      IntakeStatus.partly,
      takenAt: at('2026-12-22', '08:40'),
      actualAmount: '1 ml',
    );
    await intakes.mark(
      medicine,
      Day(2026, 12, 21),
      const ClockTime(8, 0),
      IntakeStatus.given,
    );
    final start = at('2026-12-20', '10:00');
    final episodes = container.read(episodesRepositoryProvider);
    final episode = await episodes.add(
      EpisodesCompanion(
        childId: Value(childId),
        startedAt: Value(start.utc),
        startedAtOffset: Value(start.offsetMinutes),
        startPrecision: const Value(StartPrecision.seen),
        type: const Value(EpisodeType.plegia),
        endedAt: Value(start.utc.add(const Duration(hours: 1))),
      ),
    );
    await episodes.aid.add(
      AidGivenTableCompanion(
        childId: Value(childId),
        episodeId: Value(episode),
        planItemId: Value(oxygen.id),
        actualAmount: Value(t('1 л/мин', '1 L/min')),
        givenAt: Value(start.utc.add(const Duration(minutes: 5))),
        givenAtOffset: Value(start.offsetMinutes),
      ),
    );
    await tester.pumpAndSettle();
  }
}
