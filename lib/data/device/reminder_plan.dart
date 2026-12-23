// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../features/treatment/plan_text.dart'
    show dueTimesOn, isScheduleChange;
import 'reminder_settings.dart';

// Смятането на напомнянията: чисти функции, без телефона и без текстове.

enum ReminderKind {
  /// Въпросът за дневния запис.
  daily,

  /// Приемите в един час, за всички деца заедно.
  doses,

  /// Предупреждение, че планираното напред свършва: телефонът пази ограничен
  /// брой известия.
  resume,

  /// Време е за архив.
  backup,
}

/// Кое поред е известието за същото нещо.
enum ReminderStage {
  first,
  repeat,
  snoozed,

  /// Часът е минал, без телефонът да може да напомни: бил е изключен или е
  /// сменена зоната. Казва какво липсва, без подкана да се даде.
  missed,

  /// „Дадено“ е докоснато, след като е дошъл следващият прием: не се знае за
  /// кой от двата е, затова не е записано.
  unclear,
}

/// За какво е напомнянето. Това влиза в известието и в опашката, затова е
/// само с вътрешни номера: без име, лекарство и болест.
class ReminderSlot {
  const ReminderSlot(
    this.kind,
    this.day,
    this.time, [
    this.itemIds = const [],
    this.children = 1,
  ]);

  final ReminderKind kind;
  final Day day;

  /// Часът от плана, не часът на известието.
  final ClockTime time;

  /// Продуктите от плана, които още не са отбелязани.
  final List<String> itemIds;

  /// На колко деца са продуктите.
  final int children;

  /// Едно и също за всички известия за този час.
  String get key => '${kind.name}|$day|$time';

  /// Номерът на известието. Смята се от часа, за да се намери и след рестарт.
  int id(ReminderStage stage) {
    final day = this.day.daysSince(Day(2026, 1, 1)) % 512;
    return 1000000 +
        (day * 1440 + time.minutesOfDay) * 20 +
        kind.index * 5 +
        stage.index;
  }

  Map<String, Object?> toJson() => {
    'k': kind.name,
    'd': day.iso,
    't': '$time',
    if (itemIds.isNotEmpty) 'i': itemIds,
    if (children > 1) 'c': children,
  };

  /// Хвърля [FormatException] или [TypeError] при чуждо съдържание.
  static ReminderSlot fromJson(Map<String, Object?> json) => ReminderSlot(
    ReminderKind.values.byName(json['k'] as String),
    Day.parse(json['d'] as String),
    ClockTime.parse(json['t'] as String),
    [...?(json['i'] as List?)?.cast<String>()],
    json['c'] as int? ?? 1,
  );
}

/// Едно известие, което трябва да чака в телефона.
class PlannedReminder {
  const PlannedReminder(this.slot, this.stage, this.at, {this.until});

  final ReminderSlot slot;
  final ReminderStage stage;

  /// Кога идва, в UTC.
  final DateTime at;

  /// Докога има смисъл: идва следващият прием на същия продукт.
  final DateTime? until;

  int get id => slot.id(stage);
}

/// „След 1 час“ и „След 15 мин“: за кой час и кога пак.
typedef Snoozes = Map<String, ({ReminderSlot slot, DateTime at})>;

/// Записите, от които зависят напомнянията.
class ReminderData {
  const ReminderData({
    required this.children,
    required this.items,
    required this.changes,
    required this.intakes,
    required this.entries,
  });

  /// Само собствените деца.
  final List<Child> children;
  final List<PlanItem> items;

  /// Историята на плана: режимът може да се сменя чак „от утре“.
  final List<PlanChange> changes;
  final List<Intake> intakes;
  final List<DayEntry> entries;

  Set<String> get _childIds => {
    for (final child in children)
      if (!child.isDeleted) child.id,
  };

  /// Денят е попълнен, когато за всяко дете е отговорено имало ли е пристъпи.
  /// Без деца няма какво да се попълва.
  bool isDayFilled(Day day) => _childIds.every(
    (id) =>
        entryFor(entries.where((e) => e.childId == id), day)?.episodeStatus !=
        null,
  );

