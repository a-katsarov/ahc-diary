// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/episodes_repository.dart';
import '../../data/repositories/local_values.dart';
import '../../data/repositories/observations_repository.dart';
import '../../data/repositories/plan_repository.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import 'given_dose.dart';
import 'plan_text.dart';
import 'stored_text.dart';

/// Старият и новият час на един и същи прием; `null` е „без час“.
typedef MovedTimes = Map<ClockTime?, ClockTime?>;

/// Връща направеното с едно действие.
typedef Undo = Future<void> Function();

final planActionsProvider = Provider(
  (ref) => PlanActions(
    ref.watch(databaseProvider),
    ref.watch(planItemsRepositoryProvider),
    ref.watch(planChangesRepositoryProvider),
    ref.watch(intakesRepositoryProvider),
    ref.watch(episodesRepositoryProvider).aid,
  ),
);

/// Действията върху плана. Всяко пише продукта и историята заедно.
class PlanActions {
  PlanActions(this._db, this._items, this._changes, this._intakes, this._aid);

  final AppDatabase _db;
  final PlanItemsRepository _items;
  final PlanChangesRepository _changes;
  final IntakesRepository _intakes;
  final AidRepository _aid;
  late final _local = LocalValuesStore(_db);
  late final _photos = AttachmentsRepository(_items.db, _items.stamp);
  late final _observations = ObservationsRepository(_items.db, _items.stamp);

  /// Нов продукт. Без дата на започване в историята няма ред: не се измисля.
  Future<Undo> add(
    AppLocalizations l10n, {
    required String childId,
    required PlanRole role,
    required PlanCategory category,
    required PlanDraft draft,
    required Day? startedOn,
    bool doNotStopAbruptly = false,
    String? continuesId,
  }) => _db.transaction(() async {
    final id = await _items.add(
      _values(draft).copyWith(
        childId: Value(childId),
        role: Value(role),
        category: Value(category),
        startedOn: Value(startedOn),
        doNotStopAbruptly: Value(doNotStopAbruptly),
        continuesId: Value(continuesId),
      ),
    );
    final started = startedOn == null
        ? null
        : await _addStarted(childId, id, startedOn, l10n.draftSchedule(draft));
    // Вече се приема нещо: отговорът от началната настройка не важи.
    final tookNothing =
        role == PlanRole.ongoing && await _local.takesNothing(childId);
    if (tookNothing) await _local.setTakesNothing(childId, value: false);
    return () => _db.transaction(() async {
      if (started != null) await _changes.remove(started);
      await _items.remove(id);
      if (tookNothing) await _local.setTakesNothing(childId, value: true);
    });
  });

