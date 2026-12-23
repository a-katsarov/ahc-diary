// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/backup/moved_episodes.dart' show isCleared;
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/episodes_repository.dart';
import '../../data/repositories/observations_repository.dart';
import '../../data/repositories/plan_repository.dart';
import '../../data/repositories/record_repository.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import 'episode_records.dart';

final moveEpisodeProvider = Provider(
  (ref) => MoveEpisode(
    ref.watch(databaseProvider),
    ref.watch(episodesRepositoryProvider),
    ref.watch(recordStampProvider),
  ),
);

/// Мести пристъп, записан при грешното дете, с всичко към него.
///
/// Новото дете получава копие, а старият запис се изтрива с отметка. Смяна на
/// детето в самия ред не би стигнала до телефона на другия родител: сливането
/// я пропуска, а изтриването и новия запис ги пренася. Файлът на видеото е
/// един и остава, докато сочи към него поне едното описание.
class MoveEpisode {
  const MoveEpisode(this._db, this._episodes, this._stamp);

  final AppDatabase _db;
  final EpisodesRepository _episodes;
  final RecordStamp _stamp;

  /// Връща номера на пристъпа при [childId]. Планът остава при старото дете, а
  /// даденото пази своите име, вид, доза и реално количество.
  Future<String> move(EpisodeRecord record, String childId) =>
      _db.transaction(() async {
        final old = record.episode.id;
        final observations = ObservationsRepository(_db, _stamp);
        final attachments = AttachmentsRepository(_db, _stamp);
        final id = await _copy(_episodes, old, {
          'child_id': childId,
          // Пристъпът, който този продължава, си остава при старото дете.
          'continues_episode_id': null,
          'joined_into_id': null,
          'moved_to_id': null,
        });
        final owner = {'child_id': childId, 'episode_id': id};
        for (final part in await _episodes.parts.live(_of(old)).get()) {
          await _copy(_episodes.parts, part.id, owner);
        }
        for (final given in await _episodes.aid.live(_of(old)).get()) {
          await _copy(_episodes.aid, given.id, {
            ...owner,
            'plan_item_id': null,
            if (given.planItemId != null && given.productName == null)
              ..._product(record.planItemOf(given)),
          });
        }
        for (final seen in await observations.live(_of(old)).get()) {
          await _copy(observations, seen.id, {...owner, 'plan_item_id': null});
        }
        final videos = <String, String>{};
        for (final video in await attachments.live(_of(old)).get()) {
          videos[video.id] = await _copy(attachments, video.id, {
            ...owner,
            'plan_item_id': null,
          });
        }
        for (final event in await _episodes.events.live(_of(old)).get()) {
          await _copy(_episodes.events, event.id, {
            ...owner,
            // Редът за видео сочи към описанието му.
            if (event.type == EpisodeEventType.video)
              'value': videos[event.value] ?? event.value,
          });
        }
        await _episodes.removeMoved(old, to: id);
        await _relink(old, id, childId);
        return id;
      });