  /// Продуктите с напомняне, които се дължат в [day], по час. С [marked] са и отбелязаните.
  Map<ClockTime, List<PlanItem>> dosesOn(Day day, {bool marked = false}) {
    final children = _childIds;
    final byTime = <ClockTime, List<PlanItem>>{};
    for (final item in items) {
      if (!item.reminder ||
          item.role != PlanRole.ongoing ||
          !children.contains(item.childId)) {
        continue;
      }
      for (final time in _timesOn(item, day).toSet()) {
        if (marked || !isMarked(item.id, day, time)) {
          byTime.putIfAbsent(time, () => []).add(item);
        }
      }
    }
    return {
      for (final time in byTime.keys.toList()..sort()) time: byTime[time]!,
    };
  }

  /// Часовете за [day]. При смяна „от утре“ продуктът вече носи новите, а днес
  /// важат старите: те се четат от историята само тогава.
  List<ClockTime> _timesOn(PlanItem item, Day day) {
    final changesLater = changes.any(
      (c) =>
          !c.isDeleted &&
          c.planItemId == item.id &&
          c.changedOn > day &&
          isScheduleChange(c.type),
    );
    if (changesLater) return dueTimesOn(item, changes, day);
    return item.isDueOn(day) ? item.times : const [];
  }

  /// Всеки отговор спира напомнянето, не само „дадено“.
  bool isMarked(String itemId, Day day, ClockTime time) => intakes.any(
    (i) =>
        !i.isDeleted &&
        i.planItemId == itemId &&
        i.day == day &&
        i.plannedTime == time,
  );

  /// Кога идва следващият прием на някой от продуктите в [slot], и да не е
  /// отбелязан. До две седмици напред: дните се повтарят всяка седмица.
  DateTime? nextDose(ReminderSlot slot, DayZone zone) {
    final after = zone.momentOf(slot.day, slot.time).utc;
    DateTime? next;
    for (final item in items) {
      if (!slot.itemIds.contains(item.id)) continue;
      for (var offset = 0; offset <= 14; offset++) {
        final day = slot.day.addDays(offset);
        final times = [
          for (final time in _timesOn(item, day))
            if (zone.momentOf(day, time).utc case final at
                when at.isAfter(after))
              at,
        ];
        if (times.isEmpty) continue;
        final first = times.reduce((a, b) => a.isBefore(b) ? a : b);
        if (next == null || first.isBefore(next)) next = first;
        break;
      }
    }
    return next;
  }

  /// Има ли в [now] още смисъл от вече показано известие.
  bool isPending(ReminderSlot slot, DateTime now, DayZone zone) {
    final until = switch (slot.kind) {
      ReminderKind.doses => nextDose(slot, zone),
      // На следващия ден идва новото.
      _ => zone.momentOf(slot.day.addDays(1), slot.time).utc,
    };
    if (until != null && !now.toUtc().isBefore(until)) return false;
    return switch (slot.kind) {
      ReminderKind.daily => !isDayFilled(slot.day),
      // За архива решава [backupDueOn].
      ReminderKind.resume || ReminderKind.backup => false,
      ReminderKind.doses => items.any(
        (item) =>
            slot.itemIds.contains(item.id) &&
            // Сменен час или ден: старото известие би подканило за втора доза.
            _timesOn(item, slot.day).contains(slot.time) &&
            _childIds.contains(item.childId) &&
            !isMarked(item.id, slot.day, slot.time),
      ),
    };
  }

  /// Неотбелязаните приеми в [day], по едно за всеки час.
  Iterable<ReminderSlot> doseSlots(Day day) => [
    for (final MapEntry(key: time, value: due) in dosesOn(day).entries)
      ReminderSlot(ReminderKind.doses, day, time, [
        for (final item in due) item.id,
      ], {for (final item in due) item.childId}.length),
  ];
}

const dailyRepeatAfter = Duration(hours: 1);
const dosesRepeatAfter = Duration(minutes: 30);
const dailySnooze = Duration(hours: 1);
const dosesSnooze = Duration(minutes: 15);

/// Най-много колко назад се казва за неотбелязан прием.
const missedWithin = Duration(hours: 6);

/// Колко преди последния планиран прием се казва, че напомнянията спират.
/// Десетте минути са, за да не дойде точно с прием.
const _resumeBefore = [
  Duration(hours: 48, minutes: 10),
  Duration(hours: 24, minutes: 10),
];

