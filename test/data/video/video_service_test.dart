// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/data/video/video_failure.dart';
import 'package:ahc_diary/data/video/video_service.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'video_support.dart';

void main() {
  late VideoPhone phone;
  late AppDatabase db;
  late ChildrenRepository children;
  late EpisodesRepository episodes;
  late AttachmentsRepository attachments;
  late VideoService videos;
  late String childId;
  late Episode episode;
  var now = DateTime.utc(2026, 12, 22, 12);

  Future<String> addChild() => children.add(
    ChildrenCompanion(
      name: const Value('child-1'),
      birthDate: Value(Day(2019, 5, 4)),
      avatarColor: const Value(0),
    ),
  );

  Future<Episode> addEpisode(String childId) async => (await episodes.byId(
    await episodes.add(
      EpisodesCompanion(
        childId: Value(childId),
        startedAt: Value(now),
        startedAtOffset: const Value(120),
        startPrecision: const Value(StartPrecision.seen),
        type: const Value(EpisodeType.plegia),
      ),
    ),
  ))!;

  setUp(() async {
    now = DateTime.utc(2026, 12, 22, 12);
    phone = VideoPhone();
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final stamp = RecordStamp(deviceId: 'device', clock: () => now);
    children = ChildrenRepository(db, stamp);
    episodes = EpisodesRepository(db, stamp);
    attachments = AttachmentsRepository(db, stamp);
    videos = VideoService(
      db: db,
      episodes: episodes,
      attachments: attachments,
      store: phone.store,
      clock: () => now,
    );
    childId = await addChild();
    episode = await addEpisode(childId);
  });

  Future<Attachment> film(Episode episode) async {
    await videos.add(
      episode,
      phone.recording(),
      takenAt: Moment(now, 120),
      duration: const Duration(seconds: 65),
    );
    return (await attachments.forChild(episode.childId)).last;
  }

  test('видеото влиза в пристъпа и в хода му, а часовникът тече', () async {
    final video = await film(episode);
    expect(video.episodeId, episode.id);
    expect(video.kind, AttachmentKind.video);
    expect(video.durationSeconds, 65);
    expect(video.byteSize, 200000);
    expect(video.taken, Moment(now, 120));
    expect(phone.store.has(video.fileName), isTrue);
    expect(phone.plain, isEmpty);
    final event = (await episodes.events.forChild(childId)).single;
    expect(event.type, EpisodeEventType.video);
    expect(event.value, video.id);
    expect((await episodes.byId(episode.id))!.isOpen, isTrue);
  });

  test('без ред в базата не остава и файл', () async {
    // Пациентът е само за четене: базата отказва.
    await db.customStatement("UPDATE children SET origin = 'patient'");
    await expectLater(
      videos.add(
        episode,
        phone.recording(),
        takenAt: Moment(now, 120),
        duration: Duration.zero,
      ),
      throwsA(isA<ReadOnlyChildException>()),
    );
    expect(phone.names(phone.videos), isEmpty);
    // Заснетото остава за нов опит.
    expect(phone.plain, ['REC1.mp4']);
    expect(await attachments.allWithDeleted(), isEmpty);
  });

  test('изтритото видео изчезва веднага, заедно с реда в хода', () async {
    final first = await film(episode);
    final second = await film(episode);
    await videos.remove(first);
    expect(phone.names(phone.videos), {second.fileName});
    expect((await attachments.forChild(childId)).single.id, second.id);
    expect((await episodes.events.forChild(childId)).single.value, second.id);
  });

  test('изтрит пристъп: файлът чака „Отмени“ и после си отива', () async {
    final video = await film(episode);
    await episodes.remove(episode.id);
    now = now.add(const Duration(hours: 1));
    await videos.sweep(undoWindow: const Duration(days: 1));
    expect(phone.store.has(video.fileName), isTrue);

    await episodes.restore(episode.id);
    await videos.sweep();
    expect(phone.store.has(video.fileName), isTrue);
    expect(await attachments.forChild(childId), hasLength(1));

    await episodes.remove(episode.id);
    await videos.sweep(restorable: {video.id});
    expect(phone.store.has(video.fileName), isTrue);
    await videos.sweep();
    expect(phone.names(phone.videos), isEmpty);
  });

  test('изтрито дете: неговите файлове си отиват, другите остават', () async {
    await film(episode);
    final other = await film(await addEpisode(await addChild()));
    await children.deleteForever(childId);
    expect(await videos.sweep(), 1);
    expect(phone.names(phone.videos), {other.fileName});
  });

  group('видео към изтрит пристъп', () {
    Future<void> late(Episode episode) => videos.add(
      episode,
      phone.recording(),
      takenAt: Moment(now, 120),
      duration: const Duration(seconds: 5),
    );

    test('не се записва, оригиналът чака; след „Отмени“ става', () async {
      await episodes.remove(episode.id);
      await expectLater(
        late(episode),
        failsWithVideo(VideoProblem.episodeDeleted),
      );
      expect(await attachments.allWithDeleted(), isEmpty);
      expect(phone.names(phone.videos), isEmpty);
      expect(phone.plain, ['REC1.mp4']);
      await episodes.restore(episode.id);
      await late(episode);
      expect(await attachments.forChild(childId), hasLength(1));
      expect(phone.plain, isEmpty);
    });

    /// Пристъпът [gone] е станал част от [kept], както при внасяне.
    Future<void> join(Episode gone, Episode kept) async {
      now = now.add(const Duration(minutes: 5));
      await episodes.patch(
        kept.id,
        const EpisodesCompanion(note: Value('събран')),
      );
      await episodes.patch(
        gone.id,
        EpisodesCompanion(joinedIntoId: Value(kept.id)),
      );
      await episodes.remove(gone.id);
    }

    Future<void> expectSavedTo(Episode kept) async {
      await late(episode);
      final video = (await attachments.forChild(childId)).single;
      expect(video.episodeId, kept.id);
      final event = (await episodes.events.forChild(childId)).single;
      expect(event.type, EpisodeEventType.video);
      expect(event.episodeId, kept.id);
    }

    test('слят без нищо към него, а другият е редактиран после', () async {
      final kept = await addEpisode(childId);
      await join(episode, kept);
      now = now.add(const Duration(hours: 3));
      await episodes.patch(
        kept.id,
        const EpisodesCompanion(note: Value('допълнен')),
      );
      await expectSavedTo(kept);
    });

    test('слят, а друг близък е променен в същия миг', () async {
      final kept = await addEpisode(childId);
      final near = await addEpisode(childId);
      await join(episode, kept);
      await episodes.patch(
        near.id,
        const EpisodesCompanion(note: Value('и той')),
      );
      await expectSavedTo(kept);
    });

    test('близък пристъп без сливане не взима видеото', () async {
      final near = await addEpisode(childId);
      now = now.add(const Duration(minutes: 5));
      await episodes.patch(
        near.id,
        const EpisodesCompanion(note: Value('друг')),
      );
      await episodes.remove(episode.id);
      await expectLater(
        late(episode),
        failsWithVideo(VideoProblem.episodeDeleted),
      );
    });

    test('няколко поредни сливания: отива при последния', () async {
      final second = await addEpisode(childId);
      final third = await addEpisode(childId);
      await join(episode, second);
      now = now.add(const Duration(days: 2));
      await join(second, third);
      now = now.add(const Duration(days: 2));
      const window = Duration(days: 1);
      expect(await videos.mayStillSave(episode.id, undoWindow: window), isTrue);
      await expectSavedTo(third);
    });

    test('слят, а другият е изтрит: чака, докато той се връща', () async {
      final kept = await addEpisode(childId);
      await join(episode, kept);
      now = now.add(const Duration(days: 2));
      await episodes.remove(kept.id);
      const window = Duration(days: 1);
      await expectLater(
        late(episode),
        failsWithVideo(VideoProblem.episodeDeleted),
      );
      expect(await videos.mayStillSave(episode.id, undoWindow: window), isTrue);
      now = now.add(const Duration(days: 2));
      expect(
        await videos.mayStillSave(episode.id, undoWindow: window),
        isFalse,
      );
      expect(
        await videos.mayStillSave(
          episode.id,
          undoWindow: window,
          restorable: {kept.id},
        ),
        isTrue,
      );
    });

    /// Както го е оставяла предишната версия: жив ред към изтрит пристъп.
    Future<Attachment> stranded() async {
      final video = await film(episode);
      await episodes.remove(episode.id);
      await db.customStatement('UPDATE attachments SET deleted_at = NULL');
      await db.customStatement('UPDATE episode_events SET deleted_at = NULL');
      return video;
    }

    test('останалото се чисти чак когато изтриването е окончателно', () async {
      final video = await stranded();
      await videos.sweep(undoWindow: const Duration(days: 1));
      await videos.sweep(restorableEpisodes: {episode.id});
      expect(phone.store.has(video.fileName), isTrue);
      expect(await attachments.forChild(childId), hasLength(1));
      await videos.sweep();
      expect(phone.names(phone.videos), isEmpty);
      expect(await attachments.forChild(childId), isEmpty);
      expect(await episodes.events.forChild(childId), isEmpty);
    });

    test('останалото към слят пристъп се премества, а не се трие', () async {
      final video = await film(episode);
      final kept = await addEpisode(childId);
      await join(episode, kept);
      await db.customStatement('UPDATE attachments SET deleted_at = NULL');
      await videos.sweep();
      expect(phone.store.has(video.fileName), isTrue);
      expect((await attachments.forChild(childId)).single.episodeId, kept.id);
    });

    test('живите видеа и пациентите не се пипат', () async {
      final video = await stranded();
      await db.customStatement("UPDATE children SET origin = 'patient'");
      final other = await film(await addEpisode(await addChild()));
      await videos.sweep();
      expect(phone.names(phone.videos), {video.fileName, other.fileName});
    });
  });

  test('почистването при грешка в базата не трие нищо', () async {
    final video = await film(episode);
    await db.customStatement('PRAGMA foreign_keys = OFF');
    await db.customStatement('DROP TABLE attachments');
    await expectLater(videos.sweep(), throwsA(anything));
    expect(phone.store.has(video.fileName), isTrue);
  });

  test('име, което е и на друг запис, не се трие', () async {
    final video = await film(episode);
    final other = await addEpisode(await addChild());
    await attachments.add(
      AttachmentsCompanion(
        childId: Value(other.childId),
        episodeId: Value(other.id),
        kind: const Value(AttachmentKind.video),
        fileName: Value(video.fileName),
        byteSize: const Value(1),
        takenAt: Value(now),
        takenAtOffset: const Value(120),
      ),
    );
    await videos.remove(video);
    expect(phone.store.has(video.fileName), isTrue);
    await videos.remove((await attachments.forChild(other.childId)).single);
    expect(phone.store.has(video.fileName), isFalse);
  });

  test('видео на пациент не може да се изтрие отделно', () async {
    final video = await film(episode);
    await db.customStatement("UPDATE children SET origin = 'patient'");
    await expectLater(
      videos.remove(video),
      throwsA(isA<ReadOnlyChildException>()),
    );
    expect(phone.store.has(video.fileName), isTrue);
  });

  test('липсващ файл не пречи на пристъпа', () async {
    final video = await film(episode);
    File('${phone.videos.path}/${video.fileName}').deleteSync();
    await expectLater(
      phone.store.openCopy(video.fileName),
      failsWithVideo(VideoProblem.missing),
    );
    expect(await episodes.byId(episode.id), isNotNull);
    await videos.remove(video);
    expect(await attachments.forChild(childId), isEmpty);
  });
}
