// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/device/reminder_plan.dart';
import 'package:ahc_diary/data/device/reminder_settings.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/records.dart';

// Измислени записи.

final _stamp = DateTime.utc(2026);

Child _child(String id) => Child(
  id: id,
  createdAt: _stamp,
  updatedAt: _stamp,
  revision: 1,
  deviceId: 'device',
  name: 'Име $id',
  birthDate: Day(2020, 1, 1),
  avatarColor: 0,
);

PlanItem _item(
  String id,
  List<String> times, {
  String child = 'child',
  PlanRole role = PlanRole.ongoing,
  bool reminder = true,
  String? from,
  String? to,
  Set<int>? weekdays,
}) => PlanItem(
  id: id,
  childId: child,
  createdAt: _stamp,
  updatedAt: _stamp,
  revision: 1,
  deviceId: 'device',
  role: role,
  category: PlanCategory.medicine,
  name: 'Продукт $id',
  times: [for (final time in times) ClockTime.parse(time)],
  reminder: reminder,
  weekdays: weekdays,
  startedOn: from == null ? null : Day.parse(from),
  endedOn: to == null ? null : Day.parse(to),
);

Intake _intake(
  String item,
  String day,
  String time, [
  IntakeStatus status = IntakeStatus.given,
]) => Intake(
  id: 'intake-$item-$day-$time',
  childId: 'child',
  createdAt: _stamp,
  updatedAt: _stamp,
  revision: 1,
  deviceId: 'device',
  planItemId: item,
  day: Day.parse(day),
  plannedTime: ClockTime.parse(time),
  status: status,
);

const _onlyDoses = ReminderSettings(daily: false);
const _onlyDaily = ReminderSettings(doses: false);

List<PlannedReminder> _plan({
  ReminderSettings settings = const ReminderSettings(),
  List<String> children = const ['child'],
  List<PlanItem> items = const [],
  List<PlanChange> changes = const [],
  List<Intake> intakes = const [],
  List<DayEntry> entries = const [],
  Snoozes snoozes = const {},
  required Moment now,
  int limit = 60,
  int days = 2,
  Map<String, DateTime> missed = const {},
  Set<String> handled = const {},
}) => planReminders(
  settings: settings,
  data: ReminderData(
    children: [for (final id in children) _child(id)],
    items: items,
    changes: changes,
    intakes: intakes,
    entries: entries,
  ),
  snoozes: snoozes,
  now: now.utc,
  zone: zone,
  limit: limit,
  days: days,
  missed: missed,
  handled: handled,
);

/// „doses 2026-12-22 14:30 first [a, b]“, по часовника в София.
List<String> _show(List<PlannedReminder> planned) => [
  for (final r in planned)
    if (r.slot.kind != ReminderKind.resume)
      [
        r.slot.kind.name,
        zone.momentAt(r.at).day,
        zone.momentAt(r.at).time,
        r.stage.name,
        if (r.slot.itemIds.isNotEmpty) r.slot.itemIds,
      ].join(' '),
];

