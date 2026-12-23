// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../backup/diary_rows.dart' hide childrenTable;
import '../backup/moved_episodes.dart';
import '../db/database.dart';
import 'local_values.dart';
import 'record_repository.dart';

class ChildrenRepository extends RecordRepository<$ChildrenTable, Child> {
  ChildrenRepository(super.db, super.stamp);

  @override
  TableInfo<$ChildrenTable, Child> get table => db.children;

  /// Собствените деца, по реда на добавяне.
  Stream<List<Child>> watchOwn() => _watch(ChildOrigin.own);

  /// Същите, прочетени веднъж.
  Future<List<Child>> own() => _query(ChildOrigin.own).get();

  /// Пациентите, внесени само за четене.
  Stream<List<Child>> watchPatients() => _watch(ChildOrigin.patient);

  /// Всички: и собствени, и пациенти.
  Stream<List<Child>> watchAll() => _watch(null);

  Stream<List<Child>> _watch(ChildOrigin? origin) => _query(origin).watch();

  Selectable<Child> _query(ChildOrigin? origin) => live(
    (t) => origin == null ? const Constant(true) : t.origin.equalsValue(origin),
    order: [
      (t) => OrderingTerm(expression: t.createdAt),
      (t) => OrderingTerm(expression: t.id),
    ],
  );

  /// Изтрива завинаги детето и всичко негово, без отметка и без история.
  /// От свое дете остава само белег в `deleted_children`, за да не го върне
  /// по-стар архив; пациент може да се внесе пак. Екраните викат
  /// `childDeletionProvider`, който чисти и следите извън базата.
  ///
  /// Пристъпите, преместени при него от друго дете, остават там само като
  /// празни отметки. [cleanup] е каквото още трябва да се изчисти извън базата:
  /// пише се заедно с изтриването, за да се довърши и след прекъсване.
  Future<void> deleteForever(String childId, {Object? cleanup}) =>
      db.transaction(() async {
        final child = await (db.select(
          db.children,
        )..where((t) => t.id.equals(childId))).getSingleOrNull();
        if (child == null) {
          throw RecordNotFoundException(table.actualTableName, childId);
        }
        await _erase(childId);
        if (cleanup != null) {
          await LocalValuesStore(db).set('$cleanupPrefix$childId', cleanup);
        }
        if (child.isPatient) return;
        await db
            .into(db.deletedChildren)
            .insertOnConflictUpdate(
              DeletedChildrenCompanion.insert(
                id: childId,
                deletedAt: stamp.clock().toUtc(),
              ),
            );
      });

  static const cleanupPrefix = 'children.cleanup.';

  Future<void> _erase(String childId) async {
    final episodes = [
      for (final row
          in await db
              .customSelect(
                'SELECT id, child_id, deleted_at, moved_to_id, joined_into_id '
                'FROM $episodesTable',
              )
              .get())
        row.data,
    ];
    final moved = leadingTo(childId, episodes);
    if (moved.isNotEmpty) {
      final rows = await readRows(
        db,
        childIds: {
          for (final row in episodes)
            if (moved.contains(row.id)) row.childId,
        }..remove(childId),
      );
      await writeRows(db, clearedRows(rows, moved));
    }
    // Редът на таблиците няма значение: връзките се проверяват накрая.
    await db.customStatement('PRAGMA defer_foreign_keys = ON');
    for (final info in db.allTables) {
      if (!info.columnsByName.containsKey('child_id')) continue;
      await db.customUpdate(
        'DELETE FROM "${info.actualTableName}" WHERE child_id = ?',
        variables: [Variable<String>(childId)],
        updates: {info},
        updateKind: UpdateKind.delete,
      );
    }
    await db.customUpdate(
      'DELETE FROM local_values WHERE instr(key, ?1) OR instr(value, ?1)',
      variables: [Variable<String>(childId)],
      updates: {db.localValues},
      updateKind: UpdateKind.delete,
    );
    await (db.delete(db.children)..where((t) => t.id.equals(childId))).go();
  }

  /// Маха току-що добавено дете, все едно не е било: без белег. `false`, ако
  /// вече има записи, и изтрити с отметка, или данните му са допълвани: тогава
  /// нищо не се променя.
  Future<bool> discardNew(String childId) => db.transaction(() async {
    if (await _hasRecords(childId).getSingle()) return false;
    await _erase(childId);
    return true;
  });

  /// Дали към детето вече има нещо друго освен първите му данни.
  Stream<bool> watchHasRecords(String childId) =>
      _hasRecords(childId).watchSingle();

  Selectable<bool> _hasRecords(String childId) {
    final tables = [
      for (final info in db.allTables)
        if (info.columnsByName.containsKey('child_id')) info,
    ];
    final parts = [
      for (final info in tables)
        'EXISTS (SELECT 1 FROM "${info.actualTableName}" WHERE child_id = ?1'
            ')',
      // Телефоните, подробностите и поправките са в самия профил.
      'EXISTS (SELECT 1 FROM children WHERE id = ?1 AND revision > 1)',
    ];
    return db
        .customSelect(
          'SELECT ${parts.join(' OR ')} AS found',
          variables: [Variable<String>(childId)],
          readsFrom: {...tables, db.children},
        )
        .map((row) => row.read<bool>('found'));
  }

  /// Белезите за окончателно изтритите деца: за архива и сливането.
  Future<List<DeletedChild>> deletedForever() =>
      db.select(db.deletedChildren).get();

  /// Маха белега, когато родителят изрично поиска детето обратно от архив.
  Future<void> forgetDeletion(String childId) =>
      (db.delete(db.deletedChildren)..where((t) => t.id.equals(childId))).go();
}
