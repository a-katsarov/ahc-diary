// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:ahc_diary/data/backup/archive_format.dart';
import 'package:ahc_diary/data/backup/archive_videos.dart';
import 'package:ahc_diary/data/backup/file_exchange.dart';
import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/backup/sync_state.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/video/video_service.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_page.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/doctor/doctor_routes.dart';
import 'package:ahc_diary/features/video/video_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../data/backup/backup_support.dart' show runHere, testPassword;
import '../../data/video/video_support.dart';
import '../../support/pump_app.dart';
import '../backup/backup_fakes.dart';
import '../doctor/doctor_support.dart';
import '../episode/support.dart' show Saved;
import 'video_fakes.dart';

/// Файловете са истински; само системните прозорци са подменени.
class FolderExchange extends FakeExchange {
  FolderExchange(this.folder);

  final Directory folder;
  File? sent;

  @override
  Future<File> newFile(String name) async => File(p.join(folder.path, name));

  @override
  Future<bool> shareFile(File file, {Object? origin}) async {
    sent = file;
    return true;
  }

  /// Избраният файл минава през същото четене като на телефона.
  Future<void> choose(File file) async {
    final parts = await readPickedArchive(
      file.openRead(),
      videoFile: () async => File(p.join(folder.path, 'picked-videos')),
    );
    pickedVideos = parts.videos;
    incoming = (name: 'x.diary', bytes: parts.archive);
  }

  @override
  Future<IncomingFile?> pick() async => incoming;
}

/// Истинските файлове минават през цикъла на събитията, който в екранен тест
/// стои.
Future<void> settleFiles(WidgetTester tester) async {
  // Всяко четене и писане иска отделен оборот, затова се чака, докато лентата
  // за напредък изчезне.
  final busy = find.byType(LinearProgressIndicator);
  for (var i = 0; i < 40 || (i < 3000 && busy.evaluate().isNotEmpty); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 1)),
    );
    await tester.pump(const Duration(milliseconds: 1));
  }
  await tester.pumpAndSettle();
}

