// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:typed_data';

import 'package:ahc_diary/data/backup/backup_failure.dart';
import 'package:ahc_diary/data/backup/diary_rows.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/backup/sync_state.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/treatment/plan_actions.dart';
import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter_test/flutter_test.dart';

import '../../features/treatment/plan_support.dart' show planDraft;
import 'backup_support.dart';

void main() {
  late Phone mum, dad;
  final start = DateTime.utc(2026, 12, 20, 15, 5);

  setUp(() {
    mum = Phone('мама');
    dad = Phone('татко');
  });

  /// Двата телефона с едно и също дете и един пристъп.
  Future<(String child, String episode)> shared() async {
    final child = await mum.addChild();
    final episode = await mum.addEpisode(child, start);
    await mum.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(Severity.mild)),
    );
    await dad.import(await mum.export());
    return (child, episode);
  }

  /// Всеки внася файла на другия и накрая имат едно и също.
  Future<void> expectSameAfterExchange() async {
    final fromMum = await mum.export(), fromDad = await dad.export();
    await mum.import(fromDad);
    await dad.import(fromMum);
    expect(contentOf(await mum.rows()), contentOf(await dad.rows()));
    // Още една размяна изравнява и подписите, после няма нищо ново.
    await dad.import(await mum.export());
    await mum.import(await dad.export());
    expect(await mum.rows(), await dad.rows());
    expect((await mum.look(await dad.export())).isEmpty, isTrue);
    expect((await dad.look(await mum.export())).isEmpty, isTrue);
  }

  test('празен телефон получава точно същото, и изтритото', () async {
    await mum.fill();
    final result = await dad.import(await mum.export());
    expect(await dad.rows(), await mum.rows());
    // Дете, продукт, промяна, пристъп, ден, състояние, фактор, прием и
    // наблюдение; видеото е към пристъпа.
    expect(result.added, 9);
    expect(result.conflicts, isEmpty);
    expect(result.duplicates, isEmpty);
  });

  test('повторното внасяне не променя нищо', () async {
    await mum.fill();
    final file = await mum.export();
    await dad.import(file);
    final before = await dad.rows();
    final again = await dad.look(file);
    expect(again.isEmpty, isTrue);
    expect(again.unchanged, 9);
    expect(again.writes.values.every((rows) => rows.isEmpty), isTrue);
    await dad.import(file);
    expect(await dad.rows(), before);
  });

  test('собственият архив на същия телефон не връща старото', () async {
    final child = await mum.addChild();
    final episode = await mum.addEpisode(child, start);
    final old = await mum.export();
    await mum.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(Severity.severe)),
    );
    final before = await mum.rows();
    final result = await mum.import(old);
    expect(result.isEmpty, isTrue);
    expect(await mum.rows(), before);
  });

  test('промяна само от единия минава без въпрос, в двете посоки', () async {
    final (_, episode) = await shared();
    await dad.episodes.patch(
      episode,
      const EpisodesCompanion(note: Value('видя го баба')),
    );
    final result = await mum.import(await dad.export());
    expect(result.updated.single.key.id, episode);
    expect(result.conflicts, isEmpty);
    expect((await mum.episodes.byId(episode))!.note, 'видя го баба');
    // Старият файл на мама не връща промяната на татко.
    expect((await dad.look(await mum.export())).isEmpty, isTrue);

    await mum.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(Severity.severe)),
    );
    final back = await dad.import(await mum.export());
    expect(back.conflicts, isEmpty);
    expect((await dad.episodes.byId(episode))!.severity, Severity.severe);
  });

  test('промени в различни полета остават и двете, без въпрос', () async {
    final (_, episode) = await shared();
    await mum.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(Severity.severe)),
    );
    for (final note in ['първа', 'втора', 'трета']) {
      await dad.episodes.patch(episode, EpisodesCompanion(note: Value(note)));
    }
    final result = await mum.look(await dad.export());
    expect(result.conflicts, isEmpty);
    expect(result.updated.single.key.id, episode);
    await expectSameAfterExchange();
    final merged = (await mum.episodes.byId(episode))!;
    expect(merged.note, 'трета');
    expect(merged.severity, Severity.severe);
  });

  test('изчистено от единия поле не се връща от другия', () async {
    final (_, episode) = await shared();
    await mum.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(null)),
    );
    await dad.episodes.patch(
      episode,
      const EpisodesCompanion(note: Value('бележка')),
    );
    await expectSameAfterExchange();
    final merged = (await dad.episodes.byId(episode))!;
    expect(merged.severity, isNull);
    expect(merged.note, 'бележка');
  });

  test('едно и също поле се избира поле по поле', () async {
    final (_, episode) = await shared();
    FieldKey field(String column) =>
        (table: episodesTable, id: episode, column: column);
    await mum.episodes.patch(
      episode,
      const EpisodesCompanion(
        note: Value('на мама'),
        severity: Value(Severity.severe),
        pain: Value(true),
      ),
    );
    await dad.episodes.patch(
      episode,
      const EpisodesCompanion(
        note: Value('на татко'),
        severity: Value(Severity.moderate),
        place: Value(Place.away),
      ),
    );
    final file = await dad.export();
    final conflict = (await mum.look(file)).conflicts.single;
    expect(conflict.key, (table: episodesTable, id: episode));
    expect(
      {for (final clash in conflict.fields) clash.key},
      {field('note'), field('severity')},
    );
    // И на другия телефон предложението е за същата версия.
    final other = (await dad.look(await mum.export())).conflicts.single;
    expect(other.suggested, isNot(conflict.suggested));

    await mum.import(
      file,
      MergeAnswers(
        fields: {
          field('note'): MergeSide.mine,
          field('severity'): MergeSide.theirs,
        },
      ),
    );
    final merged = (await mum.episodes.byId(episode))!;
    expect(merged.note, 'на мама');
    expect(merged.severity, Severity.moderate);
    expect(merged.pain, isTrue);
    expect(merged.place, Place.away);
    expect((await mum.look(file)).isEmpty, isTrue, reason: 'вече е решено');
    final atDad = await dad.import(await mum.export());
    expect(atDad.conflicts, isEmpty);
    expect(await dad.rows(), await mum.rows());
  });

  test(
    'начало от единия и по-ранен край от другия се избират заедно',
    () async {
      final (_, episode) = await shared();
      await mum.episodes.patch(
        episode,
        EpisodesCompanion(
          startedAt: Value(start.add(const Duration(minutes: 30))),
        ),
      );
      await dad.episodes.patch(
        episode,
        EpisodesCompanion(
          endedAt: Value(start.add(const Duration(minutes: 10))),
        ),
      );
      final conflict = (await mum.look(await dad.export())).conflicts.single;
      expect(
        conflict.fields.single.columns,
        containsAll(['started_at', 'ended_at']),
      );
      await expectSameAfterExchange();
      final merged = (await mum.episodes.byId(episode))!;
      expect(merged.endedAt!.isBefore(merged.startedAt), isFalse);
    },
  );

  test('план и дадено не се смесват от две версии', () async {
    final (child, _) = await shared();
    final item = await mum.addPlanItem(child);
    await dad.import(await mum.export());
    await mum.plan.patch(
      item,
      const PlanItemsCompanion(amount: Value('5'), unit: Value(DoseUnit.mg)),
    );
    await dad.plan.patch(
      item,
      const PlanItemsCompanion(concentration: Value('10 mg/ml')),
    );
    final file = await dad.export();
    final conflict = (await mum.look(file)).conflicts.single;
    expect(conflict.fields, isEmpty, reason: 'избира се цялата версия');
    await mum.import(
      file,
      MergeAnswers(conflicts: {conflict.key: MergeSide.mine}),
    );
    final kept = (await mum.plan.byId(item))!;
    expect(kept.amount, '5');
    expect(kept.concentration, isNull);
    await dad.import(await mum.export());
    expect((await dad.plan.byId(item))!.concentration, isNull);
    // Отхвърлената версия остава в историята и на двата телефона.
    for (final phone in [mum, dad]) {
      expect([
        for (final edit in await phone.plan.history(item)) edit.before,
      ], contains(containsPair('concentration', '10 mg/ml')));
    }
  });

  test('включените от двамата подробности остават всички', () async {
    final (child, _) = await shared();
    await mum.children.patch(
      child,
      const ChildrenCompanion(enabledDetails: Value(['b', 'a'])),
    );
    await dad.children.patch(
      child,
      const ChildrenCompanion(enabledDetails: Value(['c', 'a'])),
    );
    expect((await mum.look(await dad.export())).conflicts, isEmpty);
    await expectSameAfterExchange();
    for (final phone in [mum, dad]) {
      expect((await phone.children.byId(child))!.enabledDetails, [
        'a',
        'b',
        'c',
      ]);
    }
  });

  test('двама сливат поотделно и после единият променя: без въпрос', () async {
    final (_, episode) = await shared();
    for (final (phone, note) in [(mum, 'мама'), (dad, 'татко')]) {
      await phone.episodes.patch(episode, EpisodesCompanion(note: Value(note)));
    }
    final fromMum = await mum.export(), fromDad = await dad.export();
    await mum.import(fromDad);
    await dad.import(fromMum);
    await dad.episodes.patch(
      episode,
      const EpisodesCompanion(note: Value('ново')),
    );
    final result = await mum.import(await dad.export());
    expect(result.conflicts, isEmpty);
    expect((await mum.episodes.byId(episode))!.note, 'ново');
  });

  test('двамата водят отделно, редът на внасяне няма значение', () async {
    final (child, episode) = await shared();
    await mum.addEpisode(child, start.add(const Duration(days: 1)));
    await dad.addEpisode(child, start.add(const Duration(days: 2)));
    final day = Day(2026, 12, 21);
    await mum.entries.save(
      child,
      day,
      const DayEntriesCompanion(sleepHours: Value(9)),
    );
    await dad.entries.save(
      child,
      day,
      const DayEntriesCompanion(sleepHours: Value(7)),
    );
    await mum.addAid(child, episode, start);
    await dad.episodes.patch(
      episode,
      const EpisodesCompanion(note: Value('бележка')),
    );
    expect((await mum.look(await dad.export())).sharedDays, 1);
    await expectSameAfterExchange();
    expect((await mum.episodes.forChild(child)).length, 3);
    expect((await mum.entries.forChild(child)).length, 2);
  });

  test('трима родители стигат до едно и също', () async {
    final gran = Phone('баба');
    final (child, episode) = await shared();
    await gran.import(await dad.export());
    await gran.episodes.patch(
      episode,
      const EpisodesCompanion(note: Value('баба')),
    );
    await dad.import(await gran.export());
    await dad.addEpisode(child, start.add(const Duration(days: 3)));
    // Мама получава промяната на баба през татко, без конфликт.
    final atMum = await mum.import(await dad.export());
    expect(atMum.conflicts, isEmpty);
    expect((await mum.look(await gran.export())).isEmpty, isTrue);
    expect(await mum.rows(), await dad.rows());
  });

  group('изтриване', () {
    test('минава при другия заедно с хода и частите', () async {
      final (child, episode) = await shared();
      await mum.addAid(child, episode, start);
      await mum.episodes.remove(episode);
      final result = await dad.import(await mum.export());
      expect(result.deleted.single.key.id, episode);
      expect(await dad.episodes.forChild(child), isEmpty);
      expect(await dad.episodes.aid.forChild(child), isEmpty);
      // Старият файл не го връща.
      expect((await mum.look(await dad.export())).isEmpty, isTrue);
    });

    test('срещу промяна: пита се, а по подразбиране записът остава', () async {
      final (child, episode) = await shared();
      await dad.episodes.parts.setForEpisode(
        (await dad.episodes.byId(episode))!,
        {BodyPart.face},
      );
      await mum.import(await dad.export());
      await mum.episodes.remove(episode);
      await dad.episodes.patch(
        episode,
        const EpisodesCompanion(note: Value('важно')),
      );
      final result = await mum.look(await dad.export());
      expect(result.conflicts.single.suggested, MergeSide.theirs);
      await expectSameAfterExchange();
      expect((await mum.episodes.byId(episode))!.note, 'важно');
      expect(await mum.episodes.parts.forChild(child), hasLength(1));
    });

    test('срещу промяна: може да се избере изтриването', () async {
      final (child, episode) = await shared();
      await dad.addAid(child, episode, start);
      await mum.episodes.remove(episode);
      await dad.episodes.patch(
        episode,
        const EpisodesCompanion(note: Value('важно')),
      );
      final key = (table: episodesTable, id: episode);
      await mum.import(
        await dad.export(),
        MergeAnswers(conflicts: {key: MergeSide.mine}),
      );
      expect(await mum.episodes.forChild(child), isEmpty);
      expect(await mum.episodes.aid.forChild(child), isEmpty);
      await dad.import(await mum.export());
      expect(await dad.episodes.forChild(child), isEmpty);
      expect(await dad.episodes.aid.forChild(child), isEmpty);
      expect(await dad.rows(), await mum.rows());
    });

    test(
      'дадено лекарство към изтрит пристъп се пита, в двете посоки',
      () async {
        final (child, episode) = await shared();
        await mum.episodes.remove(episode);
        await dad.addAid(child, episode, start);
        final fromMum = await mum.export(), fromDad = await dad.export();
        for (final (phone, file, live) in [
          (mum, fromDad, MergeSide.theirs),
          (dad, fromMum, MergeSide.mine),
        ]) {
          final result = await phone.look(file);
          expect(result.isEmpty, isFalse);
          final conflict = result.conflicts.single;
          expect(conflict.kind, ConflictKind.deleted);
          expect(conflict.key, (table: episodesTable, id: episode));
          expect(conflict.suggested, live, reason: 'по-безопасното');
        }
        await expectSameAfterExchange();
        expect(await mum.episodes.forChild(child), hasLength(1));
        expect(await mum.episodes.aid.forChild(child), hasLength(1));
      },
    );

    test('избраното изтриване маха и даденото, без нов въпрос', () async {
      final (child, episode) = await shared();
      await mum.episodes.remove(episode);
      await dad.addAid(child, episode, start);
      final file = await dad.export();
      final key = (table: episodesTable, id: episode);
      await mum.import(file, MergeAnswers(conflicts: {key: MergeSide.mine}));
      expect(await mum.episodes.aid.forChild(child), isEmpty);
      expect((await mum.look(file)).isEmpty, isTrue);
      final back = await dad.import(await mum.export());
      expect(back.conflicts, isEmpty);
      expect(back.deleted, hasLength(1));
      expect(await dad.episodes.aid.forChild(child), isEmpty);
    });

    test('видяното преди изтриването не се пита', () async {
      final (child, episode) = await shared();
      await dad.addAid(child, episode, start);
      await mum.import(await dad.export());
      await mum.episodes.remove(episode);
      final result = await dad.look(await mum.export());
      expect(result.conflicts, isEmpty);
      expect(result.deleted, hasLength(1));
    });

    test('изтрито дете не се връща само, но може да се избере', () async {
      final (child, episode) = await shared();
      final old = await mum.export();
      await mum.children.remove(child);
      await mum.db.customStatement('DELETE FROM episodes');
      final before = await mum.rows();
      final result = await mum.look(old);
      expect(result.isEmpty, isTrue);
      expect(result.conflicts.single.suggested, MergeSide.mine);
      expect(result.writes.values.every((rows) => rows.isEmpty), isTrue);
      await mum.import(old);
      expect(await mum.rows(), before);

      final key = (table: childrenTable, id: child);
      await mum.import(old, MergeAnswers(conflicts: {key: MergeSide.theirs}));
      expect(await mum.children.byId(child), isNotNull);
      expect(await mum.episodes.byId(episode), isNotNull);
    });
  });

  group('продукт и отметките му', () {
    final day = Day(2026, 12, 21);
    late String child, item;
    final corrected = planDraft(amount: '0.5', times: '08:00, 20:00');

    PlanActions actions(Phone phone) => PlanActions(
      phone.db,
      phone.plan,
      PlanChangesRepository(phone.db, phone.stamp),
      phone.intakes,
      phone.episodes.aid,
    );

    Future<String> mark(Phone phone) async {
      await phone.intakes.mark(
        (await phone.plan.byId(item))!,
        day,
        const ClockTime(8, 0),
        IntakeStatus.given,
      );
      return (await phone.intakes.forChild(child)).single.id;
    }

    setUp(() async {
      (child, _) = await shared();
      item = await mum.addPlanItem(child);
      await mum.plan.patch(
        item,
        const PlanItemsCompanion(amount: Value('5'), unit: Value(DoseUnit.ml)),
      );
      await dad.import(await mum.export());
    });

    test('поправена доза в отметка минава при другия, и връщането', () async {
      final intake = await mark(mum);
      await dad.import(await mum.export());
      Future<PlanItem> planned() async => (await dad.plan.byId(item))!;
      final plan = await planned();
      final undo = await actions(dad)
          .correct(plan, corrected, startedOn: plan.startedOn, fixMarks: true);
      Future<Intake> seen(Phone phone) async =>
          (await phone.intakes.byId(intake))!;
      expect((await seen(dad)).doseAmount, '0.5');
      // Старият файл на мама не връща грешната доза.
      expect((await dad.look(await mum.export())).isEmpty, isTrue);
      final result = await mum.import(await dad.export());
      expect(result.conflicts, isEmpty);
      expect((await seen(mum)).doseAmount, '0.5');
      expect((await seen(mum)).author, 'мама', reason: 'тя е отбелязала');
      expect((await mum.look(await dad.export())).isEmpty, isTrue);

      await undo();
      await mum.import(await dad.export());
      expect((await seen(mum)).doseAmount, (await seen(dad)).doseAmount);
      expect((await seen(mum)).doseAmount, isNot('0.5'));
    });

    test('поправена доза в помощ при пристъп също минава', () async {
      final episode = (await mum.episodes.forChild(child)).single.id;
      final aid = await mum.addAid(child, episode, start);
      await mum.episodes.aid.patch(
        aid,
        AidGivenTableCompanion(
          planItemId: Value(item),
          // Без измерено количество: то не се поправя с плана.
          actualAmount: const Value(null),
          doseAmount: const Value('5'),
          doseUnit: const Value(DoseUnit.ml),
        ),
      );
      await dad.import(await mum.export());
      final plan = (await dad.plan.byId(item))!;
      await actions(dad)
          .correct(plan, corrected, startedOn: plan.startedOn, fixAid: {aid});
      expect((await dad.episodes.aid.byId(aid))!.doseAmount, '0.5');
      expect((await dad.look(await mum.export())).isEmpty, isTrue);
      final result = await mum.import(await dad.export());
      expect(result.conflicts, isEmpty);
      expect((await mum.episodes.aid.byId(aid))!.doseAmount, '0.5');
    });

    test(
      'поправена от единия доза и друга промяна от другия се питат',
      () async {
        final intake = await mark(mum);
        await dad.import(await mum.export());
        final plan = (await dad.plan.byId(item))!;
        await actions(
          dad,
        ).correct(plan, corrected, startedOn: plan.startedOn, fixMarks: true);
        await mum.intakes.patch(
          intake,
          const IntakesCompanion(status: Value(IntakeStatus.missed)),
        );
        final result = await mum.look(await dad.export());
        expect([
          for (final conflict in result.conflicts) conflict.key,
        ], contains((table: 'intakes', id: intake)));
      },
    );

    final unseen = <String, Future<void> Function()>{
      'прием': () => mark(dad),
      'помощ': () async {
        final episode = (await dad.episodes.forChild(child)).single.id;
        await dad.addAid(child, episode, start);
        await dad.db.customStatement('UPDATE aid_given SET plan_item_id = ?', [
          item,
        ]);
      },
      'наблюдение': () => dad.observations.add(
        ObservationsCompanion(
          childId: Value(child),
          planItemId: Value(item),
          day: Value(day),
          kind: const Value(ObservationKind.temperature),
          numericValue: const Value(37.5),
        ),
      ),
      'снимка': () => dad.attachments.add(
        AttachmentsCompanion(
          childId: Value(child),
          planItemId: Value(item),
          kind: const Value(AttachmentKind.photo),
          fileName: const Value('01900000-0000-7000-8000-000000000001.img'),
          byteSize: const Value(10),
          takenAt: Value(start),
          takenAtOffset: const Value(120),
        ),
      ),
    };
    for (final MapEntry(key: name, value: add) in unseen.entries) {
      test('изтрит продукт с невидяно към него се пита: $name', () async {
        await mum.plan.remove(item);
        await add();
        final fromMum = await mum.export(), fromDad = await dad.export();
        for (final (phone, file, live) in [
          (mum, fromDad, MergeSide.theirs),
          (dad, fromMum, MergeSide.mine),
        ]) {
          final conflict = (await phone.look(file)).conflicts.single;
          expect(conflict.kind, ConflictKind.deleted);
          expect(conflict.key, (table: 'plan_items', id: item));
          expect(conflict.suggested, live, reason: 'остава');
        }
        await expectSameAfterExchange();
        expect((await mum.plan.byId(item))!.deletedAt, isNull);
      });
    }

    test('„остава“ връща и редовете в „Промени“ на изтрития продукт', () async {
      await mum.plan.change(
        (await mum.plan.byId(item))!,
        const PlanItemsCompanion(amount: Value('6')),
        type: PlanChangeType.doseChanged,
        changedOn: day,
        before: '5',
        after: '6',
      );
      await dad.import(await mum.export());
      final undo = await actions(mum).delete((await mum.plan.byId(item))!);
      expect(undo, isNotNull);
      await mark(dad);
      await expectSameAfterExchange();
      for (final phone in [mum, dad]) {
        expect(await phone.plan.byId(item), isNotNull);
        final changes = await PlanChangesRepository(
          phone.db,
          phone.stamp,
        ).forChild(child);
        expect([for (final change in changes) change.after], ['6']);
      }
    });

    test('избраното изтриване на продукт маха и приема му', () async {
      await mum.plan.remove(item);
      await mark(dad);
      final key = (table: 'plan_items', id: item);
      await mum.import(
        await dad.export(),
        MergeAnswers(conflicts: {key: MergeSide.mine}),
      );
      expect(await mum.intakes.forChild(child), isEmpty);
      final back = await dad.import(await mum.export());
      expect(back.conflicts, isEmpty);
      expect(await dad.intakes.forChild(child), isEmpty);
    });

    test('видян прием не спира изтриването на продукта', () async {
      await mark(dad);
      await mum.import(await dad.export());
      await mum.plan.remove(item);
      final result = await dad.look(await mum.export());
      expect(result.conflicts, isEmpty);
      expect(result.deleted, isNotEmpty);
    });

    test('редът в „Промени“ е на избраната версия на плана', () async {
      for (final (phone, amount) in [(mum, '6'), (dad, '7')]) {
        await phone.plan.change(
          (await phone.plan.byId(item))!,
          PlanItemsCompanion(amount: Value(amount)),
          type: PlanChangeType.doseChanged,
          changedOn: day,
          before: '5',
          after: amount,
        );
      }
      final key = (table: 'plan_items', id: item);
      await mum.import(
        await dad.export(),
        MergeAnswers(conflicts: {key: MergeSide.theirs}),
      );
      await dad.import(await mum.export());
      for (final phone in [mum, dad]) {
        expect((await phone.plan.byId(item))!.amount, '7');
        final changes = await PlanChangesRepository(
          phone.db,
          phone.stamp,
        ).forChild(child);
        expect([for (final change in changes) change.after], ['7']);
      }
    });
  });

  group('един ден от двамата', () {
    final day = Day(2026, 12, 21);
    late String child;

    setUp(() async {
      (child, _) = await shared();
      await mum.entries.save(
        child,
        day,
        const DayEntriesCompanion(
          episodeStatus: Value(EpisodeDayStatus.none),
          sleepHours: Value(9),
        ),
      );
    });

    test('различен отговор се пита; изборът важи и за другия', () async {
      await dad.entries.save(
        child,
        day,
        const DayEntriesCompanion(
          episodeStatus: Value(EpisodeDayStatus.mayHaveMissed),
          awakenings: Value(2),
        ),
      );
      final file = await dad.export();
      final conflict = (await mum.look(file)).conflicts.single;
      expect(conflict.kind, ConflictKind.sameSlot);
      expect(
        conflict.suggested,
        MergeSide.theirs,
        reason: '„може да съм пропуснал“ е по-предпазливо',
      );
      await mum.import(
        file,
        MergeAnswers(conflicts: {conflict.key: MergeSide.mine}),
      );
      expect(await mum.entries.forChild(child), hasLength(2));
      // Както го показват екраните, а не само последният запис.
      Future<EpisodeDayStatus?> shown(Phone phone) async =>
          entryFor(await phone.entries.forChild(child), day)!.episodeStatus;
      expect(await shown(mum), EpisodeDayStatus.none);
      expect((await mum.look(file)).isEmpty, isTrue);
      final back = await dad.import(await mum.export());
      expect(back.conflicts, isEmpty, reason: 'мама вече е решила');
      expect(await shown(dad), EpisodeDayStatus.none);
    });

    test(
      'след решен ден нова различна поправка от двамата пак се пита',
      () async {
        await dad.entries.save(
          child,
          day,
          const DayEntriesCompanion(sleepHours: Value(7)),
        );
        await expectSameAfterExchange();
        await mum.entries.save(
          child,
          day,
          const DayEntriesCompanion(sleepHours: Value(10)),
        );
        await dad.entries.save(
          child,
          day,
          const DayEntriesCompanion(sleepHours: Value(4)),
        );
        final result = await mum.look(await dad.export());
        expect(result.conflicts.single.kind, ConflictKind.sameSlot);
      },
    );

    test('изборът се пише в запис на избиращия, не в чужд', () async {
      final gran = Phone('баба');
      await gran.import(await dad.export());
      await gran.entries.save(
        child,
        day,
        const DayEntriesCompanion(sleepHours: Value(6)),
      );
      final aunt = Phone('леля');
      await aunt.import(await gran.export());
      final before = contentOf(await aunt.rows())['day_entries']!;
      final file = await mum.export();
      final conflict = (await aunt.look(file)).conflicts.single;
      expect(conflict.kind, ConflictKind.sameSlot);
      // Леля няма свой запис за деня и избира по-стария отговор.
      final other = conflict.suggested == MergeSide.mine
          ? MergeSide.theirs
          : MergeSide.mine;
      await aunt.import(file, MergeAnswers(conflicts: {conflict.key: other}));
      final after = contentOf(await aunt.rows())['day_entries']!;
      for (final id in before.keys) {
        expect(after[id], before[id], reason: 'чуждият запис е същият');
      }
      final entries = await aunt.entries.forChild(child);
      expect(entries, hasLength(3));
      final own = entries.singleWhere((e) => e.author == 'леля');
      expect(own.deviceId, aunt.deviceId);
      expect(entryFor(entries, day)!.sleepHours, own.sleepHours);
      expect((await aunt.look(file)).isEmpty, isTrue);
    });

    test('два чужди записа от различни файлове също се сравняват', () async {
      final gran = Phone('баба');
      await gran.import(await mum.export());
      await dad.entries.save(
        child,
        day,
        const DayEntriesCompanion(sleepHours: Value(5)),
      );
      final result = await gran.look(await dad.export());
      expect(result.conflicts.single.kind, ConflictKind.sameSlot);
    });

    test('допълващи се отговори не се питат', () async {
      await dad.entries.save(
        child,
        day,
        const DayEntriesCompanion(awakenings: Value(2)),
      );
      final result = await mum.look(await dad.export());
      expect(result.conflicts, isEmpty);
      expect(result.sharedDays, 1);
    });

    test('същото количество на друг език или с друг знак не се пита', () async {
      final item = await mum.addPlanItem(child);
      await dad.import(await mum.export());
      Future<List<ConflictKind>> asked(
        String atMum,
        String atDad, {
        String? planned,
        String? plannedAtDad,
      }) async {
        for (final (phone, amount, dose) in [
          (mum, atMum, planned),
          (dad, atDad, plannedAtDad),
        ]) {
          final plan = (await phone.plan.byId(item))!;
          await phone.intakes.mark(
            plan,
            day,
            const ClockTime(8, 0),
            IntakeStatus.given,
          );
          final mark = (await phone.intakes.forChild(child)).single;
          await phone.intakes.patch(
            mark.id,
            IntakesCompanion(
              actualAmount: Value(amount),
              doseAmount: Value(dose),
            ),
          );
        }
        final result = await mum.look(await dad.export());
        return [for (final conflict in result.conflicts) conflict.kind];
      }

      expect(await asked('5 капки', '5 drops'), isEmpty);
      expect(await asked('2,5 ml', '2.5 ml'), isEmpty);
      expect(
        await asked('5 ml', '5 ml', planned: '2,5', plannedAtDad: '2.5'),
        isEmpty,
      );
      for (final (atMum, atDad) in [
        ('5 капки', '6 drops'),
        ('5 капки', '5 ml'),
      ]) {
        expect(await asked(atMum, atDad), [
          ConflictKind.sameSlot,
        ], reason: '$atMum и $atDad');
      }
    });

    test('един и същ прием, отбелязан различно, се пита', () async {
      final item = await mum.addPlanItem(child);
      await dad.import(await mum.export());
      for (final (phone, status) in [
        (mum, IntakeStatus.missed),
        (dad, IntakeStatus.given),
      ]) {
        await phone.intakes.mark(
          (await phone.plan.byId(item))!,
          day,
          const ClockTime(8, 0),
          status,
        );
      }
      final result = await mum.look(await dad.export());
      expect(result.conflicts.single.key.table, 'intakes');
    });
  });

  test('записи с час в бъдещето се броят за предупреждение', () async {
    final (child, _) = await shared();
    await dad.addEpisode(child, Phone.now.add(const Duration(days: 2)));
    expect((await mum.look(await dad.export())).future, 1);
    await dad.addEpisode(child, Phone.now.subtract(const Duration(days: 2)));
    expect((await mum.look(await dad.export())).future, 1);
  });

  group('сгрешен часовник', () {
    test('променен запис с час от утре не скрива следваща промяна', () async {
      final (_, episode) = await shared();
      final now = Phone.now;
      Phone.now = now.add(const Duration(days: 1));
      await mum.episodes.patch(
        episode,
        const EpisodesCompanion(note: Value('от утре')),
      );
      final file = await mum.export();
      Phone.now = now;
      await dad.import(file);
      // И двамата променят наново, вече с верен час.
      await mum.episodes.patch(
        episode,
        const EpisodesCompanion(note: Value('на мама')),
      );
      for (final note in ['едно', 'две']) {
        await dad.episodes.patch(episode, EpisodesCompanion(note: Value(note)));
      }
      expect((await dad.look(await mum.export())).conflicts, hasLength(1));
      expect((await mum.look(await dad.export())).conflicts, hasLength(1));
    });

    test('друг запис с верен час не минава за видян', () async {
      final (child, episode) = await shared();
      final now = Phone.now;
      Phone.now = now.add(const Duration(days: 1));
      await mum.addEpisode(child, start.add(const Duration(days: 3)));
      final file = await mum.export();
      Phone.now = now;
      await dad.import(file);
      await mum.episodes.patch(
        episode,
        const EpisodesCompanion(note: Value('на мама')),
      );
      for (final note in ['едно', 'две']) {
        await dad.episodes.patch(episode, EpisodesCompanion(note: Value(note)));
      }
      expect((await dad.look(await mum.export())).conflicts, hasLength(1));
    });

    test('бъдещият час не минава на другия телефон', () async {
      final (child, episode) = await shared();
      final now = Phone.now;
      Phone.now = now.add(const Duration(days: 400));
      await mum.episodes.patch(
        episode,
        const EpisodesCompanion(note: Value('мама')),
      );
      await mum.addEpisode(child, start.add(const Duration(days: 3)));
      final file = await mum.export();
      Phone.now = now;
      await dad.episodes.patch(
        episode,
        const EpisodesCompanion(note: Value('татко')),
      );
      await dad.import(file);
      final limit = Phone.now.millisecondsSinceEpoch + 1;
      for (final row in (await dad.rows())[episodesTable]!.values) {
        expect(row.updatedAt, lessThanOrEqualTo(limit));
      }
    });
  });

  group('поправен часовник', () {
    /// Часовникът на мама е бил десет дни напред и вече е верен.
    Future<String> afterFix() async {
      final (child, _) = await shared();
      final now = Phone.now;
      Phone.now = now.add(const Duration(days: 10));
      await mum.entries.save(
        child,
        Day(2026, 12, 18),
        const DayEntriesCompanion(sleepHours: Value(8)),
      );
      Phone.now = now;
      return child;
    }

    final day = Day(2026, 12, 19);
    Future<void> answer(Phone who, String child, EpisodeDayStatus status) => who
        .entries
        .save(child, day, DayEntriesCompanion(episodeStatus: Value(status)));

    test('по-късният отговор на татко печели и на двата телефона', () async {
      final child = await afterFix();
      await answer(mum, child, EpisodeDayStatus.none);
      await answer(dad, child, EpisodeDayStatus.allRecorded);
      final fromMum = await mum.export(), fromDad = await dad.export();
      for (final (phone, file) in [(mum, fromDad), (dad, fromMum)]) {
        final seen = await phone.look(file);
        expect(seen.conflicts.single.kind, ConflictKind.sameSlot);
        await phone.import(file);
        final shown = entryFor(await phone.entries.forChild(child), day)!;
        expect(shown.episodeStatus, EpisodeDayStatus.allRecorded);
      }
    });

    test('различни поправки на един запис пак се питат', () async {
      final child = await afterFix();
      await mum.import(await dad.export());
      await dad.import(await mum.export());
      final id = (await mum.episodes.forChild(child)).single.id;
      await mum.episodes.patch(id, const EpisodesCompanion(note: Value('а')));
      await dad.episodes.patch(id, const EpisodesCompanion(note: Value('б')));
      final fromMum = await mum.export(), fromDad = await dad.export();
      expect((await mum.look(fromDad)).conflicts, hasLength(1));
      expect((await dad.look(fromMum)).conflicts, hasLength(1));
    });

    test('поправка на записа с бъдещ час стига до другия', () async {
      final child = await afterFix();
      await dad.import(await mum.export());
      await mum.entries.save(
        child,
        Day(2026, 12, 18),
        const DayEntriesCompanion(sleepHours: Value(6)),
      );
      final result = await dad.import(await mum.export());
      expect(result.conflicts, isEmpty);
      expect((await dad.entries.forChild(child)).single.sleepHours, 6);
    });
  });

  group('възможно повторение', () {
    late String child, atMum, atDad;

    setUp(() async {
      (child, _) = await shared();
      final evening = start.add(const Duration(days: 1));
      atMum = await mum.addEpisode(child, evening, note: 'от мама');
      atDad = await dad.addEpisode(
        child,
        evening.add(const Duration(minutes: 5)),
        minutes: null,
        note: 'от татко',
      );
      await dad.episodes.patch(
        atDad,
        const EpisodesCompanion(severity: Value(Severity.moderate)),
      );
      await dad.addAid(child, atDad, evening);
      await dad.episodes.parts.setForEpisode(
        (await dad.episodes.byId(atDad))!,
        {BodyPart.face, BodyPart.trunk},
      );
      await mum.episodes.parts.setForEpisode(
        (await mum.episodes.byId(atMum))!,
        {BodyPart.face},
      );
    });

    test('само се предлага; без отговор остават и двата', () async {
      final result = await mum.import(await dad.export());
      expect(result.duplicates, [(mineId: atMum, theirsId: atDad)]);
      expect(await mum.episodes.forChild(child), hasLength(3));
      expect((await mum.look(await dad.export())).duplicates, isEmpty);
    });

    test('„един е“ събира въведеното от двамата', () async {
      final file = await dad.export();
      await mum.import(
        file,
        MergeAnswers(sameEpisode: {(mineId: atMum, theirsId: atDad): true}),
      );
      final episodes = await mum.episodes.forChild(child);
      expect(episodes, hasLength(2));
      final joined = episodes.first;
      expect(joined.note, 'от мама\nот татко');
      expect(joined.severity, Severity.moderate);
      expect(joined.isOpen, isFalse);
      final aid = await mum.episodes.aid.forChild(child);
      expect(aid.single.episodeId, joined.id);
      final gone = (await mum.rows())[episodesTable]!.values.singleWhere(
        (row) => row.id != joined.id && {atMum, atDad}.contains(row.id),
      );
      expect(gone.isDeleted, isTrue);
      expect(gone['joined_into_id'], joined.id);
      final parts = await mum.episodes.parts.forChild(child);
      expect([
        for (final part in parts) part.part,
      ], unorderedEquals([BodyPart.face, BodyPart.trunk]));
      expect((await mum.look(file)).isEmpty, isTrue);
      final back = await dad.import(await mum.export());
      expect(back.conflicts, isEmpty);
      expect(back.duplicates, isEmpty);
      expect(await dad.rows(), await mum.rows());
    });

    test('различните отговори за един пристъп се избират по полета', () async {
      final day = start.add(const Duration(days: 5));
      final a = await mum.addEpisode(child, day);
      final b = await dad.addEpisode(child, day, type: EpisodeType.plegia);
      await mum.episodes.patch(
        a,
        const EpisodesCompanion(
          severity: Value(Severity.mild),
          pain: Value(true),
        ),
      );
      await dad.episodes.patch(
        b,
        const EpisodesCompanion(
          severity: Value(Severity.severe),
          place: Value(Place.away),
        ),
      );
      final pair = (mineId: a, theirsId: b);
      final file = await dad.export();
      final same = MergeAnswers(
        sameEpisode: {pair: true, (mineId: atMum, theirsId: atDad): false},
      );
      final join = (await mum.look(file, same)).joins[pair]!;
      expect(
        {for (final clash in join.fields) clash.key.column},
        {'type', 'severity'},
      );
      FieldKey field(String column) =>
          (table: episodesTable, id: join.key.id, column: column);
      for (final (type, severity) in [
        (MergeSide.mine, MergeSide.theirs),
        (MergeSide.theirs, MergeSide.mine),
      ]) {
        final phone = Phone('мама');
        await phone.import(await mum.export());
        final joined = same.copyWith(
          fields: {field('type'): type, field('severity'): severity},
        );
        await phone.import(file, joined);
        final episode = (await phone.episodes.byId(join.key.id))!;
        final mineType = type == MergeSide.mine;
        expect(
          episode.type,
          mineType ? EpisodeType.dystonia : EpisodeType.plegia,
        );
        expect(episode.severity, mineType ? Severity.severe : Severity.mild);
        expect(episode.pain, isTrue);
        expect(episode.place, Place.away);
        // Отпадналото и от двамата е в историята, с автора си.
        final lost = <String, Object?>{};
        // Другият запис е изтрит, но пази своето; оттам го чете „История“.
        final twin = (await phone
            .rows())[episodesTable]![join.key.id == a ? b : a]!;
        expect(twin['joined_into_id'], join.key.id);
        for (final column in ['type', 'severity']) {
          lost['${twin['author']} $column'] = twin[column];
        }
        for (final edit in await phone.episodes.history(episode.id)) {
          for (final MapEntry(:key, :value) in edit.before.entries) {
            if (value != null && {'type', 'severity'}.contains(key)) {
              lost['${edit.author} $key'] = value;
            }
          }
        }
        expect(
          lost,
          containsPair(
            mineType ? 'татко type' : 'мама type',
            mineType ? EpisodeType.plegia.name : EpisodeType.dystonia.name,
          ),
        );
        expect(
          lost,
          containsPair(
            mineType ? 'мама severity' : 'татко severity',
            mineType ? Severity.mild.name : Severity.severe.name,
          ),
        );
        expect((await phone.look(file)).isEmpty, isTrue);
      }
    });

    test('разлика само в секундите не се пита', () async {
      final day = start.add(const Duration(days: 5));
      final a = await mum.addEpisode(
        child,
        day.add(const Duration(seconds: 20)),
      );
      final b = await dad.addEpisode(
        child,
        day.add(const Duration(seconds: 5)),
      );
      final pair = (mineId: a, theirsId: b);
      final same = MergeAnswers(sameEpisode: {pair: true});
      final result = await mum.import(await dad.export(), same);
      final join = result.joins[pair]!;
      expect(join.fields, isEmpty);
      final joined = (await mum.episodes.byId(join.key.id))!;
      // Предложеното: по-ранното начало с края си.
      expect(joined.startedAt, day.add(const Duration(seconds: 5)));
      expect(joined.endedAt, day.add(const Duration(minutes: 40, seconds: 5)));
    });

    test('помощ към събран и после изтрит пристъп се пита', () async {
      await mum.import(
        await dad.export(),
        MergeAnswers(sameEpisode: {(mineId: atMum, theirsId: atDad): true}),
      );
      await mum.episodes.remove(atMum);
      final before = (await mum.episodes.aid.forChild(child)).length;
      expect(before, 0);
      final late = await dad.addAid(
        child,
        atDad,
        start.add(const Duration(days: 1, minutes: 20)),
      );
      final fromMum = await mum.export(), fromDad = await dad.export();
      for (final (phone, file, live) in [
        (mum, fromDad, MergeSide.theirs),
        (dad, fromMum, MergeSide.mine),
      ]) {
        final conflict = (await phone.look(file)).conflicts.single;
        expect(conflict.kind, ConflictKind.deleted);
        expect(conflict.key, (table: episodesTable, id: atDad));
        expect(conflict.suggested, live);
      }
      await expectSameAfterExchange();
      for (final phone in [mum, dad]) {
        final aid = (await phone.episodes.aid.byId(late))!;
        expect(aid.episodeId, atDad);
        expect(await phone.episodes.byId(atDad), isNotNull);
      }
    });

    test('начало и край на един пристъп се избират заедно', () async {
      final day = start.add(const Duration(days: 5));
      final a = await mum.addEpisode(child, day);
      final b = await dad.addEpisode(
        child,
        day.subtract(const Duration(minutes: 5)),
        minutes: 3,
      );
      final pair = (mineId: a, theirsId: b);
      final file = await dad.export();
      final same = MergeAnswers(sameEpisode: {pair: true});
      final clash = (await mum.look(file, same)).joins[pair]!.fields.single;
      expect(clash.columns, containsAll(['started_at', 'ended_at']));
      await mum.import(
        file,
        same.copyWith(fields: {clash.key: MergeSide.mine}),
      );
      final joined = (await mum.episodes.byId(clash.key.id))!;
      expect(joined.startedAt, day);
      expect(joined.endedAt, day.add(const Duration(minutes: 40)));
    });

    test('добавеното после към събрания пристъп отива при общия', () async {
      await mum.import(
        await dad.export(),
        MergeAnswers(sameEpisode: {(mineId: atMum, theirsId: atDad): true}),
      );
      final joined = (await mum.episodes.forChild(child)).first.id;
      final gone = joined == atMum ? atDad : atMum;
      // Татко още не знае за събирането, ако махнатият е неговият.
      final late = Phone('баба');
      await late.import(await dad.export());
      await late.import(await mum.export());
      await dad.addAid(
        child,
        atDad,
        start.add(const Duration(days: 1, minutes: 20)),
      );
      for (final phone in [mum, late]) {
        final result = await phone.import(await dad.export());
        expect(result.conflicts, isEmpty);
        final aid = await phone.episodes.aid.forChild(child);
        expect(aid, hasLength(2));
        expect({for (final given in aid) given.episodeId}, {joined});
        expect((await phone.rows())[episodesTable]![gone]!.isDeleted, isTrue);
      }
    });

    test('и двамата казват „един е“: резултатът е еднакъв', () async {
      final fromMum = await mum.export(), fromDad = await dad.export();
      await mum.import(
        fromDad,
        MergeAnswers(sameEpisode: {(mineId: atMum, theirsId: atDad): true}),
      );
      await dad.import(
        fromMum,
        MergeAnswers(sameEpisode: {(mineId: atDad, theirsId: atMum): true}),
      );
      expect(contentOf(await mum.rows()), contentOf(await dad.rows()));
    });

    test('близко начало се пита и при друг вид, далечното не', () async {
      final day = start.add(const Duration(days: 5));
      await mum.addEpisode(child, day, type: EpisodeType.plegia);
      final other = await dad.addEpisode(
        child,
        day.add(const Duration(minutes: 9)),
      );
      final later = await dad.addEpisode(
        child,
        day.add(const Duration(hours: 2)),
        type: EpisodeType.plegia,
      );
      final result = await mum.look(await dad.export());
      final offered = [for (final pair in result.duplicates) pair.theirsId];
      expect(offered, contains(other));
      expect(offered, isNot(contains(later)));
    });

    test('голямо застъпване се пита и при друг вид', () async {
      final day = start.add(const Duration(days: 5));
      await mum.addEpisode(child, day, minutes: 600, type: EpisodeType.plegia);
      final other = await dad.addEpisode(
        child,
        day.add(const Duration(hours: 1)),
        minutes: 500,
      );
      final result = await mum.look(await dad.export());
      expect([for (final p in result.duplicates) p.theirsId], contains(other));
    });

    test('след „не“ се предлага следващият близък', () async {
      final day = start.add(const Duration(days: 5));
      final near = await mum.addEpisode(child, day);
      final next = await mum.addEpisode(
        child,
        day.subtract(const Duration(minutes: 20)),
      );
      final theirs = await dad.addEpisode(
        child,
        day.add(const Duration(minutes: 2)),
      );
      final file = await dad.export();
      final first = (mineId: near, theirsId: theirs);
      expect((await mum.look(file)).duplicates, contains(first));
      final result = await mum.look(
        file,
        MergeAnswers(sameEpisode: {first: false}),
      );
      expect(
        result.duplicates,
        containsAll([first, (mineId: next, theirsId: theirs)]),
      );
    });

    test('събраният пристъп взима по-ранното начало с края си', () async {
      final day = start.add(const Duration(days: 5));
      final a = await mum.addEpisode(child, day, minutes: null);
      final b = await dad.addEpisode(
        child,
        day.subtract(const Duration(minutes: 9)),
        minutes: 5,
      );
      await mum.import(
        await dad.export(),
        MergeAnswers(sameEpisode: {(mineId: a, theirsId: b): true}),
      );
      final joined = (await mum.episodes.forChild(child))
          .firstWhere((e) => e.id == a || e.id == b);
      expect(joined.startedAt, day.subtract(const Duration(minutes: 9)));
      expect(joined.endedAt, day.subtract(const Duration(minutes: 4)));
    });
  });

  group('детето', () {
    late String atMum, atDad;

    setUp(() async {
      atMum = await mum.addChild('Първо');
      atDad = await dad.addChild('Първо', Day(2019, 5, 4));
      await mum.addEpisode(atMum, start);
      await dad.addEpisode(atDad, start.add(const Duration(days: 1)));
      await mum.children.patch(
        atMum,
        const ChildrenCompanion(allergies: Value('пеницилин')),
      );
      await dad.children.patch(
        atDad,
        const ChildrenCompanion(
          contacts: Value('д-р Примеров'),
          contactList: Value([EmergencyContact(name: 'Б', phone: '112')]),
        ),
      );
    });

    test('добавено поотделно не се слива без отговор', () async {
      final result = await mum.look(await dad.export());
      expect(result.children.single.recognized, isFalse);
      expect(result.children.single.mine, isNull);
      expect(result.added, 2, reason: 'ново дете и неговият пристъп');
    });

    test('„същото“ събира записите и се помни и на двата телефона', () async {
      await mum.import(
        await dad.export(),
        MergeAnswers(children: {atDad: atMum}),
      );
      final children = (await mum.children.allWithDeleted());
      expect(children.single.id, atMum);
      expect(children.single.allergies, 'пеницилин');
      expect(children.single.contacts, 'д-р Примеров');
      expect(children.single.contactList, hasLength(1));
      expect(await mum.episodes.forChild(atMum), hasLength(2));
      expect((await mum.look(await dad.export())).isEmpty, isTrue);

      // Татко не е питан: връзката идва с архива.
      final back = await dad.import(await mum.export());
      expect(back.children.single.recognized, isTrue);
      final child = (await dad.children.allWithDeleted()).single;
      expect(child.id, atDad);
      expect(child.allergies, 'пеницилин');
      expect(await dad.episodes.forChild(atDad), hasLength(2));
      expect((await mum.look(await dad.export())).isEmpty, isTrue);
    });

    test('нова връзка с различни данни се пита поле по поле', () async {
      // Само татко е пипал алергиите и часовата история не помага.
      await dad.children.patch(
        atDad,
        const ChildrenCompanion(allergies: Value('няма известни')),
      );
      final link = {atDad: atMum};
      final file = await dad.export();
      final conflict = (await mum.look(
        file,
        MergeAnswers(children: link),
      )).conflicts.single;
      expect(conflict.key, (table: childrenTable, id: atMum));
      final field = conflict.fields.single.key;
      expect(field.column, 'allergies');
      await mum.import(
        file,
        MergeAnswers(children: link, fields: {field: MergeSide.mine}),
      );
      expect((await mum.children.byId(atMum))!.allergies, 'пеницилин');
      final back = await dad.import(await mum.export());
      expect(back.conflicts, isEmpty, reason: 'вече е решено');
      expect((await dad.children.byId(atDad))!.allergies, 'пеницилин');
    });

    test('нова връзка: промяна само от единия не минава без въпрос', () async {
      final a = await mum.addChild('Второ', Day(2022, 1, 1));
      final b = await dad.addChild('Второ', Day(2022, 1, 2));
      await dad.children.patch(
        b,
        ChildrenCompanion(birthDate: Value(Day(2022, 1, 3))),
      );
      final result = await mum.look(
        await dad.export(childIds: {b}),
        MergeAnswers(children: {b: a}),
      );
      expect(result.conflicts.single.fields.single.key.column, 'birth_date');
    });

    test('архив на едно дете не носи другото', () async {
      final second = await mum.addChild('Второ', Day(2022, 1, 1));
      await mum.addEpisode(second, start);
      final file = await mum.open(await mum.export(childIds: {second}));
      expect(file.rows[childrenTable]!.keys, [second]);
      expect(
        file.rows[episodesTable]!.values.map((row) => row.childId).toSet(),
        {second},
      );
      expect(file.sync.seen.keys, [second]);
    });
  });

  group('окончателно изтрито дете', () {
    late String child, episode;
    late List<int> old;

    setUp(() async {
      (child, episode) = await shared();
      old = await mum.export();
      await mum.children.deleteForever(child);
    });

    test('не се връща от по-стар архив', () async {
      final before = await mum.rows();
      final result = await mum.look(Uint8List.fromList(old));
      expect(result.erasedHere.single.id, child);
      expect(result.isEmpty, isTrue);
      expect(result.children, isEmpty);
      await mum.import(Uint8List.fromList(old));
      expect(await mum.rows(), before);
      expect(await mum.children.deletedForever(), hasLength(1));
    });

    test('връща се само по избор; отмяната пак го маха', () async {
      final result = await mum.import(
        Uint8List.fromList(old),
        MergeAnswers(returnedChildren: {child}),
      );
      expect(result.returned, {child});
      expect(await mum.episodes.byId(episode), isNotNull);
      expect(await mum.children.deletedForever(), isEmpty);
      await mum.service.undoLast((await mum.undo.read())!);
      expect((await mum.rows())[childrenTable], isEmpty);
      expect(await mum.children.deletedForever(), hasLength(1));
    });

    test('белегът идва с архива, но не трие дете на другия телефон', () async {
      final other = await mum.addChild('Второ', Day(2022, 1, 1));
      final file = await mum.export();
      final result = await dad.import(file);
      expect(result.erasedThere.single.id, child);
      expect(await dad.children.byId(child), isNotNull);
      expect(await dad.children.byId(other), isNotNull);
      expect(await dad.children.deletedForever(), isEmpty);
    });

    test('белегът важи и на нов телефон', () async {
      await mum.addChild('Второ', Day(2022, 1, 1));
      final phone = Phone('нов');
      await phone.import(await mum.export());
      final result = await phone.look(Uint8List.fromList(old));
      expect(result.erasedHere.single.id, child);
      expect(result.isEmpty, isTrue);
    });

    test('архив само на едно дете не издава другите', () async {
      await mum.addChild('Второ', Day(2022, 1, 1));
      final third = await mum.addChild('Трето', Day(2023, 1, 1));
      final file = await mum.open(await mum.export(childIds: {third}));
      expect(file.deletedChildren, isEmpty);
    });

    test('отмяна на внасяне не връща изтрито след него дете', () async {
      final undo = (await dad.undo.read())!;
      await dad.children.deleteForever(child);
      await dad.service.undoLast(undo);
      expect((await dad.rows())[childrenTable], isEmpty);
      expect((await dad.rows())[episodesTable], isEmpty);
      expect(await dad.children.deletedForever(), hasLength(1));
    });
  });

  test('отстъпилата версия остава в историята', () async {
    final (_, episode) = await shared();
    await mum.episodes.patch(
      episode,
      const EpisodesCompanion(note: Value('от мама')),
    );
    for (final note in ['едно', 'две']) {
      await dad.episodes.patch(episode, EpisodesCompanion(note: Value(note)));
    }
    await mum.import(await dad.export());
    expect((await mum.episodes.byId(episode))!.note, 'две');
    expect([
      for (final change in await mum.episodes.history(episode)) change.before,
    ], contains(equals({'note': 'от мама'})));
    // Белегът е само за реда от сливането, не за поправките на родителите.
    final edits = (await mum.rows())[historyTable]!.values.where(
      (edit) => edit['record_id'] == episode,
    );
    final merged = edits.singleWhere((edit) => edit['from_import'] == 1);
    expect(merged['before'], contains('от мама'));
    expect(merged['author'], 'мама');
    expect(edits.where((edit) => edit['from_import'] == 0), isNotEmpty);
  });

  test('връзката „продължение на“ минава и при събиране на пристъпи', () async {
    final (child, _) = await shared();
    final evening = start.add(const Duration(days: 1));
    final atMum = await mum.addEpisode(child, evening);
    final next = await mum.addEpisode(
      child,
      evening.add(const Duration(hours: 5)),
    );
    await mum.episodes.patch(
      next,
      EpisodesCompanion(continuesEpisodeId: Value(atMum)),
    );
    final atDad = await dad.addEpisode(child, evening);
    final pair = (mineId: atDad, theirsId: atMum);
    await dad.import(
      await mum.export(),
      MergeAnswers(sameEpisode: {pair: true}),
    );
    final kept = (await dad.episodes.forChild(child))
        .firstWhere((e) => e.startedAt == evening);
    final linked = (await dad.episodes.byId(next))!;
    expect(linked.continuesEpisodeId, kept.id);
    checkReferences(await dad.rows());
  });

  test('запис със същия id при друго дете се отказва', () async {
    final (child, episode) = await shared();
    final second = await dad.addChild('Второ', Day(2022, 1, 1));
    expect(child, isNot(second));
    await dad.db.customStatement(
      'UPDATE episodes SET child_id = ? WHERE id = ?',
      [second, episode],
    );
    final before = await mum.rows();
    await expectLater(
      mum.import(await dad.export()),
      failsWith(BackupProblem.invalidContent),
    );
    expect(await mum.rows(), before);
  });

  test('знанието за другите телефони се пази и чете', () {
    const state = SyncState();
    final more = state
        .plus('a', seen: {'x': 5}, sameAs: {'b', 'a'})
        .plus('a', seen: {'x': 3, 'y': 1});
    expect(more.seen, {
      'a': {'x': 5, 'y': 1},
    });
    expect(more.sameAs, {
      'a': {'b'},
    });
    expect(SyncState.fromJson(more.toJson()).toJson(), more.toJson());
    expect(SyncState.fromJson('друго').seen, isEmpty);
  });

  test('записаното от другия родител пази автора си', () async {
    final (_, episode) = await shared();
    final row = await dad.db
        .customSelect(
          'SELECT author FROM episodes WHERE id = ?',
          variables: [Variable<String>(episode)],
        )
        .getSingle();
    expect(row.data['author'], 'мама');
  });
}
