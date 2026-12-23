// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/day_data.dart';
import '../../domain/time.dart';
import '../db/converters.dart';
import '../db/database.dart';
import 'record_repository.dart';

class DayEntriesRepository
    extends ChildRecordRepository<$DayEntriesTable, DayEntry> {
  DayEntriesRepository(super.db, super.stamp);

  @override
  TableInfo<$DayEntriesTable, DayEntry> get table => db.dayEntries;

  @override
  get order => [(t) => OrderingTerm(expression: t.day)];

  /// Своят запис за деня, този, който [save] променя. За показване е
  /// `entryFor`.
  Stream<DayEntry?> watchDay(String childId, Day day) =>
      _on(childId, day).watch().map(_own);

  DayEntry? _own(List<DayEntry> entries) =>
      latestRecord(entries.where(stamp.signs));

  /// Създава своя запис за деня или променя подадените полета в него. Записът
  /// на другия родител не се пипа.
  Future<void> save(String childId, Day day, DayEntriesCompanion values) =>
      db.transaction(() async {
        final current = _own(await _on(childId, day).get());
        if (current == null) {
          await add(values.copyWith(childId: Value(childId), day: Value(day)));
          return;
        }
        // Нов отговор отменя старото решение.
        final answered =
            values.episodeStatus.present &&
            !values.statusDecision.present &&
            values.episodeStatus.value != current.episodeStatus;
        await patch(
          current.id,
          answered
              ? values.copyWith(statusDecision: const Value(null))
              : values,
        );
      });

  /// Изрично решение при различни отговори: [status] важи, докато другият
  /// родител не смени своя. Неговият отговор си остава в неговия запис.
  Future<void> decideStatus(String childId, Day day, EpisodeDayStatus status) =>
      db.transaction(() async {
        final entries = await _on(childId, day).get();
        await save(
          childId,
          day,
          DayEntriesCompanion(
            episodeStatus: Value(status),
            statusDecision: Value({
              for (final entry in entries)
                if (!stamp.signs(entry))
                  if (entry.episodeStatus case final other?
                      when other != status)
                    entry.id: other,
            }),
          ),
        );
      });

  SimpleSelectStatement<$DayEntriesTable, DayEntry> _on(
    String childId,
    Day day,
  ) => live((t) => t.childId.equals(childId) & t.day.equalsValue(day));
}

class DayStatesRepository
    extends ChildRecordRepository<$DayStatesTable, DayState> {
  DayStatesRepository(super.db, super.stamp);

  @override
  TableInfo<$DayStatesTable, DayState> get table => db.dayStates;

  @override
  get order => [(t) => OrderingTerm(expression: t.day)];

  Stream<DayState?> watchDay(String childId, Day day, StateKind kind) =>
      _on(childId, day, kind).watch().map(latestRecord);

  /// Записва своето състояние за деня. При „няма“ частите се изпразват.
  Future<void> save(
    String childId,
    Day day,
    StateKind kind, {
    required StateGrade grade,
    Set<BodyPart> parts = const {},
    Set<DayPart> dayParts = const {},
  }) => db.transaction(() async {
    final none = grade == StateGrade.none;
    final values = DayStatesCompanion(
      grade: Value(grade),
      parts: Value(none ? const {} : parts),
      dayParts: Value(none ? const {} : dayParts),
    );
    final current = latestRecord(
      (await _on(childId, day, kind).get()).where(stamp.signs),
    );
    if (current != null) return patch(current.id, values);
    await add(
      values.copyWith(
        childId: Value(childId),
        day: Value(day),
        kind: Value(kind),
      ),
    );
  });

  /// Маха своя отговор. Ако другият родител е отговорил, остава неговият.
  Future<void> clear(String childId, Day day, StateKind kind) => removeOwnWhere(
    columns.childId.equals(childId) &
        columns.day.equalsValue(day) &
        columns.kind.equalsValue(kind),
  );

  SimpleSelectStatement<$DayStatesTable, DayState> _on(
    String childId,
    Day day,
    StateKind kind,
  ) => live(
    (t) =>
        t.childId.equals(childId) &
        t.day.equalsValue(day) &
        t.kind.equalsValue(kind),
  );
}

class ExposuresRepository
    extends ChildRecordRepository<$ExposuresTable, Exposure> {
  ExposuresRepository(super.db, super.stamp);

  @override
  TableInfo<$ExposuresTable, Exposure> get table => db.exposures;

  @override
  get order => [
    (t) => OrderingTerm(expression: t.day),
    (t) => OrderingTerm(expression: t.id),
  ];

  Stream<List<Exposure>> watchDay(String childId, Day day) => live(
    (t) => t.childId.equals(childId) & t.day.equalsValue(day),
    order: order,
  ).watch();

  /// Отбелязва или маха фактор за деня. Повторно отбелязване не прави втори, а
  /// се маха само своята отметка.
  Future<void> setFactor(
    String childId,
    Day day,
    String factor, {
    required bool present,
    ClockTime? time,
  }) => db.transaction(() async {
    final same =
        columns.childId.equals(childId) &
        columns.day.equalsValue(day) &
        columns.factor.equals(factor);
    if (!present) return removeOwnWhere(same);
    final own = latestRecord(
      (await live((_) => same).get()).where(stamp.signs),
    );
    if (own != null) {
      if (time == null) return;
      return patch(own.id, ExposuresCompanion(time: Value(time)));
    }
    await add(
      ExposuresCompanion(
        childId: Value(childId),
        day: Value(day),
        factor: Value(factor),
        time: Value(time),
      ),
    );
  });
}

/// За заявки по период: денят като текст се сравнява правилно.
extension DayRange on GeneratedColumnWithTypeConverter<Day, String> {
  Expression<bool> isWithin(Day first, Day last) {
    const converter = DayConverter();
    return isBetweenValues(converter.toSql(first), converter.toSql(last));
  }
}
