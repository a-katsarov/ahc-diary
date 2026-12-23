// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/backup/archive_content.dart';
import 'package:ahc_diary/data/backup/archive_videos.dart';
import 'package:ahc_diary/data/backup/backup_failure.dart';
import 'package:ahc_diary/data/backup/diary_rows.dart';
import 'package:ahc_diary/data/backup/merge.dart';
import 'package:ahc_diary/data/backup/patient_archive.dart';
import 'package:ahc_diary/data/backup/patient_doubts.dart';
import 'package:ahc_diary/data/backup/sync_state.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/data/video/video_service.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../video/video_support.dart';
import 'backup_support.dart';

/// Кога лекарят е отбелязал съгласието.
final consentTime = DateTime.utc(2026, 12, 20, 7, 45);

extension on Phone {
  Future<MergeResult> importPatient(Uint8List file) async {
    final preview = await service.previewPatient(await open(file));
    await service.applyPatient(preview, consentAt: consentTime);
    return preview.result;
  }

  Future<List<Child>> patients() async => [
    for (final child in await children.allWithDeleted())
      if (child.isPatient) child,
  ];

  Future<List<Child>> own() async => [
    for (final child in await children.allWithDeleted())
      if (!child.isPatient) child,
  ];
}

void main() {
  late Phone parent, doctor;
  final start = DateTime.utc(2026, 12, 18, 15);
  setUp(() {
    Phone.now = DateTime.utc(2026, 12, 20, 8);
    parent = Phone('мама');
    doctor = Phone('лекар');
  });

  test('пациентът е пълен, с дата и съгласие, и не е собствено дете', () async {
    final child = await parent.fill();
    await doctor.importPatient(await parent.export());
    final patient = (await doctor.patients()).single;
    expect(patient.id, patientRecordId(child));
    expect(patient.archiveDate, Day(2026, 12, 20));
    expect(patient.consentConfirmedAt, consentTime);
    expect(await doctor.own(), isEmpty);
    final theirs = await parent.rows(), mine = await doctor.rows();
    for (final table in backupTables) {
      expect(mine[table], hasLength(theirs[table]!.length), reason: table);
    }
    checkReferences(mine);
  });

  test('всеки запис на пациента е само за четене', () async {
    await parent.fill();
    await doctor.importPatient(await parent.export());
    final patient = (await doctor.patients()).single;
    final before = await doctor.rows();
    final readOnly = throwsA(isA<ReadOnlyChildException>());
    final episode = (await doctor.episodes.forChild(patient.id)).first;
    final item = (await doctor.plan.forChild(patient.id)).first;
    final day = Day(2026, 12, 2);
    for (final attempt in <Future<Object?> Function()>[
      () => doctor.addEpisode(patient.id, start),
      () => doctor.episodes.patch(
        episode.id,
        const EpisodesCompanion(note: Value('x')),
      ),
      () => doctor.episodes.remove(episode.id),
      () =>
          doctor.episodes.parts.setForEpisode(episode, BodyPart.values.toSet()),
      () => doctor.addAid(patient.id, episode.id, start),
      () => doctor.entries.save(
        patient.id,
        day,
        const DayEntriesCompanion(note: Value('x')),
      ),
      () => doctor.states.save(
        patient.id,
        day,
        StateKind.weakness,
        grade: StateGrade.mild,
        parts: const {},
        dayParts: const {},
      ),
      () => doctor.exposures.setFactor(patient.id, day, 'water', present: true),
      () => doctor.intakes.mark(item, day, null, IntakeStatus.given),
      () => doctor.children.patch(
        patient.id,
        const ChildrenCompanion(name: Value('x')),
      ),
      () => doctor.children.remove(patient.id),
    ]) {
      await expectLater(attempt(), readOnly);
    }
    expect(await doctor.rows(), before);
  });

  test('по-нов архив обновява същия пациент', () async {
    final child = await parent.addChild();
    final episode = await parent.addEpisode(child, start);
    await doctor.importPatient(await parent.export());

    Phone.now = DateTime.utc(2026, 12, 23, 8);
    await parent.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(Severity.severe)),
    );
    await parent.addEpisode(child, start.add(const Duration(days: 4)));
    final preview = await doctor.service.previewPatient(
      await doctor.open(await parent.export()),
    );
    expect(preview.result.children.single.recognized, isTrue);
    expect(preview.result.conflicts, isEmpty);
    expect(preview.result.added, 1);
    expect(preview.result.updated, hasLength(1));
    await doctor.service.applyPatient(preview, consentAt: consentTime);

    final patient = (await doctor.patients()).single;
    expect(patient.archiveDate, Day(2026, 12, 23));
    final episodes = await doctor.episodes.forChild(patient.id);
    expect(episodes, hasLength(2));
    expect(episodes.last.severity, Severity.severe);
  });

  test('по-стар архив не връща нищо назад', () async {
    final child = await parent.addChild();
    final episode = await parent.addEpisode(child, start);
    final older = await parent.export();
    Phone.now = DateTime.utc(2026, 12, 23, 8);
    await parent.episodes.patch(
      episode,
      const EpisodesCompanion(severity: Value(Severity.severe)),
    );
    await parent.addEpisode(child, start.add(const Duration(days: 4)));
    await doctor.importPatient(await parent.export());
    final before = contentOf(await doctor.rows())..remove(childrenTable);

    final preview = await doctor.service.previewPatient(
      await doctor.open(older),
    );
    expect(preview.result.isEmpty, isTrue);
    await doctor.service.applyPatient(preview, consentAt: consentTime);
    expect(contentOf(await doctor.rows())..remove(childrenTable), before);
    expect((await doctor.patients()).single.archiveDate, Day(2026, 12, 23));
  });

  test('същият архив пак: само новата дата, без конфликт', () async {
    final child = await parent.fill();
    await doctor.importPatient(await parent.export());
    Phone.now = DateTime.utc(2026, 12, 24, 8);
    await doctor.importPatient(await parent.export());
    final patient = (await doctor.patients()).single;
    expect(patient.archiveDate, Day(2026, 12, 24));
    expect(patient.id, patientRecordId(child));
    expect(patient.revision, 1);
  });

  group('едно и също дете е и собствено, и пациент', () {
    late String child;
    late Uint8List archive;
    setUp(() async {
      child = await parent.fill();
      archive = await parent.export();
    });

    Future<void> expectBoth() async {
      final own = (await doctor.own()).single;
      final patient = (await doctor.patients()).single;
      expect(own.id, child);
      expect(own.archiveDate, isNull);
      expect(patient.id, patientRecordId(child));
      final rows = await doctor.rows();
      checkReferences(rows);
      final theirs = await parent.rows();
      for (final table in backupTables) {
        expect(
          rows[table],
          hasLength(2 * theirs[table]!.length),
          reason: table,
        );
      }
      // Собственото може да се променя, пациентът не.
      await doctor.addEpisode(own.id, start);
      await expectLater(
        doctor.addEpisode(patient.id, start),
        throwsA(isA<ReadOnlyChildException>()),
      );
    }

    test('първо собствено, после пациент', () async {
      await doctor.import(archive);
      final before = await readRows(doctor.db, childIds: {child});
      await doctor.importPatient(archive);
      expect(await readRows(doctor.db, childIds: {child}), before);
      await expectBoth();
    });

    test('първо пациент, после собствено', () async {
      await doctor.importPatient(archive);
      final id = patientRecordId(child);
      final before = await readRows(doctor.db, childIds: {id});
      await doctor.import(archive);
      expect(await readRows(doctor.db, childIds: {id}), before);
      await expectBoth();
    });

    test('архив на всички не изнася пациента', () async {
      await doctor.import(archive);
      await doctor.importPatient(archive);
      final content = await parent.open(await doctor.export());
      expect(content.rows[childrenTable]!.keys, [child]);
    });

    test('изтритият пациент не засяга собственото', () async {
      await doctor.import(archive);
      await doctor.importPatient(archive);
      final before = await readRows(doctor.db, childIds: {child});
      await doctor.children.deleteForever(patientRecordId(child));
      expect(await readRows(doctor.db), before);
    });
  });

  test('отмяна на внасянето връща предишния архив', () async {
    final child = await parent.addChild();
    await parent.addEpisode(child, start);
    await doctor.importPatient(await parent.export());
    final before = await doctor.rows();
    Phone.now = DateTime.utc(2026, 12, 23, 8);
    await parent.addEpisode(child, start.add(const Duration(days: 4)));
    await doctor.importPatient(await parent.export());
    await doctor.service.undoLast((await doctor.undo.read())!);
    expect(await doctor.rows(), before);
  });

  test('решението за деня сочи към записа с номера на пациента', () {
    final rows = emptyRows();
    rows['day_entries']!['a'] = {
      'id': 'a',
      'child_id': 'c',
      'device_id': 'd',
      'status_decision': '{"b":"none"}',
    };
    final file = ArchiveContent(
      exportedAt: consentTime,
      deviceId: 'd',
      author: null,
      sync: const SyncState(),
      rows: rows,
    );
    final row = asPatientArchive(file, const {}).rows['day_entries']!.values;
    expect(row.single['status_decision'], '{"${patientRecordId('b')}":"none"}');
    expect(row.single['device_id'], 'd');
  });

  test('без час на съгласието пациент не се записва', () async {
    await parent.addChild();
    final preview = await doctor.service.previewPatient(
      await doctor.open(await parent.export()),
    );
    expect(() => doctor.service.apply(preview), throwsArgumentError);
    expect(await doctor.patients(), isEmpty);
  });

  test('часът на архива се пази точно, старият не го връща', () async {
    final child = await parent.addChild();
    Phone.now = DateTime.utc(2026, 12, 20, 8);
    final older = await parent.export();
    Phone.now = DateTime.utc(2026, 12, 20, 18);
    final newer = await parent.export();
    final id = patientRecordId(child);
    int? known() => SyncState.read(doctor.settings).exportedAt[id];
    await doctor.importPatient(newer);
    final at = (await doctor.open(newer)).exportedAt.millisecondsSinceEpoch;
    expect(known(), at);
    await doctor.importPatient(older);
    expect(known(), at);
    // Не излиза оттук с архив.
    final own = await doctor.addChild();
    final content = await doctor.open(await doctor.export());
    expect(content.sync.exportedAt, isEmpty);
    expect(content.rows[childrenTable]!.keys, [own]);
  });

  group('два архива към един лекар', () {
    late Phone dad;
    late String child, episode;
    setUp(() async {
      dad = Phone('татко');
      child = await parent.addChild();
      episode = await parent.addEpisode(child, start);
      await dad.import(await parent.export());
      // Двамата променят едно и също, без да са се виждали.
      await parent.episodes.patch(
        episode,
        const EpisodesCompanion(severity: Value(Severity.mild)),
      );
      await dad.episodes.patch(
        episode,
        const EpisodesCompanion(severity: Value(Severity.severe)),
      );
      // И записват един пристъп поотделно.
      final evening = start.add(const Duration(days: 1));
      await parent.addEpisode(child, evening);
      await dad.addEpisode(child, evening.add(const Duration(minutes: 5)));
    });

    test('без въпроси, без подпис на лекаря, по-новото печели', () async {
      // Различни отговори за един ден, отделни добавки и изтриване.
      final day = Day(2026, 12, 18);
      await parent.entries.save(
        child,
        day,
        const DayEntriesCompanion(episodeStatus: Value(EpisodeDayStatus.none)),
      );
      await dad.entries.save(
        child,
        day,
        const DayEntriesCompanion(
          episodeStatus: Value(EpisodeDayStatus.mayHaveMissed),
          note: Value('татко'),
        ),
      );
      await parent.addPlanItem(child);
      await dad.addAid(child, episode, start.add(const Duration(minutes: 9)));
      final results = <DiaryRows>[];
      for (final order in [
        [parent, dad],
        [dad, parent],
      ]) {
        final phone = Phone('лекар');
        for (final from in order) {
          final result = await phone.importPatient(await from.export());
          expect(result.conflicts, isEmpty);
          expect(result.duplicates, isEmpty);
        }
        final id = patientRecordId(child);
        final episodes = await phone.episodes.forChild(id);
        // И двата записа за вечерта остават.
        expect(episodes, hasLength(3));
        expect(
          episodes
              .singleWhere((e) => e.id == patientRecordId(episode))
              .severity,
          Severity.severe,
        );
        final rows = await phone.rows();
        expect(doubtsIn(rows, consentTime), (episodes: 1, answers: 1));
        for (final table in rows.entries) {
          for (final row in table.value.values) {
            expect(row.deviceId, isNot(phone.deviceId), reason: table.key);
          }
        }
        results.add(rows);
      }
      // Редът на двата архива не променя нито един ред.
      expect(contentOf(results.last), contentOf(results.first));
    });

    test(
      'изтрит пристъп с даденото от другия остава, с всичко към него',
      () async {
        await dad.addAid(child, episode, start.add(const Duration(minutes: 9)));
        await parent.episodes.parts.setForEpisode(
          (await parent.episodes.byId(episode))!,
          {BodyPart.leftArm},
        );
        final withParts = await parent.export();
        await parent.episodes.remove(episode);
        final deleted = await parent.export();
        final withAid = await dad.export();
        for (final order in [
          [withAid, deleted],
          [withParts, deleted, withAid],
          [deleted, withAid, deleted],
        ]) {
          final phone = Phone('лекар');
          for (final file in order) {
            expect((await phone.importPatient(file)).conflicts, isEmpty);
          }
          final id = patientRecordId(child);
          final left = await phone.episodes.forChild(id);
          expect(left.map((e) => e.id), contains(patientRecordId(episode)));
          expect(await phone.episodes.aid.forChild(id), hasLength(1));
          expect((await phone.episodes.parts.forChild(id)).map((p) => p.part), [
            BodyPart.leftArm,
          ]);
          checkReferences(await phone.rows());
        }
      },
    );

    test('изтрит пристъп, който другият е виждал целия, си отива', () async {
      await doctor.importPatient(await dad.export());
      await parent.import(await dad.export());
      await parent.episodes.remove(episode);
      await doctor.importPatient(await parent.export());
      final left = await doctor.episodes.forChild(patientRecordId(child));
      expect(left.map((e) => e.id), isNot(contains(patientRecordId(episode))));
    });
  });

  group('номер, който е вече в другия дневник, отказва файла', () {
    /// Същият архив, но с номера на пациента: направен е нарочно.
    Future<ArchiveContent> forged(Uint8List file) async {
      final content = await doctor.open(file);
      final renamed = asPatientArchive(content, const {});
      return ArchiveContent(
        exportedAt: content.exportedAt,
        deviceId: content.deviceId,
        author: content.author,
        sync: content.sync,
        rows: renamed.rows,
      );
    }

    test('пациентът не се презаписва от „собствен“ архив', () async {
      await parent.fill();
      final file = await parent.export();
      await doctor.importPatient(file);
      final before = await doctor.rows();
      await expectLater(
        doctor.service.preview(await forged(file)),
        failsWith(BackupProblem.invalidContent),
      );
      expect(await doctor.rows(), before);
    });

    test('собственото не се презаписва от архив за пациент', () async {
      await parent.fill();
      final file = await parent.export();
      await doctor.service.apply(
        await doctor.service.preview(await forged(file)),
      );
      final before = await doctor.rows();
      await expectLater(
        doctor.importPatient(file),
        failsWith(BackupProblem.invalidContent),
      );
      expect(await doctor.rows(), before);
    });
  });

  group('видеа в архива', () {
    late VideoPhone sender, receiver;
    late String child;
    setUp(() async {
      sender = VideoPhone();
      receiver = VideoPhone();
      child = await parent.addChild();
      final episode = (await parent.episodes.byId(
        await parent.addEpisode(child, start),
      ))!;
      final videos = VideoService(
        db: parent.db,
        episodes: parent.episodes,
        attachments: AttachmentsRepository(parent.db, parent.stamp),
        store: sender.store,
        clock: Phone.tick,
      );
      for (final length in [150000, 65536]) {
        await videos.add(
          episode,
          sender.recording(VideoPhone.content(length)),
          takenAt: Moment(start, 120),
          duration: const Duration(seconds: 5),
        );
      }
    });

    Future<ArchiveVideos> all() async => ArchiveVideos(
      key: generateDatabaseKey(),
      files: [
        for (final video in await AttachmentsRepository(
          parent.db,
          parent.stamp,
        ).forChild(child))
          (fileName: video.fileName, byteSize: video.byteSize),
      ],
    );

    Future<File> archiveFile() async {
      final videos = await all();
      final target = File('${sender.root.path}/x.diary');
      await writeArchiveWithVideos(
        target: target,
        main: await parent.service.create(
          password: testPassword,
          videos: videos,
        ),
        videos: videos,
        store: sender.store,
        run: runHere,
      );
      return target;
    }

    Future<({Uint8List archive, File? videos})> picked(File file) =>
        readPickedArchive(
          file.openRead(),
          videoFile: () async => File('${receiver.root.path}/incoming'),
        );

    for (final asPatient in [false, true]) {
      test('минават целите, пациент: $asPatient', () async {
        final file = await picked(await archiveFile());
        final content = await doctor.open(file.archive);
        if (asPatient) {
          await doctor.service.applyPatient(
            await doctor.service.previewPatient(content),
            consentAt: consentTime,
          );
        } else {
          await doctor.service.apply(await doctor.service.preview(content));
        }
        final names = {
          for (final video in content.videos!.files)
            video.fileName: asPatient
                ? patientFileName(video.fileName)
                : video.fileName,
        };
        final failed = await importArchiveVideos(
          source: file.videos!,
          videos: content.videos!,
          names: names,
          store: receiver.store,
          run: runHere,
        );
        expect(failed, 0);
        final rows = await AttachmentsRepository(
          doctor.db,
          doctor.stamp,
        ).allWithDeleted();
        expect({for (final row in rows) row.fileName}, names.values.toSet());
        for (final row in rows) {
          final copy = await receiver.store.openCopy(row.fileName);
          expect(copy.readAsBytesSync(), VideoPhone.content(row.byteSize));
          await receiver.store.closeCopy(copy);
        }
        expect(receiver.keys.key, isNot(sender.keys.key));
        expect(receiver.plain, isEmpty);
      });
    }

    test('повредено видео не спира другото и записите', () async {
      final file = await archiveFile();
      final bytes = file.readAsBytesSync();
      bytes[bytes.length - 100] ^= 1;
      file.writeAsBytesSync(bytes);
      final parts = await picked(file);
      final content = await doctor.open(parts.archive);
      expect(
        await importArchiveVideos(
          source: parts.videos!,
          videos: content.videos!,
          names: {
            for (final v in content.videos!.files) v.fileName: v.fileName,
          },
          store: receiver.store,
          run: runHere,
        ),
        1,
      );
      expect(receiver.names(receiver.videos), hasLength(1));
    });

    test('размерът е от файла, повреденото се пропуска и се брои', () async {
      final names = [for (final v in (await all()).files) v.fileName];
      final broken = sender.store.file(names.first);
      final bytes = broken.readAsBytesSync();
      broken.writeAsBytesSync([...bytes]..[bytes.length - 5] ^= 1);
      // Редът в базата казва друго за размера.
      await parent.db.customStatement('UPDATE attachments SET byte_size = 7');
      final (:files, :skipped) = await checkedVideos(
        names: [...names, '01900000-0000-7000-8000-000000000099.vid'],
        store: sender.store,
        run: runHere,
      );
      expect(skipped, 2);
      expect(files, [(fileName: names.last, byteSize: 65536)]);
      final target = File('${sender.root.path}/y.diary');
      final videos = ArchiveVideos(key: generateDatabaseKey(), files: files);
      await writeArchiveWithVideos(
        target: target,
        main: await parent.service.create(
          password: testPassword,
          videos: videos,
        ),
        videos: videos,
        store: sender.store,
        run: runHere,
      );
      expect((await picked(target)).videos, isNotNull);
    });

    test('повторено име влиза в архива веднъж', () async {
      final name = (await all()).files.first.fileName;
      final (:files, :skipped) = await checkedVideos(
        names: [name, name],
        store: sender.store,
        run: runHere,
      );
      expect(files.map((v) => v.fileName), [name]);
      expect(skipped, 0);
    });

    test('готов файл, който не съвпада със списъка, не се издава', () async {
      final videos = await all();
      final wrong = ArchiveVideos(
        key: videos.key,
        files: [
          for (final v in videos.files)
            (fileName: v.fileName, byteSize: v.byteSize + 1),
        ],
      );
      final target = File('${sender.root.path}/z.diary');
      await expectLater(
        writeArchiveWithVideos(
          target: target,
          main: await parent.export(),
          videos: wrong,
          store: sender.store,
          run: runHere,
        ),
        failsWith(BackupProblem.cannotCreate),
      );
      expect(target.existsSync(), isFalse);
    });

    test('видеата, за които няма място, не пълнят телефона', () async {
      final file = await archiveFile();
      final target = File('${receiver.root.path}/incoming');
      await expectLater(
        readPickedArchive(
          file.openRead(),
          videoFile: () async => target,
          maxVideos: 70000,
        ),
        failsWith(BackupProblem.noSpace),
      );
      expect(target.existsSync(), isFalse);
    });

    test('внесено видео не презаписва тукашно', () async {
      final file = await picked(await archiveFile());
      final content = await doctor.open(file.archive);
      final name = content.videos!.files.first.fileName;
      final own = await receiver.store.save(
        receiver.recording(VideoPhone.content(10)),
      );
      receiver.store.settle([own.fileName]);
      final before = receiver.store.file(own.fileName).readAsBytesSync();
      expect(
        await importArchiveVideos(
          source: file.videos!,
          videos: content.videos!,
          names: {name: own.fileName},
          store: receiver.store,
          run: runHere,
        ),
        1,
      );
      expect(receiver.store.file(own.fileName).readAsBytesSync(), before);
    });

    test('без видеа архивът е като преди и се чете, както е', () async {
      final bytes = await parent.export();
      expect(bytes[8], 1);
      final file = File('${sender.root.path}/old.diary')
        ..writeAsBytesSync(bytes);
      final parts = await picked(file);
      expect(parts.archive, bytes);
      expect(parts.videos, isNull);
      expect((await doctor.open(parts.archive)).videos, isNull);
      // Описанието на видеото идва и без файла: личи си, че го има другаде.
      await doctor.import(bytes);
      expect((await doctor.rows())['attachments'], hasLength(2));
    });

    test('отрязан в самия архив се отказва', () async {
      final file = await archiveFile();
      final bytes = file.readAsBytesSync();
      file.writeAsBytesSync(bytes.sublist(0, 200));
      await expectLater(picked(file), failsWith(BackupProblem.cannotOpen));
    });

    test('списък с чуждо име или размер се отказва', () {
      final key = generateDatabaseKey();
      const name = '01900000-0000-7000-8000-000000000001.vid';
      expect(
        ArchiveVideos.fromJson({
          'key': key,
          'files': [
            [name, 5],
          ],
        }),
        isNotNull,
      );
      for (final files in [
        [
          ['../diary.db', 5],
        ],
        [
          [name, 0],
        ],
        [
          [name, 5],
          [name, 5],
        ],
        [
          [name],
        ],
      ]) {
        expect(ArchiveVideos.fromJson({'key': key, 'files': files}), isNull);
      }
      expect(ArchiveVideos.fromJson({'key': 'x', 'files': const []}), isNull);
    });
  });
}
