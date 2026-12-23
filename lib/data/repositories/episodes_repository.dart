// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../db/database.dart';
import 'observations_repository.dart';
import 'record_repository.dart';

class EpisodesRepository
    extends ChildRecordRepository<$EpisodesTable, Episode> {
  EpisodesRepository(super.db, super.stamp)
    : events = EpisodeEventsRepository(db, stamp),
      parts = EpisodePartsRepository(db, stamp),
      aid = AidRepository(db, stamp),
      _observations = ObservationsRepository(db, stamp),
      _attachments = AttachmentsRepository(db, stamp);

  final EpisodeEventsRepository events;
  final EpisodePartsRepository parts;
  final AidRepository aid;
  final ObservationsRepository _observations;
  final AttachmentsRepository _attachments;

  @override
  TableInfo<$EpisodesTable, Episode> get table => db.episodes;

  @override
  get order => [
    (t) => OrderingTerm.desc(t.startedAt),
    (t) => OrderingTerm(expression: t.id),
  ];

  /// Пристъпите без край, най-новият е първи.
  Stream<List<Episode>> watchOpen(String childId) => live(
    (t) => t.childId.equals(childId) & t.endedAt.isNull(),
    order: order,
  ).watch();

  /// Изтрива пристъпа заедно с хода му, частите, даденото, наблюденията и
  /// описанията на видеата към него. Частите, които го продължават, минават към
  /// предишната: без нея един пристъп би станал два.
  @override
  Future<void> remove(String id) => db.transaction(() async {
    final before = await byId(id);
    await super.remove(id);
    final deletedAt = (await _anyById(id))?.deletedAt;
    if (deletedAt == null) return;
    if (before?.continuesEpisodeId case final previous?) {
      for (final next in await _continuing(id)) {
        await patch(
          next.id,
          // Връзка към себе си архивът не приема.
          EpisodesCompanion(
            continuesEpisodeId: Value(next.id == previous ? null : previous),
          ),
        );
      }
    }
    await events.removeWhere(db.episodeEvents.episodeId.equals(id), deletedAt);
    await parts.removeWhere(db.episodeParts.episodeId.equals(id), deletedAt);
    await aid.removeWhere(db.aidGivenTable.episodeId.equals(id), deletedAt);
    await _observations.removeWhere(
      db.observations.episodeId.equals(id),
      deletedAt,
    );
    await _attachments.removeWhere(
      db.attachments.episodeId.equals(id),
      deletedAt,
    );
  });

  /// Връща пристъпа и само това, което е изтрито или вързано другаде заедно с
  /// него.
  @override
  Future<void> restore(String id) => db.transaction(() async {
    final removed = await _anyById(id);
    final deletedAt = removed?.deletedAt;
    if (removed == null || deletedAt == null) return;
    await super.restore(id);
    if (removed.joinedIntoId != null || removed.movedToId != null) {
      // Върнат е: вече не е събран с друг, нито преместен.
      await patch(
        id,
        const EpisodesCompanion(
          joinedIntoId: Value(null),
          movedToId: Value(null),
        ),
      );
    }
    if (removed.continuesEpisodeId case final previous?) {
      for (final next in await _continuing(previous)) {
        if (next.id != id && await _wasRelinked(next.id, id, deletedAt)) {
          await patch(
            next.id,
            EpisodesCompanion(continuesEpisodeId: Value(id)),
          );
        }
      }
    }
    await events.restoreWhere(db.episodeEvents.episodeId.equals(id), deletedAt);
    await parts.restoreWhere(db.episodeParts.episodeId.equals(id), deletedAt);
    await aid.restoreWhere(db.aidGivenTable.episodeId.equals(id), deletedAt);
    await _observations.restoreWhere(
      db.observations.episodeId.equals(id),
      deletedAt,
    );
    await _attachments.restoreWhere(
      db.attachments.episodeId.equals(id),
      deletedAt,
    );
  });

  /// Изтрива пристъпа, защото вече е записан като [to] при друго дете.
  Future<void> removeMoved(String id, {required String to}) =>
      db.transaction(() async {
        await patch(id, EpisodesCompanion(movedToId: Value(to)));
        await remove(id);
      });

  Future<List<Episode>> _continuing(String id) =>
      live((t) => t.continuesEpisodeId.equals(id)).get();

  /// Дали последната промяна на връзката на [id] е от изтриването на
  /// [removed], а не избор на родителя.
  Future<bool> _wasRelinked(
    String id,
    String removed,
    DateTime deletedAt,
  ) async {
    final column = db.episodes.continuesEpisodeId.name;
    final last = (await history(id))
        .where((change) => change.before.containsKey(column))
        .firstOrNull;
    return last != null &&
        last.before[column] == removed &&
        !last.changedAt.isBefore(deletedAt);
  }

  Future<Episode?> _anyById(String id) =>
      (db.select(db.episodes)..where((t) => t.id.equals(id))).getSingleOrNull();
}

