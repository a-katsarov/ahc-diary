// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'backup_support.dart';

const _file = '01900000-0000-7000-8000-000000000001.vid';

/// Видео, изтрито от единия родител: другият решава за своя файл.
void main() {
  late Phone mum, dad;
  late AttachmentsRepository mumVideos, dadVideos;
  late String child, episode, video;
  late Set<String> files;
  final start = DateTime.utc(2026, 12, 18, 15);

  BackupService service() => BackupService(
    db: dad.db,
    settings: dad.settings,
    deviceId: dad.deviceId,
    clock: Phone.tick,
    undo: dad.undo,
    run: runHere,
    cost: cheapCost,
    hasVideo: files.contains,
  );

  setUp(() async {
    mum = Phone('мама');
    dad = Phone('татко');
    files = {_file};
    mumVideos = AttachmentsRepository(mum.db, mum.stamp);
    dadVideos = AttachmentsRepository(dad.db, dad.stamp);
    child = await mum.addChild();
    episode = await mum.addEpisode(child, start);
    video = await mumVideos.add(
      AttachmentsCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        kind: const Value(AttachmentKind.video),
        fileName: const Value(_file),
        byteSize: const Value(5),
        takenAt: Value(start),
        takenAtOffset: const Value(120),
      ),
    );
    await mum.episodes.events.add(
      EpisodeEventsCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        happenedAt: Value(start),
        happenedAtOffset: const Value(120),
        type: const Value(EpisodeEventType.video),
        value: Value(video),
      ),
    );
    await dad.import(await mum.export());
  });

  /// Както го трие приложението: видеото и редът в хода.
  Future<void> mumDeletes() async {
    await mumVideos.remove(video);
    for (final event in await mum.episodes.events.forChild(child)) {
      await mum.episodes.events.remove(event.id);
    }
  }

  Future<ImportPreview> look([
    MergeAnswers answers = const MergeAnswers(),
  ]) async => service().preview(await dad.open(await mum.export()), answers);

  test('пита се отделно и по подразбиране остава, с реда в хода', () async {
    await mumDeletes();
    final preview = await look();
    final question = preview.result.conflicts.single;
    expect(question.key, (table: 'attachments', id: video));
    expect(question.kind, ConflictKind.deleted);
    expect(question.chosen, MergeSide.mine);
    expect(preview.result.deletedVideos, 0);
    await service().apply(preview);
    expect(await dadVideos.forChild(child), hasLength(1));
    expect(await dad.episodes.events.forChild(child), hasLength(1));
    // Решението е взето: същият файл не пита пак.
    expect((await look()).result.conflicts, isEmpty);
  });

  test('изборът „изтрий“ се брои и важи и за реда в хода', () async {
    await mumDeletes();
    final preview = await look(
      MergeAnswers(
        conflicts: {(table: 'attachments', id: video): MergeSide.theirs},
      ),
    );
    expect(preview.result.deletedVideos, 1);
    await service().apply(preview);
    expect(await dadVideos.forChild(child), isEmpty);
    expect(await dad.episodes.events.forChild(child), isEmpty);
  });

  test('без файла тук няма какво да се губи и не се пита', () async {
    files.clear();
    await mumDeletes();
    final result = (await look()).result;
    expect(result.conflicts, isEmpty);
    expect(result.deletedVideos, 0);
  });

  test('преместен при друго дете пристъп не пита за видеото си', () async {
    final second = await mum.addChild('Второ');
    final moved = await mum.addEpisode(second, start);
    await mumVideos.add(
      AttachmentsCompanion(
        childId: Value(second),
        episodeId: Value(moved),
        kind: const Value(AttachmentKind.video),
        fileName: const Value(_file),
        byteSize: const Value(5),
        takenAt: Value(start),
        takenAtOffset: const Value(120),
      ),
    );
    await mum.episodes.remove(episode);
    final preview = await look(MergeAnswers(children: {second: null}));
    expect(preview.result.conflicts, isEmpty);
    expect(preview.result.duplicates, isEmpty);
    expect(preview.result.deletedVideos, 0);
    await service().apply(preview);
    expect(await dad.episodes.forChild(child), isEmpty);
    expect(await dadVideos.forChild(second), hasLength(1));
  });

  test('изтрит пристъп с видео тук също се пита', () async {
    await mum.episodes.remove(episode);
    final preview = await look();
    final question = preview.result.conflicts.single;
    expect(question.key, (table: 'episodes', id: episode));
    expect(question.chosen, MergeSide.mine);
    final other = await look(
      MergeAnswers(
        conflicts: {(table: 'episodes', id: episode): MergeSide.theirs},
      ),
    );
    expect(other.result.deletedVideos, 1);

    await service().apply(preview);
    expect(await dad.episodes.forChild(child), hasLength(1));
    expect(await dadVideos.forChild(child), hasLength(1));
  });

  test('видео, изтрито преди пристъпа, остава със запазения пристъп', () async {
    await mumDeletes();
    await mum.episodes.remove(episode);
    final preview = await look();
    expect(preview.result.conflicts.single.key.table, 'episodes');
    expect(preview.result.deletedVideos, 0);
    await service().apply(preview);
    expect(await dad.episodes.forChild(child), hasLength(1));
    expect(await dadVideos.forChild(child), hasLength(1));
    expect(await dad.episodes.events.forChild(child), hasLength(1));
  });

  group('слят пристъп с видео не се връща като празен дубликат', () {
    test('видеото е към отпадналия пристъп', () async {
      // Записаният от татко е по-нов и отпада; видеото е към него.
      await mum.addEpisode(child, start.add(const Duration(days: 1)));
      final other = await dad.addEpisode(
        child,
        start.add(const Duration(days: 1)),
      );
      await dadVideos.add(
        AttachmentsCompanion(
          childId: Value(child),
          episodeId: Value(other),
          kind: const Value(AttachmentKind.video),
          fileName: const Value('01900000-0000-7000-8000-000000000002.vid'),
          byteSize: const Value(5),
          takenAt: Value(start),
          takenAtOffset: const Value(120),
        ),
      );
      files.add('01900000-0000-7000-8000-000000000002.vid');
      final file = await mum.open(await dad.export());
      final asked = (await mum.service.preview(file)).result.duplicates.single;
      await mum.service.apply(
        await mum.service.preview(
          file,
          MergeAnswers(sameEpisode: {asked: true}),
        ),
      );
      final result = (await look()).result;
      expect(result.conflicts, isEmpty);
      expect(result.deletedVideos, 0);
      await service().apply(await look());
      final live = await dad.episodes.forChild(child);
      expect(live, hasLength(2));
      for (final v in await dadVideos.forChild(child)) {
        expect(live.map((e) => e.id), contains(v.episodeId));
      }
      expect(await dadVideos.forChild(child), hasLength(2));
      expect(live.map((e) => e.id), isNot(contains(other)));
    });

    test('слял съм аз: старият архив не връща отпадналия', () async {
      final evening = start.add(const Duration(days: 1));
      await dad.addEpisode(child, evening);
      await mum.addEpisode(child, evening);
      final before = await mum.export();
      final file = await dad.open(before);
      final asked = (await service().preview(file)).result.duplicates.single;
      await service().apply(
        await service().preview(file, MergeAnswers(sameEpisode: {asked: true})),
      );
      final again = await service().preview(await dad.open(before));
      expect(again.result.conflicts, isEmpty);
      await service().apply(again);
      expect(await dad.episodes.forChild(child), hasLength(2));
      expect(await dadVideos.forChild(child), hasLength(1));
    });
  });

  test('моето изтриване не се връща от стария архив', () async {
    await dadVideos.remove(video);
    final result = (await look()).result;
    expect(result.conflicts, isEmpty);
    expect(result.isEmpty, isTrue);
  });
}