  /// Лечението се е променило от [changedOn]: пише се в историята. Отметките
  /// от този ден нататък отиват в новия час на приема си ([moved]): даденото
  /// остава дадено и не се напомня втори път. С [fixMarks] родителят е казал, че
  /// отбелязаното оттогава вече е било с новата доза; [fixAid] са `id` на
  /// помощта при пристъп, дадена с нея.
  Future<Undo> change(
    AppLocalizations l10n,
    PlanItem item,
    PlanDraft draft, {
    required Day changedOn,
    required Day? startedOn,
    bool? doNotStopAbruptly,
    MovedTimes moved = const {},
    bool fixMarks = false,
    Set<String> fixAid = const {},
    String? reason,
  }) => _db.transaction(() async {
    final history = await _historyOf(item);
    final undo = await _patch(
      item,
      draft,
      startedOn,
      doNotStopAbruptly ?? item.doNotStopAbruptly,
    );
    final undoMarks = await _rewriteMarks(
      item,
      from: changedOn,
      moved: moved,
      history: history,
      corrected: fixMarks
          ? (mark) => _corrected(mark, item, history, draft, moved)
          : null,
    );
    final undoAid = await _rewriteAid(
      item,
      draft,
      from: changedOn,
      history: history,
      fix: fixAid,
    );
    final old = draftOf(item);
    final added = <String>[];
    Future<void> record(PlanChangeType type, String? before, String? after) =>
        _changes
            .add(
              PlanChangesCompanion(
                childId: Value(item.childId),
                planItemId: Value(item.id),
                changedOn: Value(changedOn),
                type: Value(type),
                before: Value(before),
                after: Value(after),
                reason: Value(reason),
                previous: Value(takeSnapshot(item)),
              ),
            )
            .then(added.add);

    final before = l10n.draftSchedule(old), after = l10n.draftSchedule(draft);
    if (before != after) {
      await record(_scheduleChange(l10n, old, draft), before, after);
    }
    // Насрочено спиране: „беше“ в него е режимът, който се спира.
    final stop = (await _historyOf(item))
        .where(
          (c) => c.type == PlanChangeType.stopped && c.changedOn > changedOn,
        )
        .firstOrNull;
    if (stop != null && stop.before != after) {
      await _changes.patch(stop.id, PlanChangesCompanion(before: Value(after)));
    }
    final was = l10n.draftDetails(old), now = l10n.draftDetails(draft);
    final labels = l10n.changedDetails(old, draft);
    if (labels.isNotEmpty) {
      String lines(Map<String, String> values) => [
        for (final label in labels)
          _line(label, values[label] ?? l10n.treatmentNothing),
      ].join('\n');
      await record(PlanChangeType.other, lines(was), lines(now));
    }
    return () => _db.transaction(() async {
      for (final id in added) {
        await _changes.remove(id);
      }
      if (stop != null) {
        await _changes.patch(
          stop.id,
          PlanChangesCompanion(before: Value(stop.before)),
        );
      }
      await undoAid();
      await undoMarks();
      await undo();
    });
  });

  /// От кой ден важи сегашният режим: дотам стига и поправката. `null` е
  /// отначало.
  Future<Day?> currentSince(PlanItem item) async =>
      lastRegimeChange(item, await _historyOf(item))?.changedOn;

  /// Отметките със старата доза, които [draft] би сменил: от [from] при
  /// промяна, а при поправка от последната промяна на режима.
  Future<List<Intake>> marksWithOldDose(
    PlanItem item,
    PlanDraft draft,
    MovedTimes moved, {
    Day? from,
  }) async {
    final history = await _historyOf(item);
    final since = from ?? lastRegimeChange(item, history)?.changedOn;
    return [
      for (final mark in await _intakes.forChild(item.childId))
        if (mark.planItemId == item.id &&
            (since == null || mark.day >= since) &&
            _corrected(mark, item, history, draft, moved) != null)
          mark,
    ];
  }

  /// Поправената доза за [mark]; `null`, ако отметката не е със старата доза
  /// или новият режим няма такъв час. Не се пипа и отметка, при която нищо не е
  /// дадено. Въведеното количество остава.
  GivenDose? _corrected(
    Intake mark,
    PlanItem item,
    List<PlanChange> history,
    PlanDraft draft,
    MovedTimes moved,
  ) {
    if (mark.status == IntakeStatus.missed ||
        mark.status == IntakeStatus.unknown) {
      return null;
    }
    final now = withDraft(item, draft);
    final time = moved.containsKey(mark.plannedTime)
        ? moved[mark.plannedTime]
        : mark.plannedTime;
    if (now.times.isEmpty ? time != null : !now.times.contains(time)) {
      return null;
    }
    return correctedDose(
      recorded: intakeDoseOn(mark, item, history),
      old: GivenDose.of(item, mark.plannedTime),
      now: GivenDose.of(now, time),
      actual: mark.actualAmount,
    );
  }

  /// Помощта при пристъп, записана със старата доза, която [draft] би сменил:
  /// от [from] при промяна, а при поправка от последната промяна на режима.
  Future<List<AidGiven>> aidWithOldDose(
    PlanItem item,
    PlanDraft draft, {
    Day? from,
  }) async {
    final history = await _historyOf(item);
    final since = from ?? lastRegimeChange(item, history)?.changedOn;
    return [
      for (final given in await _aid.forChild(item.childId))
        if (given.planItemId == item.id &&
            (since == null || given.start.day >= since) &&
            _correctedAid(given, item, history, draft) != null)
          given,
    ];
  }