class EpisodeEventsRepository
    extends ChildRecordRepository<$EpisodeEventsTable, EpisodeEvent> {
  EpisodeEventsRepository(super.db, super.stamp);

  @override
  TableInfo<$EpisodeEventsTable, EpisodeEvent> get table => db.episodeEvents;

  @override
  get order => [
    (t) => OrderingTerm(expression: t.happenedAt),
    (t) => OrderingTerm(expression: t.id),
  ];

  Stream<List<EpisodeEvent>> watchForEpisode(String episodeId) =>
      live((t) => t.episodeId.equals(episodeId), order: order).watch();
}

class EpisodePartsRepository
    extends ChildRecordRepository<$EpisodePartsTable, EpisodePart> {
  EpisodePartsRepository(super.db, super.stamp);

  @override
  TableInfo<$EpisodePartsTable, EpisodePart> get table => db.episodeParts;

  @override
  get order => [(t) => OrderingTerm(expression: t.id)];

  Stream<Set<BodyPart>> watchForEpisode(String episodeId) =>
      live((t) => t.episodeId.equals(episodeId))
          .watch()
          .map((rows) => {for (final row in rows) row.part});

  /// Записва точно тези части: добавя липсващите и трие излишните.
  Future<void> setForEpisode(Episode episode, Set<BodyPart> parts) =>
      db.transaction(() async {
        final rows = await live((t) => t.episodeId.equals(episode.id)).get();
        final current = {for (final row in rows) row.part};
        for (final row in rows) {
          if (!parts.contains(row.part)) await remove(row.id);
        }
        for (final part in parts.difference(current)) {
          await add(
            EpisodePartsCompanion(
              childId: Value(episode.childId),
              episodeId: Value(episode.id),
              part: Value(part),
            ),
          );
        }
      });
}

class AidRepository
    extends ChildRecordRepository<$AidGivenTableTable, AidGiven> {
  AidRepository(super.db, super.stamp);

  @override
  TableInfo<$AidGivenTableTable, AidGiven> get table => db.aidGivenTable;

  @override
  get order => [
    (t) => OrderingTerm(expression: t.givenAt),
    (t) => OrderingTerm(expression: t.id),
  ];

  /// Продукт от плана се записва с това, което планът има в момента;
  /// подаденото има предимство.
  @override
  Future<String> add(Insertable<AidGiven> values) => db.transaction(() async {
    final columns = values.toColumns(false);
    final itemId = switch (columns['plan_item_id']) {
      Variable(:final String value) => value,
      _ => null,
    };
    if (itemId == null) return super.add(values);
    final item = await (db.select(
      db.planItems,
    )..where((t) => t.id.equals(itemId))).getSingleOrNull();
    if (item == null) return super.add(values);
    final dose = GivenDose.of(item);
    return super.add(
      RawValuesInsertable({
        ...AidGivenTableCompanion(
          productName: Value(item.name),
          productCategory: Value(item.category),
        ).toColumns(false),
        // Дозата е една: подадено дори едно поле значи, че е подадена цялата.
        if (!columns.keys.any((name) => name.startsWith('dose_')))
          ...AidGivenTableCompanion(
            doseAmount: Value(dose.amount),
            doseUnit: Value(dose.unit),
            doseConcentration: Value(dose.concentration),
            doseFlow: Value(dose.flow),
            doseMinutes: Value(dose.minutes),
            doseDropsPerMl: Value(dose.dropsPerMl),
          ).toColumns(false),
        ...columns,
      }),
    );
  });

  Stream<List<AidGiven>> watchForEpisode(String episodeId) =>
      live((t) => t.episodeId.equals(episodeId), order: order).watch();
}