/// Приемите, чийто час е минал, без телефонът да е напомнил. Вика се след
/// рестарт и след смяна на часа или зоната. [known] са тези, за които вече е
/// казано или известието им е на екрана.
List<ReminderSlot> missedDoses({
  required ReminderSettings settings,
  required ReminderData data,
  required Snoozes snoozes,
  required Set<String> known,
  required DateTime now,
  required DayZone zone,
}) {
  if (!settings.doses) return const [];
  final utcNow = now.toUtc();
  final today = zone.dayOf(now);
  return [
    for (final day in [today.addDays(-1), today])
      for (final slot in data.doseSlots(day))
        if (zone.momentOf(slot.day, slot.time).utc case final at
            when !at.isAfter(utcNow) &&
                utcNow.difference(at) <= missedWithin &&
                !known.contains(slot.key) &&
                !(snoozes[slot.key]?.at.isAfter(utcNow) ?? false) &&
                !(settings.dosesRepeat &&
                    snoozes[slot.key] == null &&
                    at.add(dosesRepeatAfter).isAfter(utcNow)) &&
                (data.nextDose(slot, zone)?.isAfter(utcNow) ?? true))
          slot,
  ];
}

/// Известията напред от [now], подредени по час и най-много [limit].
///
/// Часът е местен и се смята за всеки ден поотделно, затова лятното време не
/// го мести. [handled] са часовете с докоснато „Дадено“, което още не е в
/// базата, а [missed] е кога се казва за пропуснатите от телефона.
List<PlannedReminder> planReminders({
  required ReminderSettings settings,
  required ReminderData data,
  required Snoozes snoozes,
  required DateTime now,
  required DayZone zone,
  required int limit,
  int days = 14,
  Set<String> handled = const {},
  Map<String, DateTime> missed = const {},
}) {
  final utcNow = now.toUtc();
  final today = zone.dayOf(now);
  final planned = <PlannedReminder>[];

  void add(ReminderSlot slot, Duration? repeatAfter, DateTime? until) {
    void plan(ReminderStage stage, DateTime at) {
      if (!at.isAfter(utcNow)) return;
      // След следващия прием старото би подканило за втора доза.
      if (until != null && !at.isBefore(until)) return;
      planned.add(PlannedReminder(slot, stage, at, until: until));
    }

    if (handled.contains(slot.key)) return;
    final first = zone.momentOf(slot.day, slot.time).utc;
    if (missed[slot.key] case final at? when !first.isAfter(utcNow)) {
      return plan(ReminderStage.missed, at);
    }
    // Отложеното замества повторението: най-много още веднъж.
    if (snoozes[slot.key] case final snooze?) {
      return plan(ReminderStage.snoozed, snooze.at);
    }
    plan(ReminderStage.first, first);
    if (repeatAfter != null) plan(ReminderStage.repeat, first.add(repeatAfter));
  }

  // От вчера: повторението и отложеното може да минат след полунощ.
  for (var offset = -1; offset < days; offset++) {
    final day = today.addDays(offset);
    if (settings.daily && data._childIds.isNotEmpty && !data.isDayFilled(day)) {
      add(
        ReminderSlot(ReminderKind.daily, day, settings.dailyTime),
        settings.dailyRepeat ? dailyRepeatAfter : null,
        zone.momentOf(day.addDays(1), settings.dailyTime).utc,
      );
    }
    if (!settings.doses) continue;
    for (final slot in data.doseSlots(day)) {
      add(
        slot,
        settings.dosesRepeat ? dosesRepeatAfter : null,
        data.nextDose(slot, zone),
      );
    }
  }
  if (planned.isEmpty) return planned;
  planned.sort((a, b) => a.at.compareTo(b.at));

  // Местата за предупрежденията са запазени предварително.
  final room = limit - _resumeBefore.length;
  final horizon = today.addDays(days);
  var hasMore =
      settings.daily && data._childIds.isNotEmpty ||
      settings.doses &&
          // Дните се повтарят всяка седмица; две стигат и при ново начало.
          daysBetween(
            horizon,
            horizon.addDays(13),
          ).any((day) => data.doseSlots(day).isNotEmpty);
  if (planned.length > room) {
    // Първо отпадат далечните повторения, после далечните дни.
    final near = utcNow.add(const Duration(days: 2));
    planned.removeWhere(
      (r) => r.stage == ReminderStage.repeat && r.at.isAfter(near),
    );
  }
  if (planned.length > room) {
    planned.removeRange(room, planned.length);
    hasMore = true;
  }
  // Лечението свършва само: няма какво да продължи.
  if (!hasMore) return planned;

  final last = planned.last.at;
  final warnings = [
    for (final before in _resumeBefore)
      if (last.subtract(before) case final at when at.isAfter(utcNow)) at,
  ];
  // Планираното е за под ден: предупреждението идва по средата.
  if (warnings.isEmpty) warnings.add(utcNow.add(last.difference(utcNow) ~/ 2));
  for (final at in warnings) {
    final moment = zone.momentAt(at);
    planned.add(
      PlannedReminder(
        ReminderSlot(ReminderKind.resume, moment.day, moment.time),
        ReminderStage.first,
        at,
      ),
    );
  }
  return planned..sort((a, b) => a.at.compareTo(b.at));
}

