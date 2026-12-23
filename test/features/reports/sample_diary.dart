// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:math';
import 'dart:ui' show Locale;

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_actions.dart'
    show encodeParts;
import 'package:ahc_diary/features/reports/data/diary_index.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart' show takeSnapshot;
import 'package:drift/drift.dart' show Value;

import '../../support/sofia_zone.dart';

/// Измислен дневник: еднакъв при всяко пускане, с дни без запис, застъпени
/// пристъпи, минаване през полунощ и дни с неясен отговор.
class SampleDiary {
  SampleDiary({
    required this.days,
    DateTime? now,
    this.childId = 'child',
    String? prefix,
    int seed = 7,
    bool openEpisode = false,
    int products = 3,
    int changes = 3,
    int freeAid = 0,
    List<(DateTime, DateTime?, {bool endKnown, bool approximate})>
        extraEpisodes =
        const [],
  }) : now = now ?? DateTime.utc(2026, 12, 22, 12, 20),
       _prefix = prefix ?? childId {
    final random = Random(seed);
    final today = zone.dayOf(this.now);
    final first = today.addDays(-days);
    for (var i = 0; i < products; i++) {
      items.add(
        _item(
          '$_prefix-item-$i',
          'Примерен продукт ${i + 1}',
          PlanRole.ongoing,
        ),
      );
    }
    assert(changes == 0 || products > 0, 'Промяната е на продукт.');
    for (var i = 0; i < changes; i++) {
      final item = i % products;
      final day = first.addDays((i + 1) * days ~/ (changes + 1));
      if (i == 0) {
        items[0] = _item(items[0].id, items[0].name, items[0].role, from: day);
      }
      // Последната промяна стига до днешния план, предишните са преди нея.
      final left = (changes - 1 - i) ~/ products;
      planChanges.add(
        PlanChange(
          id: _id(),
          childId: childId,
          createdAt: _stamp,
          updatedAt: _stamp,
          revision: 1,
          deviceId: 'device',
          planItemId: items[item].id,
          changedOn: day,
          type: i == 0 ? PlanChangeType.started : PlanChangeType.doseChanged,
          before: i == 0 ? null : _schedule(item, left + 2),
          after: _schedule(item, left + 1),
        ),
      );
    }
    items.add(_item('$_prefix-aid', 'Помощ от плана', PlanRole.duringEpisode));
    for (var i = 0; i < days; i++) {
      _addDay(random, first.addDays(i), i);
    }
    for (var i = 0; i < freeAid && i < episodes.length; i++) {
      aid.add(_aid(episodes[i], null, 'Друга помощ ${i + 1}', 3 + i));
    }
    for (final (start, end, :endKnown, :approximate) in extraEpisodes) {
      episodes.add(
        _episode(
          start,
          end,
          EpisodeType.plegia,
          endKnown: endKnown,
          approximate: approximate,
        ),
      );
    }
    if (openEpisode) {
      episodes.add(
        _episode(
          this.now.subtract(const Duration(minutes: 95)),
          null,
          EpisodeType.plegia,
        ),
      );
    }
  }

  /// Празен дневник с три продукта, в който тестът добавя свои записи.
  factory SampleDiary.blank({String childId = 'child', String? prefix}) =>
      SampleDiary(days: 0, childId: childId, changes: 0, prefix: prefix);

  /// Пристъп по часовника в София: `addEpisode('2026-12-14', '10:00', 20)`.
  Episode addEpisode(
    String day,
    String time,
    int minutes, {
    EpisodeType type = EpisodeType.plegia,
    String? ownType,
    int? approximateCount,
    String? continues,
    Answer? responds,
    Answer? stridor,
    Answer? backToUsual,
    Place? place,
    String? note,
  }) {
    final start = zone.momentOf(Day.parse(day), ClockTime.parse(time)).utc;
    final episode = _episode(
      start,
      start.add(Duration(minutes: minutes)),
      type,
      ownType: ownType,
      approximateCount: approximateCount,
      continues: continues,
      responds: responds,
      stridor: stridor,
      backToUsual: backToUsual,
      place: place,
      note: note,
    );
    episodes.add(episode);
    return episode;
  }