void main() {
  final noon = at('2026-12-22', '12:00');

  group('дневно напомняне', () {
    test('идва в избрания час и още веднъж след час', () {
      expect(_show(_plan(settings: _onlyDaily, now: noon)), [
        'daily 2026-12-22 20:30 first',
        'daily 2026-12-22 21:30 repeat',
        'daily 2026-12-23 20:30 first',
        'daily 2026-12-23 21:30 repeat',
      ]);
      const once = ReminderSettings(
        doses: false,
        dailyRepeat: false,
        dailyTime: ClockTime(22, 0),
      );
      expect(_show(_plan(settings: once, now: noon)), [
        'daily 2026-12-22 22:00 first',
        'daily 2026-12-23 22:00 first',
      ]);
    });

    test('попълненият ден се пропуска, следващият остава', () {
      expect(
        _show(
          _plan(
            settings: _onlyDaily,
            now: noon,
            entries: [entry('2026-12-22', EpisodeDayStatus.none)],
          ),
        ),
        ['daily 2026-12-23 20:30 first', 'daily 2026-12-23 21:30 repeat'],
      );
    });

    test('без отговор за пристъпите денят не е попълнен', () {
      expect(
        _plan(
          settings: _onlyDaily,
          now: noon,
          entries: [entry('2026-12-22', null)],
        ).first.slot.day,
        Day(2026, 12, 22),
      );
    });

    test('попълнен само за едното дете: пак идва', () {
      expect(
        _show(
          _plan(
            settings: _onlyDaily,
            children: ['child', 'second'],
            now: noon,
            entries: [entry('2026-12-22', EpisodeDayStatus.none)],
          ),
        ).first,
        'daily 2026-12-22 20:30 first',
      );
    });

    test('без деца и при изключен ключ няма нищо', () {
      expect(_plan(children: const [], now: noon), isEmpty);
      expect(
        _plan(
          settings: const ReminderSettings(daily: false, doses: false),
          items: [
            _item('a', ['14:00']),
          ],
          now: noon,
        ),
        isEmpty,
      );
    });

    test('повторението след полунощ е за вчерашния ден', () {
      const late = ReminderSettings(doses: false, dailyTime: ClockTime(23, 30));
      final planned = _plan(settings: late, now: at('2026-12-22', '00:10'));
      expect(_show(planned).first, 'daily 2026-12-22 00:30 repeat');
      final repeat = planned.firstWhere(
        (r) => r.slot.kind == ReminderKind.daily,
      );
      expect(repeat.slot.day, Day(2026, 12, 21));
    });
  });

  group('лекарства', () {
    test('един час е едно известие, и за две деца', () {
      final planned = _plan(
        settings: _onlyDoses,
        children: ['child', 'second'],
        items: [
          _item('a', ['14:00', '20:00']),
          _item('b', ['14:00'], child: 'second'),
        ],
        now: noon,
        days: 1,
      );
      expect(_show(planned), [
        'doses 2026-12-22 14:00 first [a, b]',
        'doses 2026-12-22 14:30 repeat [a, b]',
        'doses 2026-12-22 20:00 first [a]',
        'doses 2026-12-22 20:30 repeat [a]',
      ]);
    });

    test('само в срок, с напомняне, постоянно и на наличното дете', () {
      expect(
        _show(
          _plan(
            settings: const ReminderSettings(daily: false, dosesRepeat: false),
            items: [
              _item('active', ['14:00'], from: '2026-12-23'),
              _item('stopped', ['14:00'], to: '2026-12-22'),
              _item('stops', ['15:00'], to: '2026-12-23'),
              _item('silent', ['14:00'], reminder: false),
              _item('episode', ['14:00'], role: PlanRole.duringEpisode),
              _item('gone', ['14:00'], child: 'deleted'),
              _item('no-time', []),
            ],
            now: noon,
          ),
        ),
        [
          'doses 2026-12-22 15:00 first [stops]',
          'doses 2026-12-23 14:00 first [active]',
        ],
      );
    });

    test('отбелязаното отпада, каквото и да е отговорено', () {
      final items = [
        _item('a', ['14:00']),
        _item('b', ['14:00']),
      ];
      expect(
        _show(
          _plan(
            settings: _onlyDoses,
            items: items,
            intakes: [_intake('a', '2026-12-22', '14:00', IntakeStatus.missed)],
            now: noon,
            days: 1,
          ),
        ),
        [
          'doses 2026-12-22 14:00 first [b]',
          'doses 2026-12-22 14:30 repeat [b]',
        ],
      );
      expect(
        _plan(
          settings: _onlyDoses,
          items: items,
          intakes: [
            for (final id in ['a', 'b']) _intake(id, '2026-12-22', '14:00'),
          ],
          now: noon,
          days: 1,
        ),
        isEmpty,
      );
    });

    test('неотбелязано в 14:00: в 14:10 остава само повторението', () {
      expect(
        _show(
          _plan(
            settings: _onlyDoses,
            items: [
              _item('a', ['14:00']),
            ],
            now: at('2026-12-22', '14:10'),
            days: 1,
          ),
        ),
        ['doses 2026-12-22 14:30 repeat [a]'],
      );
    });

    test('отложеното замества повторението, и след като мине', () {
      final slot = ReminderSlot(
        ReminderKind.doses,
        Day(2026, 12, 22),
        const ClockTime(14, 0),
        const ['a'],
      );
      final snoozes = {
        slot.key: (slot: slot, at: at('2026-12-22', '14:25').utc),
      };
      List<String> planAt(String time) => _show(
        _plan(
          settings: _onlyDoses,
          items: [
            _item('a', ['14:00']),
          ],
          snoozes: snoozes,
          now: at('2026-12-22', time),
          days: 1,
        ),
      );
      expect(planAt('14:10'), ['doses 2026-12-22 14:25 snoozed [a]']);
      expect(planAt('14:26'), isEmpty);
    });

    test('часът с неприето „Дадено“ мълчи', () {
      expect(
        _show(
          _plan(
            settings: _onlyDoses,
            items: [
              _item('a', ['14:00', '20:00']),
            ],
            now: at('2026-12-22', '14:05'),
            days: 1,
            handled: {'doses|2026-12-22|14:00'},
          ),
        ),
        [
          'doses 2026-12-22 20:00 first [a]',
          'doses 2026-12-22 20:30 repeat [a]',
        ],
      );
    });
  });

  group('следващият прием на същия продукт', () {
    const once = ReminderSettings(daily: false, dosesRepeat: false);
    ReminderData data(List<PlanItem> items) => ReminderData(
      children: [_child('child')],
      items: items,
      changes: const [],
      intakes: const [],
      entries: const [],
    );
    ReminderSlot slot(
      String day,
      String time, [
      List<String> ids = const ['a'],
    ]) => ReminderSlot(
      ReminderKind.doses,
      Day.parse(day),
      ClockTime.parse(time),
      ids,
    );

    test('маха старото известие, а другият продукт не го маха', () {
      final both = data([
        _item('a', ['08:00', '20:00']),
        _item('b', ['12:00']),
      ]);
      final old = slot('2026-12-22', '08:00');
      bool pendingAt(String day, String time) =>
          both.isPending(old, at(day, time).utc, zone);
      expect(pendingAt('2026-12-22', '12:01'), isTrue);
      expect(pendingAt('2026-12-22', '19:59'), isTrue);
      expect(pendingAt('2026-12-22', '20:00'), isFalse);
    });

    test('веднъж седмично: стои до другата седмица', () {
      final weekly = data([
        _item('a', ['08:00'], weekdays: {2}),
      ]);
      expect(
        weekly.nextDose(slot('2026-12-22', '08:00'), zone),
        at('2026-12-29', '08:00').utc,
      );
    });

    test('повторение и отложено след следващия прием не идват', () {
      final items = [
        _item('a', ['08:00', '08:20']),
      ];
      expect(
        _show(
          _plan(
            settings: _onlyDoses,
            items: items,
            now: at('2026-12-22', '07:00'),
            days: 1,
          ),
        ),
        [
          'doses 2026-12-22 08:00 first [a]',
          'doses 2026-12-22 08:20 first [a]',
          'doses 2026-12-22 08:50 repeat [a]',
        ],
      );
      final first = slot('2026-12-22', '08:00');
      expect(
        _show(
          _plan(
            settings: once,
            items: items,
            snoozes: {
              first.key: (slot: first, at: at('2026-12-22', '08:25').utc),
            },
            now: at('2026-12-22', '08:10'),
            days: 1,
          ),
        ),
        ['doses 2026-12-22 08:20 first [a]'],
      );
    });

    test('всяко планирано знае докога важи', () {
      final planned = _plan(
        settings: once,
        items: [
          _item('a', ['08:00', '20:00']),
        ],
        now: at('2026-12-22', '07:00'),
        days: 1,
      );
      expect(planned.first.until, at('2026-12-22', '20:00').utc);
    });
  });

  group('телефонът не е могъл да напомни', () {
    List<String> missedAt(
      String time, {
      List<String> times = const ['08:00'],
      String day = '2026-12-22',
      ReminderSettings settings = const ReminderSettings(dosesRepeat: false),
      Set<String> known = const {},
      List<Intake> intakes = const [],
      Set<int>? weekdays,
    }) => [
      for (final slot in missedDoses(
        settings: settings,
        data: ReminderData(
          children: [_child('child')],
          items: [_item('a', times, weekdays: weekdays)],
          changes: const [],
          intakes: intakes,
          entries: const [],
        ),
        snoozes: const {},
        known: known,
        now: at(day, time).utc,
        zone: zone,
      ))
        '${slot.day} ${slot.time}',
    ];

    test('казва се до шест часа назад', () {
      expect(missedAt('07:59'), isEmpty);
      expect(missedAt('08:00'), ['2026-12-22 08:00']);
      expect(missedAt('14:00'), ['2026-12-22 08:00']);
      expect(missedAt('14:01'), isEmpty);
    });

    test('но само до следващия прием на продукта', () {
      const times = ['08:00', '12:00'];
      expect(missedAt('11:59', times: times), ['2026-12-22 08:00']);
      expect(missedAt('12:01', times: times), ['2026-12-22 12:00']);
    });

    test('вчерашен прием след полунощ и недължим ден', () {
      expect(missedAt('01:00', times: ['23:50']), ['2026-12-21 23:50']);
      expect(missedAt('09:00', weekdays: {1}), isEmpty);
    });

    test('отбелязано, вече казано и предстоящо повторение: нищо', () {
      expect(
        missedAt('09:00', intakes: [_intake('a', '2026-12-22', '08:00')]),
        isEmpty,
      );
      expect(missedAt('09:00', known: {'doses|2026-12-22|08:00'}), isEmpty);
      const repeating = ReminderSettings();
      expect(missedAt('08:10', settings: repeating), isEmpty);
      expect(missedAt('08:31', settings: repeating), ['2026-12-22 08:00']);
      expect(
        missedAt('09:00', settings: const ReminderSettings(doses: false)),
        isEmpty,
      );
    });

    test('зона на запад: часът пак предстои и се напомня нормално', () {
      final planned = _plan(
        settings: const ReminderSettings(daily: false, dosesRepeat: false),
        items: [
          _item('a', ['08:00']),
        ],
        missed: {'doses|2026-12-22|08:00': at('2026-12-22', '06:00').utc},
        now: at('2026-12-22', '07:00'),
        days: 1,
      );
      expect(_show(planned), ['doses 2026-12-22 08:00 first [a]']);
    });
  });

  group('избрани дни от седмицата', () {
    const once = ReminderSettings(daily: false, dosesRepeat: false);
    // 21.12.2026 е понеделник.
    test('понеделник и четвъртък: нищо във вторник и другите дни', () {
      final planned = _plan(
        settings: once,
        items: [
          _item('a', ['08:00'], weekdays: {1, 4}),
        ],
        now: at('2026-12-21', '07:00'),
        days: 9,
      );
      expect(_show(planned), [
        'doses 2026-12-21 08:00 first [a]',
        'doses 2026-12-24 08:00 first [a]',
        'doses 2026-12-28 08:00 first [a]',
      ]);
    });

    test('без избор и празен избор значат всеки ден', () {
      for (final weekdays in [null, <int>{}]) {
        expect(
          _show(
            _plan(
              settings: once,
              items: [
                _item('a', ['08:00'], weekdays: weekdays),
              ],
              now: at('2026-12-21', '07:00'),
              days: 7,
            ),
          ),
          hasLength(7),
        );
      }
    });

    test('в един час остава само дължимото за деня', () {
      expect(
        _show(
          _plan(
            settings: once,
            items: [
              _item('monday', ['08:00'], weekdays: {1}),
              _item('daily', ['08:00']),
            ],
            now: at('2026-12-21', '07:00'),
          ),
        ),
        [
          'doses 2026-12-21 08:00 first [monday, daily]',
          'doses 2026-12-22 08:00 first [daily]',
        ],
      );
    });

    test('повторението след полунощ е за дължимия ден, не за новия', () {
      final planned = _plan(
        settings: _onlyDoses,
        items: [
          _item('a', ['23:50'], weekdays: {1}),
        ],
        now: at('2026-12-21', '23:55'),
        days: 2,
      );
      expect(_show(planned), ['doses 2026-12-22 00:20 repeat [a]']);
      final repeat = planned.firstWhere(
        (r) => r.slot.kind == ReminderKind.doses,
      );
      expect(repeat.slot.day, Day(2026, 12, 21));
    });

    test('прием точно в полунощ е в започващия ден', () {
      expect(
        _show(
          _plan(
            settings: once,
            items: [
              _item('a', ['00:00'], weekdays: {2}),
            ],
            now: at('2026-12-21', '12:00'),
            days: 3,
          ),
        ),
        ['doses 2026-12-22 00:00 first [a]'],
      );
    });

    test('смяната на времето не мести деня и часа', () {
      // 29.03 и 25.10.2026 са недели: ден от 23 и от 25 часа.
      for (final (now, days) in [
        ('2026-03-28', ['2026-03-29', '2026-03-30', '2026-04-05']),
        ('2026-10-24', ['2026-10-25', '2026-10-26', '2026-11-01']),
      ]) {
        for (final time in ['00:00', '08:00', '23:50']) {
          expect(
            _show(
              _plan(
                settings: once,
                items: [
                  _item('a', [time], weekdays: {7, 1}),
                ],
                now: at(now, '12:00'),
                days: 9,
              ),
            ),
            [for (final day in days) 'doses $day $time first [a]'],
          );
        }
      }
    });

    test('показаното известие отпада при смяна на деня или часа', () {
      final slot = ReminderSlot(
        ReminderKind.doses,
        Day(2026, 12, 21),
        const ClockTime(8, 0),
        const ['a'],
      );
      bool pending(PlanItem item) => ReminderData(
        children: [_child('child')],
        items: [item],
        changes: const [],
        intakes: const [],
        entries: const [],
      ).isPending(slot, at('2026-12-21', '08:05').utc, zone);
      expect(pending(_item('a', ['08:00'], weekdays: {1})), isTrue);
      expect(pending(_item('a', ['08:00'], weekdays: {2})), isFalse);
      expect(pending(_item('a', ['09:00'])), isFalse);
    });
  });

  group('смяна „от утре“', () {
    PlanChange change(String before, String after, PlanChangeType type) =>
        PlanChange(
          id: 'change',
          childId: 'child',
          createdAt: _stamp,
          updatedAt: _stamp,
          revision: 1,
          deviceId: 'device',
          planItemId: 'a',
          changedOn: Day(2026, 12, 23),
          type: type,
          before: before,
          after: after,
        );
    const once = ReminderSettings(daily: false, dosesRepeat: false);

    test('днес важи старият час, от утре новият', () {
      final planned = _plan(
        settings: once,
        items: [
          _item('a', ['21:00']),
        ],
        changes: [change('20:00', '21:00', PlanChangeType.timeChanged)],
        now: noon,
      );
      expect(_show(planned), [
        'doses 2026-12-22 20:00 first [a]',
        'doses 2026-12-23 21:00 first [a]',
      ]);
    });

    test('показаното в стария час остава, в новия днес няма', () {
      final data = ReminderData(
        children: [_child('child')],
        items: [
          _item('a', ['21:00']),
        ],
        changes: [change('20:00', '21:00', PlanChangeType.timeChanged)],
        intakes: const [],
        entries: const [],
      );
      ReminderSlot slot(int hour) => ReminderSlot(
        ReminderKind.doses,
        Day(2026, 12, 22),
        ClockTime(hour, 0),
        const ['a'],
      );
      final evening = at('2026-12-22', '20:05').utc;
      expect(data.isPending(slot(20), evening, zone), isTrue);
      expect(data.isPending(slot(21), evening, zone), isFalse);
    });

    test('нови дни от утре: днешният прием остава', () {
      final planned = _plan(
        settings: once,
        items: [
          _item('a', ['20:00'], weekdays: {1, 4}),
        ],
        changes: [
          change('20:00', 'Mon Thu, 20:00', PlanChangeType.daysChanged),
        ],
        now: noon,
        days: 3,
      );
      expect(_show(planned), [
        'doses 2026-12-22 20:00 first [a]',
        'doses 2026-12-24 20:00 first [a]',
      ]);
    });
  });

  test('три приема на ден са три отделни известия', () {
    expect(
      _show(
        _plan(
          settings: const ReminderSettings(daily: false, dosesRepeat: false),
          items: [
            _item('a', ['08:00', '14:00', '20:00']),
          ],
          now: at('2026-12-22', '07:00'),
          days: 1,
        ),
      ),
      [
        'doses 2026-12-22 08:00 first [a]',
        'doses 2026-12-22 14:00 first [a]',
        'doses 2026-12-22 20:00 first [a]',
      ],
    );
  });

  group('лятно часово време', () {
    test('часът остава местният през пролетта и есента', () {
      for (final (day, next) in [
        ('2026-03-28', '2026-03-29'),
        ('2026-10-24', '2026-10-25'),
      ]) {
        final planned = _plan(
          settings: const ReminderSettings(daily: false, dosesRepeat: false),
          items: [
            _item('a', ['08:00']),
          ],
          now: at(day, '07:00'),
        );
        expect(_show(planned), [
          'doses $day 08:00 first [a]',
          'doses $next 08:00 first [a]',
        ]);
        final apart = planned[1].at.difference(planned[0].at);
        expect(apart, isNot(const Duration(hours: 24)));
      }
    });

    test('несъществуващият час идва един час по-късно, не изчезва', () {
      expect(
        _show(
          _plan(
            settings: const ReminderSettings(daily: false, dosesRepeat: false),
            items: [
              _item('a', ['03:30']),
            ],
            now: at('2026-03-29', '01:00'),
            days: 1,
          ),
        ),
        ['doses 2026-03-29 04:30 first [a]'],
      );
    });

    test('повтореният час идва веднъж', () {
      expect(
        _plan(
          settings: const ReminderSettings(daily: false, dosesRepeat: false),
          items: [
            _item('a', ['03:30']),
          ],
          now: at('2026-10-25', '01:00'),
          days: 1,
        ).where((r) => r.slot.kind == ReminderKind.doses),
        hasLength(1),
      );
    });
  });

  group('ограничението на телефона', () {
    final many = [
      _item('a', [
        for (var h = 6; h < 22; h += 2) '${'$h'.padLeft(2, '0')}:00',
      ]),
    ];

    test('никога повече от позволеното, най-близките остават', () {
      final planned = _plan(items: many, now: noon, days: 14, limit: 20);
      expect(planned.length, inInclusiveRange(19, 20));
      expect(_show(planned).first, 'doses 2026-12-22 12:30 repeat [a]');
      final limit = noon.utc.add(const Duration(days: 2));
      expect(
        planned.where(
          (r) => r.stage == ReminderStage.repeat && r.at.isAfter(limit),
        ),
        isEmpty,
      );
    });

    test('предупреждението не измества прием', () {
      final all = _plan(items: many, now: noon, days: 14, limit: 1000);
      final cut = _plan(items: many, now: noon, days: 14, limit: 60);
      final doses = _show(cut).where((r) => !r.contains('repeat')).toList();
      expect(
        doses,
        _show(all).where((r) => !r.contains('repeat')).take(doses.length),
      );
      expect(
        cut.where((r) => r.slot.kind == ReminderKind.resume),
        hasLength(2),
      );
    });

    test(
      'идва два пъти, поне ден преди последния прием и не заедно с него',
      () {
        for (final limit in [40, 60, 400]) {
          final planned = _plan(items: many, now: noon, days: 14, limit: limit);
          final warnings = [
            for (final r in planned)
              if (r.slot.kind == ReminderKind.resume) r.at,
          ];
          final others = [
            for (final r in planned)
              if (r.slot.kind != ReminderKind.resume) r.at,
          ];
          expect(warnings, hasLength(2));
          for (final warning in warnings) {
            expect(
              others.last.difference(warning),
              greaterThanOrEqualTo(const Duration(hours: 24)),
            );
            expect(others, isNot(contains(warning)));
          }
        }
      },
    );

    test('лечението свършва само: няма предупреждение', () {
      List<PlannedReminder> planFor(ReminderSettings settings, {String? to}) =>
          _plan(
            settings: settings,
            items: [
              _item('a', ['20:00'], to: to),
            ],
            now: noon,
            days: 14,
            limit: 60,
          ).where((r) => r.slot.kind == ReminderKind.resume).toList();
      expect(planFor(_onlyDoses, to: '2026-12-30'), isEmpty);
      expect(planFor(_onlyDoses), hasLength(2));
      // Дневното напомняне продължава и без лекарства.
      expect(planFor(const ReminderSettings(), to: '2026-12-30'), hasLength(2));
    });

    test('рядък продукт след края на планираното също продължава', () {
      final planned = _plan(
        settings: _onlyDoses,
        items: [
          _item('a', ['20:00'], weekdays: {1}),
        ],
        now: noon,
        days: 14,
        limit: 60,
      );
      expect(planned.any((r) => r.slot.kind == ReminderKind.resume), isTrue);
    });

    test('съвсем кратък план: предупреждението пак идва преди края', () {
      final planned = _plan(items: many, now: noon, days: 14, limit: 6);
      final warning = planned.singleWhere(
        (r) => r.slot.kind == ReminderKind.resume,
      );
      expect(warning.at.isBefore(planned.last.at), isTrue);
      expect(warning.at.isAfter(noon.utc), isTrue);
    });

    test('номерата са различни и се повтарят след рестарт', () {
      List<int> ids() => [
        for (final r in _plan(items: many, now: noon, days: 14, limit: 400))
          r.id,
      ];
      expect(ids().toSet(), hasLength(ids().length));
      expect(ids(), ids());
      expect(ids().every((id) => id > 0 && id < 0x7fffffff), isTrue);
    });
  });

  group('напомняне за архив', () {
    final now = at('2026-12-22', '12:00').utc;
    DateTime days(int before) => now.subtract(Duration(days: before));
    ReminderSettings every(
      int weeks, {
      Map<String, DateTime> last = const {},
      DateTime? since,
    }) => ReminderSettings(
      backupWeeks: weeks,
      backupSince: since ?? days(0),
      lastBackups: last,
    );
    PlannedReminder? plan(ReminderSettings settings, List<Child> children) =>
        planBackup(
          settings: settings,
          children: children,
          now: now,
          zone: zone,
        );
    final a = _child('a');
    final b = _child('b');

    test('изключено по подразбиране; без деца няма', () {
      expect(const ReminderSettings().backupWeeks, 0);
      expect(plan(const ReminderSettings(), [a]), isNull);
      expect(plan(every(1), []), isNull);
    });

    test('толкова седмици след последния архив', () {
      for (final weeks in ReminderSettings.backupChoices) {
        final next = plan(every(weeks, last: {'a': days(3)}), [a])!;
        expect(next.slot.day, Day(2026, 12, 19).addDays(weeks * 7));
        expect(next.slot.time, backupTime);
        expect(next.at, zone.momentOf(next.slot.day, backupTime).utc);
      }
    });

    test('решава най-старият архив от всички деца', () {
      final settings = every(2, last: {'a': days(1), 'b': days(10)});
      expect(plan(settings, [a, b])!.slot.day, Day(2026, 12, 26));
      // Скорошен архив за всички: чак след пълния период.
      final recent = every(2, last: {'a': days(0), 'b': days(0)});
      expect(plan(recent, [a, b])!.slot.day, Day(2027, 1, 5));
    });

    test('без архив се брои от включването, не идва веднага', () {
      expect(plan(every(1), [a])!.slot.day, Day(2026, 12, 29));
      // Детето без архив не се крие зад другото.
      expect(
        plan(every(1, last: {'a': days(0)}, since: days(5)), [a, b])!.slot.day,
        Day(2026, 12, 24),
      );
    });

    test('пропуснатото не се трупа: следващото е след цял период', () {
      final next = plan(every(1, last: {'a': days(30)}), [a])!;
      expect(next.at.isAfter(now), isTrue);
      expect(next.at.difference(now).inDays, lessThan(7));
      // 22.11 + n × 7 дни.
      expect(next.slot.day.daysSince(Day(2026, 11, 22)) % 7, 0);
    });
  });

  test('съдържанието на известието е само с вътрешни номера', () {
    final payload = ReminderPayload(
      ReminderSlot(
        ReminderKind.doses,
        Day(2026, 12, 22),
        const ClockTime(14, 0),
        const ['a', 'b'],
      ),
      noon.utc,
      exact: true,
      stage: ReminderStage.missed,
      showsName: true,
      expiresAfter: const Duration(minutes: 30),
    );
    final read = ReminderPayload.tryParse(payload.encode())!;
    expect(read.encode(), payload.encode());
    expect(read.slot.key, payload.slot.key);
    expect(read.at, noon.utc);
    expect((read.stage, read.showsName), (ReminderStage.missed, true));
    expect(payload.encode(), isNot(contains('Продукт')));
    for (final foreign in [null, '', 'x', '{}', '[1]', '{"k":"doses"}']) {
      expect(ReminderPayload.tryParse(foreign), isNull);
    }
  });

  test('настройките: по подразбиране и развален час', () {
    final standard = ReminderSettings.read(SettingsStore.inMemory());
    expect(
      (standard.daily, standard.dailyTime, standard.doses, standard.doseNames),
      (true, const ClockTime(20, 30), true, false),
    );
    final broken = ReminderSettings.read(
      SettingsStore.inMemory({ReminderSettings.dailyTimeKey: '99:99'}),
    );
    expect(broken.dailyTime, const ClockTime(20, 30));
  });
}