  /// Поправената доза по плана за [given]; `null`, ако не е със старата.
  /// Въведеното от родителя количество не се пипа.
  GivenDose? _correctedAid(
    AidGiven given,
    PlanItem item,
    List<PlanChange> history,
    PlanDraft draft,
  ) => correctedDose(
    recorded: aidDoseOn(given, item, history),
    old: GivenDose.of(item),
    now: GivenDose.of(withDraft(item, draft)),
    actual: given.actualAmount,
  );

  /// Часовете от [times], в които от [from] нататък има отметка.
  Future<Set<ClockTime?>> markedTimes(
    PlanItem item,
    Set<ClockTime?> times, {
    required Day? from,
  }) async => {
    for (final intake in await _intakes.forChild(item.childId))
      if (intake.planItemId == item.id &&
          (from == null || intake.day >= from) &&
          times.contains(intake.plannedTime))
        intake.plannedTime,
  };

  /// Последният ден от [from] нататък с отметка в час от [times], а без тях
  /// в който и да е; `null`, ако
  /// няма. Нов час от такъв ден би показал дадена доза като недадена.
  Future<Day?> lastMarkedDay(
    PlanItem item,
    Set<ClockTime?>? times, {
    required Day from,
  }) async {
    Day? last;
    for (final intake in await _intakes.forChild(item.childId)) {
      if (intake.planItemId != item.id ||
          intake.day < from ||
          !(times?.contains(intake.plannedTime) ?? true)) {
        continue;
      }
      if (last == null || intake.day > last) last = intake.day;
    }
    return last;
  }

  /// Поправка на грешка при въвеждане: нов ред в историята няма, а сгрешеното
  /// „става“ в последния ред се поправя. Стига назад до последната промяна на
  /// режима. Отметките отиват в поправения час, а записаното в тях се сменя само
  /// с [fixMarks], а в помощта при пристъп от [fixAid].
  Future<Undo> correct(
    PlanItem item,
    PlanDraft draft, {
    Day? startedOn,
    bool? doNotStopAbruptly,
    MovedTimes moved = const {},
    bool fixMarks = false,
    Set<String> fixAid = const {},
    AppLocalizations? l10n,
    Day? today,
  }) => _db.transaction(() async {
    final history = await _historyOf(item);
    final edge = lastRegimeChange(item, history);
    final undo = await _patch(
      item,
      draft,
      startedOn,
      doNotStopAbruptly ?? item.doNotStopAbruptly,
    );
    final undoMarks = await _rewriteMarks(
      item,
      from: edge?.changedOn,
      moved: moved,
      history: history,
      corrected: fixMarks
          ? (mark) => _corrected(mark, item, history, draft, moved)
          : null,
    );
    final undoAid = await _rewriteAid(
      item,
      draft,
      from: edge?.changedOn,
      history: history,
      fix: fixAid,
    );
    final texts =
        l10n ?? lookupAppLocalizations(AppLocalizations.supportedLocales.first);
    final fixed = [
      ...await _fixHistory(texts, item, draft, edge),
      ...await _fixSnapshots(item, edge, today),
    ];
    final added = edge == null
        ? const <String>[]
        : await _addToEdge(texts, item, draft, edge);
    return () => _db.transaction(() async {
      for (final id in added) {
        await _changes.remove(id);
      }
      for (final change in fixed.reversed) {
        await _changes.patch(
          change.id,
          PlanChangesCompanion(
            before: Value(change.before),
            after: Value(change.after),
            previous: Value(change.previous),
          ),
        );
      }
      await undoAid();
      await undoMarks();
      await undo();
    });
  });

