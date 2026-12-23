// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/time.dart';
import '../../features/treatment/plan_text.dart' show planItemOn;
import '../../l10n/app_localizations.dart';
import '../db/database.dart';
import '../repositories/children_repository.dart';
import '../repositories/days_repository.dart';
import '../repositories/plan_repository.dart';
import '../repositories/record_repository.dart';
import 'notification_gateway.dart';
import 'reminder_plan.dart';
import 'reminder_queue.dart';
import 'reminder_settings.dart';

/// Държи известията на телефона според записите.
///
/// Един и същ код работи в приложението и на заден план. Всяко действие може
/// да се повтори без вреда: номерата на известията се смятат от часа, а
/// „Дадено“ не прави втори запис.
class ReminderService {
  ReminderService({
    required this.database,
    required this.stamp,
    required this.zone,
    required this.settings,
    required this.texts,
    required this.gateway,
    required this.queue,
  });

  final AppDatabase database;
  final RecordStamp stamp;
  final DayZone zone;
  final ReminderSettings Function() settings;
  final AppLocalizations Function() texts;
  final NotificationGateway gateway;
  final ReminderQueue queue;

  Future<void> _last = Future.value();

  /// Записва докоснатото и пренарежда известията. Тези в следващите [renew]
  /// се подават наново, дори да изглеждат наред: след рестарт или принудително
  /// спиране телефонът ги помни, но алармите им ги няма. С [catchUp] се казва
  /// и за приемите, за които телефонът не е могъл да напомни.
  Future<void> sync({Duration renew = Duration.zero, bool catchUp = false}) {
    // Едно по едно: две пренареждания наведнъж биха си пречили.
    final result = _last.then((_) => _exclusively(() => _sync(renew, catchUp)));
    _last = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Ако друг е взел ключалката по средата, започва отначало след него, с
  /// новите записи.
  Future<void> _exclusively(Future<void> Function() work) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await queue.exclusively(stamp.clock, work);
      } on LockLost {
        if (attempt == 2) rethrow;
      }
    }
  }

  /// Известия, които телефонът не е приел при последното пренареждане.
  int get refused => _refused;
  int _refused = 0;

  Future<void> _sync(Duration renew, bool catchUp) async {
    _refused = 0;
    final now = stamp.clock();
    final renewUntil = now.toUtc().add(renew);
    final (:snoozes, :handled) = await _drain();
    final data = await load();
    final unclear = await _unclearSlots(data, now.toUtc());
    final settings = this.settings();
    final access = await gateway.access();
    final shown = [
      for (final notice in await gateway.shown())
        // Чуждите известия в приложението не се пипат.
        if (ReminderPayload.tryParse(notice.payload) case final payload?)
          (id: notice.id, payload: payload),
    ];
    final missed = _missed(
      data,
      settings,
      snoozes,
      onScreen: {for (final notice in shown) notice.payload.slot.key},
      handled: handled,
      find: catchUp && access.notifications,
    );
    final planned = access.notifications
        ? planReminders(
            settings: settings,
            data: data,
            snoozes: snoozes,
            handled: handled,
            missed: missed,
            now: now,
            zone: zone,
            limit: gateway.limit,
          )
        : <PlannedReminder>[];
    final backupDue = backupDueOn(settings, data.children, zone);
    if (access.notifications) {
      final backup = planBackup(
        settings: settings,
        children: data.children,
        now: now,
        zone: zone,
      );
      if (backup != null) planned.add(backup);
    }
    final wanted = {
      for (final notice in _notices(planned, data, settings, access))
        notice.id: notice,
    };

    final waiting = <int>{};
    final pending = await gateway.pending();
    final lost = await gateway.lost([for (final notice in pending) notice.id]);
    for (final notice in pending) {
      if (ReminderPayload.tryParse(notice.payload) == null) continue;
      final next = wanted[notice.id];
      if (next == null) {
        await _try(() => gateway.cancel(notice.id));
      } else if (!lost.contains(notice.id) &&
          !next.payload.at.isBefore(renewUntil) &&
          notice.title == next.title &&
          notice.body == next.body &&
          notice.payload == next.payload.encode()) {
        waiting.add(notice.id);
      }
    }
    for (final (:id, :payload) in shown) {
      if (wanted.containsKey(id)) continue;
      final slot = payload.slot;
      if (payload.stage == ReminderStage.unclear &&
          unclear.containsKey(slot.key)) {
        continue;
      }
      final snooze = snoozes[slot.key]?.at;
      final outdated = slot.kind == ReminderKind.backup
          // Направен е архив или напомнянето е изключено.
          ? backupDue == null ||
                slot.day < backupDue ||
                // Дошло е следващото.
                !zone
                    .momentOf(
                      slot.day.addDays(settings.backupWeeks * 7),
                      slot.time,
                    )
                    .utc
                    .isAfter(now.toUtc())
          : !data.isPending(slot, now, zone) ||
                handled.contains(slot.key) ||
                (slot.kind == ReminderKind.doses && !settings.doses) ||
                (slot.kind == ReminderKind.daily && !settings.daily) ||
                // Отложено е и предстои. Дошлото отложено остава на екрана.
                (snooze != null &&
                    (snooze.isAfter(now.toUtc()) ||
                        payload.stage == ReminderStage.first ||
                        payload.stage == ReminderStage.repeat));
      if (outdated) {
        await _try(() => gateway.cancel(id));
      } else if (payload.showsName && !settings.doseNames) {
        // Името вече е скрито: известието остава, но без него.
        await _try(
          () => gateway.replace(
            _notice(
              slot,
              payload.stage,
              now.toUtc(),
              settings,
              const {},
              // Срокът му за изчезване остава същият.
              expiresAfter: switch (payload.expiresAfter) {
                final expires? =>
                  payload.at.add(expires).difference(now.toUtc()),
                null => null,
              },
            ),
            texts(),
          ),
        );
      }
    }
    // Предупрежденията, че напомнянията скоро спират, са първи: ако телефонът
    // прекъсне работата, поне те остават.
    final order = [
      for (final first in [true, false])
        ...wanted.values.where(
          (n) => (n.payload.slot.kind == ReminderKind.resume) == first,
        ),
    ];
    for (final notice in order) {
      if (!waiting.contains(notice.id)) await _schedule(notice);
    }
  }

  /// За кой прием е докоснато „Дадено“, без да е ясно; последният такъв.
  ReminderSlot? get unclear => _unclear;
  ReminderSlot? _unclear;

  /// Родителят е отворил приемите за деня: повече не се казва.
  Future<void> dismissUnclear() => _exclusively(() async {
    for (final (file, action) in queue.readUnclear()) {
      await queue.remove(file);
      await _try(() => gateway.cancel(action.slot.id(ReminderStage.unclear)));
    }
    _unclear = null;
  });

  /// Отбелязаните междувременно и по-старите от ден отпадат.
  Future<Map<String, ReminderSlot>> _unclearSlots(
    ReminderData data,
    DateTime now,
  ) async {
    final slots = <String, ReminderSlot>{};
    for (final (file, action) in queue.readUnclear()) {
      final slot = action.slot;
      final open = slot.itemIds.any(
        (id) =>
            data.items.any((item) => item.id == id) &&
            !data.isMarked(id, slot.day, slot.time),
      );
      if (open && now.difference(action.at) <= const Duration(days: 1)) {
        slots[slot.key] = slot;
      } else {
        await queue.remove(file);
      }
    }
    _unclear = slots.values.lastOrNull;
    return slots;
  }

  /// Казва веднага, че „Дадено“ не е записано. Докосването отваря приемите за
  /// деня, в който е бил часът.
  Future<void> _tellUnclear(ReminderSlot slot) => _try(
    () => gateway.replace(
      _notice(
        slot,
        ReminderStage.unclear,
        stamp.clock().toUtc(),
        settings(),
        const {},
      ),
      texts(),
    ),
  );

  /// Едно отказано известие не спира останалите.
  Future<bool> _try(Future<void> Function() action) async {
    queue.ensureMine();
    try {
      await action();
      return true;
    } on Object {
      _refused++;
      return false;
    }
  }

  /// Без право на точна аларма известието пак идва, може би по-късно.
  Future<void> _schedule(ReminderNotice notice) async {
    if (notice.payload.exact) {
      queue.ensureMine();
      try {
        return await gateway.schedule(notice, texts());
      } on Object {
        await _try(() => gateway.schedule(notice.inexact(), texts()));
        return;
      }
    }
    await _try(() => gateway.schedule(notice, texts()));
  }

  /// Кога се казва за всеки неотбелязан прием; казаното се помни два дни.
  Map<String, DateTime> _missed(
    ReminderData data,
    ReminderSettings settings,
    Snoozes snoozes, {
    required Set<String> onScreen,
    required Set<String> handled,
    required bool find,
  }) {
    final now = stamp.clock().toUtc();
    final saved = queue.readMissed();
    final known = {
      for (final MapEntry(:key, :value) in saved.entries)
        if (now.difference(value) < const Duration(days: 2)) key: value,
    };
    if (find) {
      for (final slot in missedDoses(
        settings: settings,
        data: data,
        snoozes: snoozes,
        known: {...known.keys, ...onScreen, ...handled},
        now: now,
        zone: zone,
      )) {
        known[slot.key] = now.add(const Duration(seconds: 20));
      }
    }
    // Казаното преди повече от два дни не се пази.
    if (known.length != saved.length ||
        known.keys.any((key) => !saved.containsKey(key))) {
      queue.writeMissed(known);
    }
    return known;
  }

  Iterable<ReminderNotice> _notices(
    List<PlannedReminder> planned,
    ReminderData data,
    ReminderSettings settings,
    ReminderAccess access,
  ) sync* {
    final names = {for (final item in data.items) item.id: item.name};
    final repeats = {
      for (final reminder in planned)
        if (reminder.stage == ReminderStage.repeat)
          reminder.slot.key: reminder.at,
    };
    for (final reminder in planned) {
      final slot = reminder.slot;
      final repeat = reminder.stage == ReminderStage.first
          ? repeats[slot.key]
          : null;
      yield _notice(
        slot,
        reminder.stage,
        reminder.at,
        settings,
        names,
        // За дневния запис няколко минути закъснение не пречат.
        exact: slot.kind == ReminderKind.doses && access.exactAlarms,
        // За един час и един продукт стои само последното.
        expiresAfter: (repeat ?? reminder.until)?.difference(reminder.at),
      );
    }
  }

  ReminderNotice _notice(
    ReminderSlot slot,
    ReminderStage stage,
    DateTime at,
    ReminderSettings settings,
    Map<String, String> names, {
    bool exact = false,
    Duration? expiresAfter,
  }) {
    final shownNames = slot.kind == ReminderKind.doses && settings.doseNames
        ? [for (final id in slot.itemIds) ?names[id]]
        : const <String>[];
    final (title, body) = noticeText(
      texts(),
      slot,
      stage: stage,
      onDay: zone.dayOf(at),
      dated: !gateway.removesExpired,
      names: shownNames,
    );
    return ReminderNotice(
      id: slot.id(stage),
      title: title,
      body: body,
      payload: ReminderPayload(
        slot,
        at,
        stage: stage,
        exact: exact,
        showsName: shownNames.isNotEmpty,
        expiresAfter: expiresAfter,
      ),
    );
  }

  /// Докоснат бутон: първо в опашката, после в базата.
  Future<void> handle(ReminderAction action) async {
    await enqueue(queue, gateway, action, texts(), zone);
    await sync();
  }

  /// След това докосването е запазено, дори базата да не се отвори.
  static Future<void> enqueue(
    ReminderQueue queue,
    NotificationGateway gateway,
    ReminderAction action,
    AppLocalizations texts,
    DayZone zone,
  ) async {
    await queue.add(action);
    for (final stage in ReminderStage.values) {
      await gateway.cancel(action.slot.id(stage));
    }
    if (action.type != ReminderActionType.snooze) return;
    // Отложеното се подава веднага и без базата: иначе при неуспех след това
    // нямаше да дойде нито то, нито повторението. После се уточнява от [sync].
    const stage = ReminderStage.snoozed;
    final slot = action.slot;
    final (title, body) = noticeText(
      texts,
      slot,
      stage: stage,
      onDay: zone.dayOf(action.snoozedUntil),
      dated: !gateway.removesExpired,
    );
    final access = await gateway.access();
    final notice = ReminderNotice(
      id: slot.id(stage),
      title: title,
      body: body,
      payload: ReminderPayload(
        slot,
        action.snoozedUntil,
        stage: stage,
        exact: slot.kind == ReminderKind.doses && access.exactAlarms,
      ),
    );
    try {
      await gateway.schedule(notice, texts);
    } on Object {
      if (!notice.payload.exact) rethrow;
      await gateway.schedule(notice.inexact(), texts);
    }
  }

  /// Докоснати „Дадено“, които базата не е приела или не се четат. Първите остават в опашката и се
  /// опитват пак при всяко пренареждане.
  int get unsaved => _unsaved;
  int _unsaved = 0;

  /// Прехвърля „Дадено“ в базата и връща отложените, които още важат, и
  /// часовете с „Дадено“, което базата не е приела.
  Future<({Snoozes snoozes, Set<String> handled})> _drain() async {
    final handled = <String>{};
    final snoozes = <String, ({ReminderSlot slot, DateTime at})>{};
    final now = stamp.clock().toUtc();
    var unsaved = 0;
    for (final (file, action) in await queue.read()) {
      final slot = action.slot;
      if (action.type == ReminderActionType.given) {
        try {
          if (await _markGiven(slot, action.at)) {
            await queue.remove(file);
          } else {
            await queue.setUnclear(file);
            await _tellUnclear(slot);
          }
        } on LockLost {
          rethrow;
        } on Object {
          // Един неуспех не спира останалите напомняния. За този час вече е
          // казано „Дадено“: повторно известие би подканило за втора доза.
          unsaved++;
          handled.add(slot.key);
        }
        continue;
      }
      final at = action.snoozedUntil;
      // Минало отложено остава още малко: то замества и повторението.
      if (now.difference(at) > const Duration(days: 1)) {
        await queue.remove(file);
      } else {
        snoozes[slot.key] = (slot: slot, at: at);
      }
    }
    _unsaved = unsaved + await queue.unreadable(now);
    return (snoozes: snoozes, handled: handled);
  }

  /// `false`, ако следващият прием вече е бил дошъл: тогава може да е даден
  /// новият, а известието да е старото, и не се записва нищо.
  ///
  /// Веднъж за час и продукт. Вече даден отговор не се променя, а реалният
  /// час остава празен, както при „Дадено“ в приложението.
  Future<bool> _markGiven(ReminderSlot slot, DateTime tappedAt) =>
      database.transaction(() async {
        final next = (await load(silent: true)).nextDose(slot, zone);
        if (next != null && !tappedAt.isBefore(next)) return false;
        final intakes = IntakesRepository(database, stamp);
        final items = PlanItemsRepository(database, stamp);
        final children = ChildrenRepository(database, stamp);
        final changes = PlanChangesRepository(database, stamp);
        for (final id in slot.itemIds) {
          final item = await items.byId(id);
          if (item == null) continue;
          final child = await children.byId(item.childId);
          if (child == null || child.origin != ChildOrigin.own) continue;
          final marked = await intakes
              .live(
                (t) =>
                    t.planItemId.equals(id) &
                    t.day.equalsValue(slot.day) &
                    t.plannedTime.equalsValue(slot.time),
              )
              .get();
          if (marked.isEmpty) {
            // Отметката пази дозата. При промяна „от утре“ продуктът вече носи
            // новата, а даденото е по плана за деня на приема.
            await intakes.mark(
              planItemOn(item, await changes.forChild(child.id), slot.day),
              slot.day,
              slot.time,
              IntakeStatus.given,
            );
          }
        }
        return true;
      });

  /// Записите от вчера нататък за собствените деца.
  /// Със [silent] са и продуктите без напомняне: техният следващ прием също
  /// решава за кой ден е „Дадено“.
  Future<ReminderData> load({bool silent = false}) async {
    final from = zone.dayOf(stamp.clock()).addDays(-2);
    final last = from.addDays(400);
    final intakes = IntakesRepository(database, stamp);
    final entries = DayEntriesRepository(database, stamp);
    final changes = PlanChangesRepository(database, stamp);
    final children = await ChildrenRepository(database, stamp).watchOwn().first;
    return ReminderData(
      children: children,
      changes: [
        for (final child in children) ...await changes.forChild(child.id),
      ],
      items: await PlanItemsRepository(database, stamp)
          .live((t) => silent ? const Constant(true) : t.reminder.equals(true))
          .get(),
      intakes: await intakes.live((t) => t.day.isWithin(from, last)).get(),
      entries: await entries.live((t) => t.day.isWithin(from, last)).get(),
    );
  }
}