/// Докосва нещо, след което има лента за напредък: тя не спира сама.
Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await settleFiles(tester);
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  Future<TestDiary> open(
    WidgetTester tester,
    VideoPhone phone,
    FolderExchange exchange, {
    List<String> children = const ['child-1'],
    BackgroundRunner background = runHere,
  }) async {
    final diary = await pumpDiary(
      tester,
      children: children,
      dataDirectory: phone.videos.parent,
      overrides: [
        ...backupOverrides(exchange, background: background),
        videoStoreProvider.overrideWithValue(phone.store),
        videoCameraProvider.overrideWithValue(FakeCamera.new),
        freeSpaceProvider.overrideWithValue(() => null),
      ],
    );
    await settleFiles(tester);
    return diary;
  }

  Future<Attachment> film(
    TestDiary diary,
    VideoPhone phone, [
    List<int>? bytes,
  ]) async {
    await diary.addEpisode(('2026-12-22', '13:00'), ('2026-12-22', '13:30'));
    final episode = (await diary.episodes()).first;
    await diary.tester.runAsync(
      () => diary.container
          .read(videoServiceProvider)
          .add(
            episode,
            phone.recording(bytes),
            takenAt: Moment(testNow, 120),
            duration: const Duration(seconds: 65),
          ),
    );
    return (await diary.container
            .read(attachmentsRepositoryProvider)
            .forChild(diary.childId))
        .last;
  }

  testWidgets('VideoScope чисти при старт и при връщане', (tester) async {
    final phone = VideoPhone();
    phone.recording();
    phone.videos.createSync(recursive: true);
    File(p.join(phone.videos.path, '01900000-0000-7000-8000-000000000009.vid'))
        .writeAsBytesSync([1]);
    final diary = await open(tester, phone, FolderExchange(phone.root));
    expect(phone.plain, isEmpty);
    expect(phone.names(phone.videos), isEmpty);

    final video = await film(diary, phone);
    phone.recording();
    final episodes = diary.container.read(episodesRepositoryProvider);
    await episodes.remove(video.episodeId!);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settleFiles(tester);
    // Незащитеното го няма, а „Отмени“ още връща видеото.
    expect(phone.plain, isEmpty);
    expect(phone.store.has(video.fileName), isTrue);
  });

  test('sweepVideos пази каквото последното внасяне може да върне', () async {
    final phone = VideoPhone();
    final parent = await parentPhone();
    final folder = phone.videos..createSync(recursive: true);
    final file = File(p.join(folder.path, videoName))..writeAsBytesSync([1]);
    final row = (await parent.phone.rows())['attachments']!.values.single;
    await parent.phone.db.customStatement(
      'UPDATE attachments SET deleted_at = 1',
    );
    final undo = UndoStore(phone.root, parent.phone.keys, <T>(work) => work());
    await undo.prepare(
      ImportUndo(
        importedAt: testNow,
        author: null,
        sync: const SyncState(),
        entries: [
          (table: 'attachments', before: row, after: {'id': row['id']}),
        ],
      ),
    );
    await undo.commit();
    final videos = VideoService(
      db: parent.phone.db,
      episodes: parent.phone.episodes,
      attachments: AttachmentsRepository(parent.phone.db, parent.phone.stamp),
      store: phone.store,
      clock: () => testNow,
    );
    await sweepVideos(videos, undo);
    expect(file.existsSync(), isTrue);
    await undo.clear();
    await sweepVideos(videos, undo);
    expect(file.existsSync(), isFalse);
  });

  test('sweepVideos пази видеото към пристъп от последното внасяне', () async {
    final phone = VideoPhone();
    final parent = await parentPhone();
    final db = parent.phone.db;
    phone.videos.createSync(recursive: true);
    final file = File(p.join(phone.videos.path, videoName))
      ..writeAsBytesSync([1]);
    final video = (await parent.phone.rows())['attachments']!.values.single;
    final episode = (await parent.phone
        .rows())['episodes']![video['episode_id']]!;
    // Внасянето е изтрило само пристъпа; редът на видеото е останал жив.
    await db.customStatement(
      'UPDATE episodes SET deleted_at = 1 WHERE id = ?',
      [episode['id']],
    );
    final undo = UndoStore(phone.root, parent.phone.keys, <T>(work) => work());
    Future<void> remember(String table, Map<String, Object?> row) async {
      await undo.prepare(
        ImportUndo(
          importedAt: testNow,
          author: null,
          sync: const SyncState(),
          entries: [
            (table: table, before: row, after: {'id': row['id']}),
          ],
        ),
      );
      await undo.commit();
    }

    final videos = VideoService(
      db: db,
      episodes: parent.phone.episodes,
      attachments: AttachmentsRepository(db, parent.phone.stamp),
      store: phone.store,
      clock: () => testNow,
    );
    await remember('episodes', episode);
    await sweepVideos(videos, undo);
    expect(file.existsSync(), isTrue);
    // Внасянето е пипнало друго: пристъпът вече не може да се върне.
    await remember('plan_items', {'id': episode['id']});
    await sweepVideos(videos, undo);
    expect(file.existsSync(), isFalse);
  });

  testWidgets('пълният път: архив с видеа, внасяне при лекар, гледане', (
    tester,
  ) async {
    final phone = VideoPhone();
    final exchange = FolderExchange(phone.root);
    final diary = await open(tester, phone, exchange);
    final good = VideoPhone.content(90000);
    final video = await film(diary, phone, good);
    final broken = await film(diary, phone);
    final file = phone.store.file(broken.fileName);
    file.writeAsBytesSync(file.readAsBytesSync()..[5000] ^= 1);

    await diary.push(BackupRoutes.backup);
    await settleFiles(tester);
    final password = tester
        .widget<PassphraseText>(find.byType(PassphraseText))
        .password;
    await diary.tap(find.textContaining('Include the videos and photos'));
    await diary.tap(find.byType(CheckboxListTile).first);
    await tapAndWait(tester, find.byIcon(Icons.share_outlined));
    expect(exchange.sent, isNotNull);
    expect(
      find.textContaining('1 video or photo could not be opened'),
      findsOneWidget,
    );

    await tester.runAsync(() => exchange.choose(exchange.sent!));
    await diary.push(DoctorRoutes.import);
    await diary.tapText('Choose a file');
    await tester.enterText(find.byType(TextField), password);
    await tapAndWait(tester, find.text('Open'));
    await diary.tap(find.text('Import the videos and photos too'));
    await diary.tapText(backupTexts(AppLanguage.english).doctorConsentCheck);
    await tapAndWait(tester, find.text('Import as patient'));
    expect(find.text('The patient has been imported'), findsOneWidget);

    final patient = (await diary.patients()).single;
    final copies = await diary.container
        .read(attachmentsRepositoryProvider)
        .forChild(patient.id);
    expect(copies, hasLength(2));
    final here = copies.where((v) => phone.store.has(v.fileName)).single;
    expect(here.fileName, isNot(video.fileName));
    await tester.runAsync(() async {
      final copy = await phone.store.openCopy(here.fileName);
      expect(copy.readAsBytesSync(), good);
      await phone.store.closeCopy(copy);
    });
    expect(phone.plain, isEmpty);
  });

  testWidgets('смяна на парола и формат, докато се проверяват видеата, не '
      'влиза в архива', (tester) async {
    final phone = VideoPhone();
    final exchange = FolderExchange(phone.root);
    Completer<void>? gate;
    final diary = await open(
      tester,
      phone,
      exchange,
      background: <T>(work) async {
        await gate?.future;
        return work();
      },
    );
    await film(diary, phone);
    await diary.push(BackupRoutes.backup);
    await settleFiles(tester);
    await diary.tapText('Use my own password');
    final password = find.byType(TextField).first;
    await tester.enterText(password, testPassword);
    await tester.pumpAndSettle();
    await diary.tap(find.textContaining('Include the videos and photos'));
    await diary.tap(find.byType(CheckboxListTile).first);

    final waiting = gate = Completer<void>();
    final share = find.byIcon(Icons.share_outlined);
    await tester.ensureVisible(share);
    await tester.pumpAndSettle();
    await tester.tap(share);
    Future<void> frames() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 1)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
    }

    await frames();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    // Полетата не приемат докосване, а и клавиатурата да пише, не важи.
    await tester.ensureVisible(find.text('Excel'));
    await frames();
    await tester.tap(find.text('Excel'), warnIfMissed: false);
    await frames();
    expect(password, findsOneWidget, reason: 'още е архив с парола');
    await tester.enterText(password, 'съвсем друга дълга парола');
    waiting.complete();
    gate = null;
    await settleFiles(tester);

    expect(p.extension(exchange.sent!.path), '.diary');
    await tester.runAsync(() => exchange.choose(exchange.sent!));
    expect(exchange.pickedVideos, isNotNull);
    expect(
      await openArchive(exchange.incoming!.bytes, testPassword),
      isA<Map<Object?, Object?>>(),
    );
  });
}
