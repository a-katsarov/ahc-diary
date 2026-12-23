// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../db/database.dart';
import '../repositories/episodes_repository.dart';
import '../repositories/observations_repository.dart';
import 'video_failure.dart';
import 'video_store.dart';

/// Видеата към пристъпите: файлът и редът в базата вървят заедно.
class VideoService {
  const VideoService({
    required this.db,
    required this.episodes,
    required this.attachments,
    required this.store,
    required this.clock,
  });

  final AppDatabase db;
  final EpisodesRepository episodes;
  final AttachmentsRepository attachments;
  final VideoStore store;
  final DateTime Function() clock;

  /// Прибира заснетото: шифрова го, записва видеото и часа му в хода на
  /// пристъпа и чак тогава трие оригинала. При грешка оригиналът остава и може
  /// да се опита пак. Връща номера на видеото.
  ///
  /// Към изтрит пристъп не се записва: видеото би останало невидимо.
  Future<String> add(
    Episode episode,
    File recording, {
    required Moment takenAt,
    required Duration duration,
    bool replaceLostKey = false,
  }) async {
    // Преди тежката работа и пак в транзакцията: може да се изтрие междувременно.
    await _liveEpisode(episode.id);
    final (:fileName, :byteSize) = await store.save(
      recording,
      replaceLostKey: replaceLostKey,
    );
    final String id;
    try {
      id = await db.transaction(() async {
        final target = await _liveEpisode(episode.id);
        final id = await attachments.add(
          AttachmentsCompanion(
            childId: Value(target.childId),
            episodeId: Value(target.id),
            kind: const Value(AttachmentKind.video),
            fileName: Value(fileName),
            byteSize: Value(byteSize),
            durationSeconds: Value(duration.inSeconds),
            takenAt: Value(takenAt.utc),
            takenAtOffset: Value(takenAt.offsetMinutes),
          ),
        );
        await episodes.events.add(
          EpisodeEventsCompanion(
            childId: Value(target.childId),
            episodeId: Value(target.id),
            happenedAt: Value(takenAt.utc),
            happenedAtOffset: Value(takenAt.offsetMinutes),
            type: const Value(EpisodeEventType.video),
            // За кое видео е редът в хода: двете се махат заедно.
            value: Value(id),
          ),
        );
        return id;
      });
    } on Object {
      await store.delete(fileName);
      rethrow;
    } finally {
      store.settle([fileName]);
    }
    await store.discard(recording);
    return id;
  }

  /// Пристъпът, ако е жив, или този, с който е събран.
  Future<Episode> _liveEpisode(String id) async {
    final live = _liveIn(await _joinedFrom(id));
    if (live == null) throw const VideoException(VideoProblem.episodeDeleted);
    return live;
  }

  /// Има ли още пристъп, към който видеото може да се запише. [restorable] са
  /// тези, които последното внасяне може да върне.
  Future<bool> mayStillSave(
    String episodeId, {
    required Duration undoWindow,
    Set<String> restorable = const {},
  }) async => _mayReturn(
    await _joinedFrom(episodeId),
    clock().toUtc(),
    undoWindow,
    restorable,
  );

  /// Празен списък значи, че детето е изтрито завинаги.
  bool _mayReturn(
    List<Episode> joined,
    DateTime now,
    Duration undoWindow,
    Set<String> restorable,
  ) => joined.any(
    (episode) =>
        episode.deletedAt == null ||
        restorable.contains(episode.id) ||
        now.difference(episode.deletedAt!) < undoWindow,
  );

  Episode? _liveIn(List<Episode> joined) =>
      joined.where((episode) => episode.deletedAt == null).firstOrNull;

  /// Пристъпът и след него тези, с които е събиран при внасяне, до първия
  /// жив. Внасянията може да са няколко поред.
  Future<List<Episode>> _joinedFrom(String id) async {
    final joined = <String, Episode>{};
    String? next = id;
    // Чужд архив може да съдържа и кръг.
    while (next != null && !joined.containsKey(next)) {
      final wanted = next;
      final episode = await (db.select(
        db.episodes,
      )..where((t) => t.id.equals(wanted))).getSingleOrNull();
      if (episode == null) break;
      joined[wanted] = episode;
      next = episode.deletedAt == null ? null : episode.joinedIntoId;
    }
    return [...joined.values];
  }