  void addEntry(
    String day,
    EpisodeDayStatus? status, {
    String device = 'device',
    String? author,
    int version = 0,
    double? sleep,
    StateGrade? fatigue,
    int? falls,
    Answer? vomiting,
    String? note,
  }) => entries.add(
    DayEntry(
      id: _id(),
      childId: childId,
      createdAt: _stamp,
      updatedAt: _stamp.add(Duration(minutes: version)),
      revision: 1,
      deviceId: device,
      author: author,
      day: Day.parse(day),
      episodeStatus: status,
      sleepHours: sleep,
      fatigue: fatigue,
      falls: falls,
      vomiting: vomiting,
      note: note,
    ),
  );

  void addState(
    String day,
    StateKind kind,
    StateGrade grade, {
    String device = 'device',
    String? author,
    int version = 0,
  }) => states.add(
    DayState(
      id: _id(),
      childId: childId,
      createdAt: _stamp,
      updatedAt: _stamp.add(Duration(minutes: version)),
      revision: 1,
      deviceId: device,
      author: author,
      day: Day.parse(day),
      kind: kind,
      grade: grade,
      parts: const {},
      dayParts: const {},
    ),
  );

  void addIntake(
    int item,
    String day,
    ClockTime time,
    IntakeStatus status, {
    String device = 'device',
    int version = 0,
    Moment? taken,
    String? missedReason,
    String? givenBy,
    String? strength,
  }) => intakes.add(
    Intake(
      id: _id(),
      childId: childId,
      createdAt: _stamp,
      updatedAt: _stamp.add(Duration(minutes: version)),
      revision: 1,
      deviceId: device,
      planItemId: items[item].id,
      day: Day.parse(day),
      plannedTime: time,
      status: status,
      takenAt: taken?.utc,
      takenAtOffset: taken?.offsetMinutes,
      missedReason: missedReason,
      givenBy: givenBy,
      doseAmount: strength == null ? null : '3 ml',
      doseConcentration: strength,
    ),
  );

  /// В [time] страната се е сменила на [parts].
  void addSwitch(Episode episode, String day, String time, Set<BodyPart> to) {
    final moment = zone.momentOf(Day.parse(day), ClockTime.parse(time));
    events.add(
      EpisodeEvent(
        id: _id(),
        childId: childId,
        createdAt: _stamp,
        updatedAt: _stamp,
        revision: 1,
        deviceId: 'device',
        episodeId: episode.id,
        happenedAt: moment.utc,
        happenedAtOffset: moment.offsetMinutes,
        type: EpisodeEventType.sideSwitched,
        value: encodeParts(to),
      ),
    );
    parts[episode.id] = to;
  }

  void addObservation(
    ObservationKind kind,
    String day, {
    String? until,
    String? text,
    double? value,
    StateGrade? grade,
    int? item,
    Answer? hadComplications,
    String? complications,
  }) => observations.add(
    Observation(
      id: _id(),
      childId: childId,
      createdAt: _stamp,
      updatedAt: _stamp,
      revision: 1,
      deviceId: 'device',
      kind: kind,
      day: Day.parse(day),
      endedOn: until == null ? null : Day.parse(until),
      description: text,
      numericValue: value,
      grade: grade,
      planItemId: item == null ? null : items[item].id,
      hadComplications: hadComplications,
      complications: complications,
    ),
  );

  void addFactor(String day, Factor factor, {ClockTime? time}) => exposures.add(
    Exposure(
      id: _id(),
      childId: childId,
      createdAt: _stamp,
      updatedAt: _stamp,
      revision: 1,
      deviceId: 'device',
      day: Day.parse(day),
      factor: factor.name,
      time: time,
    ),
  );

  void addDoseChange(int item, String day, String before) => planChanges.add(
    PlanChange(
      id: _id(),
      childId: childId,
      createdAt: _stamp,
      updatedAt: _stamp,
      revision: 1,
      deviceId: 'device',
      planItemId: items[item].id,
      changedOn: Day.parse(day),
      type: PlanChangeType.doseChanged,
      before: before,
      after: _schedule(item, 1),
    ),
  );