/// Часът на напомнянето за архив: през деня, встрани от приемите и вечерта.
const backupTime = ClockTime(11, 0);

/// Денят, от който архивът е стар: избраните седмици след най-стария последен
/// архив на собствено дете. `null`, ако е изключено или няма деца.
Day? backupDueOn(
  ReminderSettings settings,
  Iterable<Child> children,
  DayZone zone,
) {
  if (settings.backupWeeks == 0) return null;
  Day? oldest;
  for (final child in children) {
    if (child.isDeleted) continue;
    final since = settings.backupSince;
    final start =
        settings.lastBackups[child.id] ??
        // Без архив се брои от включването или от добавянето на детето.
        (since == null || child.createdAt.isAfter(since)
            ? child.createdAt
            : since);
    final day = zone.dayOf(start);
    if (oldest == null || day < oldest) oldest = day;
  }
  return oldest?.addDays(settings.backupWeeks * 7);
}

/// Следващото напомняне за архив: най-много едно чака, а ако не е направен,
/// другото е чак след още толкова седмици. То е извън ограничението за
/// останалите и не измества прием.
PlannedReminder? planBackup({
  required ReminderSettings settings,
  required Iterable<Child> children,
  required DateTime now,
  required DayZone zone,
}) {
  var day = backupDueOn(settings, children, zone);
  if (day == null) return null;
  final today = zone.dayOf(now);
  final step = settings.backupWeeks * 7;
  if (day < today) {
    final late = today.daysSince(day);
    day = day.addDays((late + step - 1) ~/ step * step);
  }
  var at = zone.momentOf(day, backupTime).utc;
  if (!at.isAfter(now.toUtc())) {
    day = day.addDays(step);
    at = zone.momentOf(day, backupTime).utc;
  }
  return PlannedReminder(
    ReminderSlot(ReminderKind.backup, day, backupTime),
    ReminderStage.first,
    at,
    // Неотговореното отстъпва на следващото.
    until: zone.momentOf(day.addDays(step), backupTime).utc,
  );
}

/// Съдържанието, което телефонът връща при докосване на известие. По него се
/// познава и дали чакащото известие е още вярно.
class ReminderPayload {
  const ReminderPayload(
    this.slot,
    this.at, {
    this.stage = ReminderStage.first,
    this.exact = false,
    this.showsName = false,
    this.expiresAfter,
  });

  final ReminderSlot slot;
  final DateTime at;
  final ReminderStage stage;

  /// С точна аларма на Android.
  final bool exact;

  /// В текста има лекарство.
  final bool showsName;

  /// Изчезва, когато идва повторното или следващият прием на продукта.
  final Duration? expiresAfter;

  String encode() => jsonEncode({
    ...slot.toJson(),
    'a': at.millisecondsSinceEpoch ~/ 1000,
    if (stage != ReminderStage.first) 's': stage.name,
    if (exact) 'x': 1,
    if (showsName) 'n': 1,
    if (expiresAfter case final expires?) 'e': expires.inSeconds,
  });

  /// `null` за чуждо или развалено съдържание.
  static ReminderPayload? tryParse(String? text) {
    if (text == null || text.isEmpty) return null;
    try {
      final json = (jsonDecode(text) as Map).cast<String, Object?>();
      return ReminderPayload(
        ReminderSlot.fromJson(json),
        DateTime.fromMillisecondsSinceEpoch(
          (json['a'] as int) * 1000,
          isUtc: true,
        ),
        stage: switch (json['s']) {
          final String name => ReminderStage.values.byName(name),
          _ => ReminderStage.first,
        },
        exact: json['x'] == 1,
        showsName: json['n'] == 1,
        expiresAfter: switch (json['e']) {
          final int seconds => Duration(seconds: seconds),
          _ => null,
        },
      );
    } on Object {
      return null;
    }
  }
}
