// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/own_record.dart';
import '../db/database.dart';
import '../db/tables.dart';

/// С какво се подписва всеки запис.
class RecordStamp {
  RecordStamp({
    required this.deviceId,
    this.author,
    this.earlierAuthors = const {},
    DateTime Function()? clock,
    String Function()? newId,
  }) : clock = clock ?? DateTime.now,
       newId = newId ?? const Uuid().v7;

  final String deviceId;

  /// Кой въвежда, например „мама“. Може да липсва.
  final String? author;

  /// Имената, с които този телефон е подписвал преди.
  final Set<String> earlierAuthors;
  final DateTime Function() clock;
  final String Function() newId;

  /// Дали записът е на този, който въвежда сега. Решава авторът; телефонът се
  /// гледа само при запис без автор, защото сливането сменя `deviceId` и на
  /// чужд запис. Отговорите за деня на другия родител не се променят.
  bool signs(DiaryRecord record) => signsAs(record.author, record.deviceId);

  bool signsAs(String? writer, String device) => isOwnSignature(
    writer: writer,
    device: device,
    myDeviceId: deviceId,
    myNames: {?author, ...earlierAuthors},
  );
}

class RecordNotFoundException implements Exception {
  const RecordNotFoundException(this.table, this.id);

  final String table;
  final String id;

  @override
  String toString() => 'RecordNotFoundException($table, $id)';
}

/// Опит да се промени пациент, внесен само за четене.
class ReadOnlyChildException implements Exception {
  const ReadOnlyChildException(this.childId);

  final String childId;

  @override
  String toString() => 'ReadOnlyChildException($childId)';
}

/// Общото за всички таблици: попълва общите полета, трие с отметка и връща
/// само неизтритите записи. Всяка промяна оставя старите стойности в
/// `record_changes`, а записите на пациент не се променят.
abstract class RecordRepository<T extends RecordTable, R extends DiaryRecord> {
  RecordRepository(this.db, this.stamp);

  final AppDatabase db;
  final RecordStamp stamp;

  TableInfo<T, R> get table;

  T get columns => table.asDslTable;

  static const _ownedByRepository = {
    'id',
    'child_id',
    'created_at',
    'updated_at',
    'revision',
    'device_id',
    'author',
    'deleted_at',
  };

  int get _clock => stamp.clock().toUtc().millisecondsSinceEpoch;

  /// Подписвал ли е този телефон запис с името [author].
  Future<bool> hasSignedAs(String author) async {
    final signed = [
      for (final info in db.allTables)
        if (info.columnsByName.containsKey('author'))
          'SELECT 1 FROM "${info.actualTableName}" '
              'WHERE device_id = ?1 AND author = ?2',
    ];
    final found = await db
        .customSelect(
          '${signed.join(' UNION ALL ')} LIMIT 1',
          variables: [
            Variable<String>(stamp.deviceId),
            Variable<String>(author),
          ],
        )
        .get();
    return found.isNotEmpty;
  }

  /// Колоната с детето; при самото дете е неговото `id`.
  String get _childColumn =>
      table.columnsByName.containsKey('child_id') ? 'child_id' : 'id';

  /// Добавя запис и връща новия му `id`. Общите полета се попълват тук;
  /// `childId` се подава, където го има.
  Future<String> add(Insertable<R> values) => db.transaction(() async {
    final id = stamp.newId();
    final clock = _clock;
    await db
        .into(table)
        .insert(
          RawValuesInsertable<R>({
            ...values.toColumns(true),
            'id': Variable<String>(id),
            'created_at': Variable<int>(clock),
            'updated_at': Variable<int>(clock),
            'revision': const Variable<int>(1),
            'device_id': Variable<String>(stamp.deviceId),
            'author': Variable<String>(stamp.author),
          }),
        );
    await _requireOwn((await _rawRow(id))!);
    return id;
  });

  /// Променя само подадените полета (`Value(null)` изчиства поле).
  Future<void> patch(String id, Insertable<R> values) =>
      db.transaction(() async {
        final before = await _rawRow(id);
        if (before == null || before['deleted_at'] != null) {
          throw RecordNotFoundException(table.actualTableName, id);
        }
        await _change(before, {
          for (final MapEntry(:key, :value) in values.toColumns(false).entries)
            if (!_ownedByRepository.contains(key)) key: value,
        });
      });