  /// Продуктът [item] е преименуван на [day]; преди това е бил [before].
  void addRename(int item, String day, String before) => planChanges.add(
    PlanChange(
      id: _id(),
      childId: childId,
      createdAt: _stamp,
      updatedAt: _stamp,
      revision: 1,
      deviceId: 'device',
      planItemId: items[item].id,
      changedOn: Day.parse(day),
      type: PlanChangeType.doseChanged,
      previous: jsonEncode({
        ...jsonDecode(takeSnapshot(items[item])) as Map<String, Object?>,
        'name': before,
      }),
    ),
  );

  /// Пристъп на три части с отговори, серия и дни с отговори.
  void addChainAndAnswers() {
    final first = addEpisode(
      '2026-12-08',
      '10:00',
      60,
      responds: Answer.no,
      place: Place.away,
      note: 'примерна бележка за пристъпа',
    );
    final second = addEpisode(
      '2026-12-08',
      '13:00',
      30,
      continues: first.id,
      stridor: Answer.yes,
    );
    final third = addEpisode(
      '2026-12-08',
      '15:00',
      45,
      type: EpisodeType.dystonia,
      continues: second.id,
    );
    parts[first.id] = {BodyPart.leftArm};
    parts[second.id] = {BodyPart.rightArm};
    parts[third.id] = {BodyPart.rightArm, BodyPart.leftArm};
    addEpisode('2026-12-08', '19:00', 20, approximateCount: 8);
    addEntry(
      '2026-12-08',
      EpisodeDayStatus.allRecorded,
      fatigue: StateGrade.mild,
      falls: 2,
      vomiting: Answer.no,
    );
  }

  static Moment at(String day, String time) =>
      zone.momentOf(Day.parse(day), ClockTime.parse(time));

  /// Пристъп с кислород 10:05–10:20, спрян заради маската, и приеми с реален
  /// час, причина и кой е дал дозата.
  void addGivenDetails() {
    final episode = addEpisode('2026-12-09', '10:00', 40);
    final start = at('2026-12-09', '10:05'), end = at('2026-12-09', '10:20');
    aid.add(
      AidGiven(
        id: _id(),
        childId: childId,
        createdAt: _stamp,
        updatedAt: _stamp,
        revision: 1,
        deviceId: 'device',
        episodeId: episode.id,
        productName: 'Примерен кислород',
        productCategory: PlanCategory.oxygen,
        givenAt: start.utc,
        givenAtOffset: start.offsetMinutes,
        endedAt: end.utc,
        endedAtOffset: end.offsetMinutes,
        tolerance: Tolerance.no,
        // Готовият отговор за маската, на български.
        stopReason: lookupAppLocalizations(const Locale('bg'))
            .detailsOxygenStopOptions
            .split('; ')[1],
        afterEffects: 'кашлица, сънливост, примерна мисъл',
      ),
    );
    // Едно с реално количество и едно непотвърдено.
    for (final (name, time, actual) in [
      ('Примерна помощ', '10:22', '2 ml'),
      ('Друга помощ', '10:30', null),
    ]) {
      final given = at('2026-12-09', time);
      aid.add(
        AidGiven(
          id: _id(),
          childId: childId,
          createdAt: _stamp,
          updatedAt: _stamp,
          revision: 1,
          deviceId: 'device',
          episodeId: episode.id,
          productName: name,
          productCategory: PlanCategory.medicine,
          givenAt: given.utc,
          givenAtOffset: given.offsetMinutes,
          actualAmount: actual,
          doseAmount: '2 ml',
          doseConcentration: '5 mg/ml',
        ),
      );
    }
    addFactor('2026-12-09', Factor.noise, time: const ClockTime(9, 30));
    addIntake(
      0,
      '2026-12-09',
      const ClockTime(8, 0),
      IntakeStatus.given,
      taken: at('2026-12-09', '08:25'),
      givenBy: 'примерна баба',
      strength: '1 mg/ml',
    );
    addIntake(
      0,
      '2026-12-09',
      const ClockTime(20, 0),
      IntakeStatus.missed,
      missedReason: 'повръщаше',
    );
  }

