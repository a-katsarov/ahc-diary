// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/days_repository.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value, Variable;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Записите на двамата родители вече са на един телефон, след внасяне.
void main() {
  late AppDatabase db;
  late RecordStamp mum;
  late RecordStamp dad;
  late String childId;
  var now = DateTime.utc(2026, 12, 1, 18);
  final day = Day(2026, 12, 1);

  DayEntriesRepository entries(RecordStamp who) =>
      DayEntriesRepository(db, who);
  Future<DayEntry> shown() async =>
      entryFor(await entries(mum).forChild(childId), day)!;
  Future<void> answer(RecordStamp who, EpisodeDayStatus status) {
    now = now.add(const Duration(minutes: 1));
    return entries(who)
        .save(childId, day, DayEntriesCompanion(episodeStatus: Value(status)));
  }

  /// Записът без промяна: съдържание, подпис, ревизия и час.
  Future<Map<String, Object?>> raw(String table, String id) async =>
      (await db
              .customSelect(
                'SELECT * FROM $table WHERE id = ?',
                variables: [Variable<String>(id)],
              )
              .getSingle())
          .data;

  setUp(() async {
    now = DateTime.utc(2026, 12, 1, 18);
    db = AppDatabase(NativeDatabase.memory());
    mum = RecordStamp(deviceId: 'phone-1', author: 'мама', clock: () => now);
    dad = RecordStamp(deviceId: 'phone-2', author: 'татко', clock: () => now);
    childId = await ChildrenRepository(db, mum).add(
      ChildrenCompanion(
        name: const Value('Първо'),
        birthDate: Value(Day(2020, 1, 1)),
        avatarColor: const Value(0),
      ),
    );
  });
  tearDown(() => db.close());

  test('поправката на мама не пипа и не преподписва записа на татко', () async {
    await entries(dad).save(
      childId,
      day,
      const DayEntriesCompanion(
        episodeStatus: Value(EpisodeDayStatus.mayHaveMissed),
        note: Value('бележка на татко'),
      ),
    );
    final his = (await entries(dad).forChild(childId)).single;
    final before = await raw('day_entries', his.id);
    now = now.add(const Duration(hours: 1));
    await entries(mum).save(
      childId,
      day,
      const DayEntriesCompanion(
        episodeStatus: Value(EpisodeDayStatus.none),
        note: Value('бележка на мама'),
      ),
    );
    expect(await raw('day_entries', his.id), before);
    expect(await entries(mum).forChild(childId), hasLength(2));
    final merged = await shown();
    expect(merged.episodeStatus, EpisodeDayStatus.mayHaveMissed);
    expect(merged.note, 'бележка на татко\nбележка на мама');
    expect(
      (await entries(mum).watchDay(childId, day).first)!.note,
      'бележка на мама',
    );
    // Втората поправка е в същия неин запис.
    await answer(mum, EpisodeDayStatus.allRecorded);
    expect(await entries(mum).forChild(childId), hasLength(2));
  });

  test('свой е записът от същия автор на друг телефон', () async {
    await answer(mum, EpisodeDayStatus.none);
    final newPhone = RecordStamp(
      deviceId: 'phone-3',
      author: ' мама ',
      clock: () => now,
    );
    await answer(newPhone, EpisodeDayStatus.allRecorded);
    expect(await entries(mum).forChild(childId), hasLength(1));
    // След сливане чужд запис може да носи тукашния номер на телефон.
    expect(
      RecordStamp(
        deviceId: 'phone-1',
        author: 'татко',
      ).signs((await entries(mum).forChild(childId)).single),
      isFalse,
    );
    final nameless = RecordStamp(deviceId: 'phone-4', clock: () => now);
    await answer(nameless, EpisodeDayStatus.none);
    expect(await entries(mum).forChild(childId), hasLength(2));
  });

  group('решение при различни отговори', () {
    setUp(() async {
      await answer(dad, EpisodeDayStatus.mayHaveMissed);
      await answer(mum, EpisodeDayStatus.none);
    });

    test('важи изборът, а отговорът на другия остава', () async {
      expect((await shown()).episodeStatus, EpisodeDayStatus.mayHaveMissed);
      await entries(mum).decideStatus(childId, day, EpisodeDayStatus.none);
      expect((await shown()).episodeStatus, EpisodeDayStatus.none);
      final all = await entries(mum).forChild(childId);
      expect(
        all.singleWhere(dad.signs).episodeStatus,
        EpisodeDayStatus.mayHaveMissed,
      );
      expect(decidedStatus(statusAnswers(all)), EpisodeDayStatus.none);
    });

    test('може да се избере и отговорът на другия', () async {
      await entries(mum)
          .decideStatus(childId, day, EpisodeDayStatus.mayHaveMissed);
      expect((await shown()).episodeStatus, EpisodeDayStatus.mayHaveMissed);
      expect(
        {
          for (final e in statusAnswers(await entries(mum).forChild(childId)))
            e.episodeStatus,
        },
        {EpisodeDayStatus.mayHaveMissed},
      );
    });

    test('отпада, щом някой отговори отново', () async {
      await entries(mum).decideStatus(childId, day, EpisodeDayStatus.none);
      // Друго поле не е нов отговор.
      await entries(dad)
          .save(childId, day, const DayEntriesCompanion(sleepHours: Value(8)));
      expect((await shown()).episodeStatus, EpisodeDayStatus.none);
      await answer(dad, EpisodeDayStatus.allRecorded);
      await answer(dad, EpisodeDayStatus.mayHaveMissed);
      // Върнал е същия отговор: решението е за него.
      expect((await shown()).episodeStatus, EpisodeDayStatus.none);
      await answer(mum, EpisodeDayStatus.allRecorded);
      expect((await shown()).episodeStatus, EpisodeDayStatus.mayHaveMissed);
      await answer(mum, EpisodeDayStatus.none);
      expect((await shown()).episodeStatus, EpisodeDayStatus.mayHaveMissed);
    });

    test('две противоположни решения не дават „нямаше“', () async {
      await entries(mum).decideStatus(childId, day, EpisodeDayStatus.none);
      await entries(dad)
          .decideStatus(childId, day, EpisodeDayStatus.mayHaveMissed);
      expect((await shown()).episodeStatus, EpisodeDayStatus.mayHaveMissed);
    });
  });

  test('състояние, фактор и прием: всеки променя и маха само своето', () async {
    final states = [DayStatesRepository(db, dad), DayStatesRepository(db, mum)];
    final factors = [
      ExposuresRepository(db, dad),
      ExposuresRepository(db, mum),
    ];
    final itemId = await PlanItemsRepository(db, mum).add(
      PlanItemsCompanion(
        childId: Value(childId),
        role: const Value(PlanRole.ongoing),
        category: const Value(PlanCategory.other),
        name: const Value('Примерен продукт'),
        times: const Value([ClockTime(8, 0)]),
        reminder: const Value(false),
      ),
    );
    final item = (await PlanItemsRepository(db, mum).byId(itemId))!;
    final intakes = [IntakesRepository(db, dad), IntakesRepository(db, mum)];
    const eight = ClockTime(8, 0);

    await states.first.save(
      childId,
      day,
      StateKind.weakness,
      grade: StateGrade.severe,
    );
    await factors.first.setFactor(childId, day, 'water', present: true);
    await intakes.first.mark(item, day, eight, IntakeStatus.given);
    final his = {
      'day_states': (await states.first.forChild(childId)).single.id,
      'exposures': (await factors.first.forChild(childId)).single.id,
      'intakes': (await intakes.first.forChild(childId)).single.id,
    };
    Future<List<Map<String, Object?>>> hisRows() async => [
      for (final MapEntry(:key, :value) in his.entries) await raw(key, value),
    ];
    final before = await hisRows();
    now = now.add(const Duration(minutes: 5));

    await states.last.save(
      childId,
      day,
      StateKind.weakness,
      grade: StateGrade.none,
    );
    await factors.last.setFactor(childId, day, 'water', present: true);
    await factors.last.setFactor(childId, day, 'water', present: false);
    await intakes.last.mark(item, day, eight, IntakeStatus.missed);
    expect(await hisRows(), before);
    expect(await states.last.forChild(childId), hasLength(2));
    expect(
      stateFor(
        await states.last.forChild(childId),
        day,
        StateKind.weakness,
      )!.grade,
      StateGrade.none,
    );
    expect(await factors.last.forChild(childId), hasLength(1));
    expect(await intakes.last.forChild(childId), hasLength(2));

    await states.last.clear(childId, day, StateKind.weakness);
    await intakes.last.mark(item, day, eight, null);
    expect(await hisRows(), before);
    expect(await states.last.forChild(childId), hasLength(1));
    expect(await intakes.last.forChild(childId), hasLength(1));
  });

  test('един фактор от двамата: по един запис, денят се брои веднъж', () async {
    final hers = ExposuresRepository(db, mum),
        his = ExposuresRepository(db, dad);
    await his.setFactor(childId, day, 'water', present: true);
    await hers.setFactor(childId, day, 'water', present: true);
    await hers.setFactor(childId, day, 'water', present: true);
    final all = await hers.forChild(childId);
    expect({for (final e in all) e.author}, {'мама', 'татко'});
    expect(all, hasLength(2));
    // Часът се сменя само в своя запис.
    const time = ClockTime(9, 0);
    await hers.setFactor(childId, day, 'water', present: true, time: time);
    expect(
      {for (final e in await hers.forChild(childId)) (e.author, e.time)},
      {('мама', time), ('татко', null)},
    );
    await hers.setFactor(childId, day, 'water', present: false);
    expect((await hers.forChild(childId)).single.author, 'татко');
  });

  test('без истинска разлика редът не се пипа', () async {
    await answer(dad, EpisodeDayStatus.none);
    final his = (await entries(dad).forChild(childId)).single;
    final before = await raw('day_entries', his.id);
    now = now.add(const Duration(hours: 1));
    await entries(mum).patch(
      his.id,
      const DayEntriesCompanion(
        episodeStatus: Value(EpisodeDayStatus.none),
        note: Value(null),
      ),
    );
    expect(await raw('day_entries', his.id), before);
    await entries(mum)
        .patch(his.id, const DayEntriesCompanion(sleepHours: Value(9)));
    final changed = await raw('day_entries', his.id);
    expect(changed['revision'], 2);
    expect(changed['sleep_hours'], 9);
    expect((await entries(mum).history(his.id)).single.before, {
      'sleep_hours': null,
    });
  });

  test('след поправен часовник бъдещият час не се наследява', () async {
    // Часовникът е бил десет дни напред, после е поправен.
    final right = now;
    now = right.add(const Duration(days: 10));
    await answer(mum, EpisodeDayStatus.none);
    now = right;
    final states = DayStatesRepository(db, mum);
    await states.save(childId, day, StateKind.weakness, grade: StateGrade.mild);
    expect((await states.forChild(childId)).single.updatedAt, right);
    // И поправка на същия запис носи верния час, а историята му е подредена.
    await answer(mum, EpisodeDayStatus.allRecorded);
    final hers = (await entries(mum).forChild(childId)).single;
    expect(hers.updatedAt, now);
    await answer(mum, EpisodeDayStatus.none);
    expect(
      [for (final c in await entries(mum).history(hers.id)) c.before],
      [
        {'episode_status': 'allRecorded'},
        {'episode_status': 'none'},
      ],
    );
    // По-късният отговор на татко е последният.
    await answer(dad, EpisodeDayStatus.allRecorded);
    expect((await shown()).episodeStatus, EpisodeDayStatus.allRecorded);
  });

  test('малко върнат часовник не прави промяната по-стара', () async {
    await answer(mum, EpisodeDayStatus.none);
    final first = (await entries(mum).forChild(childId)).single;
    now = now.subtract(const Duration(minutes: 3));
    await answer(mum, EpisodeDayStatus.mayHaveMissed);
    final second = (await entries(mum).forChild(childId)).single;
    expect(second.updatedAt.isAfter(first.updatedAt), isTrue);
  });

  group('сменено име', () {
    test('старите имена на този телефон са свои', () async {
      await answer(mum, EpisodeDayStatus.none);
      final renamed = RecordStamp(
        deviceId: 'phone-1',
        author: 'Мария',
        earlierAuthors: {'мама'},
        clock: () => now,
      );
      await answer(renamed, EpisodeDayStatus.allRecorded);
      final all = await entries(mum).forChild(childId);
      expect(all.single.author, 'Мария');
      expect(all.single.revision, 2);
      expect(renamed.signs(all.single), isTrue);
      await answer(dad, EpisodeDayStatus.none);
      final his = (await entries(dad).forChild(childId)).singleWhere(dad.signs);
      expect(renamed.signs(his), isFalse);
    });

    test('главните букви и интервалите не правят друг човек', () async {
      await answer(mum, EpisodeDayStatus.none);
      final record = (await entries(mum).forChild(childId)).single;
      for (final name in ['Мама', ' МАМА ', 'мама']) {
        expect(
          RecordStamp(deviceId: 'phone-9', author: name).signs(record),
          isTrue,
          reason: name,
        );
      }
    });

    test('и при отговорите за деня е един човек', () async {
      await answer(mum, EpisodeDayStatus.none);
      final one = (await entries(mum).forChild(childId)).single;
      DayEntry other(String? author, String device) => DayEntry(
        id: '$author $device',
        childId: childId,
        createdAt: now,
        updatedAt: now.add(const Duration(minutes: 1)),
        revision: 1,
        deviceId: device,
        author: author,
        day: day,
        episodeStatus: EpisodeDayStatus.allRecorded,
      );
      expect(statusAnswers([one, other(' Мама', 'phone-9')]), hasLength(1));
      expect(statusAnswers([one, other('татко', 'phone-1')]), hasLength(2));
      expect(statusAnswers([one, other(null, 'phone-9')]), hasLength(2));
    });

    test('помни се само име, с което вече е подписвано', () async {
      final container = ProviderContainer(
        overrides: [
          databaseOpeningProvider.overrideWith((ref) => db),
          settingsStoreProvider.overrideWithValue(
            SettingsStore.inMemory({'app.deviceId': 'phone-1'}),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(databaseOpeningProvider.future);
      final change = container.read(changeAuthorProvider);
      Set<String> earlier() => container.read(settingsProvider).earlierAuthors;
      // Сбъркано и веднага поправено: записите на татко остават негови.
      await change('татко');
      await change('мама');
      expect(earlier(), isEmpty);
      await change('Мария');
      expect(earlier(), {'мама'}, reason: 'детето е добавено от „мама“');
      final stamp = container.read(recordStampProvider);
      expect(stamp.author, 'Мария');
      expect(stamp.signsAs('Мама ', 'друг'), isTrue);
      expect(stamp.signsAs('татко', 'phone-1'), isFalse);
      await change(null);
      expect(
        container.read(recordStampProvider).signsAs('мама', 'друг'),
        isTrue,
      );
    });
  });

  test('второ изтриване не мести часа и връщането пак е пълно', () async {
    final episodes = EpisodesRepository(db, mum);
    final id = await episodes.add(
      EpisodesCompanion(
        childId: Value(childId),
        startedAt: Value(now),
        startedAtOffset: const Value(120),
        startPrecision: const Value(StartPrecision.seen),
        type: const Value(EpisodeType.plegia),
      ),
    );
    await episodes.parts.setForEpisode((await episodes.byId(id))!, {
      BodyPart.face,
    });
    await episodes.remove(id);
    final first = await raw('episodes', id);
    now = now.add(const Duration(minutes: 5));
    await episodes.remove(id);
    expect(await raw('episodes', id), first);
    expect(await episodes.history(id), hasLength(1));
    await episodes.restore(id);
    expect(await episodes.parts.forChild(childId), hasLength(1));
  });
}