  /// Поправя подадените полета, без да сменя кой и кога е направил записа:
  /// отметката на другия родител остава негова. Кой е поправил личи в
  /// историята, по която и сливането познава по-новата версия. Изтрит запис не
  /// се пипа.
  Future<void> amend(String id, Insertable<R> values) =>
      db.transaction(() async {
        final before = await _rawRow(id);
        if (before == null || before['deleted_at'] != null) return;
        await _change(before, {
          for (final MapEntry(:key, :value) in values.toColumns(false).entries)
            if (!_ownedByRepository.contains(key)) key: value,
        }, keepSigner: true);
      });

  /// Изтрива с отметка. Може да се върне с [restore].
  Future<void> remove(String id) => _markDeleted(id, _clock);

  Future<void> restore(String id) => _markDeleted(id, null);

  Future<void> _markDeleted(String id, int? at) => db.transaction(() async {
    final before = await _rawRow(id);
    if (before == null) return;
    // Второ изтриване не мести часа на първото: по него се връща заедно с
    // изтритото.
    if (at != null && before['deleted_at'] != null) return;
    await _change(before, {'deleted_at': Variable<int>(at)});
  });

  /// Изтрива с отметка всички неизтрити редове по условие, с един и същ час.
  Future<void> removeWhere(Expression<bool> condition, [DateTime? at]) =>
      _markWhere(
        condition & columns.deletedAt.isNull(),
        at?.toUtc().millisecondsSinceEpoch ?? _clock,
      );

  /// Изтрива с отметка само своите записи по условие.
  Future<void> removeOwnWhere(Expression<bool> condition) =>
      db.transaction(() async {
        for (final row in await live((_) => condition).get()) {
          if (stamp.signs(row)) await remove(row.id);
        }
      });

  /// Връща редовете, изтрити точно в [deletedAt].
  Future<void> restoreWhere(Expression<bool> condition, DateTime deletedAt) =>
      _markWhere(
        condition & columns.deletedAt.equals(deletedAt.millisecondsSinceEpoch),
        null,
      );

  Future<void> _markWhere(Expression<bool> condition, int? at) =>
      db.transaction(() async {
        final rows = await (db.select(table)..where((_) => condition)).get();
        for (final row in rows) {
          await _markDeleted(row.id, at);
        }
      });

  /// Редът, както е в SQLite, за сравнение преди и след промяна.
  Future<Map<String, Object?>?> _rawRow(String id) async =>
      (await db
              .customSelect(
                'SELECT * FROM "${table.actualTableName}" WHERE id = ?',
                variables: [Variable<String>(id)],
              )
              .getSingleOrNull())
          ?.data;

  /// Единственото място, което променя ред. Вика се в транзакция.
  Future<void> _change(
    Map<String, Object?> before,
    Map<String, Expression> changes, {
    bool keepSigner = false,
  }) async {
    await _requireOwn(before);
    // Без истинска разлика редът не се пипа: иначе ще изглежда по-нов и
    // подписан от друг.
    final real = {
      for (final MapEntry(:key, :value) in changes.entries)
        if (_differs(value, before[key])) key: value,
    };
    if (real.isEmpty) return;
    final id = before['id']! as String;
    final now = _clock;
    await (db.update(table)..where((_) => columns.id.equals(id))).write(
      keepSigner
          // Само с 1 ms: иначе от двете отметки за един прием би важала
          // поправената, а не последната.
          ? RawValuesInsertable<R>({
              ...real,
              'updated_at': const CustomExpression<int>('updated_at + 1'),
              'revision': const CustomExpression<int>('revision + 1'),
            })
          : _touched(real, now),
    );
    final after = (await _rawRow(id))!;
    await _requireOwn(after);
    final previous = {
      for (final column in real.keys)
        if (after[column] != before[column]) column: before[column],
    };
    await db
        .into(db.recordChanges)
        .insert(
          RecordChangesCompanion.insert(
            id: stamp.newId(),
            childId: before[_childColumn]! as String,
            changedTable: table.actualTableName,
            recordId: id,
            changedAt: await _historyTime(
              id,
              keepSigner ? now : after['updated_at']! as int,
            ),
            deviceId: stamp.deviceId,
            author: Value(stamp.author),
            before: previous,
          ),
        );
  }