  /// Записи от „Подробности“: проява с край, без край, процедура и тегло.
  void addDetails() {
    addObservation(
      ObservationKind.symptom,
      '2026-12-10',
      until: '2026-12-12',
      text: 'примерна сънливост',
      grade: StateGrade.moderate,
      item: 0,
    );
    addObservation(
      ObservationKind.symptom,
      '2026-12-15',
      text: 'примерен обрив',
    );
    addObservation(
      ObservationKind.procedure,
      '2026-12-11',
      text: 'примерна процедура',
      hadComplications: Answer.yes,
      complications: 'примерно усложнение',
    );
    addObservation(ObservationKind.weight, '2026-12-11', value: 14.2);
  }

  /// Три плегии: 20 мин, 60 мин и една, за която се знае само началото.
  factory SampleDiary.unknownEnd({
    String childId = 'child',
    bool approximate = false,
  }) {
    DateTime at(int day, int hour) =>
        zone.momentOf(Day(2026, 12, day), ClockTime(hour, 0)).utc;
    return SampleDiary(
      days: 0,
      childId: childId,
      changes: 0,
      extraEpisodes: [
        (
          at(14, 10),
          at(14, 10).add(const Duration(minutes: 20)),
          endKnown: true,
          approximate: approximate,
        ),
        (at(15, 10), at(15, 11), endKnown: true, approximate: false),
        (at(16, 10), at(16, 10), endKnown: false, approximate: false),
      ],
    );
  }

  static const zone = SofiaZone();
  static final _stamp = DateTime.utc(2026);

  final int days;
  final DateTime now;
  final String childId;

  /// Начало на идентификаторите: два дневника на едно дете са различни.
  final String _prefix;
  var _next = 0;

  final episodes = <Episode>[];
  final parts = <String, Set<BodyPart>>{};
  final aid = <AidGiven>[];
  final entries = <DayEntry>[];
  final states = <DayState>[];
  final exposures = <Exposure>[];
  final intakes = <Intake>[];
  final items = <PlanItem>[];
  final planChanges = <PlanChange>[];
  final events = <EpisodeEvent>[];
  final observations = <Observation>[];

  RuleContext get context => RuleContext(zone: zone, now: now);

  DiaryRecords get records => (
    episodes: episodes,
    aid: aid,
    entries: entries,
    states: states,
    exposures: exposures,
    intakes: intakes,
  );

  ReportSources get sources => (
    index: DiaryIndex(records, context, observations: observations),
    parts: parts,
    items: items,
    changes: planChanges,
    events: {
      for (final event in events)
        event.episodeId: [
          for (final other in events)
            if (other.episodeId == event.episodeId) other,
        ],
    },
    observations: observations,
  );

  Child child({String name = 'Примерно дете'}) => Child(
    id: childId,
    createdAt: _stamp,
    updatedAt: _stamp,
    revision: 1,
    deviceId: 'device',
    name: name,
    birthDate: Day(2019, 5, 4),
    variant: 'примерен вариант',
    avatarColor: 0,
  );

  String _id() => '$_prefix-${_next++}';

  /// Както планът се пише в историята; при [count] 1 е днешният.
  static String _schedule(int item, int count) => switch (item) {
    0 => '08:00 $count табл., 20:00 ${count + 1} табл.',
    1 => '$count табл., 20:00, пн чт',
    _ => '$count табл., 20:00',
  };

