// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/notification_gateway.dart';
import 'package:ahc_diary/data/device/reminder_plan.dart';
import 'package:ahc_diary/data/device/reminder_queue.dart';
import 'package:ahc_diary/data/device/reminder_service.dart';
import 'package:ahc_diary/data/device/reminder_settings.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/days_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';

import '../../support/records.dart';
import 'device_fakes.dart';

// Измислени продукти и имена.

void main() {
  late AppDatabase database;
  late Directory folder;
  late FakeNotifications phone;
  late DateTime now;
  late ReminderSettings settings;
  late String childId;
  var language = 'bg';

  RecordStamp stamp() => RecordStamp(deviceId: 'device', clock: () => now);

  ReminderService service() => ReminderService(
    database: database,
    stamp: stamp(),
    zone: zone,
    settings: () => settings,
    texts: () => lookupAppLocalizations(Locale(language)),
    gateway: phone,
    queue: ReminderQueue(folder),
  );

  void setClock(String day, String time) => now = at(day, time).utc;

  Future<PlanItem> addItem(List<String> times, {String? name}) async {
    final items = PlanItemsRepository(database, stamp());
    final id = await items.add(
      PlanItemsCompanion(
        childId: Value(childId),
        role: const Value(PlanRole.ongoing),
        category: const Value(PlanCategory.medicine),
        name: Value(name ?? 'Примерен продукт'),
        times: Value([for (final time in times) ClockTime.parse(time)]),
        reminder: const Value(true),
      ),
    );
    return (await items.byId(id))!;
  }

  Future<List<Intake>> intakes() =>
      IntakesRepository(database, stamp()).forChild(childId);

  ReminderSlot firstDose() => phone.of(ReminderKind.doses).first.payload.slot;

  ReminderAction given(ReminderSlot slot) =>
      ReminderAction(ReminderActionType.given, slot, now);
  ReminderAction snooze(ReminderSlot slot) =>
      ReminderAction(ReminderActionType.snooze, slot, now);

  setUp(() async {
    setClock('2026-12-22', '12:00');
    settings = const ReminderSettings();
    language = 'bg';
    database = AppDatabase(NativeDatabase.memory());
    folder = await Directory.systemTemp.createTemp('reminders');
    phone = FakeNotifications();
    childId = await ChildrenRepository(database, stamp()).add(
      ChildrenCompanion(
        name: const Value('Измислено'),
        birthDate: Value(Day(2020, 1, 1)),
        avatarColor: const Value(0),
      ),
    );
  });

  tearDown(() async {
    await database.close();
    await folder.delete(recursive: true);
  });

  test('второ пренареждане без промяна не подава нищо', () async {
    await addItem(['14:00']);
    await service().sync();
    final count = phone.scheduled;
    expect(count, phone.waiting.length);
    await service().sync();
    expect(phone.scheduled, count);
  });

  test('след рестарт на телефона всичко се подава наново', () async {
    await addItem(['14:00']);
    await service().sync();
    final count = phone.scheduled;
    await service().sync(renew: const Duration(days: 400));
    expect(phone.scheduled, 2 * count);
  });

  test(
    'след принудително спиране се насрочват всички, не само близките',
    () async {
      await service().sync();
      final all = {...phone.waiting.keys};
      expect(phone.of(ReminderKind.daily), hasLength(28));
      expect(phone.of(ReminderKind.resume), hasLength(2));
      phone.forceStop();
      expect(phone.armed, isEmpty);
      // Както при отваряне на приложението.
      await service().sync(renew: const Duration(hours: 36));
      expect({for (final notice in phone.armed) notice.id}, all);
      // Второто отваряне не подава нищо излишно.
      final count = phone.scheduled;
      await service().sync();
      expect(phone.scheduled, count);
    },
  );

  test('предупрежденията, че скоро спират, се подават първи', () async {
    await service().sync();
    expect(
      [for (final n in phone.order.take(3)) n.payload.slot.kind],
      [ReminderKind.resume, ReminderKind.resume, ReminderKind.daily],
    );
  });

  test('отнета ключалка: нищо по стари записи, после отначало', () async {
    final item = await addItem(['14:00']);
    var taken = false;
    phone.beforeSchedule = () async {
      if (taken) return;
      taken = true;
      // Друг е взел ключалката, а приемът вече е отбелязан.
      final lock = File('${folder.path}/lock')
        ..writeAsStringSync('$pid друг ${now.millisecondsSinceEpoch}');
      await IntakesRepository(database, stamp()).mark(
        item,
        Day(2026, 12, 22),
        const ClockTime(14, 0),
        IntakeStatus.given,
      );
      lock.deleteSync();
    };
    await service().sync();
    expect(
      phone
          .of(ReminderKind.doses)
          .where((n) => n.payload.slot.day == Day(2026, 12, 22)),
      isEmpty,
    );
    expect(phone.of(ReminderKind.doses), isNotEmpty);
    expect(folder.listSync(), isEmpty);
  });

  test('попълненият ден маха чакащото и показаното', () async {
    await service().sync();
    setClock('2026-12-22', '20:31');
    phone.showDue(now);
    expect(phone.onScreen, hasLength(1));
    await DayEntriesRepository(database, stamp()).save(
      childId,
      Day(2026, 12, 22),
      const DayEntriesCompanion(episodeStatus: Value(EpisodeDayStatus.none)),
    );
    await service().sync();
    expect(phone.onScreen, isEmpty);
    expect(
      phone.of(ReminderKind.daily).first.payload.slot.day,
      Day(2026, 12, 23),
    );
  });

  test('спряно лекарство и друг час', () async {
    settings = const ReminderSettings(daily: false);
    final item = await addItem(['14:00']);
    await service().sync();
    final items = PlanItemsRepository(database, stamp());
    await items.patch(
      item.id,
      const PlanItemsCompanion(times: Value([ClockTime(15, 0)])),
    );
    await service().sync();
    expect(firstDose().time, const ClockTime(15, 0));
    expect(
      phone.of(ReminderKind.doses).map((n) => n.payload.slot.time).toSet(),
      {const ClockTime(15, 0)},
    );
    await items.patch(
      item.id,
      PlanItemsCompanion(endedOn: Value(Day(2026, 12, 22))),
    );
    await service().sync();
    expect(phone.waiting, isEmpty);
  });

  test('„Дадено“ записва всички продукти в часа, веднъж', () async {
    final first = await addItem(['14:00']);
    final second = await addItem(['14:00', '20:00']);
    await service().sync();
    setClock('2026-12-22', '14:05');
    phone.showDue(now);
    final slot = firstDose();
    // Двойно натискане, преди първото да е свършило.
    final running = service();
    await Future.wait([
      running.handle(given(slot)),
      running.handle(given(slot)),
    ]);
    // И още веднъж от друг процес.
    await service().handle(given(slot));

    final saved = await intakes();
    expect(saved.map((i) => i.planItemId).toSet(), {first.id, second.id});
    expect(saved, hasLength(2));
    for (final intake in saved) {
      expect(intake.day, Day(2026, 12, 22));
      expect(intake.plannedTime, const ClockTime(14, 0));
      expect(intake.status, IntakeStatus.given);
      // Реалният час не се измисля.
      expect(intake.takenAt, isNull);
    }
    expect(phone.onScreen, isEmpty);
    expect(folder.listSync(), isEmpty);
    expect(firstDose().time, const ClockTime(20, 0));
  });

  test('„Дадено“ отбелязва само приема за този час', () async {
    final item = await addItem(['08:00', '14:00', '20:00']);
    setClock('2026-12-22', '07:00');
    await service().sync();
    await service().handle(given(firstDose()));
    expect((await intakes()).single.plannedTime, const ClockTime(8, 0));
    // Другите два приема за деня продължават да чакат.
    expect(
      [
        for (final n in phone.of(ReminderKind.doses))
          if (n.payload.slot.day == Day(2026, 12, 22) &&
              n.payload.stage == ReminderStage.first)
            (n.payload.slot.time, n.payload.slot.itemIds.single),
      ],
      [(const ClockTime(14, 0), item.id), (const ClockTime(20, 0), item.id)],
    );
  });

  test('за пациент няма напомняния и „Дадено“ не пише', () async {
    await addItem(['14:00']);
    await service().sync();
    final slot = firstDose();
    await database.customStatement("UPDATE children SET origin = 'patient'");
    await service().handle(given(slot));
    expect(phone.waiting, isEmpty);
    expect(await intakes(), isEmpty);
    expect(folder.listSync(), isEmpty);
  });

  test('смяна на дните маха чакащото за недължимия ден', () async {
    settings = const ReminderSettings(daily: false);
    final item = await addItem(['14:00']);
    await service().sync();
    // 22.12.2026 е вторник; остават понеделник и четвъртък.
    await PlanItemsRepository(
      database,
      stamp(),
    ).patch(item.id, const PlanItemsCompanion(weekdays: Value({1, 4})));
    await service().sync();
    expect(
      phone
          .of(ReminderKind.doses)
          .map((n) => n.payload.slot.day.weekday)
          .toSet(),
      {1, 4},
    );
  });

  group('еднакъв час в два дни, без пренареждане между тях', () {
    late ReminderSlot monday;
    late ReminderSlot tuesday;

    setUp(() async {
      settings = const ReminderSettings(daily: false);
      phone.removesExpired = false;
      await addItem(['08:00'], name: 'Първи');
      setClock('2026-12-21', '07:00');
      await service().sync();
      // Телефонът показва и двете; приложението не е отваряно.
      setClock('2026-12-22', '08:05');
      phone.showDue(now);
      final slots = [
        for (final notice in phone.onScreen.values)
          if (notice.payload.stage == ReminderStage.first) notice.payload.slot,
      ];
      monday = slots.firstWhere((s) => s.day == Day(2026, 12, 21));
      tuesday = slots.firstWhere((s) => s.day == Day(2026, 12, 22));
    });

    test('на iPhone заглавията са различни', () {
      expect(
        {
          for (final notice in phone.onScreen.values)
            if (notice.payload.stage == ReminderStage.first) notice.title,
        },
        {
          'понеделник, 08:00: време е за прием',
          'вторник, 08:00: време е за прием',
        },
      );
    });

    test('„Дадено“ на старото не се записва и се казва', () async {
      final running = service();
      await running.handle(given(monday));
      expect(await intakes(), isEmpty);
      expect(running.unclear?.day, Day(2026, 12, 21));
      final told = phone.onScreen[monday.id(ReminderStage.unclear)]!;
      expect(told.title, 'Не е записано: понеделник, 08:00');
      expect(ReminderButtonSet.of(told.payload).buttons, isEmpty);
      // Остава и след ново пренареждане, и след рестарт.
      final later = service();
      await later.sync();
      expect(later.unclear?.day, Day(2026, 12, 21));
      expect(phone.onScreen, contains(told.id));

      // Новото си остава и се записва за своя ден.
      await later.handle(given(tuesday));
      expect((await intakes()).single.day, Day(2026, 12, 22));
      expect(later.unclear?.day, Day(2026, 12, 21));

      await later.dismissUnclear();
      expect(later.unclear, isNull);
      expect(phone.onScreen, isNot(contains(told.id)));
      expect(folder.listSync(), isEmpty);
    });

    test(
      'докоснато навреме, но записано по-късно: важи часът на докосването',
      () async {
        await ReminderService.enqueue(
          ReminderQueue(folder),
          phone,
          ReminderAction(
            ReminderActionType.given,
            monday,
            at('2026-12-22', '07:59').utc,
          ),
          lookupAppLocalizations(const Locale('bg')),
          zone,
        );
        final running = service();
        await running.sync();
        expect((await intakes()).single.day, Day(2026, 12, 21));
        expect(running.unclear, isNull);
      },
    );

    test('отбелязано от родителя: повече не се казва', () async {
      final running = service();
      await running.handle(given(monday));
      final item = (await PlanItemsRepository(
        database,
        stamp(),
      ).byId(monday.itemIds.single))!;
      await IntakesRepository(
        database,
        stamp(),
      ).mark(item, monday.day, monday.time, IntakeStatus.missed);
      await running.sync();
      expect(running.unclear, isNull);
      expect(phone.onScreen, isNot(contains(monday.id(ReminderStage.unclear))));
    });

    test('изтриване на детето маха и показаните известия', () async {
      settings = ReminderSettings(
        backupWeeks: 1,
        lastBackups: {childId: at('2026-12-15', '09:00').utc},
      );
      phone.waiting.clear();
      phone.onScreen.clear();
      setClock('2026-12-22', '07:00');
      await service().sync();
      setClock('2026-12-22', '11:05');
      phone.showDue(now);
      final running = service();
      await running.handle(given(monday));
      Set<(ReminderKind, ReminderStage)> shown() => {
        for (final notice in phone.onScreen.values)
          (notice.payload.slot.kind, notice.payload.stage),
      };
      expect(
        shown(),
        containsAll([
          (ReminderKind.doses, ReminderStage.first),
          (ReminderKind.doses, ReminderStage.unclear),
          (ReminderKind.backup, ReminderStage.first),
        ]),
      );

      await ChildrenRepository(database, stamp()).deleteForever(childId);
      await running.sync();
      expect(shown(), isEmpty);
      expect(phone.waiting, isEmpty);
      expect(running.unclear, isNull);

      // Докоснато точно преди да изчезне: нищо не се записва и не се връща.
      await running.handle(given(tuesday));
      await running.handle(snooze(tuesday));
      expect(
        await IntakesRepository(database, stamp()).allWithDeleted(),
        isEmpty,
      );
      expect(phone.waiting, isEmpty);
      expect(phone.onScreen, isEmpty);
      expect(running.unclear, isNull);
      expect(running.unsaved, 0);
    });

    test('и когато напомнянето вече е изключено', () async {
      await PlanItemsRepository(database, stamp()).patch(
        monday.itemIds.single,
        const PlanItemsCompanion(reminder: Value(false)),
      );
      await service().handle(given(monday));
      expect(await intakes(), isEmpty);
    });
  });

  test('промяна „от утре“: в отметката е днешната доза', () async {
    final items = PlanItemsRepository(database, stamp());
    final item = await addItem(['14:00']);
    await items.patch(
      item.id,
      const PlanItemsCompanion(amount: Value('1'), unit: Value(DoseUnit.ml)),
    );
    final before = (await items.byId(item.id))!;
    // Продуктът вече носи утрешната доза, старата е в историята.
    await items.patch(item.id, const PlanItemsCompanion(amount: Value('2')));
    await PlanChangesRepository(database, stamp()).add(
      PlanChangesCompanion(
        childId: Value(childId),
        planItemId: Value(item.id),
        changedOn: Value(Day(2026, 12, 23)),
        type: const Value(PlanChangeType.doseChanged),
        previous: Value(takeSnapshot(before)),
      ),
    );
    await service().sync();
    final today = firstDose();
    await service().handle(given(today));
    setClock('2026-12-23', '14:05');
    await service().handle(
      given(
        ReminderSlot(today.kind, Day(2026, 12, 23), today.time, today.itemIds),
      ),
    );
    final doses = {
      for (final intake in await intakes())
        intake.day.day: (intake.doseAmount, intake.doseUnit),
    };
    expect(doses, {22: ('1', DoseUnit.ml), 23: ('2', DoseUnit.ml)});
  });

  test('„Дадено“ не сменя вече даден отговор', () async {
    final item = await addItem(['14:00']);
    await service().sync();
    final slot = firstDose();
    await IntakesRepository(database, stamp()).mark(
      item,
      Day(2026, 12, 22),
      const ClockTime(14, 0),
      IntakeStatus.partly,
    );
    await service().handle(given(slot));
    expect((await intakes()).single.status, IntakeStatus.partly);
  });

  test('„Дадено“ след полунощ е за деня от плана', () async {
    await addItem(['23:50']);
    await service().sync();
    final slot = firstDose();
    setClock('2026-12-23', '00:20');
    await service().handle(given(slot));
    expect((await intakes()).single.day, Day(2026, 12, 22));
  });

  test('докоснатото се запазва и когато базата не се отваря', () async {
    await addItem(['14:00']);
    await service().sync();
    final slot = firstDose();
    // Само опашката: така е при заключено хранилище на ключа.
    await ReminderService.enqueue(
      ReminderQueue(folder),
      phone,
      given(slot),
      lookupAppLocalizations(const Locale('bg')),
      zone,
    );
    expect(await intakes(), isEmpty);
    expect(phone.waiting.containsKey(slot.id(ReminderStage.repeat)), isFalse);
    final text = File(folder.listSync().single.path).readAsStringSync();
    expect(text, isNot(contains('Примерен')));
    expect(text, isNot(contains('Измислено')));

    await service().sync();
    expect(await intakes(), hasLength(1));
    expect(folder.listSync(), isEmpty);
  });

  test('отложеното идва и когато базата не се отваря', () async {
    await addItem(['14:00']);
    await service().sync();
    final slot = firstDose();
    setClock('2026-12-22', '14:05');
    await ReminderService.enqueue(
      ReminderQueue(folder),
      phone,
      snooze(slot),
      lookupAppLocalizations(const Locale('bg')),
      zone,
    );
    final notice = phone.waiting[slot.id(ReminderStage.snoozed)]!;
    expect(notice.payload.at, at('2026-12-22', '14:20').utc);
    expect(notice.title, '14:00: време е за прием');
  });

  test('неуспял запис: остава, казва се и не спира напомнянията', () async {
    await addItem(['14:00', '20:00']);
    await service().sync();
    final slot = firstDose();
    await database.customStatement(
      "CREATE TRIGGER full BEFORE INSERT ON intakes "
      "BEGIN SELECT RAISE(ABORT, 'full'); END",
    );
    final running = service();
    await running.handle(given(slot));
    expect(running.unsaved, 1);
    expect(folder.listSync(), hasLength(1));
    // За даденото не се подканя пак, другият прием остава.
    expect(
      phone.of(ReminderKind.doses).first.payload.slot.time,
      const ClockTime(20, 0),
    );

    await database.customStatement('DROP TRIGGER full');
    await running.sync();
    expect(running.unsaved, 0);
    expect(await intakes(), hasLength(1));
    expect(folder.listSync(), isEmpty);
  });

  test('изтрито лекарство и развален файл не спират опашката', () async {
    final gone = await addItem(['14:00']);
    final kept = await addItem(['14:00']);
    await service().sync();
    final slot = firstDose();
    await PlanItemsRepository(database, stamp()).remove(gone.id);
    File('${folder.path}/0.json').writeAsStringSync('{');
    final running = service();
    await running.handle(given(slot));
    expect((await intakes()).single.planItemId, kept.id);
    // Може да е било „Дадено“: казва се един ден, после се чисти.
    final bad = File('${folder.path}/0.json.bad')..setLastModifiedSync(now);
    await running.sync();
    expect(running.unsaved, 1);
    now = now.add(const Duration(hours: 25));
    await running.sync();
    expect(running.unsaved, 0);
    expect(bad.existsSync(), isFalse);
  });

  test('„След 15 мин“ идва веднъж и оцелява при рестарт', () async {
    settings = const ReminderSettings(daily: false);
    await addItem(['14:00']);
    await service().sync();
    setClock('2026-12-22', '14:10');
    phone.showDue(now);
    final slot = phone.onScreen.values.first.payload.slot;
    await service().handle(snooze(slot));
    expect(phone.onScreen, isEmpty);
    final next = phone.of(ReminderKind.doses).first;
    expect(next.payload.at, at('2026-12-22', '14:25').utc);

    phone.waiting.clear();
    await service().sync(renew: const Duration(days: 400));
    expect(phone.of(ReminderKind.doses).first.id, next.id);

    // Отложеното вече е на екрана: пренареждане не бива да го маха.
    setClock('2026-12-22', '14:26');
    phone.showDue(now);
    expect(phone.onScreen.keys, [next.id]);
    await service().sync();
    await service().sync(renew: const Duration(days: 400));
    expect(phone.onScreen.keys, [next.id]);

    // Отбелязано междувременно: отложеното отпада.
    await service().handle(given(slot));
    expect(phone.onScreen, isEmpty);
    expect(
      phone.of(ReminderKind.doses).first.payload.slot.day,
      Day(2026, 12, 23),
    );
    // След ден файлът се чисти.
    setClock('2026-12-23', '15:00');
    await service().sync();
    expect(folder.listSync(), isEmpty);
  });

  test('„След 1 час“ за дневния запис', () async {
    await service().sync();
    setClock('2026-12-22', '20:40');
    phone.showDue(now);
    await service().handle(snooze(phone.onScreen.values.first.payload.slot));
    final next = phone.of(ReminderKind.daily);
    expect(next.first.payload.at, at('2026-12-22', '21:40').utc);
    expect(next[1].payload.slot.day, Day(2026, 12, 23));
  });

  test('името е скрито, докато родителят не го разреши', () async {
    await addItem(['14:00'], name: 'Първи');
    await addItem(['14:00'], name: 'Втори');
    await service().sync();
    final hidden = phone.of(ReminderKind.doses).first;
    expect(
      (hidden.title, hidden.body, hidden.payload.showsName),
      (
        '14:00: време е за прием',
        '2 продукта. Отворете, за да видите подробности.',
        false,
      ),
    );
    settings = const ReminderSettings(doseNames: true);
    await service().sync();
    final shown = phone.of(ReminderKind.doses).first;
    expect(
      (shown.title, shown.body, shown.payload.showsName),
      ('14:00: време е за прием', 'Първи, Втори. 2 продукта.', true),
    );
    for (final notice in phone.waiting.values) {
      final text = '${notice.title} ${notice.body} ${notice.payload.encode()}';
      expect(text, isNot(contains('Измислено')));
    }
  });

  test('скриване на името сменя и вече показаното известие', () async {
    await addItem(['14:00'], name: 'Първи');
    settings = const ReminderSettings(doseNames: true);
    await service().sync();
    setClock('2026-12-22', '14:05');
    phone.showDue(now);
    expect(phone.onScreen.values.single.body, contains('Първи'));
    settings = const ReminderSettings();
    await service().sync();
    final notice = phone.onScreen.values.single;
    expect(notice.title, '14:00: време е за прием');
    expect(notice.body, isNot(contains('Първи')));
    expect(notice.payload.showsName, isFalse);
    // Първото изчезва в 14:30, когато идва повторното: остават 25 минути.
    expect(notice.payload.expiresAfter, const Duration(minutes: 25));
    // Втори път няма какво да се сменя.
    await service().sync();
    expect(phone.replaced, 1);
  });

  test('следващият прием маха старото, чуждият не', () async {
    settings = const ReminderSettings(daily: false);
    await addItem(['08:00', '20:00']);
    await addItem(['12:00']);
    setClock('2026-12-22', '07:00');
    await service().sync();
    for (final time in ['08:31', '12:31']) {
      setClock('2026-12-22', time);
      phone.showDue(now);
      await service().sync();
    }
    Set<ClockTime> times() => {
      for (final n in phone.onScreen.values) n.payload.slot.time,
    };
    expect(times(), {const ClockTime(8, 0), const ClockTime(12, 0)});
    setClock('2026-12-22', '20:00');
    phone.showDue(now);
    await service().sync();
    expect(times(), {const ClockTime(12, 0), const ClockTime(20, 0)});
    // Старият прием остава без запис, не „пропуснат“.
    expect(await intakes(), isEmpty);
  });

  test('на Android известието само изчезва при следващия прием', () async {
    settings = const ReminderSettings(daily: false, dosesRepeat: false);
    await addItem(['14:00', '20:00']);
    await service().sync();
    expect(
      phone.of(ReminderKind.doses).first.payload.expiresAfter,
      const Duration(hours: 6),
    );
  });

  test('след полунощ часът е с „вчера“', () async {
    settings = const ReminderSettings(daily: false);
    await addItem(['23:50']);
    await service().sync();
    final [first, repeat, ...] = phone.of(ReminderKind.doses);
    expect(first.title, '23:50: време е за прием');
    expect(repeat.title, 'Вчера, 23:50: време е за прием');
  });

  test('две деца в един час: без „Дадено“, един продукт: „Дадено“', () async {
    final texts = lookupAppLocalizations(const Locale('bg'));
    List<String> buttons() {
      final set = ReminderButtonSet.of(
        phone.of(ReminderKind.doses).first.payload,
      );
      return [for (final button in set.buttons) set.label(texts, button)];
    }

    await addItem(['14:00']);
    await service().sync();
    expect(buttons(), ['Дадено', 'След 15 мин']);
    await addItem(['14:00']);
    await service().sync();
    expect(buttons(), ['Всички дадени', 'След 15 мин']);

    final first = childId;
    childId = await ChildrenRepository(database, stamp()).add(
      ChildrenCompanion(
        name: const Value('Друго'),
        birthDate: Value(Day(2021, 1, 1)),
        avatarColor: const Value(1),
      ),
    );
    await addItem(['14:00']);
    await service().sync();
    childId = first;
    final notice = phone.of(ReminderKind.doses).first;
    expect(buttons(), ['След 15 мин']);
    expect(notice.payload.slot.children, 2);
    expect(
      notice.body,
      startsWith(
        lookupAppLocalizations(const Locale('bg')).settingsNoticeFamily(3, 2),
      ),
    );
  });

  test('едно отказано известие не спира останалите и се брои', () async {
    settings = const ReminderSettings(daily: false);
    await addItem(['14:00', '20:00']);
    phone.refuses = (n) => n.payload.slot.time == const ClockTime(14, 0);
    final running = service();
    await running.sync();
    expect(running.refused, greaterThan(0));
    expect(firstDose().time, const ClockTime(20, 0));
    phone.refuses = null;
    await running.sync();
    expect(running.refused, 0);
    expect(firstDose().time, const ClockTime(14, 0));
  });

  test('отказана точна аларма: идва неточна, без тревога', () async {
    await addItem(['14:00']);
    phone.refuses = (n) => n.payload.exact;
    final running = service();
    await running.sync();
    expect(running.refused, 0);
    expect(phone.of(ReminderKind.doses).first.payload.exact, isFalse);
    // Щом телефонът разреши, минава на точна.
    phone.refuses = null;
    await running.sync();
    expect(phone.of(ReminderKind.doses).first.payload.exact, isTrue);
  });

  test('след рестарт: казва се веднъж, че приемът не е отбелязан', () async {
    settings = const ReminderSettings(daily: false);
    await addItem(['08:00']);
    setClock('2026-12-22', '09:00');
    const everything = Duration(days: 400);
    await service().sync(renew: everything, catchUp: true);
    final notice = phone.of(ReminderKind.doses).first;
    expect(notice.title, 'Не е отбелязан приемът в 08:00');
    expect(notice.payload.stage, ReminderStage.missed);
    expect(notice.payload.at.isAfter(now), isTrue);
    expect(ReminderButtonSet.of(notice.payload).buttons, [
      ReminderButtons.given,
    ]);
    // Обикновено пренареждане преди да е дошло не го маха.
    await service().sync();
    expect(phone.waiting.containsKey(notice.id), isTrue);

    setClock('2026-12-22', '09:05');
    phone.showDue(now);
    await service().sync();
    expect(phone.onScreen.keys, [notice.id]);
    // Махнато от човека: нова смяна на часа не го връща.
    phone.onScreen.clear();
    await service().sync(renew: everything, catchUp: true);
    expect(
      phone
          .of(ReminderKind.doses)
          .where((n) => n.payload.stage == ReminderStage.missed),
      isEmpty,
    );
  });

  test('казаното за пропуснати се чисти след два дни', () async {
    await addItem(['08:00']);
    setClock('2026-12-22', '09:00');
    await service().sync(catchUp: true);
    expect(ReminderQueue(folder).readMissed(), hasLength(1));
    setClock('2026-12-24', '09:01');
    await service().sync();
    expect(ReminderQueue(folder).readMissed(), isEmpty);
  });

  test('показано известие не се дублира при смяна на зоната', () async {
    settings = const ReminderSettings(daily: false);
    await addItem(['08:00']);
    setClock('2026-12-22', '07:00');
    await service().sync();
    setClock('2026-12-22', '08:40');
    phone.showDue(now);
    await service().sync(catchUp: true);
    expect(
      phone
          .of(ReminderKind.doses)
          .where((n) => n.payload.stage == ReminderStage.missed),
      isEmpty,
    );
  });

  test('никъде в известията няма дума за болестта', () {
    final forbidden = RegExp(
      'AHC|хемиплег|hemipleg|пристъп|episode|seizure|гърч|дистон|dyston',
      caseSensitive: false,
    );
    for (final code in ['bg', 'en']) {
      final texts = lookupAppLocalizations(Locale(code));
      for (final text in [
        for (final kind in ReminderKind.values)
          for (final stage in ReminderStage.values)
            for (final children in [1, 2])
              '${noticeText(texts, ReminderSlot(kind, Day(2026, 12, 22), const ClockTime(8, 0), const ['a', 'b'], children), stage: stage)}',
        texts.settingsNoticeAllGiven,
        texts.settingsChannelDaily,
        texts.settingsChannelDoses,
        texts.settingsChannelBackup,
        texts.settingsNoticeFill,
        texts.settingsNoticeGiven,
        texts.settingsNoticeInHour,
        texts.settingsNoticeInMinutes,
        texts.settingsUnlockReason,
        texts.settingsLockedTitle,
        texts.settingsLockedBody,
      ]) {
        expect(text, isNot(matches(forbidden)));
      }
    }
  });

  group('напомняне за архив', () {
    void every(int weeks, [DateTime? last]) => settings = ReminderSettings(
      backupWeeks: weeks,
      backupSince: now,
      lastBackups: {childId: ?last},
    );

    test('най-много едно чака и не измества прием', () async {
      await addItem(['08:00', '14:00', '20:00']);
      phone.limit = 20;
      settings = const ReminderSettings(daily: false);
      await service().sync();
      final before = phone.of(ReminderKind.doses).map((n) => n.id).toList();
      expect(phone.of(ReminderKind.backup), isEmpty);

      settings = ReminderSettings(
        daily: false,
        backupWeeks: 1,
        backupSince: now,
      );
      await service().sync();
      await service().sync();
      expect(phone.of(ReminderKind.backup), hasLength(1));
      expect(phone.of(ReminderKind.doses).map((n) => n.id), before);
      final notice = phone.of(ReminderKind.backup).single;
      expect(notice.payload.exact, isFalse);
      expect('${notice.title} ${notice.body}', isNot(contains('Измислено')));
    });

    test('новият архив мести чакащото и маха показаното', () async {
      every(1);
      await service().sync();
      setClock('2026-12-29', '11:05');
      phone.showDue(now);
      expect(phone.onScreen, hasLength(greaterThan(0)));
      bool shown() => phone.onScreen.values.any(
        (n) => n.payload.slot.kind == ReminderKind.backup,
      );
      expect(shown(), isTrue);
      // Още няма архив: показаното стои, другото е след цял период.
      settings = ReminderSettings(
        backupWeeks: 1,
        backupSince: at('2026-12-22', '12:00').utc,
      );
      await service().sync();
      expect(shown(), isTrue);
      expect(
        phone.of(ReminderKind.backup).single.payload.slot.day,
        Day(2027, 1, 5),
      );
      setClock('2026-12-30', '09:00');
      every(1, now);
      await service().sync();
      expect(shown(), isFalse);
      expect(
        phone.of(ReminderKind.backup).single.payload.slot.day,
        Day(2027, 1, 6),
      );
    });

    test('неотговореното отстъпва на следващото', () async {
      settings = ReminderSettings(
        daily: false,
        backupWeeks: 1,
        backupSince: now,
      );
      await service().sync();
      expect(
        phone.of(ReminderKind.backup).single.payload.expiresAfter,
        const Duration(days: 7),
      );
      setClock('2026-12-29', '11:05');
      phone.showDue(now);
      await service().sync();
      setClock('2027-01-05', '11:05');
      phone.showDue(now);
      await service().sync();
      expect(phone.onScreen.values.map((n) => n.payload.slot.day), [
        Day(2027, 1, 5),
      ]);
    });

    test('изключването маха чакащото', () async {
      every(2);
      await service().sync();
      expect(phone.of(ReminderKind.backup), hasLength(1));
      every(0);
      await service().sync();
      expect(phone.of(ReminderKind.backup), isEmpty);
    });
  });

  test('смяна на езика сменя чакащите текстове', () async {
    await service().sync();
    language = 'en';
    await service().sync();
    expect(phone.of(ReminderKind.daily).first.title, 'How was the day?');
  });

  test('точна аларма само за лекарства и само с разрешение', () async {
    await addItem(['14:00']);
    await service().sync();
    expect(phone.of(ReminderKind.doses).first.payload.exact, isTrue);
    expect(phone.of(ReminderKind.daily).first.payload.exact, isFalse);
    phone.deviceAccess = const ReminderAccess(exactAlarms: false);
    await service().sync();
    expect(phone.of(ReminderKind.doses), isNotEmpty);
    expect(phone.of(ReminderKind.doses).first.payload.exact, isFalse);
  });

  test('отказани известия: нищо не чака', () async {
    await service().sync();
    phone.deviceAccess = const ReminderAccess(notifications: false);
    await service().sync();
    expect(phone.waiting, isEmpty);
  });

  test('първото изчезва, когато идва повторното', () async {
    await addItem(['14:00']);
    await service().sync();
    final [first, repeat, ...] = phone.of(ReminderKind.doses);
    expect(first.payload.expiresAfter, const Duration(minutes: 30));
    // Повторното стои до следващия прием на продукта.
    expect(repeat.payload.expiresAfter, const Duration(hours: 23, minutes: 30));
  });
}