  /// [endedOn] е първият ден, в който вече не се дава.
  Future<Undo> stop(
    AppLocalizations l10n,
    PlanItem item, {
    required Day endedOn,
    String? reason,
  }) => _db.transaction(() async {
    // Промяна, насрочена за деня на спирането или след него, отпада: спира се
    // режимът, който важи дотогава.
    final history = await _historyOf(item);
    final dropped = [
      for (final change in history)
        if (change.type != PlanChangeType.started &&
            change.type != PlanChangeType.stopped &&
            change.changedOn >= endedOn)
          change,
    ];
    final last = dropped.isEmpty
        ? item
        : planItemOn(item, history, endedOn.addDays(-1));
    for (final change in dropped) {
      await _changes.remove(change.id);
    }
    await _items.patch(
      item.id,
      _values(draftOf(last)).copyWith(endedOn: Value(endedOn)),
    );
    final id = await _changes.add(
      PlanChangesCompanion(
        childId: Value(item.childId),
        planItemId: Value(item.id),
        changedOn: Value(endedOn),
        type: const Value(PlanChangeType.stopped),
        before: Value(l10n.draftSchedule(draftOf(last))),
        reason: Value(reason),
        // Ако спирането се окаже грешка, насроченото се връща.
        previous: Value(
          dropped.isEmpty
              ? null
              : jsonEncode({
                  'item': takeSnapshot(item),
                  'dropped': [for (final change in dropped) change.id],
                }),
        ),
      ),
    );
    return () => _db.transaction(() async {
      await _changes.remove(id);
      for (final change in dropped) {
        await _changes.restore(change.id);
      }
      await _items.patch(
        item.id,
        _values(draftOf(item)).copyWith(endedOn: Value(item.endedOn)),
      );
    });
  });

  /// Започва отново след спиране, с попълненото във формата. Това е нов ред в
  /// плана, свързан със спрения: прекъсването личи навсякъде.
  Future<Undo> resume(
    AppLocalizations l10n,
    PlanItem item,
    PlanDraft draft,
    Day day, {
    required bool doNotStopAbruptly,
  }) => add(
    l10n,
    childId: item.childId,
    role: item.role,
    category: item.category,
    draft: draft,
    startedOn: day,
    doNotStopAbruptly: doNotStopAbruptly,
    continuesId: item.id,
  );

  /// Спирането е било грешка: продуктът продължава, все едно не е спиран.
  /// Отпадналата с него насрочена промяна се връща.
  Future<Undo> cancelStop(PlanItem item) => _db.transaction(() async {
    final stops = [
      for (final change in await _historyOf(item))
        if (change.type == PlanChangeType.stopped) change,
    ];
    final dropped = <String>[];
    var next = item;
    for (final stop in stops) {
      await _changes.remove(stop.id);
      if (stop.previous case final text?) {
        final json = (jsonDecode(text) as Map).cast<String, Object?>();
        dropped.addAll((json['dropped']! as List).cast<String>());
        next = readSnapshot(item, json['item']! as String);
      }
    }
    for (final id in dropped) {
      await _changes.restore(id);
    }
    await _items.patch(
      item.id,
      _values(draftOf(next)).copyWith(endedOn: const Value(null)),
    );
    return () => _db.transaction(() async {
      for (final id in dropped) {
        await _changes.remove(id);
      }
      for (final stop in stops) {
        await _changes.restore(stop.id);
      }
      await _items.patch(
        item.id,
        _values(draftOf(item)).copyWith(endedOn: Value(item.endedOn)),
      );
    });
  });