  void _addDay(Random random, Day day, int number) {
    // Седем поредни дни без никакъв запис и още отделни пропуснати.
    if (number % 60 >= 50 && number % 60 < 57 || random.nextDouble() < 0.1) {
      return;
    }
    final count = random.nextDouble() < 0.4 ? 1 + random.nextInt(2) : 0;
    for (var i = 0; i < count; i++) {
      final start = zone
          .momentOf(day, ClockTime(6 + random.nextInt(18), random.nextInt(60)))
          .utc;
      final type = EpisodeType
          .values[[0, 0, 0, 1, 1, 1, 2, 3, 4, 5][random.nextInt(10)]];
      final minutes = type == EpisodeType.seizure
          ? 1 + random.nextInt(4)
          : 10 + random.nextInt(400);
      final episode = _episode(
        start,
        start.add(Duration(minutes: minutes)),
        type,
      );
      episodes.add(episode);
      parts[episode.id] = random.nextBool()
          ? {BodyPart.leftArm, BodyPart.leftLeg}
          : BodySide.both.limbs.toSet();
      if (random.nextDouble() < 0.3) {
        aid.add(_aid(episode, '$_prefix-aid', null, 5 + random.nextInt(20)));
      }
    }
    entries.add(
      DayEntry(
        id: _id(),
        childId: childId,
        createdAt: _stamp,
        updatedAt: _stamp,
        revision: 1,
        deviceId: 'device',
        day: day,
        episodeStatus: count > 0
            ? EpisodeDayStatus.allRecorded
            : random.nextDouble() < 0.1
            ? EpisodeDayStatus.mayHaveMissed
            : EpisodeDayStatus.none,
        overall: OverallState.values[random.nextInt(7)],
        sleepHours: 7.5 + random.nextInt(5) / 2,
      ),
    );
    for (final kind in StateKind.values) {
      if (random.nextDouble() < 0.15) continue;
      final grade = random.nextDouble() < 0.3
          ? StateGrade.values[1 + random.nextInt(3)]
          : StateGrade.none;
      states.add(
        DayState(
          id: _id(),
          childId: childId,
          createdAt: _stamp,
          updatedAt: _stamp,
          revision: 1,
          deviceId: 'device',
          day: day,
          kind: kind,
          grade: grade,
          parts: grade == StateGrade.none ? const {} : {BodyPart.leftArm},
          dayParts: grade == StateGrade.none ? const {} : {DayPart.evening},
        ),
      );
    }
    void factor(String code) => exposures.add(
      Exposure(
        id: _id(),
        childId: childId,
        createdAt: _stamp,
        updatedAt: _stamp,
        revision: 1,
        deviceId: 'device',
        day: day,
        factor: code,
      ),
    );
    for (final value in const [Factor.water, Factor.tiredness, Factor.noise]) {
      if (random.nextDouble() < 0.25) factor(value.name);
    }
    if (number % 84 >= 30 && number % 84 < 35) factor(Factor.illness.name);
    if (number % 84 >= 12 && number % 84 < 18) factor(Factor.travel.name);
    if (random.nextDouble() < 0.2) factor('custom:Собствен');
    for (final item in items) {
      if (item.role != PlanRole.ongoing || !item.isDueOn(day)) continue;
      if (random.nextDouble() < 0.1) continue;
      for (final time in item.times) {
        intakes.add(
          Intake(
            id: _id(),
            childId: childId,
            createdAt: _stamp,
            updatedAt: _stamp,
            revision: 1,
            deviceId: 'device',
            planItemId: item.id,
            day: day,
            plannedTime: time,
            status: random.nextDouble() < 0.1
                ? IntakeStatus.missed
                : IntakeStatus.given,
          ),
        );
      }
    }
  }

  Episode _episode(
    DateTime start,
    DateTime? end,
    EpisodeType type, {
    bool endKnown = true,
    bool approximate = false,
    String? ownType,
    int? approximateCount,
    String? continues,
    Answer? responds,
    Answer? stridor,
    Answer? backToUsual,
    Place? place,
    String? note,
  }) => Episode(
    id: _id(),
    childId: childId,
    createdAt: _stamp,
    updatedAt: _stamp,
    revision: 1,
    deviceId: 'device',
    startedAt: start,
    startedAtOffset: zone.offsetAt(start),
    startPrecision: approximate
        ? StartPrecision.approximate
        : StartPrecision.seen,
    endedAt: end,
    endedAtOffset: end == null ? null : zone.offsetAt(end),
    endPrecision: endKnown ? null : EndPrecision.unknown,
    type: type,
    severity: Severity.moderate,
    ownType: ownType,
    approximateCount: approximateCount,
    continuesEpisodeId: continues,
    responds: responds,
    stridor: stridor,
    backToUsual: backToUsual,
    place: place,
    note: note,
  );

