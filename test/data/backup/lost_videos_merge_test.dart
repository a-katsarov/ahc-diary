// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'backup_support.dart';

const _file = '01890000-0000-7000-8000-000000000001.vid';

/// Базата на татко е изгубена, файлът на видеото е цял, а в архива на мама
/// видеото или пристъпът му е изтрит.
void main() {
  late Phone mum, dad;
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
    child = await mum.addChild();
    episode = await mum.addEpisode(child, start, note: 'бележка');
    video = await mum.attachments.add(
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
    await mum.addAid(child, episode, start);
  });

  Future<void> deleteVideo() async {
    await mum.attachments.remove(video);
    for (final event in await mum.episodes.events.forChild(child)) {
      await mum.episodes.events.remove(event.id);
    }
  }

  Future<ImportPreview> look([
    MergeAnswers answers = const MergeAnswers(),
  ]) async => service().preview(await dad.open(await mum.export()), answers);

  test('изтрито видео: пита се и по подразбиране остава', () async {
    await deleteVideo();
    final preview = await look();
    final question = preview.result.conflicts.single;
    expect(question.key, (table: 'attachments', id: video));
    expect(question.kind, ConflictKind.deleted);
    expect(question.chosen, MergeSide.mine);
    await service().apply(preview);
    expect((await dad.attachments.forChild(child)).single.fileName, _file);
    expect(await dad.episodes.events.forChild(child), hasLength(1));
    expect((await dad.episodes.forChild(child)).single.note, 'бележка');
    // Решението е взето: същият файл не пита пак.
    expect((await look()).result.conflicts, isEmpty);
    // Отмяната маха и приетите за тукашни редове.
    await service().undoLast((await dad.undo.read())!);
    expect(await dad.attachments.allWithDeleted(), isEmpty);
    expect(await dad.episodes.allWithDeleted(), isEmpty);
  });

  test('изборът „изтрий“ важи и за реда в хода', () async {
    await deleteVideo();
    await service().apply(
      await look(
        MergeAnswers(
          conflicts: {(table: 'attachments', id: video): MergeSide.theirs},
        ),
      ),
    );
    expect(await dad.attachments.forChild(child), isEmpty);
    expect(await dad.attachments.allWithDeleted(), hasLength(1));
    expect(await dad.episodes.events.forChild(child), isEmpty);
    expect(await dad.episodes.forChild(child), hasLength(1));
  });

  for (final live in [false, true]) {
    test('изтрит пристъп с ${live ? 'живо' : 'изтрито заедно с него'} видео: '
        'пита се за пристъпа и остава цял', () async {
      if (live) {
        // Архив, в който е изтрит само пристъпът.
        await mum.db.customStatement(
          'UPDATE episodes SET deleted_at = 5, revision = revision + 1',
        );
      } else {
        await mum.episodes.remove(episode);
      }
      final preview = await look();
      final question = preview.result.conflicts.single;
      expect(question.key, (table: 'episodes', id: episode));
      expect(question.chosen, MergeSide.mine);
      await service().apply(preview);
      expect((await dad.episodes.forChild(child)).single.note, 'бележка');
      expect((await dad.attachments.forChild(child)).single.episodeId, episode);
      expect(await dad.episodes.events.forChild(child), hasLength(1));
      expect(await dad.episodes.aid.forChild(child), hasLength(1));
      expect((await look()).result.conflicts, isEmpty);
    });
  }

  test('и при цяла база живо видео към изтрит пристъп се пита', () async {
    await dad.import(await mum.export());
    await mum.db.customStatement(
      'UPDATE episodes SET deleted_at = 5, revision = revision + 1',
    );
    final question = (await look()).result.conflicts.single;
    expect(question.key, (table: 'episodes', id: episode));
    expect(question.chosen, MergeSide.mine);
  });

  test('изтрит пристъп по избор си отива с видеото', () async {
    await mum.episodes.remove(episode);
    await service().apply(
      await look(
        MergeAnswers(
          conflicts: {(table: 'episodes', id: episode): MergeSide.theirs},
        ),
      ),
    );
    expect(await dad.episodes.forChild(child), isEmpty);
    expect(await dad.attachments.forChild(child), isEmpty);
    expect(await dad.attachments.allWithDeleted(), hasLength(1));
  });

  test('без файла тук няма въпрос и изтритото си е изтрито', () async {
    files.clear();
    await mum.episodes.remove(episode);
    final preview = await look();
    expect(preview.result.conflicts, isEmpty);
    await service().apply(preview);
    expect(await dad.episodes.forChild(child), isEmpty);
    expect(await dad.attachments.forChild(child), isEmpty);
  });

  test('видео, което е живо другаде в архива, не се пита', () async {
    final second = await mum.addChild('Второ');
    final moved = await mum.addEpisode(second, start);
    await mum.attachments.add(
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
    final preview = await look();
    expect(preview.result.conflicts, isEmpty);
    await service().apply(preview);
    expect(await dad.episodes.forChild(child), isEmpty);
    expect(await dad.attachments.forChild(second), hasLength(1));
  });
}
