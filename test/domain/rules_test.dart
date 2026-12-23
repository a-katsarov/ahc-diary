// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/records.dart';

void main() {
  final december = RuleContext(zone: zone, now: at('2026-12-22', '14:20').utc);
  Day d(String iso) => Day.parse(iso);

  Duration total(
    List<Episode> episodes,
    String day, {
    EpisodeFilter filter = EpisodeFilter.all,
    RuleContext? context,
  }) => timeInEpisodes(
    episodes,
    d(day),
    context ?? december,
    filter: filter,
  ).total;

  group('Правило 1: часове в пристъп', () {
    test('пристъп през полунощ се дели по дни', () {
      final night = episode(
        at('2026-12-01', '23:30'),
        at('2026-12-02', '01:15'),
      );
      expect(total([night], '2026-12-01'), const Duration(minutes: 30));
      expect(total([night], '2026-12-02'), const Duration(minutes: 75));
      expect(total([night], '2026-12-03'), Duration.zero);
    });

    test('край точно в полунощ не засяга новия ден', () {
      final evening = episode(
        at('2026-12-01', '22:00'),
        at('2026-12-02', '00:00'),
      );
      expect(total([evening], '2026-12-01'), const Duration(hours: 2));
      expect(touchesDay(evening, d('2026-12-02'), december), isFalse);
    });

    test('застъпените минути се броят веднъж', () {
      final overlapping = [
        episode(at('2026-12-01', '10:00'), at('2026-12-01', '12:00')),
        episode(at('2026-12-01', '11:00'), at('2026-12-01', '13:00')),
        // Изцяло вътре в първия.
        episode(at('2026-12-01', '10:15'), at('2026-12-01', '10:30')),
        // Допира се, без да се застъпва.
        episode(at('2026-12-01', '13:00'), at('2026-12-01', '13:30')),
        episode(at('2026-12-01', '15:00'), at('2026-12-01', '16:00')),
      ];
      expect(
        total(overlapping, '2026-12-01'),
        const Duration(hours: 4, minutes: 30),
      );
      expect(
        total(overlapping.reversed.toList(), '2026-12-01'),
        const Duration(hours: 4, minutes: 30),
      );
    });

    test('ден от 23 часа и ден от 25 часа', () {
      final spring = episode(
        at('2026-03-28', '12:00'),
        at('2026-03-30', '12:00'),
      );
      final autumn = episode(
        at('2026-10-24', '12:00'),
        at('2026-10-26', '12:00'),
      );
      expect(lengthOfDay(d('2026-03-29'), zone), const Duration(hours: 23));
      expect(total([spring], '2026-03-29'), const Duration(hours: 23));
      expect(lengthOfDay(d('2026-10-25'), zone), const Duration(hours: 25));
      expect(total([autumn], '2026-10-25'), const Duration(hours: 25));
    });

    test('пристъп през самата смяна на часа', () {
      // От 02:30 до 04:30 по часовника, но реално е един час.
      final spring = episode(
        at('2026-03-29', '02:30'),
        at('2026-03-29', '04:30'),
      );
      expect(total([spring], '2026-03-29'), const Duration(hours: 1));
      final autumn = episode(
        at('2026-10-25', '02:30'),
        at('2026-10-25', '04:30'),
      );
      expect(total([autumn], '2026-10-25'), const Duration(hours: 3));
    });

    test('многодневен пристъп: сборът по дни е цялата продължителност', () {
      final long = episode(
        at('2026-12-01', '18:00'),
        at('2026-12-04', '06:00'),
      );
      final days = daysBetween(d('2026-11-30'), d('2026-12-05'));
      expect(
        timeInEpisodesOver([long], days, december).total,
        const Duration(hours: 60),
      );
    });

    test('ден без записи и край преди началото са нула минути', () {
      expect(total([], '2026-12-01'), Duration.zero);
      final wrong = episode(
        at('2026-12-01', '12:00'),
        at('2026-12-01', '11:00'),
      );
      expect(total([wrong], '2026-12-01'), Duration.zero);
      expect(episodesStartedOn([wrong], d('2026-12-01')), hasLength(1));
    });

    test('изтрит пристъп не се брои', () {
      final deleted = episode(
        at('2026-12-01', '10:00'),
        at('2026-12-01', '12:00'),
        deleted: true,
      );
      expect(total([deleted], '2026-12-01'), Duration.zero);
      expect(episodesStartedOn([deleted], d('2026-12-01')), isEmpty);
      expect(episodesTouching([deleted], d('2026-12-01'), december), isEmpty);
    });

    test('пристъп от друга зона остава в деня и часа, видени там', () {
      // Записан в 23:00 при UTC-5; по софийско време вече е другият ден.
      final start = Moment(DateTime.utc(2026, 12, 2, 4), -300);
      final end = Moment(DateTime.utc(2026, 12, 2, 6), -300);
      final abroad = episode(start, end);
      expect(total([abroad], '2026-12-01'), const Duration(hours: 1));
      expect(total([abroad], '2026-12-02'), const Duration(hours: 1));
      expect(episodesStartedOn([abroad], d('2026-12-01')), hasLength(1));
    });

    test('отрязъците за графиката са от полунощ до полунощ', () {
      final night = episode(
        at('2026-12-01', '23:30'),
        at('2026-12-02', '01:15'),
      );
      final slice = slicesOf([night], d('2026-12-02'), december).single;
      expect(slice.from, Duration.zero);
      expect(slice.to, const Duration(minutes: 75));
    });
  });

  group('Правило 2: смесеният се брои и в двете', () {
    final episodes = [
      episode(at('2026-12-01', '08:00'), at('2026-12-01', '09:00')),
      episode(
        at('2026-12-01', '10:00'),
        at('2026-12-01', '12:00'),
        type: EpisodeType.dystonia,
      ),
      episode(
        at('2026-12-01', '13:00'),
        at('2026-12-01', '17:00'),
        type: EpisodeType.mixed,
      ),
      episode(
        at('2026-12-01', '20:00'),
        at('2026-12-01', '20:05'),
        type: EpisodeType.seizure,
      ),
    ];

    test('часове по вид', () {
      Duration by(EpisodeFilter filter) =>
          total(episodes, '2026-12-01', filter: filter);
      expect(by(EpisodeFilter.plegia), const Duration(hours: 5));
      expect(by(EpisodeFilter.dystonia), const Duration(hours: 6));
      expect(by(EpisodeFilter.seizure), const Duration(minutes: 5));
      // Общото не е сбор на двете: смесеният е един път.
      expect(by(EpisodeFilter.all), const Duration(hours: 7, minutes: 5));
    });

    test('очи, не знам и друго не са нито плегия, нито дистония', () {
      for (final type in [
        EpisodeType.eyes,
        EpisodeType.unknown,
        EpisodeType.other,
        EpisodeType.seizure,
      ]) {
        expect(EpisodeFilter.plegia.matches(type), isFalse);
        expect(EpisodeFilter.dystonia.matches(type), isFalse);
      }
    });
  });

  test('Правило 3: брои се в деня на началото', () {
    final night = episode(at('2026-12-01', '23:59'), at('2026-12-02', '05:00'));
    expect(episodesStartedOn([night], d('2026-12-01')), [night]);
    expect(episodesStartedOn([night], d('2026-12-02')), isEmpty);
    expect(episodesTouching([night], d('2026-12-02'), december), [night]);
  });

  group('Правило 4: ден с данни и ден без пристъп', () {
    DayCategory category(
      String day, {
      List<Episode> episodes = const [],
      List<DayEntry> entries = const [],
    }) => dayCategory(
      d(day),
      episodes: episodes,
      entries: entries,
      context: december,
    );

    test('празен ден е „няма данни“, не „без пристъп“', () {
      expect(category('2026-12-01'), DayCategory.noData);
      expect(
        category('2026-12-01', entries: [entry('2026-12-01', null)]),
        DayCategory.noData,
      );
    });

    test('само изричното „нямаше“ дава ден без пристъп', () {
      DayCategory withStatus(EpisodeDayStatus status) =>
          category('2026-12-01', entries: [entry('2026-12-01', status)]);
      expect(withStatus(EpisodeDayStatus.none), DayCategory.withoutEpisode);
      expect(withStatus(EpisodeDayStatus.allRecorded), DayCategory.unclear);
      expect(withStatus(EpisodeDayStatus.mayHaveMissed), DayCategory.unclear);
    });

    test('„нямаше“ отпада при пристъп, преминал от предния ден', () {
      final night = episode(
        at('2026-12-01', '23:00'),
        at('2026-12-02', '02:00'),
      );
      expect(
        category(
          '2026-12-02',
          episodes: [night],
          entries: [entry('2026-12-02', EpisodeDayStatus.none)],
        ),
        DayCategory.withEpisode,
      );
    });

    test('изтрит статус и изтрит пристъп не са данни', () {
      expect(
        category(
          '2026-12-01',
          episodes: [
            episode(
              at('2026-12-01', '10:00'),
              at('2026-12-01', '11:00'),
              deleted: true,
            ),
          ],
          entries: [entry('2026-12-01', EpisodeDayStatus.none, deleted: true)],
        ),
        DayCategory.noData,
      );
    });

    test('при два записа за деня важи последният променен', () {
      final entries = [
        entry('2026-12-01', EpisodeDayStatus.none, version: 2),
        entry('2026-12-01', EpisodeDayStatus.mayHaveMissed, version: 1),
      ];
      expect(
        category('2026-12-01', entries: entries),
        DayCategory.withoutEpisode,
      );
    });

    test('бройките за период са с отделен знаменател', () {
      final counts = countDays(
        daysBetween(d('2026-12-01'), d('2026-12-05')),
        episodes: [
          episode(at('2026-12-02', '10:00'), at('2026-12-02', '11:00')),
        ],
        entries: [
          entry('2026-12-01', EpisodeDayStatus.none),
          entry('2026-12-03', EpisodeDayStatus.mayHaveMissed),
        ],
        context: december,
      );
      expect(counts, (days: 5, withData: 3, withEpisode: 1, withoutEpisode: 1));
    });
  });

  group('Правило 5: отворен пристъп', () {
    final open = episode(at('2026-12-21', '22:00'), null);

    test('брои се до момента и се показва като „поне“', () {
      expect(timeInEpisodes([open], d('2026-12-22'), december), (
        total: const Duration(hours: 14, minutes: 20),
        atLeast: true,
      ));
      expect(episodeDuration(open, december), (
        total: const Duration(hours: 16, minutes: 20),
        atLeast: true,
      ));
    });

    test('вече миналият ден е точен, а бъдещият е празен', () {
      expect(timeInEpisodes([open], d('2026-12-21'), december), (
        total: const Duration(hours: 2),
        atLeast: false,
      ));
      expect(timeInEpisodes([open], d('2026-12-23'), december), (
        total: Duration.zero,
        atLeast: false,
      ));
    });

    test('приключилият не е „поне“, сборът с отворен е', () {
      final closed = episode(
        at('2026-12-20', '10:00'),
        at('2026-12-20', '11:00'),
      );
      expect(episodeDuration(closed, december).atLeast, isFalse);
      final days = daysBetween(d('2026-12-20'), d('2026-12-22'));
      expect(timeInEpisodesOver([closed, open], days, december), (
        total: const Duration(hours: 17, minutes: 20),
        atLeast: true,
      ));
    });

    test('след смяна на зоната свършва сега, а не в друг час', () {
      // Започнал е преди час и двайсет, в зона 8 часа на изток или на запад.
      final start = december.now.subtract(const Duration(minutes: 80));
      for (final offset in [120 + 480, 120 - 480]) {
        final open = episode(Moment(start, offset), null);
        expect(
          episodeDuration(open, december).total,
          const Duration(minutes: 80),
        );
        final slice = slicesOf([open], d('2026-12-22'), december).single;
        expect(slice.to, const Duration(hours: 14, minutes: 20));
        expect(slice.from, const Duration(hours: 13));
        expect(
          timeInEpisodes([open], d('2026-12-22'), december).total,
          const Duration(minutes: 80),
        );
      }
    });

    test('начало след сегашния момент е нула минути', () {
      final future = episode(at('2026-12-22', '15:00'), null);
      expect(episodeDuration(future, december).total, Duration.zero);
    });
  });

  test('Правило 6: състоянието има собствен знаменател', () {
    final counts = countStates(
      daysBetween(d('2026-12-01'), d('2026-12-06')),
      StateKind.weakness,
      states: [
        state('2026-12-01', StateKind.weakness, StateGrade.mild),
        state('2026-12-02', StateKind.weakness, StateGrade.severe),
        state('2026-12-03', StateKind.weakness, StateGrade.none),
        // Другото състояние и изтритото не влизат.
        state('2026-12-04', StateKind.stiffness, StateGrade.mild),
        state('2026-12-05', StateKind.weakness, StateGrade.mild, deleted: true),
        state('2026-12-06', StateKind.weakness, StateGrade.moderate),
      ],
      episodes: [episode(at('2026-12-02', '10:00'), at('2026-12-02', '11:00'))],
      entries: [
        entry('2026-12-01', EpisodeDayStatus.none),
        entry('2026-12-04', EpisodeDayStatus.none),
      ],
      context: december,
    );
    // За 06.12 няма статус: не се твърди, че е бил без пристъп.
    expect(counts, (answeredDays: 4, daysWithState: 3, withoutEpisode: 1));
  });

  group('Правило 7: преди и след', () {
    DiaryRecords records({
      List<Episode> episodes = const [],
      List<AidGiven> aid = const [],
      List<DayEntry> entries = const [],
      List<DayState> states = const [],
      List<Exposure> exposures = const [],
      List<Intake> intakes = const [],
    }) => (
      episodes: episodes,
      aid: aid,
      entries: entries,
      states: states,
      exposures: exposures,
      intakes: intakes,
    );

    test('28 дни от двете страни, денят на промяната е „след“', () {
      final result = countBeforeAfter(
        d('2026-11-01'),
        records: records(
          entries: [
            entry('2026-09-01', EpisodeDayStatus.none),
            entry('2026-10-03', EpisodeDayStatus.none), // 29 дни преди
            entry('2026-10-04', EpisodeDayStatus.none), // 28 дни преди
            entry('2026-10-31', EpisodeDayStatus.none),
            entry('2026-11-01', EpisodeDayStatus.none),
            entry('2026-11-28', EpisodeDayStatus.none), // последният ден
            entry('2026-11-29', EpisodeDayStatus.none),
          ],
        ),
        context: december,
      );
      expect(result.before.days, 28);
      expect(result.after.days, 28);
      expect(result.before.daysWithData, 2);
      expect(result.after.daysWithData, 2);
      expect(result.beforeIsShort, isFalse);
      expect(result.afterIsShort, isFalse);
    });

    test('по-къс период се отчита от двете страни', () {
      final result = countBeforeAfter(
        d('2026-12-20'),
        records: records(entries: [entry('2026-12-15', EpisodeDayStatus.none)]),
        context: december,
      );
      expect(result.before.days, 5);
      expect(result.beforeIsShort, isTrue);
      // 20 и 21 декември; днешният ден още тече.
      expect(result.after.days, 2);
      expect(result.afterIsShort, isTrue);
    });

    test('промяна от днес няма дни след нея', () {
      final result = countBeforeAfter(
        d('2026-12-22'),
        records: records(),
        context: december,
      );
      expect(result.after.days, 0);
      expect(result.before.days, 0);
    });

    test('бройките: пристъпи, помощ, приеми, състояния, болест, пътуване', () {
      final helped = episode(
        at('2026-11-05', '10:00'),
        at('2026-11-05', '11:00'),
        id: 'helped',
      );
      final result = countBeforeAfter(
        d('2026-11-01'),
        records: records(
          episodes: [
            helped,
            episode(at('2026-11-05', '15:00'), at('2026-11-05', '16:00')),
            episode(
              at('2026-11-06', '15:00'),
              at('2026-11-06', '16:00'),
              deleted: true,
            ),
          ],
          // Две средства в един пристъп са един пристъп с помощ.
          aid: [aid('helped'), aid('helped'), aid('other')],
          states: [
            state('2026-11-07', StateKind.weakness, StateGrade.mild),
            state('2026-11-07', StateKind.stiffness, StateGrade.none),
          ],
          exposures: [
            exposure('2026-11-08', Factor.illness),
            exposure('2026-11-09', Factor.illness),
            exposure('2026-11-09', Factor.travel),
            exposure('2026-11-10', Factor.travel, deleted: true),
          ],
          intakes: [
            intake('2026-11-11', IntakeStatus.missed),
            intake('2026-11-11', IntakeStatus.missed, item: 'second'),
            intake('2026-11-12', IntakeStatus.given),
          ],
        ),
        context: december,
      );
      expect(result.after, (
        days: 28,
        daysWithData: 1,
        daysWithEpisode: 1,
        episodes: 2,
        episodesWithAid: 1,
        missedIntakeDays: 1,
        markedIntakeDays: 2,
        weaknessDays: 1,
        stiffnessDays: 0,
        illnessDays: 2,
        travelDays: 1,
      ));
    });
  });

  group('Правило 8: фактори', () {
    // Десет попълнени дни: фактор в първите пет, пристъп в 01, 02 и 06.
    final days = daysBetween(d('2026-12-01'), d('2026-12-12'));
    final entries = [
      for (final day in daysBetween(d('2026-12-01'), d('2026-12-10')))
        entry(day.iso, EpisodeDayStatus.none),
    ];
    final episodes = [
      for (final day in ['2026-12-01', '2026-12-02', '2026-12-06'])
        episode(at(day, '10:00'), at(day, '11:00')),
    ];

    List<FactorCounts> count(
      List<Exposure> exposures, {
      FactorOutcome outcome = FactorOutcome.episode,
      List<DayState> states = const [],
    }) => countFactors(
      days,
      exposures: exposures,
      episodes: episodes,
      entries: entries,
      states: states,
      context: december,
      outcome: outcome,
    );

    test('„пристъп в X от Y дни“ с фактора и без него', () {
      final result = count([
        for (var i = 1; i <= 5; i++) exposure('2026-12-0$i', Factor.water),
        // Второ отбелязване в същия ден и ден без данни не се броят.
        exposure('2026-12-01', Factor.water),
        exposure('2026-12-11', Factor.water),
      ]);
      expect(result.single, (
        factor: 'water',
        withDays: 5,
        withHits: 2,
        withoutDays: 5,
        withoutHits: 1,
      ));
    });

    test('под пет дни не се показва', () {
      expect(
        count([
          for (var i = 1; i <= 4; i++) exposure('2026-12-0$i', Factor.water),
          exposure('2026-12-05', Factor.water, deleted: true),
        ]),
        isEmpty,
      );
    });

    test('за слабост се броят само дните с отговор за нея', () {
      final result = count(
        [for (var i = 1; i <= 7; i++) exposure('2026-12-0$i', Factor.water)],
        outcome: FactorOutcome.weakness,
        states: [
          for (var i = 1; i <= 5; i++)
            state(
              '2026-12-0$i',
              StateKind.weakness,
              i == 1 ? StateGrade.mild : StateGrade.none,
            ),
          state('2026-12-08', StateKind.weakness, StateGrade.severe),
        ],
      );
      expect(result.single, (
        factor: 'water',
        withDays: 5,
        withHits: 1,
        withoutDays: 1,
        withoutHits: 1,
      ));
    });
  });

  group('Двама родители за един ден', () {
    final day = d('2026-12-01');
    DayCategory category(List<DayEntry> entries) => dayCategory(
      day,
      episodes: const [],
      entries: entries,
      context: december,
    );

    test('„може да съм пропуснал“ има превес над „нямаше“ на другия', () {
      for (final (first, second) in [
        (EpisodeDayStatus.none, EpisodeDayStatus.mayHaveMissed),
        (EpisodeDayStatus.mayHaveMissed, EpisodeDayStatus.none),
      ]) {
        expect(
          category([
            entry('2026-12-01', first, device: 'a'),
            entry('2026-12-01', second, device: 'b', version: 1),
          ]),
          DayCategory.unclear,
          reason: '${first.name}, после ${second.name}',
        );
      }
    });

    test('по-новият отговор на същия родител заменя неговия по-стар', () {
      expect(
        category([
          entry('2026-12-01', EpisodeDayStatus.mayHaveMissed, author: 'А'),
          entry(
            '2026-12-01',
            EpisodeDayStatus.none,
            author: 'А',
            device: 'друг телефон',
            version: 1,
          ),
        ]),
        DayCategory.withoutEpisode,
      );
    });

    test('различно състояние: по-новото и признак за разликата', () {
      final states = [
        state('2026-12-01', StateKind.weakness, StateGrade.severe, version: 1),
        state('2026-12-01', StateKind.weakness, StateGrade.mild, device: 'b'),
        state('2026-12-01', StateKind.stiffness, StateGrade.mild),
        state('2026-12-01', StateKind.stiffness, StateGrade.mild, device: 'b'),
      ];
      expect(
        stateFor(states, day, StateKind.weakness)!.grade,
        StateGrade.severe,
      );
      expect(statesDiffer(states, day, StateKind.weakness), isTrue);
      expect(statesDiffer(states, day, StateKind.stiffness), isFalse);
    });
  });

  group('Правило 9: приеми', () {
    final days = daysBetween(d('2026-12-01'), d('2026-12-07'));

    // Три приема на ден, а в неделя (06.12) не се дължи.
    const morning = ClockTime(8, 0), noon = ClockTime(14, 0);
    const night = ClockTime(20, 0);
    List<ClockTime?> dueAt(Day day) =>
        day.weekday == 7 ? const [] : const [morning, noon, night];
    DoseCounts count(List<Intake> intakes, [List<Day>? wanted]) =>
        countDoses(intakes, 'item', wanted ?? days, dueAt: dueAt);

    test('един отбелязан от три приема не е изцяло даден ден', () {
      expect(
        count(
          [intake('2026-12-01', IntakeStatus.given, time: morning)],
          [d('2026-12-01')],
        ),
        (
          due: 3,
          given: 1,
          missed: 0,
          other: 0,
          unmarked: 2,
          offPlan: 0,
          differing: 0,
        ),
      );
    });

    test('всеки статус е на своето място, сборът е дължимите', () {
      final counts = count([
        intake('2026-12-01', IntakeStatus.given, time: morning),
        intake('2026-12-01', IntakeStatus.later, time: noon),
        intake('2026-12-01', IntakeStatus.missed, time: night),
        intake('2026-12-02', IntakeStatus.partly, time: morning),
        intake('2026-12-02', IntakeStatus.vomited, time: noon),
        intake('2026-12-02', IntakeStatus.unknown, time: night),
        intake('2026-12-03', IntakeStatus.given, time: morning, deleted: true),
        intake('2026-12-04', IntakeStatus.given, time: morning, item: 'other'),
        // Извън периода.
        intake('2026-12-08', IntakeStatus.given, time: morning),
        // В неделя не се дължи, но е отбелязан.
        intake('2026-12-06', IntakeStatus.given, time: morning),
        // Час, който не е в плана.
        intake('2026-12-05', IntakeStatus.given, time: const ClockTime(9, 0)),
      ]);
      expect(counts, (
        due: 18,
        given: 2,
        missed: 1,
        other: 3,
        unmarked: 12,
        offPlan: 2,
        differing: 0,
      ));
      expect(
        counts.given + counts.missed + counts.other + counts.unmarked,
        counts.due,
      );
    });

    test('един прием от двама родители се брои веднъж, по-новият важи', () {
      final intakes = [
        intake('2026-12-01', IntakeStatus.given, time: morning),
        intake('2026-12-01', IntakeStatus.given, time: morning, version: 1),
        intake('2026-12-01', IntakeStatus.missed, time: noon, version: 5),
        intake('2026-12-01', IntakeStatus.given, time: noon),
      ];
      for (final order in [intakes, intakes.reversed.toList()]) {
        final counts = count(order, [d('2026-12-01')]);
        expect((counts.given, counts.missed, counts.unmarked), (1, 1, 1));
        expect(counts.differing, 1);
        final marks = {
          for (final mark in intakeMarks(order)) mark.intake.plannedTime: mark,
        };
        expect(marks[morning]!.byTwo, isTrue);
        expect(marks[morning]!.differs, isFalse);
        expect(marks[noon]!.differs, isTrue);
        expect(marks[noon]!.intake.status, IntakeStatus.missed);
        expect(countMissedDays(order, days), (missed: 1, marked: 1));
      }
    });

    test('по-късно поправен на „дадено“ прием не е пропуснат', () {
      final intakes = [
        intake('2026-12-01', IntakeStatus.missed, time: morning),
        intake('2026-12-01', IntakeStatus.given, time: morning, version: 1),
      ];
      expect(countMissedDays(intakes, days), (missed: 0, marked: 1));
    });

    test('неотбелязаното не е пропусната доза', () {
      final counts = count([]);
      expect((counts.missed, counts.unmarked, counts.due), (0, 18, 18));
      expect(countMissedDays([], days), (missed: 0, marked: 0));
    });
  });
}