  AidGiven _aid(Episode episode, String? item, String? text, int minutes) =>
      AidGiven(
        id: _id(),
        childId: childId,
        createdAt: _stamp,
        updatedAt: _stamp,
        revision: 1,
        deviceId: 'device',
        episodeId: episode.id,
        planItemId: item,
        freeText: text,
        givenAt: episode.startedAt.add(Duration(minutes: minutes)),
        givenAtOffset: episode.startedAtOffset,
      );

  PlanItem _item(String id, String name, PlanRole role, {Day? from}) =>
      PlanItem(
        id: id,
        childId: childId,
        createdAt: _stamp,
        updatedAt: _stamp,
        revision: 1,
        deviceId: 'device',
        role: role,
        category: PlanCategory.other,
        name: name,
        amount: '1',
        unit: DoseUnit.tablets,
        // Първият продукт се дава два пъти на ден.
        times: [
          if (id.endsWith('item-0')) const ClockTime(8, 0),
          const ClockTime(20, 0),
        ],
        amountsByTime: id.endsWith('item-0')
            ? {const ClockTime(8, 0): '1', const ClockTime(20, 0): '2'}
            : null,
        // Вторият се дава само в понеделник и четвъртък.
        weekdays: id.endsWith('item-1') ? const {1, 4} : null,
        startedOn: from ?? Day(2020, 1, 1),
        reminder: false,
      );

