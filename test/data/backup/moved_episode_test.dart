// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:ahc_diary/data/backup/diary_rows.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_records.dart';
import 'package:ahc_diary/features/episode/move_episode.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import 'backup_support.dart';

/// Пристъп, записан при грешното дете: съдържанието му е на другото.
void main() {
  late Phone mum, dad;
  late String first, second, episode;
  final start = DateTime.utc(2026, 12, 18, 15, 7);
  const words = [
    'тайна',
    'поправена',
    'събитие',
    'помощта',
    'гледка',
    'abbaabbaabba',
  ];

  MoveEpisode moverOf(Phone phone) =>
      MoveEpisode(phone.db, phone.episodes, phone.stamp);

  Future<String> move(Phone phone, String id, String childId) async =>
      moverOf(phone).move(
        EpisodeRecord(
          episode: (await phone.episodes.byId(id))!,
          parts: const {},
          events: const [],
          aid: const [],
          plan: const [],
          changes: const [],
        ),
        childId,
      );

  Future<String> undo(Phone phone, String moved, Set<(String, int)> before) =>
      moverOf(phone).undo(
        moved: moved,
        originalId: episode,
        originalChild: first,
        before: before,
      );

  /// Всичко, което се пази за [child].
  String textOf(DiaryRows rows, String child) => jsonEncode([
    for (final table in rows.values)
      for (final row in table.values)
        if (row.childId == child) row,
  ]);

  void expectNoWords(String text) {
    for (final word in [...words, '${start.millisecondsSinceEpoch}']) {
      expect(text, isNot(contains(word)));
    }
  }

  /// [copied]: новият запис започва без историята на стария.
  void expectAllWords(String text, {bool copied = false}) {
    for (final word in words.skip(copied ? 1 : 0)) {
      expect(text, contains(word));
    }
  }

  setUp(() async {
    mum = Phone('мама');
    dad = Phone('татко');
    first = await mum.addChild();
    second = await mum.addChild('Второ');
    episode = await mum.addEpisode(first, start, note: 'тайна бележка');
    await mum.episodes.patch(
      episode,
      const EpisodesCompanion(note: Value('поправена бележка')),
    );
    await mum.episodes.events.add(
      EpisodeEventsCompanion(
        childId: Value(first),
        episodeId: Value(episode),
        happenedAt: Value(start),
        happenedAtOffset: const Value(120),
        type: const Value(EpisodeEventType.oxygenNotGiven),
        value: const Value('събитие'),
      ),
    );
    await mum.episodes.parts.setForEpisode(
      (await mum.episodes.byId(episode))!,
      {BodyPart.leftArm},
    );
    final aid = await mum.addAid(first, episode, start);
    await mum.episodes.aid.patch(
      aid,
      const AidGivenTableCompanion(freeText: Value('помощта')),
    );
    await mum.observations.add(
      ObservationsCompanion(
        childId: Value(first),
        episodeId: Value(episode),
        day: Value(Day(2026, 12, 18)),
        kind: const Value(ObservationKind.symptom),
        description: const Value('гледка'),
      ),
    );
    await mum.attachments.add(
      AttachmentsCompanion(
        childId: Value(first),
        episodeId: Value(episode),
        kind: const Value(AttachmentKind.photo),
        fileName: const Value('01890000-0000-7000-8000-abbaabbaabba.jpg'),
        byteSize: const Value(5),
        takenAt: Value(start),
        takenAtOffset: const Value(120),
      ),
    );
    expectAllWords(textOf(await mum.rows(), first));
  });

  test('архив на първото дете не носи нито дума от преместения', () async {
    final moved = await move(mum, episode, second);
    for (final children in [
      {first},
      {first, second},
      null,
    ]) {
      final file = await mum.open(await mum.export(childIds: children));
      expectNoWords(textOf(file.rows, first));
      final row = file.rows[episodesTable]![episode]!;
      expect(row.isDeleted, isTrue);
      expect(row['moved_to_id'], moved);
      if (children?.length != 1) {
        expectAllWords(textOf(file.rows, second), copied: true);
      }
    }
    // И при лекаря.
    final doctor = Phone('лекар');
    final preview = await doctor.service.previewPatient(
      await doctor.open(await mum.export(childIds: {first})),
    );
    await doctor.service.applyPatient(preview, consentAt: Phone.now);
    expectNoWords(
      jsonEncode([for (final t in (await doctor.rows()).values) t]),
    );
  });

  test('изтриването на второто дете изчиства стария ред и историята', () async {
    await move(mum, episode, second);
    expectAllWords(textOf(await mum.rows(), first));
    await mum.children.deleteForever(second);
    final rows = await mum.rows();
    expectNoWords(textOf(rows, first));
    expect(rows[episodesTable]!.keys, [episode]);
    final file = await mum.open(await mum.export());
    expectNoWords(textOf(file.rows, first));
  });

  test('през три деца: старите редове водят до последното', () async {
    final third = await mum.addChild('Трето');
    final atSecond = await move(mum, episode, second);
    await move(mum, atSecond, third);
    await mum.children.deleteForever(third);
    expectNoWords(textOf(await mum.rows(), first));
    expectNoWords(textOf(await mum.rows(), second));
  });

  test(
    'на другия телефон остава само отметка, „Отмени“ връща всичко',
    () async {
      await dad.import(await mum.export());
      expectAllWords(textOf(await dad.rows(), first));
      final moved = await move(mum, episode, second);
      final before = await moverOf(mum).trace(moved);
      expect((await dad.import(await mum.export())).conflicts, isEmpty);
      expectNoWords(textOf(await dad.rows(), first));
      expectAllWords(textOf(await dad.rows(), second), copied: true);
      // Обратният архив не пипа нищо при мама и отмяната остава възможна.
      expect((await mum.look(await dad.export())).isEmpty, isTrue);
      expect((await dad.look(await mum.export())).isEmpty, isTrue);
      await mum.import(await dad.export());
      expect(await undo(mum, moved, before), episode);
      expectAllWords(textOf(await mum.rows(), first));
      final file = await mum.open(await mum.export());
      expectNoWords(textOf(file.rows, second));

      expect((await dad.import(await mum.export())).conflicts, isEmpty);
      expectAllWords(textOf(await dad.rows(), first));
      expectNoWords(textOf(await dad.rows(), second));
      expect((await dad.episodes.forChild(first)).single.id, episode);
      expect((await dad.observations.forChild(first)), hasLength(1));
      expect((await mum.look(await dad.export())).isEmpty, isTrue);
    },
  );

  test('стар архив не връща изчистената история', () async {
    final old = await mum.export();
    await dad.import(old);
    await move(mum, episode, second);
    await dad.import(await mum.export());
    await dad.import(old);
    expectNoWords(textOf(await dad.rows(), first));
    await dad.children.deleteForever(second);
    await dad.import(old);
    expectNoWords(textOf(await dad.rows(), first));
  });

  test('отговорено и на двата телефона: пита се веднъж', () async {
    await dad.import(await mum.export());
    await move(mum, episode, second);
    await dad.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(Severity.severe)),
    );
    final key = (table: episodesTable, id: episode);
    for (final side in MergeSide.values) {
      final file = await mum.export();
      final seen = await dad.look(file);
      expect(seen.conflicts.single.key, key);
      if (side == MergeSide.mine) continue;
      // Татко приема местенето.
      await dad.import(file, MergeAnswers(conflicts: {key: side}));
    }
    expectNoWords(textOf(await dad.rows(), first));
    expect(textOf(await dad.rows(), first), isNot(contains('severe')));
    final back = await mum.look(await dad.export());
    expect(back.conflicts, isEmpty);
    await mum.import(await dad.export());
    await dad.import(await mum.export());
    expect((await mum.look(await dad.export())).isEmpty, isTrue);
    expect((await dad.look(await mum.export())).isEmpty, isTrue);
  });

  test('татко пази своята поправка: пристъпът остава и при него', () async {
    await dad.import(await mum.export());
    await move(mum, episode, second);
    await dad.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(Severity.severe)),
    );
    await dad.import(await mum.export(), const MergeAnswers(conflicts: {}));
    final kept = (await dad.episodes.forChild(first)).single;
    expect((kept.note, kept.severity), ('поправена бележка', Severity.severe));
    expect(
      (await dad.observations.forChild(first)).single.description,
      'гледка',
    );
    await mum.import(await dad.export());
    await dad.import(await mum.export());
    expect((await dad.look(await mum.export())).conflicts, isEmpty);
    expect((await mum.look(await dad.export())).conflicts, isEmpty);
  });

  test('„Отмени“ след изтрито второ дете отказва', () async {
    final moved = await move(mum, episode, second);
    final before = await moverOf(mum).trace(moved);
    await mum.children.deleteForever(second);
    await expectLater(
      undo(mum, moved, before),
      throwsA(isA<RecordNotFoundException>()),
    );
    expect(await mum.episodes.forChild(first), isEmpty);
  });

  test('събран с преместения също се изчиства', () async {
    final other = await mum.addEpisode(first, start, note: 'тайна втора');
    await mum.episodes.patch(
      other,
      EpisodesCompanion(joinedIntoId: Value(episode)),
    );
    await mum.episodes.remove(other);
    await move(mum, episode, second);
    expectNoWords(textOf((await mum.open(await mum.export())).rows, first));
    await mum.children.deleteForever(second);
    expectNoWords(textOf(await mum.rows(), first));
  });

  test('изтрит просто така пристъп остава цял за сливането', () async {
    await mum.episodes.remove(episode);
    final file = await mum.open(await mum.export());
    expectAllWords(textOf(file.rows, first));
  });

  test('преброява се кога архивът е без новия запис', () async {
    await move(mum, episode, second);
    expect(await countMovedAway(mum.db, {first}), 1);
    expect(await countMovedAway(mum.db, {first, second}), 0);
    expect(await countMovedAway(mum.db, {second}), 0);
  });

  test('внасянето веднага оставя белег за воден дневник', () async {
    expect(dad.settings.get<bool>('app.hasDiary'), isNull);
    await dad.import(await mum.export());
    expect(dad.settings.get<bool>('app.hasDiary'), isTrue);
  });
}