  /// Маха насрочената промяна: остава режимът, който важи на [today].
  Future<Undo> dropPending(
    AppLocalizations l10n,
    PlanItem item,
    Day today,
  ) => _db.transaction(() async {
    final history = await _historyOf(item);
    final dropped = [
      for (final change in history)
        if (change.type != PlanChangeType.started &&
            change.type != PlanChangeType.stopped &&
            change.changedOn > today)
          change,
    ];
    final last = planItemOn(item, history, today);
    for (final change in dropped) {
      await _changes.remove(change.id);
    }
    await _items.patch(item.id, _values(draftOf(last)));
    // „Беше“ в насрочено спиране е режимът, който се спира.
    final stops = [
      if (dropped.isNotEmpty)
        for (final change in history)
          if (change.type == PlanChangeType.stopped && change.changedOn > today)
            change,
    ];
    for (final stop in stops) {
      await _changes.patch(
        stop.id,
        PlanChangesCompanion(before: Value(l10n.draftSchedule(draftOf(last)))),
      );
    }
    return () => _db.transaction(() async {
      for (final stop in stops) {
        await _changes.patch(
          stop.id,
          PlanChangesCompanion(before: Value(stop.before)),
        );
      }
      for (final change in dropped) {
        await _changes.restore(change.id);
      }
      await _items.patch(item.id, _values(draftOf(item)));
    });
  });

  /// Изтрива продукт, добавен по грешка, с историята и снимките му. `null`,
  /// ако за него вече има приеми, помощ при пристъп или проява: тогава само се
  /// спира.
  Future<Undo?> delete(PlanItem item) => _db.transaction(() async {
    final intakes = await _intakes.forChild(item.childId);
    final aid = await _aid.forChild(item.childId);
    if (intakes.any((i) => i.planItemId == item.id) ||
        aid.any((a) => a.planItemId == item.id) ||
        (await _observations.live((t) => t.planItemId.equals(item.id)).get())
            .isNotEmpty) {
      return null;
    }
    final history = await _historyOf(item);
    // Само тези: изтрита преди това снимка не се връща с „Отмени“.
    final photos = await _photos
        .live((t) => t.planItemId.equals(item.id))
        .get();
    // С един и същ час: ако другият родител избере продуктът да остане,
    // сливането връща с него само изтритото заедно с него.
    await _items.remove(item.id);
    final deletedAt = (await _items.allWithDeleted())
        .firstWhere((other) => other.id == item.id)
        .deletedAt;
    await _photos.removeWhere(
      _db.attachments.planItemId.equals(item.id),
      deletedAt,
    );
    await _changes.removeWhere(
      _db.planChanges.planItemId.equals(item.id),
      deletedAt,
    );
    return () => _db.transaction(() async {
      await _items.restore(item.id);
      for (final change in history) {
        await _changes.restore(change.id);
      }
      for (final photo in photos) {
        await _photos.restore(photo.id);
      }
    });
  });

  /// Мести отметките от [from] нататък в новите часове ([moved]) и поправя
  /// записаната доза, ако [corrected] даде друга. Прием, за чийто нов час вече
  /// има отметка, остава където е. Стара отметка без доза я получава сега по
  /// [history] отпреди промяната: после планът вече не казва какво е дадено.
  Future<Undo> _rewriteMarks(
    PlanItem item, {
    required Day? from,
    required MovedTimes moved,
    required List<PlanChange> history,
    GivenDose? Function(Intake mark)? corrected,
  }) async {
    final marks = [
      for (final intake in await _intakes.forChild(item.childId))
        if (intake.planItemId == item.id &&
            (from == null || intake.day >= from))
          intake,
    ];
    final taken = {for (final mark in marks) (mark.day, mark.plannedTime)};
    final done = <Intake>[];
    for (final mark in marks) {
      var time = mark.plannedTime;
      if (moved.containsKey(time) && !taken.contains((mark.day, moved[time]))) {
        time = moved[time];
      }
      final dose = corrected?.call(mark) ?? intakeDoseOn(mark, item, history);
      if (time == mark.plannedTime && isSameDose(dose, mark.dose)) continue;
      await _rewrite(mark.id, time, dose);
      done.add(mark);
    }
    return () async {
      for (final mark in done) {
        await _rewrite(mark.id, mark.plannedTime, mark.dose);
      }
    };
  }