  /// Пристъп, който се връща при детето, от което е тръгнал, си взима мястото
  /// във веригата „продължение“: и предишния, и следващите.
  Future<void> _relink(String old, String id, String childId) async {
    final origin =
        await (_db.select(_db.episodes)
              ..where(
                (t) =>
                    t.movedToId.equals(old) &
                    t.childId.equals(childId) &
                    t.deletedAt.isNotNull(),
              )
              ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)])
              ..limit(1))
            .getSingleOrNull();
    // След внасяне старият запис може да е само празна отметка.
    if (origin == null || isCleared(origin.startedAt)) return;
    // Връщането връзва следващите както са били преди изтриването.
    await _episodes.restore(origin.id);
    for (final next in await _episodes.forChild(childId)) {
      if (next.continuesEpisodeId == origin.id) {
        await _episodes.patch(
          next.id,
          EpisodesCompanion(continuesEpisodeId: Value(id)),
        );
      }
    }
    await _episodes.removeMoved(origin.id, to: id);
    final previous = await _episodes.byId(origin.continuesEpisodeId ?? '');
    if (previous?.childId == childId) {
      await _episodes.patch(
        id,
        EpisodesCompanion(continuesEpisodeId: Value(previous!.id)),
      );
    }
  }

  /// Връща пристъпа при първото дете и дава номера му. [before] е [trace]
  /// отпреди: ако оттогава при новото дете е записано още нещо, пристъпът се
  /// мести обратно с него, вместо да се изтрие.
  Future<String> undo({
    required String moved,
    required String originalId,
    required String originalChild,
    required Set<(String, int)> before,
  }) => _db.transaction(() async {
    final original = await _anyEpisode(originalId);
    final episode = await _anyEpisode(moved);
    if (original == null || episode == null) {
      // Едното дете вече е изтрито окончателно.
      throw RecordNotFoundException('episodes', moved);
    }
    // След внасяне старият запис може да е само празна отметка.
    final isWhole = !isCleared(original.startedAt);
    if (isWhole && setEquals(await trace(moved), before)) {
      await _episodes.removeMoved(moved, to: originalId);
      await _episodes.restore(originalId);
      return originalId;
    }
    if (episode.isDeleted) {
      // Вече е върнат: с нов номер или със стария.
      var back = episode;
      for (var step = 0; back.isDeleted && step < 100; step++) {
        final next = await _anyEpisode(back.movedToId ?? '');
        if (next == null) break;
        back = next;
      }
      if (!back.isDeleted && back.childId == originalChild) return back.id;
      // Изтрит е ръчно.
      if (isWhole) {
        await _episodes.restore(originalId);
        return originalId;
      }
      await _episodes.restore(moved);
    }
    return move(await _record((await _episodes.byId(moved))!), originalChild);
  });

  Future<Episode?> _anyEpisode(String id) => (_db.select(
    _db.episodes,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Номер и поредна промяна на всичко към пристъпа, и на изтритото.
  Future<Set<(String, int)>> trace(String episodeId) async {
    final found = <(String, int)>{};
    for (final (table, column) in const [
      ('episodes', 'id'),
      ('episode_events', 'episode_id'),
      ('episode_parts', 'episode_id'),
      ('aid_given', 'episode_id'),
      ('observations', 'episode_id'),
      ('attachments', 'episode_id'),
    ]) {
      final rows = await _db
          .customSelect(
            'SELECT id, revision FROM $table WHERE $column = ?',
            variables: [Variable<String>(episodeId)],
          )
          .get();
      for (final row in rows) {
        found.add((row.read<String>('id'), row.read<int>('revision')));
      }
    }
    return found;
  }

  Future<EpisodeRecord> _record(Episode episode) async => EpisodeRecord(
    episode: episode,
    parts: {
      for (final row in await _episodes.parts.live(_of(episode.id)).get())
        row.part,
    },
    events: await _episodes.events.live(_of(episode.id)).get(),
    aid: await _episodes.aid.live(_of(episode.id)).get(),
    plan: await PlanItemsRepository(_db, _stamp).forChild(episode.childId),
    changes: await PlanChangesRepository(_db, _stamp).forChild(episode.childId),
  );

  Expression<bool> Function(dynamic) _of(String episodeId) =>
      (table) => (table.episodeId as GeneratedColumn<String>).equals(episodeId);

  /// За записи отпреди снимката на дозата: взима се от плана за онзи ден.
  Map<String, Object?> _product(PlanItem? item) {
    if (item == null) return const {};
    final dose = GivenDose.of(item);
    return {
      'product_name': item.name,
      'product_category': item.category.name,
      'dose_amount': dose.amount,
      'dose_unit': dose.unit?.name,
      'dose_concentration': dose.concentration,
      'dose_flow': dose.flow,
      'dose_minutes': dose.minutes,
      'dose_drops_per_ml': dose.dropsPerMl,
    };
  }

  /// Целият ред, както е в базата, със сменени [changes]: нова колона не се
  /// губи. Общите полета ги попълва хранилището.
  Future<String> _copy<R extends DiaryRecord>(
    RecordRepository<dynamic, R> repository,
    String id,
    Map<String, Object?> changes,
  ) async {
    final row = await _db
        .customSelect(
          'SELECT * FROM "${repository.table.actualTableName}" WHERE id = ?',
          variables: [Variable<String>(id)],
        )
        .getSingle();
    return repository.add(
      RawValuesInsertable<R>({
        for (final MapEntry(:key, :value) in {...row.data, ...changes}.entries)
          if (key != 'deleted_at') key: Variable<Object>(value),
      }),
    );
  }
}