  /// Видеа, записани към вече изтрит пристъп от по-стара версия. Щом
  /// изтриването е окончателно, видеото отива при събрания пристъп или се
  /// трие; иначе остава невидимо и заминава с архива.
  Future<void> _settleStranded(
    DateTime now,
    Duration undoWindow,
    Set<String> restorable,
  ) async {
    final query =
        db.select(db.attachments).join([
          innerJoin(
            db.episodes,
            db.episodes.id.equalsExp(db.attachments.episodeId),
          ),
          innerJoin(
            db.children,
            db.children.id.equalsExp(db.attachments.childId),
          ),
        ])..where(
          db.attachments.deletedAt.isNull() &
              db.episodes.deletedAt.isNotNull() &
              db.children.origin.equalsValue(ChildOrigin.own),
        );
    for (final row in await query.get()) {
      final video = row.readTable(db.attachments);
      final episode = row.readTable(db.episodes);
      if (restorable.contains(episode.id) ||
          now.difference(episode.deletedAt!) < undoWindow) {
        continue;
      }
      final joined = await _joinedFrom(episode.id);
      if (_liveIn(joined) case final target?) {
        await _move(video, target);
      } else if (!_mayReturn(joined, now, undoWindow, restorable)) {
        await remove(video);
      }
    }
  }

  Future<void> _move(Attachment video, Episode target) =>
      db.transaction(() async {
        await attachments.patch(
          video.id,
          AttachmentsCompanion(episodeId: Value(target.id)),
        );
        for (final event in await _eventsOf(video.id)) {
          await episodes.events.patch(
            event.id,
            EpisodeEventsCompanion(episodeId: Value(target.id)),
          );
        }
      });

  Future<List<EpisodeEvent>> _eventsOf(String videoId) => episodes.events
      .live(
        (t) =>
            t.type.equalsValue(EpisodeEventType.video) &
            t.value.equals(videoId),
      )
      .get();

  /// Трие файла само ако никой друг жив запис не сочи към него: името идва и
  /// от чужди архиви. `false`, ако е трябвало да се изтрие, а още е тук.
  Future<bool> deleteFile(String fileName) async {
    final others = await (db.select(
      db.attachments,
    )..where((t) => t.fileName.equals(fileName) & t.deletedAt.isNull())).get();
    if (others.isNotEmpty) return true;
    await store.delete(fileName);
    return !store.has(fileName);
  }

  /// Изтрива видеото веднага и завинаги; остава само отметката за сливането.
  Future<void> remove(Attachment video) async {
    await db.transaction(() async {
      await attachments.remove(video.id);
      for (final event in await _eventsOf(video.id)) {
        await episodes.events.remove(event.id);
      }
    });
    await deleteFile(video.fileName);
  }

  /// Трие файловете, към които вече нищо не сочи: на изтрит пристъп, на
  /// изтрито дете и останалите от прекъсване.
  ///
  /// Файл на изтрит запис се пази, докато е изтрит по-скоро от [undoWindow]
  /// или е сред [restorable], защото изтриването още може да се отмени. Същото
  /// важи за пристъпите от [restorableEpisodes]. С [keepUnlinked] остава и
  /// готово видео, за което в базата няма никакъв запис.
  Future<int> sweep({
    bool keepUnlinked = false,
    Duration undoWindow = Duration.zero,
    Set<String> restorable = const {},
    Set<String> restorableEpisodes = const {},
  }) async {
    // Първо файловете, после базата: видео, записано междувременно, не е в
    // списъка и не може да бъде изтрито.
    final files = await store.settled();
    final now = clock().toUtc();
    await _settleStranded(now, undoWindow, restorableEpisodes);
    final keep = <String>{};
    // При грешка в базата се спира тук и нищо не се трие.
    final rows = await db.select(db.attachments).get();
    if (keepUnlinked) keep.addAll(_unlinkedIn(files, rows));
    for (final row in rows) {
      final deletedAt = row.deletedAt;
      if (deletedAt == null ||
          restorable.contains(row.id) ||
          now.difference(deletedAt) < undoWindow) {
        keep.add(row.fileName);
      }
    }
    return store.keepOnly(keep, files);
  }

  /// Готовите видеа и снимки, за които в базата няма никакъв запис.
  Future<List<String>> unlinked() async =>
      _unlinkedIn(await store.settled(), await db.select(db.attachments).get());

  static List<String> _unlinkedIn(List<File> files, List<Attachment> rows) {
    final known = {for (final row in rows) row.fileName};
    return [
      for (final file in files)
        if (p.basename(file.path) case final name
            when isVideoFileName(name) && !known.contains(name))
          name,
    ];
  }

  /// Трие завинаги тези от [fileNames], които още са без запис.
  Future<void> deleteUnlinked(Iterable<String> fileNames) async {
    final still = {...await unlinked()};
    for (final name in fileNames) {
      if (still.contains(name)) await store.delete(name);
    }
  }

  /// Базата е празна: няма нито едно дете или пациент.
  Future<bool> isDiaryEmpty() async =>
      (await (db.select(db.children)..limit(1)).get()).isEmpty;
}