  /// Същото за помощта при пристъп от [from] нататък: [fix] са `id` на дадената
  /// с новата доза. Реално даденото количество остава.
  Future<Undo> _rewriteAid(
    PlanItem item,
    PlanDraft draft, {
    required Day? from,
    required List<PlanChange> history,
    required Set<String> fix,
  }) async {
    final done = <AidGiven>[];
    for (final given in await _aid.forChild(item.childId)) {
      if (given.planItemId != item.id ||
          (from != null && given.start.day < from)) {
        continue;
      }
      final corrected = fix.contains(given.id)
          ? _correctedAid(given, item, history, draft)
          : null;
      final dose = corrected ?? aidDoseOn(given, item, history);
      if (isSameDose(dose, given.dose)) continue;
      await _amendAid(given.id, dose);
      done.add(given);
    }
    return () async {
      for (final given in done) {
        await _amendAid(given.id, given.dose);
      }
    };
  }

  /// Сменя само планирания час и дозата. Кой и кога е отбелязал приема остава,
  /// и когато е другият родител; поправката е в историята му.
  Future<void> _rewrite(String id, ClockTime? time, GivenDose dose) =>
      _intakes.amend(
        id,
        IntakesCompanion(
          plannedTime: Value(time),
          doseAmount: Value(dose.amount),
          doseUnit: Value(dose.unit),
          doseConcentration: Value(dose.concentration),
          doseFlow: Value(dose.flow),
          doseMinutes: Value(dose.minutes),
          doseDropsPerMl: Value(dose.dropsPerMl),
        ),
      );

  Future<void> _amendAid(String id, GivenDose dose) => _aid.amend(
    id,
    AidGivenTableCompanion(
      doseAmount: Value(dose.amount),
      doseUnit: Value(dose.unit),
      doseConcentration: Value(dose.concentration),
      doseFlow: Value(dose.flow),
      doseMinutes: Value(dose.minutes),
      doseDropsPerMl: Value(dose.dropsPerMl),
    ),
  );

  PlanChangeType _scheduleChange(
    AppLocalizations l10n,
    PlanDraft old,
    PlanDraft draft,
  ) {
    if (l10n.draftDose(old) != l10n.draftDose(draft)) {
      return PlanChangeType.doseChanged;
    }
    return old.times == draft.times && old.amounts == draft.amounts
        ? PlanChangeType.daysChanged
        : PlanChangeType.timeChanged;
  }

  Future<List<PlanChange>> _historyOf(PlanItem item) async => [
    for (final change in await _changes.forChild(item.childId))
      if (change.planItemId == item.id) change,
  ];

  /// Записва полетата и датата на започване, която е и в историята.
  Future<Undo> _patch(
    PlanItem item,
    PlanDraft draft,
    Day? startedOn,
    bool doNotStopAbruptly,
  ) async {
    await _items.patch(
      item.id,
      _values(draft).copyWith(
        startedOn: Value(startedOn),
        doNotStopAbruptly: Value(doNotStopAbruptly),
      ),
    );
    final undoStarted = startedOn == item.startedOn
        ? null
        : await _moveStart(item, draft, startedOn);
    return () async {
      await undoStarted?.call();
      await _items.patch(
        item.id,
        _values(draftOf(item)).copyWith(
          startedOn: Value(item.startedOn),
          doNotStopAbruptly: Value(item.doNotStopAbruptly),
        ),
      );
    };
  }

  Future<Undo?> _moveStart(PlanItem item, PlanDraft draft, Day? day) async {
    final started = (await _historyOf(item))
        .where((change) => change.type == PlanChangeType.started)
        .firstOrNull;
    if (day == null) return null;
    if (started == null) {
      // Датата е научена по-късно, а какво е било тогава не се знае.
      final id = await _addStarted(item.childId, item.id, day, null);
      return () => _changes.remove(id);
    }
    await _changes.patch(
      started.id,
      PlanChangesCompanion(changedOn: Value(day)),
    );
    return () => _changes.patch(
      started.id,
      PlanChangesCompanion(changedOn: Value(started.changedOn)),
    );
  }