  /// Записва всичко в базата на екранния тест.
  Future<void> saveTo(AppDatabase db) => db.batch((batch) {
    batch
      ..insertAll(db.planItems, [
        for (final i in items)
          PlanItemsCompanion.insert(
            id: i.id,
            childId: childId,
            createdAt: i.createdAt,
            updatedAt: i.updatedAt,
            deviceId: i.deviceId,
            revision: 1,
            role: i.role,
            category: i.category,
            name: i.name,
            amount: Value(i.amount),
            unit: Value(i.unit),
            startedOn: Value(i.startedOn),
            concentration: Value(i.concentration),
            reminder: i.reminder,
            times: i.times,
            amountsByTime: Value(i.amountsByTime),
            weekdays: Value(i.weekdays),
          ),
      ])
      ..insertAll(db.planChanges, [
        for (final c in planChanges)
          PlanChangesCompanion.insert(
            id: c.id,
            childId: childId,
            createdAt: c.createdAt,
            updatedAt: c.updatedAt,
            deviceId: c.deviceId,
            revision: 1,
            planItemId: c.planItemId,
            changedOn: c.changedOn,
            type: c.type,
            before: Value(c.before),
            after: Value(c.after),
            previous: Value(c.previous),
          ),
      ])
      ..insertAll(db.episodes, [
        for (final e in episodes)
          EpisodesCompanion.insert(
            id: e.id,
            childId: childId,
            createdAt: e.createdAt,
            updatedAt: e.updatedAt,
            deviceId: e.deviceId,
            revision: 1,
            startedAt: e.startedAt,
            startedAtOffset: e.startedAtOffset,
            startPrecision: e.startPrecision,
            endedAt: Value(e.endedAt),
            endedAtOffset: Value(e.endedAtOffset),
            endPrecision: Value(e.endPrecision),
            type: e.type,
            severity: Value(e.severity),
            ownType: Value(e.ownType),
            approximateCount: Value(e.approximateCount),
            continuesEpisodeId: Value(e.continuesEpisodeId),
            responds: Value(e.responds),
            stridor: Value(e.stridor),
            place: Value(e.place),
            note: Value(e.note),
          ),
      ])
      ..insertAll(db.episodeParts, [
        for (final MapEntry(key: id, value: set) in parts.entries)
          for (final part in set)
            EpisodePartsCompanion.insert(
              id: '$id-${part.name}',
              childId: childId,
              createdAt: _stamp,
              updatedAt: _stamp,
              deviceId: 'device',
              revision: 1,
              episodeId: id,
              part: part,
            ),
      ])
      ..insertAll(db.aidGivenTable, [
        for (final a in aid)
          AidGivenTableCompanion.insert(
            id: a.id,
            childId: childId,
            createdAt: a.createdAt,
            updatedAt: a.updatedAt,
            deviceId: a.deviceId,
            revision: 1,
            episodeId: a.episodeId,
            planItemId: Value(a.planItemId),
            freeText: Value(a.freeText),
            givenAt: a.givenAt,
            givenAtOffset: a.givenAtOffset,
            actualAmount: Value(a.actualAmount),
            endedAt: Value(a.endedAt),
            endedAtOffset: Value(a.endedAtOffset),
            tolerance: Value(a.tolerance),
            stopReason: Value(a.stopReason),
            afterEffects: Value(a.afterEffects),
            productName: Value(a.productName),
            doseAmount: Value(a.doseAmount),
            doseConcentration: Value(a.doseConcentration),
            productCategory: Value(a.productCategory),
          ),
      ])
      ..insertAll(db.dayEntries, [
        for (final e in entries)
          DayEntriesCompanion.insert(
            id: e.id,
            childId: childId,
            createdAt: e.createdAt,
            updatedAt: e.updatedAt,
            deviceId: e.deviceId,
            author: Value(e.author),
            revision: 1,
            day: e.day,
            episodeStatus: Value(e.episodeStatus),
            overall: Value(e.overall),
            sleepHours: Value(e.sleepHours),
            fatigue: Value(e.fatigue),
            falls: Value(e.falls),
            vomiting: Value(e.vomiting),
            note: Value(e.note),
          ),
      ])
      ..insertAll(db.dayStates, [
        for (final s in states)
          DayStatesCompanion.insert(
            id: s.id,
            childId: childId,
            createdAt: s.createdAt,
            updatedAt: s.updatedAt,
            deviceId: s.deviceId,
            author: Value(s.author),
            revision: 1,
            day: s.day,
            kind: s.kind,
            grade: s.grade,
            parts: s.parts,
            dayParts: s.dayParts,
          ),
      ])
      ..insertAll(db.exposures, [
        for (final x in exposures)
          ExposuresCompanion.insert(
            id: x.id,
            childId: childId,
            createdAt: x.createdAt,
            updatedAt: x.updatedAt,
            deviceId: x.deviceId,
            revision: 1,
            day: x.day,
            factor: x.factor,
            time: Value(x.time),
          ),
      ])
      ..insertAll(db.intakes, [
        for (final i in intakes)
          IntakesCompanion.insert(
            id: i.id,
            childId: childId,
            createdAt: i.createdAt,
            updatedAt: i.updatedAt,
            deviceId: i.deviceId,
            revision: 1,
            planItemId: i.planItemId,
            day: i.day,
            plannedTime: Value(i.plannedTime),
            status: i.status,
            takenAt: Value(i.takenAt),
            takenAtOffset: Value(i.takenAtOffset),
            missedReason: Value(i.missedReason),
            givenBy: Value(i.givenBy),
            doseAmount: Value(i.doseAmount),
            doseConcentration: Value(i.doseConcentration),
          ),
      ])
      ..insertAll(db.episodeEvents, [
        for (final e in events)
          EpisodeEventsCompanion.insert(
            id: e.id,
            childId: childId,
            createdAt: e.createdAt,
            updatedAt: e.updatedAt,
            deviceId: e.deviceId,
            revision: 1,
            episodeId: e.episodeId,
            happenedAt: e.happenedAt,
            happenedAtOffset: e.happenedAtOffset,
            type: e.type,
            value: Value(e.value),
          ),
      ])
      ..insertAll(db.observations, [
        for (final o in observations)
          ObservationsCompanion.insert(
            id: o.id,
            childId: childId,
            createdAt: o.createdAt,
            updatedAt: o.updatedAt,
            deviceId: o.deviceId,
            revision: 1,
            kind: o.kind,
            day: o.day,
            endedOn: Value(o.endedOn),
            description: Value(o.description),
            numericValue: Value(o.numericValue),
            grade: Value(o.grade),
            planItemId: Value(o.planItemId),
            hadComplications: Value(o.hadComplications),
            complications: Value(o.complications),
          ),
      ]);
  });
}
