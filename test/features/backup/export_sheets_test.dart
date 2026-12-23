// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:ahc_diary/app/labels.dart';
import 'package:ahc_diary/data/backup/csv_writer.dart';
import 'package:ahc_diary/data/backup/diary_rows.dart' hide Row;
import 'package:ahc_diary/data/backup/export_table.dart';
import 'package:ahc_diary/data/backup/xlsx_writer.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_labels.dart';
import 'package:ahc_diary/features/backup/export_sheets.dart';
import 'package:ahc_diary/features/details/ready_answers.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:excel_plus/excel_plus.dart' hide TextSpan;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show Locale;

import '../../support/pump_app.dart' show memoryDatabase;
import '../../support/records.dart';

void main() {
  final stamp = DateTime.utc(2026);
  final child = Child(
    id: 'child',
    createdAt: stamp,
    updatedAt: stamp,
    revision: 1,
    deviceId: 'device',
    name: 'Първо',
    birthDate: Day(2019, 5, 4),
    avatarColor: 0,
  );
  final context = RuleContext(
    zone: zone,
    now: DateTime.utc(2026, 12, 22, 12, 20),
  );
  final bg = lookupAppLocalizations(const Locale('bg'));
  final en = lookupAppLocalizations(const Locale('en'));

  Map<String, Object?> row(ExportTable table, int index) => {
    for (final (column, spec) in table.columns.indexed)
      spec.title: table.rows[index][column],
  };

  ExportTable sheet(ExportSheet which, ChildRecords records, {Day? first}) =>
      SheetBuilder(bg, context, first: first).table(which, [records]);

  test('своето име на вида се изнася само при „Друго“', () {
    Episode named(EpisodeType type) => Episode(
      id: type.name,
      childId: 'child',
      createdAt: stamp,
      updatedAt: stamp,
      revision: 1,
      deviceId: 'device',
      startedAt: at('2026-12-01', '17:05').utc,
      startedAtOffset: 120,
      startPrecision: StartPrecision.seen,
      type: type,
      ownType: 'потрепване',
    );
    for (final (type, shown) in [
      (EpisodeType.other, 'потрепване'),
      (EpisodeType.plegia, bg.episodeType(EpisodeType.plegia)),
    ]) {
      final table = sheet(
        ExportSheet.episodes,
        ChildRecords(child: child, episodes: [named(type)]),
      );
      expect(row(table, 0)[bg.backupColType], shown);
    }
  });

  test('готовият отговор излиза на езика на таблицата, своят е дословен', () {
    final reason = ReadyAnswers.missedReason;
    final skipped = Intake(
      id: 'skipped',
      childId: 'child',
      createdAt: stamp,
      updatedAt: stamp,
      revision: 1,
      deviceId: 'device',
      planItemId: 'item',
      day: Day(2026, 12, 1),
      status: IntakeStatus.missed,
      missedReason: '${reason.on(bg).first}, бяхме на път',
    );
    final table = SheetBuilder(en, context).table(ExportSheet.intakes, [
      ChildRecords(child: child, intakes: [skipped]),
    ]);
    expect(table.rows.single, contains('${reason.on(en).first}, бяхме на път'));
  });

  test('всеки ред има колкото колоните и всяка колона е описана', () {
    final records = ChildRecords(
      child: child,
      episodes: [
        episode(at('2026-12-01', '17:05'), at('2026-12-01', '17:45'), id: 'e'),
      ],
      aid: [aid('e')],
      entries: [entry('2026-12-01', EpisodeDayStatus.allRecorded)],
      states: [state('2026-12-01', StateKind.weakness, StateGrade.none)],
      exposures: [exposure('2026-12-01', Factor.water)],
      intakes: [intake('2026-12-01', IntakeStatus.given)],
      events: [
        EpisodeEvent(
          id: 'event',
          childId: 'child',
          createdAt: stamp,
          updatedAt: stamp,
          revision: 1,
          deviceId: 'device',
          episodeId: 'e',
          happenedAt: at('2026-12-01', '17:20').utc,
          happenedAtOffset: 120,
          type: EpisodeEventType.typeChanged,
          value: 'mixed',
        ),
      ],
      planItems: [
        PlanItem(
          id: 'item',
          childId: 'child',
          createdAt: stamp,
          updatedAt: stamp,
          revision: 1,
          deviceId: 'device',
          role: PlanRole.ongoing,
          category: PlanCategory.medicine,
          name: 'Примерен продукт',
          times: const [ClockTime(8, 0)],
          reminder: false,
        ),
      ],
      observations: [
        Observation(
          id: 'observation',
          childId: 'child',
          createdAt: stamp,
          updatedAt: stamp,
          revision: 1,
          deviceId: 'device',
          day: Day(2026, 12, 1),
          kind: ObservationKind.temperature,
          numericValue: 37.5,
        ),
      ],
      planChanges: [
        PlanChange(
          id: 'change',
          childId: 'child',
          createdAt: stamp,
          updatedAt: stamp,
          revision: 1,
          deviceId: 'device',
          planItemId: 'item',
          changedOn: Day(2026, 12, 1),
          type: PlanChangeType.started,
        ),
      ],
    );
    for (final l10n in [bg, en]) {
      final tables = SheetBuilder(l10n, context).build([records]);
      expect(tables, hasLength(ExportSheet.values.length));
      expect({
        for (final table in tables) table.name,
      }, hasLength(ExportSheet.values.length));
      for (final table in tables) {
        expect(table.rows, isNotEmpty, reason: table.name);
        expect(table.name.length, lessThanOrEqualTo(31));
        for (final row in table.rows) {
          expect(row, hasLength(table.columns.length), reason: table.name);
        }
        if (table != tables.last) {
          for (final column in table.columns) {
            expect(column.description, isNotEmpty, reason: column.title);
          }
        }
      }
    }
  });

  test('всяка колона от базата е в Excel или изрично е оставена', () {
    // Нова колона пада тук, докато не се реши къде отива.
    const inSheets = {
      'episodes': {
        'started_at', 'started_at_offset', 'start_precision', 'ended_at',
        'ended_at_offset', 'ending', 'type', 'severity', 'pain', 'breathing',
        'seizure_opinion', 'aid_effect', 'note', 'before_answer',
        'end_precision', 'own_type', 'approximate_count',
        'continues_episode_id', 'place', 'doctor_confirmed', 'responds',
        'colour_change', 'breathing_pause', 'stridor', 'swallowing',
        'back_to_usual', //
      },
      'episode_events': {
        'episode_id', 'happened_at', 'happened_at_offset', 'type', 'value', //
      },
      'episode_parts': {'episode_id', 'part'},
      'aid_given': {
        'episode_id', 'plan_item_id', 'free_text', 'actual_amount', 'given_at',
        'given_at_offset', 'ended_at', 'ended_at_offset', 'tolerance',
        'stop_reason', 'after_effects', 'product_name',
        'product_category',
        'dose_amount',
        'dose_unit',
        'dose_concentration',
        'dose_flow',
        'dose_minutes', 'dose_drops_per_ml', //
      },
      'day_entries': {
        'day', 'episode_status', 'overall', 'walking', 'speech', 'eating',
        'mood', 'sleep_hours', 'awakenings', 'note', 'fatigue', 'falls',
        'choking', 'bowel_movement', 'vomiting', 'pain', //
      },
      'day_states': {'day', 'kind', 'grade', 'parts', 'day_parts'},
      'exposures': {'day', 'factor', 'time'},
      'plan_items': {
        'role', 'category', 'name', 'amount', 'unit', 'concentration', 'route',
        'times', 'when_to_give', 'repeat_rule', 'prescribed_by',
        'brand_and_batch', 'cbd_type', 'food', 'flow', 'minutes',
        'oxygen_device', 'oxygen_source', 'started_on', 'ended_on', 'form',
        'drops_per_ml', 'expires_on', 'amounts_by_time', 'weekdays',
        'do_not_stop_abruptly', //
      },
      'plan_changes': {
        'plan_item_id', 'changed_on', 'type', 'before', 'after', 'reason', //
      },
      'intakes': {
        'plan_item_id', 'day', 'planned_time', 'status', 'taken_at',
        'taken_at_offset', 'actual_amount', 'missed_reason', 'given_by',
        'dose_amount', 'dose_unit', 'dose_concentration', 'dose_flow',
        'dose_minutes', 'dose_drops_per_ml', //
      },
      'observations': {
        'episode_id', 'plan_item_id', 'day', 'time', 'kind', 'numeric_value',
        'grade', 'ended_on', 'description', 'anaesthesia',
        'had_complications', 'complications', //
      },
    };
    // Детето е само с името си, видеата са файлове, а напомнянето е настройка
    // на телефона.
    // Последните две са вътрешни за плана: промяната вече е в „Промени“.
    const leftOut = {
      'children', 'attachments', 'record_changes', 'reminder',
      // Решението за деня личи от самия отговор.
      'previous', 'continues_id', 'status_decision',
      // Само за изтрити пристъпи, а те не са в таблиците.
      'joined_into_id', 'moved_to_id', //
    };
    final database = memoryDatabase();
    addTearDown(database.close);
    for (final table in backupTables) {
      if (leftOut.contains(table)) continue;
      final columns =
          {
            for (final column in tableNamed(database, table).$columns)
              column.name,
          }.difference({
            'id', 'child_id', 'deleted_at', ...envelopeColumns, ...leftOut, //
          });
      expect(inSheets[table], columns, reason: table);
    }
  });

  test('прием, даден след полунощ, е с датата си', () {
    Intake taken(Moment at) => Intake(
      id: 'intake-${at.utc}',
      childId: 'child',
      createdAt: stamp,
      updatedAt: stamp,
      revision: 1,
      deviceId: 'device',
      planItemId: 'item',
      day: Day(2026, 12, 3),
      plannedTime: const ClockTime(23, 30),
      status: IntakeStatus.later,
      takenAt: at.utc,
      takenAtOffset: at.offsetMinutes,
    );
    final table = sheet(
      ExportSheet.intakes,
      ChildRecords(child: child, intakes: [taken(at('2026-12-04', '00:20'))]),
    );
    expect(row(table, 0)[bg.backupColTaken], '2026-12-04 00:20');
  });

  test('прием, отбелязан от двамата, е един ред със знак', () {
    Intake by(String id, IntakeStatus status, int minute) => Intake(
      id: id,
      childId: 'child',
      createdAt: stamp,
      updatedAt: stamp.add(Duration(minutes: minute)),
      revision: 1,
      deviceId: 'device',
      planItemId: 'item',
      day: Day(2026, 12, minute < 5 ? 3 : 4),
      plannedTime: const ClockTime(8, 0),
      status: status,
    );
    final table = sheet(
      ExportSheet.intakes,
      ChildRecords(
        child: child,
        intakes: [
          by('a', IntakeStatus.missed, 1),
          by('b', IntakeStatus.given, 2),
          by('c', IntakeStatus.given, 6),
          by('d', IntakeStatus.given, 7),
        ],
      ),
    );
    expect(table.rows, hasLength(2));
    expect(row(table, 0)[bg.backupColIntake], bg.enumIntakeGiven);
    expect(
      row(table, 0)[bg.backupColByTwo],
      '${bg.reportsMarkedDiffers}; '
      '${bg.reportsOtherMark(bg.intakeStatus(IntakeStatus.missed))}',
    );
    expect(row(table, 1)[bg.backupColByTwo], bg.reportsMarkedByTwo);
  });

  test('причината и даващият само от другия родител са в същия ред', () {
    Intake by(String id, IntakeStatus status, {String? why, String? who}) =>
        Intake(
          id: id,
          childId: 'child',
          createdAt: stamp,
          updatedAt: stamp.add(Duration(minutes: id.codeUnitAt(0))),
          revision: 1,
          deviceId: 'device',
          planItemId: 'item',
          day: Day(2026, 12, id.codeUnitAt(0) < 'c'.codeUnitAt(0) ? 3 : 4),
          plannedTime: const ClockTime(8, 0),
          status: status,
          missedReason: why,
          givenBy: who,
          doseDropsPerMl: 20,
        );
    final table = sheet(
      ExportSheet.intakes,
      ChildRecords(
        child: child,
        intakes: [
          by('a', IntakeStatus.missed, why: 'бяхме на път'),
          by('b', IntakeStatus.given),
          by('c', IntakeStatus.given, who: 'Баба'),
          by('d', IntakeStatus.given),
        ],
      ),
    );
    expect(table.rows, hasLength(2));
    final excel = Excel.decodeBytes(writeXlsx([table]))[table.name].rows;
    final csv = CsvDecoder(fieldDelimiter: ';').convert(
      utf8
          .decode(writeCsv(table, CsvStyle.semicolon))
          .replaceFirst('\ufeff', ''),
    );
    final column = table.columns.indexWhere(
      (column) => column.title == bg.backupColByTwo,
    );
    for (final (index, sign, added) in [
      (1, bg.reportsMarkedDiffers, 'бяхме на път'),
      (2, bg.reportsMarkedByTwo, 'Баба'),
    ]) {
      for (final cell in [
        '${excel[index][column]!.value}',
        '${csv[index][column]}',
      ]) {
        expect(cell, startsWith(sign));
        expect(cell, contains(added));
      }
    }
  });

  group('записаното само от единия родител не се губи', () {
    Intake by(
      String who,
      int minute, {
      IntakeStatus status = IntakeStatus.given,
      String? why,
      String? giver,
      String? amount,
      double? drops,
      Moment? taken,
    }) => Intake(
      id: who,
      childId: 'child',
      createdAt: stamp,
      updatedAt: stamp.add(Duration(minutes: minute)),
      revision: 1,
      deviceId: who,
      author: who,
      planItemId: 'item',
      day: Day(2026, 12, 3),
      plannedTime: const ClockTime(8, 0),
      status: status,
      missedReason: why,
      givenBy: giver,
      actualAmount: amount,
      takenAt: taken?.utc,
      takenAtOffset: taken?.offsetMinutes,
      doseAmount: '10',
      doseUnit: DoseUnit.drops,
      doseDropsPerMl: drops,
    );
    String byTwo(List<Intake> intakes) {
      final table = sheet(
        ExportSheet.intakes,
        ChildRecords(child: child, intakes: intakes),
      );
      expect(table.rows, hasLength(1), reason: 'един ред за приема');
      return '${row(table, 0)[bg.backupColByTwo]}';
    }

    test('причина и кой е дал дозата', () {
      final cell = byTwo([
        by(
          'Татко',
          1,
          status: IntakeStatus.partly,
          why: 'повърна',
          giver: 'Баба',
        ),
        by('Мама', 2, status: IntakeStatus.partly),
      ]);
      expect(cell, allOf(contains('повърна'), contains('Баба')));
      expect(cell, allOf(contains('Мама'), contains('Татко')));
    });

    test('количество, капки в 1 ml и час', () {
      final cell = byTwo([
        by(
          'Татко',
          1,
          amount: '7 капки',
          drops: 25,
          taken: at('2026-12-03', '08:40'),
        ),
        by(
          'Мама',
          2,
          amount: '9 капки',
          drops: 20,
          taken: at('2026-12-03', '08:10'),
        ),
      ]);
      expect(cell, startsWith(bg.reportsMarkedDetails));
      expect(cell, contains('Татко'));
      for (final text in ['7 капки', '25', '08:40']) {
        expect(cell, contains(text));
      }
    });

    test('при различен отговор се виждат и двата с имената', () {
      final cell = byTwo([
        by('Татко', 1, status: IntakeStatus.missed, why: 'свърши'),
        by('Мама', 2, amount: '9 капки'),
      ]);
      expect(cell, startsWith(bg.reportsMarkedDiffers));
      expect(cell, contains('Мама'));
      expect(
        cell,
        contains('Татко: ${bg.intakeStatus(IntakeStatus.missed)}, свърши'),
      );
    });

    test('еднаквото не се повтаря', () {
      // Същото количество, записано на друг език.
      expect(
        byTwo([
          by('Татко', 1, amount: '2,5 капки', drops: 20),
          by('Мама', 2, amount: '2.5 drops', drops: 20),
        ]),
        bg.reportsMarkedByTwo,
      );
      expect(
        byTwo([
          by('Татко', 1, amount: '7 капки', drops: 20),
          by('Мама', 2, amount: '7 капки', drops: 20),
        ]),
        bg.reportsMarkedByTwo,
      );
    });

    test('бележка и отговор за деня', () {
      DayEntry day(String who, int minute, {String? note, int? falls}) =>
          DayEntry(
            id: who,
            childId: 'child',
            createdAt: stamp,
            updatedAt: stamp.add(Duration(minutes: minute)),
            revision: 1,
            deviceId: who,
            author: who,
            day: Day(2026, 12, 3),
            note: note,
            falls: falls,
          );
      final shown = row(
        sheet(
          ExportSheet.days,
          ChildRecords(
            child: child,
            entries: [
              day('Татко', 1, note: 'падна на двора', falls: 2),
              day('Мама', 2, note: 'спа добре'),
            ],
          ),
        ),
        0,
      );
      expect(shown[bg.backupColNote], 'Татко: падна на двора\nМама: спа добре');
      expect(shown[bg.backupColFalls], 2);
    });
  });

  group('различните отговори за деня се виждат всички', () {
    final day = Day(2026, 12, 3);
    DayEntry entryBy(
      String? who,
      int minute, {
      double? sleep,
      UsualLevel? walking,
      int? falls,
      EpisodeDayStatus? status,
    }) => DayEntry(
      id: '$who',
      childId: 'child',
      createdAt: stamp,
      updatedAt: stamp.add(Duration(minutes: minute)),
      revision: 1,
      deviceId: '$who',
      author: who,
      day: day,
      sleepHours: sleep,
      walking: walking,
      falls: falls,
      episodeStatus: status,
    );
    DayState stateBy(
      String who,
      int minute,
      StateGrade grade, {
      Set<BodyPart> parts = const {},
      Set<DayPart> dayParts = const {},
    }) => DayState(
      id: 'state-$who',
      childId: 'child',
      createdAt: stamp,
      updatedAt: stamp.add(Duration(minutes: minute)),
      revision: 1,
      deviceId: who,
      author: who,
      day: day,
      kind: StateKind.weakness,
      grade: grade,
      parts: parts,
      dayParts: dayParts,
    );
    Map<String, Object?> dayOf({
      List<DayEntry> entries = const [],
      List<DayState> states = const [],
    }) => row(
      sheet(
        ExportSheet.days,
        ChildRecords(child: child, entries: entries, states: states),
      ),
      0,
    );

    test('отговорите за деня, с имената', () {
      final shown = dayOf(
        entries: [
          entryBy(
            'Татко',
            1,
            sleep: 6.5,
            walking: UsualLevel.usual,
            falls: 2,
            status: EpisodeDayStatus.none,
          ),
          entryBy(
            'Мама',
            2,
            sleep: 8,
            walking: UsualLevel.usual,
            status: EpisodeDayStatus.allRecorded,
          ),
        ],
      );
      expect(shown[bg.backupColSleep], 8, reason: 'остава по-новият');
      final cell = '${shown[bg.backupColByTwo]}';
      expect(cell, contains('${bg.backupColSleep}: Мама – 8 / Татко – 6,5'));
      expect(cell, contains(bg.dayStatusText(EpisodeDayStatus.none)));
      expect(cell, contains(bg.dayStatusText(EpisodeDayStatus.allRecorded)));
      expect(cell, isNot(contains(bg.backupColWalking)), reason: 'еднакво е');
      expect(cell, isNot(contains(bg.backupColFalls)), reason: 'само един');
      expect(shown[bg.backupColFalls], 2);
    });

    test('сила, места и часове на състоянието', () {
      final shown = dayOf(
        states: [
          stateBy(
            'Татко',
            1,
            StateGrade.severe,
            parts: {BodyPart.leftArm},
            dayParts: {DayPart.morning},
          ),
          stateBy('Мама', 2, StateGrade.mild),
        ],
      );
      final kind = bg.stateKind(StateKind.weakness);
      expect(shown[kind], bg.stateGrade(StateGrade.mild));
      final cell = '${shown[bg.backupColByTwo]}';
      for (final text in [
        '$kind: Мама – ',
        'Татко – ',
        bg.stateGrade(StateGrade.severe).toLowerCase(),
        bg.bodyParts({BodyPart.leftArm}),
        bg.dayPart(DayPart.morning).toLowerCase(),
      ]) {
        expect(cell, contains(text));
      }
    });

    test('еднаквото и един отговор не дават знак', () {
      for (final states in [
        [
          stateBy('Татко', 1, StateGrade.mild),
          stateBy('Мама', 2, StateGrade.mild),
        ],
        [stateBy('Мама', 2, StateGrade.mild)],
      ]) {
        expect(dayOf(states: states)[bg.backupColByTwo], isNull);
      }
    });

    test('без име остава самият отговор, и в Excel, и в CSV', () {
      final table = sheet(
        ExportSheet.days,
        ChildRecords(
          child: child,
          entries: [entryBy(null, 1, sleep: 6), entryBy('Мама', 2, sleep: 8)],
        ),
      );
      final column = table.columns.indexWhere(
        (column) => column.title == bg.backupColByTwo,
      );
      expect(column, isNonNegative);
      final excel = Excel.decodeBytes(writeXlsx([table]))[table.name].rows;
      final csv = CsvDecoder(fieldDelimiter: ';').convert(
        utf8
            .decode(writeCsv(table, CsvStyle.semicolon))
            .replaceFirst('\ufeff', ''),
      );
      final text = '${bg.backupColSleep}: Мама – 8 / 6';
      expect('${excel[1][column]!.value}', text);
      expect(csv[1][column], text);
    });
  });

  test('„Капки в 1 ml“ е в „Приеми“ и „Помощ“', () {
    for (final which in [ExportSheet.intakes, ExportSheet.aid]) {
      final titles = [
        for (final column in sheet(which, ChildRecords(child: child)).columns)
          column.title,
      ];
      expect(titles, contains(bg.backupColDrops), reason: which.name);
    }
  });

  test('различни количества и избрани дни са в „План“ и „Приеми“', () {
    final item = PlanItem(
      id: 'item',
      childId: 'child',
      createdAt: stamp,
      updatedAt: stamp,
      revision: 1,
      deviceId: 'device',
      role: PlanRole.ongoing,
      category: PlanCategory.medicine,
      name: 'Примерен продукт',
      unit: DoseUnit.ml,
      times: const [ClockTime(8, 0), ClockTime(20, 0)],
      amountsByTime: {const ClockTime(8, 0): '1', const ClockTime(20, 0): '2'},
      weekdays: const {1, 4},
      reminder: false,
    );
    final records = ChildRecords(
      child: child,
      planItems: [item],
      intakes: [
        Intake(
          id: 'intake',
          childId: 'child',
          createdAt: stamp,
          updatedAt: stamp,
          revision: 1,
          deviceId: 'device',
          planItemId: 'item',
          day: Day(2026, 12, 3),
          plannedTime: const ClockTime(20, 0),
          status: IntakeStatus.given,
        ),
      ],
    );
    final plan = row(sheet(ExportSheet.plan, records), 0);
    expect(plan[bg.backupColDose], '1 + 2 ml');
    expect(plan[bg.backupColWeekdays], 'пн, чт');
    expect(plan[bg.backupColAhead], isNull);

    // Промяна, която важи от утре: днес са старите часове.
    final ahead = row(
      sheet(
        ExportSheet.plan,
        ChildRecords(
          child: child,
          planItems: [item],
          planChanges: [
            PlanChange(
              id: 'ahead',
              childId: 'child',
              createdAt: stamp,
              updatedAt: stamp,
              revision: 1,
              deviceId: 'device',
              planItemId: 'item',
              changedOn: Day(2026, 12, 23),
              type: PlanChangeType.timeChanged,
              before: '5 ml, 07:00, 19:00',
              after: '08:00 1 ml, 20:00 2 ml, пн чт',
            ),
          ],
        ),
      ),
      0,
    );
    expect(ahead[bg.backupColDose], '5 ml');
    expect(ahead[bg.backupColTimes], '07:00, 19:00');
    expect(ahead[bg.backupColWeekdays], isNull);
    expect(
      ahead[bg.backupColAhead],
      '2026-12-23: 08:00 1 ml, 20:00 2 ml, пн чт',
    );
    final intakes = row(sheet(ExportSheet.intakes, records), 0);
    expect(intakes[bg.backupColPlannedAmount], '2 ml');

    // Дозата е сменена след приема: редът пази старата.
    final before = sheet(
      ExportSheet.intakes,
      ChildRecords(
        child: child,
        planItems: [item],
        intakes: records.intakes,
        planChanges: [
          PlanChange(
            id: 'change',
            childId: 'child',
            createdAt: stamp,
            updatedAt: stamp,
            revision: 1,
            deviceId: 'device',
            planItemId: 'item',
            changedOn: Day(2026, 12, 10),
            type: PlanChangeType.doseChanged,
            before: '5 ml, 08:00, 20:00',
            after: '08:00 1 ml, 20:00 2 ml, пн чт',
          ),
        ],
      ),
    );
    expect(row(before, 0)[bg.backupColPlannedAmount], '5 ml');

    // Записаната в отметката доза има превес над всеки план.
    final marked = sheet(
      ExportSheet.intakes,
      ChildRecords(
        child: child,
        planItems: [item],
        intakes: [
          Intake(
            id: 'marked',
            childId: 'child',
            createdAt: stamp,
            updatedAt: stamp,
            revision: 1,
            deviceId: 'device',
            planItemId: 'item',
            day: Day(2026, 12, 3),
            plannedTime: const ClockTime(20, 0),
            status: IntakeStatus.given,
            doseAmount: '3',
            doseUnit: DoseUnit.ml,
            doseConcentration: '10 mg/ml',
          ),
        ],
      ),
    );
    expect(row(marked, 0)[bg.backupColPlannedAmount], '3 ml');
    expect(row(marked, 0)[bg.backupColStrength], '10 mg/ml');
  });

  test('без отговор е празно, а не нула', () {
    final table = sheet(
      ExportSheet.days,
      ChildRecords(
        child: child,
        entries: [
          entry('2026-12-01', null),
          entry('2026-12-02', EpisodeDayStatus.none),
          entry('2026-12-03', EpisodeDayStatus.mayHaveMissed),
        ],
      ),
    );
    Object? started(int index) => row(table, index)[bg.backupColStarted];
    Object? minutes(int index) => row(table, index)[bg.backupColDayMinutes];
    expect([started(0), started(1), started(2)], [null, 0, null]);
    expect([minutes(0), minutes(1), minutes(2)], [null, 0, null]);
    expect(row(table, 0)[bg.backupColSleep], isNull);
    expect(row(table, 0)[bg.backupColAwakenings], isNull);
    // Ден без никакъв запис няма ред.
    expect(table.rows, hasLength(3));
  });

  test('отворен пристъп няма край и минути', () {
    final table = sheet(
      ExportSheet.episodes,
      ChildRecords(
        child: child,
        episodes: [episode(at('2026-12-22', '13:20'), null)],
      ),
    );
    expect(row(table, 0)[bg.backupColStart], const ClockTime(13, 20));
    expect(row(table, 0)[bg.backupColEnd], isNull);
    expect(row(table, 0)[bg.backupColMinutes], isNull);
  });

  test('неизвестен край не се показва като край', () {
    final start = at('2026-12-01', '10:00');
    final known = episode(start, at('2026-12-01', '10:20'));
    final table = sheet(
      ExportSheet.episodes,
      ChildRecords(
        child: child,
        episodes: [
          Episode(
            id: 'e',
            childId: 'child',
            createdAt: stamp,
            updatedAt: stamp,
            revision: 1,
            deviceId: 'device',
            startedAt: start.utc,
            startedAtOffset: start.offsetMinutes,
            startPrecision: StartPrecision.found,
            endedAt: known.endedAt,
            endPrecision: EndPrecision.unknown,
            type: EpisodeType.unknown,
          ),
        ],
      ),
    );
    expect(row(table, 0)[bg.backupColEnd], isNull);
    expect(row(table, 0)[bg.backupColMinutes], isNull);
  });

  test('часът е този, който родителят е видял', () {
    // Записан при отместване +60, а справката е в София.
    final start = Moment(DateTime.utc(2026, 12, 1, 22, 30), 60);
    final table = sheet(
      ExportSheet.episodes,
      ChildRecords(child: child, episodes: [episode(start, null)]),
    );
    expect(row(table, 0)[bg.commonDate], Day(2026, 12, 1));
    expect(row(table, 0)[bg.backupColStart], const ClockTime(23, 30));
  });

  test('периодът реже пристъпите, дните и обобщението', () {
    final records = ChildRecords(
      child: child,
      episodes: [
        episode(at('2026-12-01', '10:00'), at('2026-12-01', '11:00')),
        episode(at('2026-12-19', '23:30'), at('2026-12-20', '00:30')),
        episode(at('2026-12-21', '10:00'), at('2026-12-21', '10:30')),
      ],
    );
    final first = Day(2026, 12, 20);
    final episodes = sheet(ExportSheet.episodes, records, first: first);
    expect(episodes.rows, hasLength(1));
    final days = sheet(ExportSheet.days, records, first: first);
    expect(days.rows, hasLength(2));
    // Продължил след полунощ: 30 минути, но не е започнал този ден.
    expect(row(days, 0)[bg.backupColDayMinutes], 30);
    expect(row(days, 0)[bg.backupColStarted], 0);
    final summary = row(sheet(ExportSheet.summary, records, first: first), 0);
    expect(summary[bg.backupColDays], 3);
    expect(summary[bg.backupColWith], 2);
    expect(summary[bg.backupColCount], 1);
    expect(summary[bg.backupColDayMinutes], 60);
  });

  test('десет години записи се подреждат за секунди', () {
    final first = Day(2016, 12, 22);
    final records = ChildRecords(
      child: child,
      episodes: [
        for (var i = 0; i < 3650; i++)
          if (zone.momentOf(first.addDays(i), const ClockTime(10, 0))
              case final start)
            episode(
              start,
              Moment(start.utc.add(const Duration(hours: 3)), 120),
            ),
      ],
      entries: [
        for (var i = 0; i < 3650; i++)
          entry(first.addDays(i).iso, EpisodeDayStatus.allRecorded),
      ],
    );
    final watch = Stopwatch()..start();
    final tables = SheetBuilder(bg, context).build([records]);
    expect(tables[ExportSheet.days.index].rows, hasLength(3650));
    expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
  });
}