/// Текстът на известието. Името на детето и болестта никога не влизат тук.
/// [onDay] е денят, в който идва: след полунощ часът е с „вчера“. С [dated]
/// винаги е с деня от седмицата: известието може да стои и на другия ден.
(String title, String body) noticeText(
  AppLocalizations texts,
  ReminderSlot slot, {
  ReminderStage stage = ReminderStage.first,
  Day? onDay,
  bool dated = false,
  List<String> names = const [],
}) {
  switch (slot.kind) {
    case ReminderKind.daily:
      return (texts.settingsNoticeDailyTitle, texts.settingsNoticeDailyBody);
    case ReminderKind.resume:
      return (texts.settingsNoticeResumeTitle, texts.settingsNoticeResumeBody);
    case ReminderKind.backup:
      return (texts.settingsNoticeBackupTitle, texts.settingsNoticeBackupBody);
    case ReminderKind.doses:
      break;
  }
  final late = onDay != null && slot.day < onDay;
  final weekday = texts.settingsNoticeWeekdays.split(' ')[slot.day.weekday - 1];
  final onWeekday = texts.settingsNoticeOnDay(weekday, '${slot.time}');
  final list = names.join(', ');
  if (stage == ReminderStage.unclear) {
    return (
      texts.settingsNoticeUnclearTitle(onWeekday),
      texts.settingsNoticeUnclearBody,
    );
  }
  if (stage == ReminderStage.missed) {
    return (
      dated
          ? texts.settingsNoticeMissedOn(onWeekday)
          : late
          ? texts.settingsNoticeMissedYesterday('${slot.time}')
          : texts.settingsNoticeMissedTitle('${slot.time}'),
      list.isEmpty ? texts.settingsNoticeMissedBody : list,
    );
  }
  final time = dated
      ? onWeekday
      : late
      ? texts.settingsNoticeYesterday('${slot.time}')
      : '${slot.time}';
  final count = slot.itemIds.length;
  return (
    texts.settingsNoticeDosesTitle(time),
    [
      if (list.isNotEmpty) '$list.',
      if (slot.children > 1)
        texts.settingsNoticeFamily(count, slot.children)
      else if (count > 1)
        texts.settingsNoticeCount(count),
      if (list.isEmpty || slot.children > 1) texts.settingsNoticeDosesBody,
    ].join(' '),
  );
}