  Future<String> _addStarted(
    String childId,
    String itemId,
    Day day,
    String? schedule,
  ) => _changes.add(
    PlanChangesCompanion(
      childId: Value(childId),
      planItemId: Value(itemId),
      changedOn: Value(day),
      type: const Value(PlanChangeType.started),
      after: Value(schedule),
    ),
  );

  /// Поправя „става“ там, където стои старата стойност, на езика, на който е
  /// записана, а ако някоя дума вече е сменена, на [l10n]. Връща редовете, както
  /// са били.
  Future<List<PlanChange>> _fixHistory(
    AppLocalizations l10n,
    PlanItem item,
    PlanDraft draft,
    PlanChange? edge,
  ) async {
    final old = draftOf(item);
    final history = _fromEdge(await _historyOf(item), edge).reversed;
    final fixed = <PlanChange>[];
    Future<void> fix(PlanChange? change, String? after) async {
      if (change == null || after == change.after) return;
      fixed.add(change);
      await _changes.patch(
        change.id,
        PlanChangesCompanion(after: Value(after)),
      );
    }

    final schedule = history
        .where(
          (c) => c.type == PlanChangeType.started || isScheduleChange(c.type),
        )
        .firstOrNull;
    final details = history
        .where((c) => c.type == PlanChangeType.other)
        .firstOrNull;
    final languages = [
      for (final locale in AppLocalizations.supportedLocales)
        lookupAppLocalizations(locale),
    ];
    String shown(String text) => l10n.versionText(PlanVersion.parse(text));
    if ((schedule?.after, l10n.draftSchedule(old))
        case (final after?, final was?) when shown(after) == shown(was)) {
      final language = languages.firstWhere(
        (other) => other.draftSchedule(old) == after,
        orElse: () => l10n,
      );
      await fix(schedule, language.draftSchedule(draft));
    }
    if (details?.after case final after?) {
      final was = {
        for (final MapEntry(:key, :value) in l10n.draftDetails(old).entries)
          l10n.detailLine(_line(key, value)),
      };
      String fixedLine(String line) {
        if (!was.contains(l10n.detailLine(line))) return line;
        final label = line.split(': ').first;
        final language = languages.firstWhere(
          (other) => StoredText.fields.on(other).contains(label),
          orElse: () => l10n,
        );
        final field = StoredText.fields.translated(language, label);
        return _line(
          field,
          language.draftDetails(draft)[field] ?? language.treatmentNothing,
        );
      }

      await fix(details, after.split('\n').map(fixedLine).join('\n'));
    }
    return fixed;
  }

  /// Редовете от последната промяна на режима нататък. Една промяна може да е в
  /// два реда, за доза и за подробности: и двата са с една и съща снимка.
  List<PlanChange> _fromEdge(List<PlanChange> history, PlanChange? edge) {
    if (edge == null) return history;
    final first = history.indexWhere(
      (change) =>
          change.id == edge.id ||
          (change.changedOn == edge.changedOn &&
              change.previous != null &&
              change.previous == edge.previous),
    );
    return history.sublist(first);
  }

