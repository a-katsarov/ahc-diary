// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_actions.dart'
    show encodeParts;
import 'package:ahc_diary/features/reports/data/parts_course.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/records.dart';

void main() {
  final first = Day(2026, 12, 1), second = Day(2026, 12, 2);
  final context = RuleContext(zone: zone, now: at('2026-12-02', '20:00').utc);
  Episode on(
    String day,
    String from,
    String? to, {
    EpisodeType type = EpisodeType.plegia,
    bool unknownEnd = false,
    bool deleted = false,
  }) => episode(
    at(day, from),
    to == null ? null : at(day, to),
    type: type,
    endPrecision: unknownEnd ? EndPrecision.unknown : null,
    deleted: deleted,
  );

  group('до 2 часа след края на предишния', () {
    // Ръчно: А няма предишен. Б след 1:30, В след точно 2:00, Г след 2:01,
    // Д докато Г трае, Е 1:00 след края на Г, Ж след Е с неизвестен край,
    // З 1:00 след Ж.
    final episodes = [
      on('2026-12-01', '08:00', '09:00'),
      on('2026-12-01', '10:30', '11:00'),
      on('2026-12-01', '13:00', '14:00'),
      on('2026-12-01', '16:01', '20:00'),
      on('2026-12-01', '18:00', '18:30'),
      on('2026-12-01', '21:00', '21:00', unknownEnd: true),
      on('2026-12-02', '10:00', '11:00'),
      on('2026-12-02', '12:00', '13:00'),
      on('2026-12-02', '11:30', '11:40', deleted: true),
    ];

    test('ръчно сметнат пример, без значение от реда', () {
      for (final order in [episodes, episodes.reversed]) {
        expect(countRecurrences(order, [first, second]), (
          within: 4,
          known: 5,
          overlapping: 1,
          unknownEnd: 1,
          continued: 0,
        ));
      }
    });

    test('предишният може да е преди периода', () {
      expect(countRecurrences(episodes, [second]), (
        within: 1,
        known: 1,
        overlapping: 0,
        unknownEnd: 1,
        continued: 0,
      ));
    });

    test('докато един трае, следващите са започнали по време на него', () {
      expect(
        countRecurrences(
          [
            on('2026-12-02', '09:00', null),
            on('2026-12-02', '10:00', '10:05'),
            on('2026-12-02', '15:00', '15:05'),
          ],
          [second],
        ),
        (within: 0, known: 0, overlapping: 2, unknownEnd: 0, continued: 0),
      );
    });
  });

  test('частите на един пристъп: сбор, един брой и не са „нов до 2 часа“', () {
    final before = on('2026-12-01', '08:00', '08:40');
    final all = [
      before,
      episode(
        at('2026-12-01', '09:30'),
        at('2026-12-01', '10:00'),
        continues: before.id,
      ),
      on('2026-12-01', '11:00', '11:30'),
    ];
    // Третият е 1 час след края на втората част.
    expect(countRecurrences(all, [first]), (
      within: 1,
      known: 1,
      overlapping: 0,
      unknownEnd: 0,
      continued: 1,
    ));
    // 40 + 30 мин са над час, макар всяка част да е под него.
    expect(countDurations(episodeChains(all), context).bands.values, [
      1,
      1,
      0,
      0,
      0,
    ]);
    final sides = countSides(
      all,
      [first],
      context,
      spansOf: (e) => [
        (from: e.startedAt, parts: const {BodyPart.leftArm}),
      ],
    );
    expect(sides[AffectedSide.left], (
      episodes: 2,
      time: (total: const Duration(minutes: 100), atLeast: false),
      approximate: false,
    ));
  });

  test('продължителност: границата е в долната група', () {
    Episode lasting(int minutes) {
      final start = at('2026-11-01', '00:00');
      return episode(
        start,
        zone.momentAt(start.utc.add(Duration(minutes: minutes))),
      );
    }

    final counts = countDurations(
      episodeChains([
        for (final minutes in [5, 60, 61, 360, 361, 720, 721, 1440, 1441, 9000])
          lasting(minutes),
        on('2026-12-02', '09:00', null),
        on('2026-12-02', '09:00', '09:00', unknownEnd: true),
      ]),
      context,
    );
    expect(counts.bands.values, [2, 2, 2, 2, 2]);
    expect((counts.open, counts.unknownEnd), (1, 1));
  });

  test('часове по страна: смяна, застъпване, полунощ и неотбелязана', () {
    const left = {BodyPart.leftArm}, right = {BodyPart.rightLeg};
    final switched = on('2026-12-01', '10:00', '14:00');
    final overlapping = on(
      '2026-12-01',
      '11:00',
      '13:00',
      type: EpisodeType.dystonia,
    );
    final night = episode(at('2026-12-02', '23:00'), at('2026-12-03', '01:00'));
    final seizure = on(
      '2026-12-01',
      '20:00',
      '20:10',
      type: EpisodeType.seizure,
    );
    final unmarked = on('2026-12-02', '08:00', '08:00', unknownEnd: true);
    final sides = countSides(
      [switched, overlapping, night, seizure, unmarked],
      [first, second],
      context,
      spansOf: (e) => [
        if (e == switched) ...[
          (from: e.startedAt, parts: left),
          (from: at('2026-12-01', '12:00').utc, parts: right),
        ] else if (e == night)
          (from: e.startedAt, parts: {...left, ...right})
        else if (e == unmarked)
          (from: e.startedAt, parts: const {BodyPart.face})
        else
          (from: e.startedAt, parts: left),
      ],
    );
    SideTime time(int episodes, int hours, {bool atLeast = false}) => (
      episodes: episodes,
      time: (total: Duration(hours: hours), atLeast: atLeast),
      // Неизвестният край е и единственият неточен час тук.
      approximate: atLeast,
    );
    expect(sides, {
      // 10–12 и 11–13 са три часа, не четири. Гърчът не участва.
      AffectedSide.left: time(2, 3),
      AffectedSide.right: time(1, 2),
      // От 23 до полунощ: останалото е извън периода.
      AffectedSide.both: time(1, 1),
      AffectedSide.unmarked: time(1, 0, atLeast: true),
    });
  });

  test('страната се сменя след преместването на часовника', () {
    // 24.10 лятно време; в 23:30 на 25.10 зимно страната се сменя. С лятното
    // отместване отрязъкът би започнал чак на 26.10.
    final switchedAt = at('2026-10-25', '23:30').utc;
    final sides = countSides(
      [episode(at('2026-10-24', '22:00'), at('2026-10-26', '01:00'))],
      [Day(2026, 10, 25)],
      context,
      spansOf: (e) => [
        (from: e.startedAt, parts: const {BodyPart.leftArm}),
        (from: switchedAt, parts: const {BodyPart.rightArm}),
      ],
    );
    expect(sides[AffectedSide.right]!.time.total, const Duration(minutes: 30));
    // Денят е от 25 часа.
    expect(
      sides[AffectedSide.left]!.time.total,
      const Duration(hours: 24, minutes: 30),
    );
  });

  group('местата през пристъпа', () {
    const left = {BodyPart.leftArm, BodyPart.leftLeg};
    const right = {BodyPart.rightArm, BodyPart.rightLeg};
    final e = on('2026-12-01', '10:00', '14:00');
    EpisodeEvent event(
      String time,
      EpisodeEventType type, [
      Set<BodyPart>? parts,
    ]) => EpisodeEvent(
      id: time,
      childId: 'child',
      createdAt: e.createdAt,
      updatedAt: e.updatedAt,
      revision: 1,
      deviceId: 'device',
      episodeId: e.id,
      happenedAt: at('2026-12-01', time).utc,
      happenedAtOffset: 120,
      type: type,
      value: parts == null ? null : encodeParts(parts),
    );
    List<(String, AffectedSide)> course(
      Set<BodyPart> parts,
      List<EpisodeEvent> events,
    ) => [
      for (final span in partsCourse(e, parts, events))
        ('${zone.momentAt(span.from).time}', AffectedSide.of(span.parts)),
    ];

    test('без промени: отбелязаното важи за целия', () {
      expect(course(left, const []), [('10:00', AffectedSide.left)]);
    });

    test('първото отбелязване важи от началото, следващите от часа си', () {
      expect(
        course(right, [
          event('12:00', EpisodeEventType.partsChanged, right),
          event('10:05', EpisodeEventType.partsChanged, left),
        ]),
        [('10:00', AffectedSide.left), ('12:00', AffectedSide.right)],
      );
    });

    test('смяна на страната, и стар запис без стойност', () {
      for (final parts in [right, null]) {
        expect(
          course(right, [event('11:00', EpisodeEventType.sideSwitched, parts)]),
          [('10:00', AffectedSide.left), ('11:00', AffectedSide.right)],
        );
      }
    });

    test('поправено след края важи за последния отрязък', () {
      expect(
        course(
          {...left, ...right},
          [
            event('10:05', EpisodeEventType.partsChanged, left),
            event('15:00', EpisodeEventType.partsChanged, right),
          ],
        ),
        [('10:00', AffectedSide.both)],
      );
    });
  });
}
