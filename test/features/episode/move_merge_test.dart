// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/backup/backup_service.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/features/episode/episode_records.dart';
import 'package:ahc_diary/features/episode/move_episode.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../data/backup/backup_support.dart';

const _file = '01890000-0000-7000-8000-000000000001.vid';

/// Преместен пристъп с видео, пренесен до другия родител с архив.
void main() {
  late Phone mum, dad;
  late String first, second, episode;
  final start = DateTime.utc(2026, 12, 18, 15);

  BackupService serviceOf(Phone phone) => BackupService(
    db: phone.db,
    settings: phone.settings,
    deviceId: phone.deviceId,
    clock: Phone.tick,
    undo: phone.undo,
    run: runHere,
    cost: cheapCost,
    hasVideo: (name) => name == _file,
  );

  /// Внася и връща броя на въпросите към родителя.
  Future<int> carry(Phone from, Phone to) async {
    final service = serviceOf(to);
    final preview = await service.preview(await to.open(await from.export()));
    await service.apply(preview);
    return preview.result.conflicts.length;
  }

  Future<void> move(Phone phone, String id, String childId) async {
    final current = (await phone.episodes.byId(id))!;
    await MoveEpisode(phone.db, phone.episodes, phone.stamp).move(
      EpisodeRecord(
        episode: current,
        parts: const {},
        events: const [],
        aid: const [],
        plan: const [],
        changes: const [],
      ),
      childId,
    );
  }

  Future<void> expectMoved(Phone phone) async {
    expect(await phone.episodes.forChild(first), isEmpty);
    expect(await phone.attachments.forChild(first), isEmpty);
    final Episode moved = (await phone.episodes.forChild(second)).single;
    final video = (await phone.attachments.forChild(second)).single;
    expect(video.fileName, _file);
    expect(video.episodeId, moved.id);
    expect(await phone.episodes.aid.forChild(first), isEmpty);
    final given = (await phone.episodes.aid.forChild(second)).single;
    expect(given.episodeId, moved.id);
    expect(given.planItemId, isNull);
    expect(
      (given.productName, given.doseAmount, given.actualAmount),
      ('Примерен продукт', '2', '2 ml'),
    );
    final event = (await phone.episodes.events.forChild(second)).single;
    expect(event.value, video.id);
  }

  setUp(() async {
    mum = Phone('мама');
    dad = Phone('татко');
    first = await mum.addChild();
    second = await mum.addChild('Второ');
    episode = await mum.addEpisode(first, start);
    final video = await mum.attachments.add(
      AttachmentsCompanion(
        childId: Value(first),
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
        childId: Value(first),
        episodeId: Value(episode),
        happenedAt: Value(start),
        happenedAtOffset: const Value(120),
        type: const Value(EpisodeEventType.video),
        value: Value(video),
      ),
    );
    final item = await mum.addPlanItem(first);
    await mum.plan.patch(item, const PlanItemsCompanion(amount: Value('2')));
    await mum.episodes.aid.add(
      AidGivenTableCompanion(
        childId: Value(first),
        episodeId: Value(episode),
        planItemId: Value(item),
        actualAmount: const Value('2 ml'),
        givenAt: Value(start),
        givenAtOffset: const Value(120),
      ),
    );
    await carry(mum, dad);
  });

  test('преместеното при мама стига до татко без въпрос', () async {
    await move(mum, episode, second);
    expect(await carry(mum, dad), 0);
    await expectMoved(dad);
    // И обратно: старият запис на татко не връща пристъпа.
    expect(await carry(dad, mum), 0);
    await expectMoved(mum);
  });

  test('архив отпреди местенето не връща стария пристъп', () async {
    await move(mum, episode, second);
    expect(await carry(dad, mum), 0);
    await expectMoved(mum);
  });

  test(
    'местене на средна част: останалите са вързани, отмяната връща',
    () async {
      Future<String> after(String previous, int hours) async {
        final id = await mum.addEpisode(
          first,
          start.add(Duration(hours: hours)),
        );
        await mum.episodes.patch(
          id,
          EpisodesCompanion(continuesEpisodeId: Value(previous)),
        );
        return id;
      }

      final middle = await after(episode, 2);
      final last = await after(middle, 4);
      Future<String?> link(String id) async =>
          (await mum.episodes.byId(id))!.continuesEpisodeId;
      await move(mum, middle, second);
      expect(await link(last), episode);
      final moved = (await mum.episodes.forChild(second)).single.id;
      expect(await link(moved), isNull);
      final mover = MoveEpisode(mum.db, mum.episodes, mum.stamp);
      await mover.undo(
        moved: moved,
        originalId: middle,
        originalChild: first,
        before: await mover.trace(moved),
      );
      expect((await link(middle), await link(last)), (episode, middle));
    },
  );

  group('старият запис сочи към новия', () {
    Future<Episode> row(String id) => (mum.db.select(
      mum.db.episodes,
    )..where((t) => t.id.equals(id))).getSingle();

    test('„Отмени“ маха връзката', () async {
      await move(mum, episode, second);
      final moved = (await mum.episodes.forChild(second)).single;
      expect((await row(episode)).movedToId, moved.id);
      expect(moved.movedToId, isNull);
      final mover = MoveEpisode(mum.db, mum.episodes, mum.stamp);
      final back = await mover.undo(
        moved: moved.id,
        originalId: episode,
        originalChild: first,
        before: await mover.trace(moved.id),
      );
      expect(back, episode);
      expect((await mum.episodes.byId(episode))!.movedToId, isNull);
      expect(await mum.episodes.forChild(second), isEmpty);
    });

    test('местене обратно: действащият запис няма връзка', () async {
      await move(mum, episode, second);
      final moved = (await mum.episodes.forChild(second)).single;
      await move(mum, moved.id, first);
      final back = (await mum.episodes.forChild(first)).single;
      expect(back.movedToId, isNull);
      expect((await row(moved.id)).movedToId, back.id);
      expect(await mum.episodes.forChild(second), isEmpty);
      expect(await carry(mum, dad), 0);
      expect((await dad.episodes.forChild(first)).single.id, back.id);
      expect(await dad.episodes.forChild(second), isEmpty);
    });
  });

  test('архивът носи полетата по желание, и след местене', () async {
    const extras = EpisodesCompanion(
      ownType: Value('отнесеност'),
      approximateCount: Value(8),
      place: Value(Place.away),
      doctorConfirmed: Value(Answer.no),
      responds: Value(Answer.unknown),
      colourChange: Value(Answer.yes),
      breathingPause: Value(Answer.no),
      stridor: Value(Answer.unknown),
      swallowing: Value(Answer.yes),
      backToUsual: Value(Answer.no),
    );
    List<Object?> fields(Episode e) => [
      e.ownType,
      e.approximateCount,
      e.place,
      e.doctorConfirmed,
      e.responds,
      e.colourChange,
      e.breathingPause,
      e.stridor,
      e.swallowing,
      e.backToUsual,
    ];
    await mum.episodes.patch(episode, extras);
    final expected = fields((await mum.episodes.byId(episode))!);
    expect(expected, isNot(contains(null)));
    expect(await carry(mum, dad), 0);
    expect(fields((await dad.episodes.byId(episode))!), expected);
    await move(dad, episode, second);
    expect(await carry(dad, mum), 0);
    expect(fields((await mum.episodes.forChild(second)).single), expected);
  });

  group('тежестта при два телефона', () {
    /// Отбелязва [value] в хода и, както в приложението, в пристъпа.
    Future<void> mark(Phone phone, String id, Severity value) async {
      await phone.episodes.events.add(
        EpisodeEventsCompanion(
          childId: Value(first),
          episodeId: Value(id),
          happenedAt: Value(start.add(const Duration(minutes: 3))),
          happenedAtOffset: const Value(120),
          type: const Value(EpisodeEventType.severity),
          value: Value(value.name),
        ),
      );
      await phone.episodes.patch(id, EpisodesCompanion(severity: Value(value)));
    }

    Future<void> expectBoth(Severity? value) async {
      for (final phone in [mum, dad]) {
        expect((await phone.episodes.byId(episode))!.severity, value);
      }
    }

    test('остава най-тежката, без въпрос, а не по-новата', () async {
      await mark(mum, episode, Severity.severe);
      await mark(dad, episode, Severity.mild);
      expect(await carry(dad, mum), 0);
      expect(await carry(mum, dad), 0);
      await expectBoth(Severity.severe);
      expect(await carry(dad, mum), 0);
      await expectBoth(Severity.severe);
    });

    test('следва събрания ход, когато общото най-тежко е махнато', () async {
      await mark(mum, episode, Severity.severe);
      expect(await carry(mum, dad), 0);
      final severe = (await mum.episodes.events.forChild(first))
          .firstWhere((e) => e.type == EpisodeEventType.severity);
      await mum.episodes.events.remove(severe.id);
      await mum.episodes.patch(
        episode,
        const EpisodesCompanion(severity: Value(null)),
      );
      // Татко е добавил по-леко: тежестта при него не се е променила.
      await dad.episodes.events.add(
        EpisodeEventsCompanion(
          childId: Value(first),
          episodeId: Value(episode),
          happenedAt: Value(start.add(const Duration(minutes: 9))),
          happenedAtOffset: const Value(120),
          type: const Value(EpisodeEventType.severity),
          value: Value(Severity.mild.name),
        ),
      );
      expect(await carry(dad, mum), 0);
      expect(await carry(mum, dad), 0);
      await expectBoth(Severity.mild);
    });

    test('ръчната поправка се пита', () async {
      await mark(mum, episode, Severity.severe);
      await mark(dad, episode, Severity.mild);
      await dad.episodes.patch(
        episode,
        const EpisodesCompanion(severity: Value(Severity.moderate)),
      );
      expect(await carry(dad, mum), 1);
    });

    test('и при събиране на два отделни записа', () async {
      final atMum = await mum.addEpisode(
        first,
        start.add(const Duration(days: 1)),
      );
      final atDad = await dad.addEpisode(
        first,
        start.add(const Duration(days: 1)),
      );
      // Пази се по-ранният номер, а той е с по-леката.
      await mark(mum, atMum, Severity.mild);
      await mark(dad, atDad, Severity.severe);
      final result = await dad.import(
        await mum.export(),
        MergeAnswers(sameEpisode: {(mineId: atDad, theirsId: atMum): true}),
      );
      expect(result.conflicts, isEmpty);
      final joined = (await dad.episodes.forChild(first))
          .firstWhere((e) => e.startedAt == start.add(const Duration(days: 1)));
      expect(joined.severity, Severity.severe);
    });
  });

  test('архивът носи тежестта от хода, а непозната стойност не', () async {
    Future<void> mark(String value) async => mum.episodes.events.add(
      EpisodeEventsCompanion(
        childId: Value(first),
        episodeId: Value(episode),
        happenedAt: Value(start.add(const Duration(minutes: 3))),
        happenedAtOffset: const Value(120),
        type: const Value(EpisodeEventType.severity),
        value: Value(value),
      ),
    );
    await mark(Severity.severe.name);
    expect(await carry(mum, dad), 0);
    final arrived = (await dad.episodes.events.forChild(first))
        .where((e) => e.type == EpisodeEventType.severity);
    expect(arrived.single.value, 'severe');
    await mark('непозната');
    await expectLater(carry(mum, dad), throwsA(anything));
  });

  test('архивът приема останалия от кръг пристъп', () async {
    final other = await mum.addEpisode(
      first,
      start.add(const Duration(hours: 5)),
    );
    Future<void> link(String id, String to) => mum.episodes.patch(
      id,
      EpisodesCompanion(continuesEpisodeId: Value(to)),
    );
    await link(other, episode);
    await link(episode, other);
    expect(await carry(mum, dad), 0);
    await mum.episodes.remove(other);
    expect(await carry(mum, dad), 0);
    final left = (await dad.episodes.forChild(first)).single;
    expect((left.id, left.continuesEpisodeId), (episode, null));
  });

  test('върнат при първото дете: пак е на мястото си във веригата', () async {
    Future<String> after(String previous, int hours) async {
      final id = await mum.addEpisode(first, start.add(Duration(hours: hours)));
      await mum.episodes.patch(
        id,
        EpisodesCompanion(continuesEpisodeId: Value(previous)),
      );
      return id;
    }

    final middle = await after(episode, 2);
    final last = await after(middle, 4);
    for (var round = 0; round < 2; round++) {
      final here = (await mum.episodes.byId(last))!.continuesEpisodeId!;
      await move(mum, here, second);
      final moved = (await mum.episodes.forChild(second)).single;
      expect(moved.continuesEpisodeId, isNull);
      expect((await mum.episodes.byId(last))!.continuesEpisodeId, episode);
      await move(mum, moved.id, first);
      final all = await mum.episodes.forChild(first);
      expect(all, hasLength(3));
      final back = all.firstWhere((e) => e.id != episode && e.id != last);
      expect(back.continuesEpisodeId, episode);
      expect((await mum.episodes.byId(last))!.continuesEpisodeId, back.id);
      expect(await mum.episodes.forChild(second), isEmpty);
    }
    expect(await carry(mum, dad), 0);
    expect(await dad.episodes.forChild(first), hasLength(3));
  });

  test('преместеното при татко стига до мама', () async {
    await move(dad, episode, second);
    expect(await carry(dad, mum), 0);
    await expectMoved(mum);
  });
}