  /// Поправено е поле, за което в последната промяна няма ред: преди нея то
  /// остава старото, значи с нея се е сменило. Дописва се като ред към нея.
  Future<List<String>> _addToEdge(
    AppLocalizations l10n,
    PlanItem item,
    PlanDraft draft,
    PlanChange edge,
  ) async {
    if (edge.previous == null) return const [];
    final rows = _fromEdge(await _historyOf(item), edge);
    final before = draftOf(readSnapshot(item, edge.previous!));
    Future<String> add(PlanChangeType type, String? was, String? now) =>
        _changes.add(
          PlanChangesCompanion(
            childId: Value(item.childId),
            planItemId: Value(item.id),
            changedOn: Value(edge.changedOn),
            type: Value(type),
            before: Value(was),
            after: Value(now),
            previous: Value(edge.previous),
          ),
        );

    final added = <String>[];
    final was = l10n.draftSchedule(before), now = l10n.draftSchedule(draft);
    if (was != now && !rows.any((c) => isScheduleChange(c.type))) {
      added.add(await add(_scheduleChange(l10n, before, draft), was, now));
    }
    // Името се поправя за всички дни и не е промяна.
    final old = l10n.draftDetails(before)..remove(l10n.treatmentName);
    final fresh = l10n.draftDetails(draft)..remove(l10n.treatmentName);
    final known = {
      for (final row in rows)
        if (row.type == PlanChangeType.other)
          for (final line in (row.after ?? '').split('\n'))
            StoredText.fields.indexOf(line.split(': ').first),
    };
    final missing = [
      for (final label in l10n.changedDetails(before, draft))
        if (label != l10n.treatmentName &&
            !known.contains(StoredText.fields.indexOf(label)))
          label,
    ];
    if (missing.isNotEmpty) {
      String lines(Map<String, String> values) => [
        for (final label in missing)
          _line(label, values[label] ?? l10n.treatmentNothing),
      ].join('\n');
      added.add(await add(PlanChangeType.other, lines(old), lines(fresh)));
    }
    return added;
  }

  /// Снимките след последната промяна на режима ([edge]) носят същата грешка.
  /// Преди насрочена промяна (след [today]) важи днешният режим: попълнените в
  /// него форма, капки и срок са и за него.
  Future<List<PlanChange>> _fixSnapshots(
    PlanItem old,
    PlanChange? edge,
    Day? today,
  ) async {
    final now = (await _items.byId(old.id))!;
    final fixed = <PlanChange>[];
    var passed = false;
    for (final change in (await _historyOf(old)).reversed) {
      if (change.id == edge?.id) passed = true;
      final text = change.previous;
      // В спирането стои друго: какво е отпаднало с него.
      if (text == null || change.type == PlanChangeType.stopped) continue;
      final corrected = passed
          ? correctName(text, old, now)
          : correctSnapshot(text, old, now);
      final next = today != null && change.changedOn > today
          ? fillSnapshot(corrected, now)
          : corrected;
      if (next == text) continue;
      fixed.add(change);
      await _changes.patch(
        change.id,
        PlanChangesCompanion(previous: Value(next)),
      );
    }
    return fixed;
  }

  String _line(String label, String value) =>
      '$label: ${value.replaceAll('\n', ' ')}';

  PlanItemsCompanion _values(PlanDraft draft) {
    final amounts = draftAmounts(draft), times = parseTimes(draft.times);
    // По-добре отказан запис, отколкото доза до чужд час.
    if (amounts.isNotEmpty && amounts.length != times.length) {
      throw ArgumentError('amounts do not match times');
    }
    return PlanItemsCompanion(
      name: Value(draft.name),
      amount: Value(draft.amount),
      unit: Value(draft.unit),
      concentration: Value(draft.concentration),
      route: Value(draft.route),
      // Двете заедно: хранилището отказва количества за други часове.
      times: Value(parseTimes(draft.times)),
      amountsByTime: Value(
        draft.amounts == ''
            ? null
            : Map.fromIterables(parseTimes(draft.times), draftAmounts(draft)),
      ),
      weekdays: Value(
        draft.weekdays == '' ? null : parseWeekdays(draft.weekdays),
      ),
      whenToGive: Value(draft.whenToGive),
      repeatRule: Value(draft.repeatRule),
      prescribedBy: Value(draft.prescribedBy),
      brandAndBatch: Value(draft.brandAndBatch),
      cbdType: Value(draft.cbdType),
      food: Value(draft.food),
      flow: Value(draft.flow),
      minutes: Value(draft.minutes),
      oxygenDevice: Value(draft.device),
      oxygenSource: Value(draft.source),
      form: Value(draft.form),
      dropsPerMl: Value(draft.dropsPerMl),
      expiresOn: Value(draft.expiresOn),
      reminder: Value(draft.reminder),
    );
  }
}