  /// Часът на поправката, но след предишната на същия запис: по него се реди
  /// историята, и когато часовникът е върнат назад.
  Future<DateTime> _historyTime(String id, int at) async {
    final latest = db.recordChanges.changedAt.max();
    final last =
        await (db.selectOnly(db.recordChanges)
              ..addColumns([latest])
              ..where(
                db.recordChanges.recordId.equals(id) &
                    db.recordChanges.changedTable.equals(table.actualTableName),
              ))
            .map((row) => row.read(latest))
            .getSingle();
    return DateTime.fromMillisecondsSinceEpoch(
      last == null || last < at ? at : last + 1,
      isUtc: true,
    );
  }

  bool _differs(Expression value, Object? old) =>
      value is! Variable || db.typeMapping.mapToSqlVariable(value.value) != old;

  Future<void> _requireOwn(Map<String, Object?> row) async {
    final childId = row[_childColumn]! as String;
    final origin =
        await (db.selectOnly(db.children)
              ..addColumns([db.children.origin])
              ..where(db.children.id.equals(childId)))
            .map((result) => result.read(db.children.origin))
            .getSingleOrNull();
    if (origin == ChildOrigin.patient.name) {
      throw ReadOnlyChildException(childId);
    }
  }

  /// Часовникът сега. Малко връщане назад не прави промяната по-стара, но час
  /// от бъдещето не се наследява: иначе отговорът би бил „последният“ дни
  /// наред. Коя версия продължава другата, сливането решава по ревизиите.
  RawValuesInsertable<R> _touched(Map<String, Expression> changes, int now) =>
      RawValuesInsertable<R>({
        ...changes,
        'updated_at': _nextTime(now),
        'revision': const CustomExpression<int>('revision + 1'),
        'device_id': Variable<String>(stamp.deviceId),
        'author': Variable<String>(stamp.author),
      });

  static const _clockSlip = Duration(minutes: 5);

  Expression<int> _nextTime(int now) => CustomExpression<int>(
    'CASE WHEN updated_at BETWEEN $now AND ${now + _clockSlip.inMilliseconds} '
    'THEN updated_at + 1 ELSE $now END',
  );

  /// Поправките на един запис, последната е първа.
  Stream<List<RecordChange>> watchHistory(String id) => _history(id).watch();

  Future<List<RecordChange>> history(String id) => _history(id).get();

  SimpleSelectStatement<$RecordChangesTable, RecordChange> _history(
    String id,
  ) => db.select(db.recordChanges)
    ..where(
      (t) =>
          t.recordId.equals(id) & t.changedTable.equals(table.actualTableName),
    )
    ..orderBy([(t) => OrderingTerm.desc(t.changedAt)]);

  Future<R?> byId(String id) =>
      live((_) => columns.id.equals(id)).getSingleOrNull();

  Stream<R?> watchById(String id) =>
      live((_) => columns.id.equals(id)).watchSingleOrNull();

  /// Заявка само за неизтрити записи.
  SimpleSelectStatement<T, R> live(
    Expression<bool> Function(T) condition, {
    List<OrderingTerm Function(T)> order = const [],
  }) => db.select(table)
    ..where((_) => condition(columns) & columns.deletedAt.isNull())
    ..orderBy(order);

  /// Всички редове с изтритите: само за архива и сливането.
  Future<List<R>> allWithDeleted() => (db.select(
    table,
  )..orderBy([(_) => OrderingTerm(expression: columns.id)])).get();

  /// Записва реда точно както е, с общите му полета: само за сливането.
  /// Работи и за пациент и не оставя история.
  Future<void> writeAsIs(Insertable<R> row) =>
      db.into(table).insertOnConflictUpdate(row);
}

/// Таблица, в която всеки запис принадлежи на дете.
abstract class ChildRecordRepository<
  T extends ChildRecordTable,
  R extends ChildRecord
>
    extends RecordRepository<T, R> {
  ChildRecordRepository(super.db, super.stamp);

  /// Подредбата на [watchForChild].
  List<OrderingTerm Function(T)> get order;

  Stream<List<R>> watchForChild(String childId) =>
      live((t) => t.childId.equals(childId), order: order).watch();

  Future<List<R>> forChild(String childId) =>
      live((t) => t.childId.equals(childId), order: order).get();
}
