// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:ahc_diary/data/backup/sync_state.dart';
import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/device/app_lock.dart';
import 'package:ahc_diary/data/device/device_auth.dart';
import 'package:ahc_diary/data/device/pin_store.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/video/video_failure.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/video/unsaved_videos.dart';
import 'package:ahc_diary/features/video/video_camera.dart';
import 'package:ahc_diary/features/video/video_providers.dart';
import 'package:ahc_diary/features/video/video_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../data/device/device_fakes.dart';
import '../../support/pump_app.dart';
import '../backup/backup_fakes.dart';
import '../episode/support.dart';
import 'video_fakes.dart';

/// Плейърът се затваря през истинския цикъл на събитията.
Future<void> settle(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  late MemoryVideoStore store;
  late FakeCamera camera;
  late FakeVideoPlatform player;
  late FakeVideoDevice device;
  late TestClock clock;
  setUp(() {
    store = MemoryVideoStore();
    camera = FakeCamera();
    device = FakeVideoDevice();
    clock = TestClock();
    VideoPlayerPlatform.instance = player = FakeVideoPlatform();
  });

  Future<TestDiary> open(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeChoice theme = ThemeChoice.light,
    double textScale = 1,
    Size size = const Size(390, 844),
    int? freeSpace,
  }) => pumpDiary(
    tester,
    language: language,
    theme: theme,
    textScale: textScale,
    size: size,
    children: ['child-1'],
    clock: clock.call,
    overrides: videoOverrides(
      store,
      camera: camera,
      device: device,
      freeSpace: freeSpace,
    ),
  );

  /// Редовете „Видео“ в хода; видът на пристъпа има свой ред.
  Future<List<EpisodeEvent>> videoEvents(TestDiary diary) async => [
    for (final event in await diary.events())
      if (event.type == EpisodeEventType.video) event,
  ];

  Future<List<Attachment>> videosOf(TestDiary diary) => diary.container
      .read(attachmentsRepositoryProvider)
      .forChild(diary.childId);

  /// Готово видео към отворен пристъп.
  Future<String> filmed(TestDiary diary) async {
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    final episode = (await diary.episodes()).single;
    await diary.container
        .read(videoServiceProvider)
        .add(
          episode,
          (await camera.stop()),
          takenAt: Moment(clock.now, 120),
          duration: const Duration(seconds: 65),
        );
    return id;
  }

  testWidgets('снимане от пристъпа: спира, пази се и се вижда в списъка', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(EpisodeRoutes.live);
    await diary.tapText('Record video');
    expect(find.textContaining('whole body'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);

    await diary.tapText('Start recording');
    clock.forward(const Duration(seconds: 12));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Recording: 0:12 of up to 3:00'), findsOneWidget);
    // Часовникът на пристъпа продължава.
    expect(find.text('20:12'), findsOneWidget);

    await diary.tapText('Stop and save');
    expect(camera.calls, ['open', 'start', 'stop', 'close']);
    // Екранът е буден само докато се снима и записва.
    expect(device.calls, ['on', 'saving', 'saved', 'off']);
    expect(store.discarded, ['/tmp/REC.mp4']);
    expect(store.recordings, 0);
    expect(find.text('Video saved, only in the app.'), findsOneWidget);
    final video = (await videosOf(diary)).single;
    expect(video.durationSeconds, 12);
    expect((await diary.onlyEpisode()).isOpen, isTrue);
    expect(find.text('length 0:12, 34 MB'), findsOneWidget);
    expect(await videoEvents(diary), hasLength(1));
  });

  testWidgets('спира само на третата минута', (tester) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    clock.forward(const Duration(minutes: 3));
    await tester.pump(const Duration(minutes: 3));
    await tester.pumpAndSettle();
    expect((await videosOf(diary)).single.durationSeconds, 180);
  });

  testWidgets('„Назад“ и излизане от приложението не губят видеото', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(await videosOf(diary), hasLength(1));
    // Съобщението за първото стои над бутона.
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();

    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(await videosOf(diary), hasLength(2));
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('екранът е сменен по време на снимане: пак се пази', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    await diary.go('/today');
    expect(await videosOf(diary), hasLength(1));
    expect(camera.calls.last, 'close');
  });

  testWidgets('съобщението след сменен екран стои 6 секунди', (tester) async {
    store.problem = VideoProblem.noSpace;
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    await diary.go('/today');
    expect(
      tester.widget<SnackBar>(find.byType(SnackBar)).duration,
      const Duration(seconds: 6),
    );
  });

  testWidgets('отказано разрешение: обяснение, а пристъпът върви', (
    tester,
  ) async {
    camera.problem = CameraProblem.denied;
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(EpisodeRoutes.live);
    await diary.tapText('Record video');
    expect(
      find.textContaining('may not use the camera', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Start recording'), findsNothing);
    camera.problem = null;
    await diary.tapText('Try again');
    expect(find.text('Start recording'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Episode ended'), findsOneWidget);
    expect((await diary.onlyEpisode()).isOpen, isTrue);
  });

  testWidgets('малко място: предупреждение, без място: без снимане', (
    tester,
  ) async {
    var diary = await open(tester, freeSpace: 200 * 1000 * 1000);
    var id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    expect(
      find.textContaining('Little free space', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Start recording'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    diary = await open(tester, freeSpace: 50 * 1000 * 1000);
    id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    camera.calls.clear();
    await diary.push(VideoRoutes.record(id));
    expect(
      find.textContaining('Not enough free space', findRichText: true),
      findsOneWidget,
    );
    expect(camera.calls, isEmpty);
  });

  /// Заснето видео, което не може да се запише.
  Future<TestDiary> failedSave(WidgetTester tester, VideoProblem why) async {
    store.problem = why;
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    await diary.tapText('Stop and save');
    return diary;
  }

  Finder rich(String text) => find.textContaining(text, findRichText: true);

  testWidgets('неуспешен запис: заснетото чака и вторият опит го пази', (
    tester,
  ) async {
    store.saving = Completer();
    store.problem = VideoProblem.noSpace;
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    await tester.tap(find.text('Stop and save'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Saving the video'), findsOneWidget);
    store.saving!.complete();
    await tester.pumpAndSettle();
    // Вярната причина, а не общо „проверете мястото“.
    expect(rich('no free space left'), findsOneWidget);
    expect(await videosOf(diary), isEmpty);
    expect(await videoEvents(diary), isEmpty);
    expect(store.discarded, isEmpty);

    store.problem = null;
    await diary.tapText('Try again');
    expect(await videosOf(diary), hasLength(1));
    expect(store.discarded, ['/tmp/REC.mp4']);
    expect(find.text('Video saved, only in the app.'), findsOneWidget);
  });

  testWidgets('„Откажи се“ пита, преди заснетото да се изтрие', (tester) async {
    final diary = await failedSave(tester, VideoProblem.cannotSave);
    expect(rich('could not be written'), findsOneWidget);
    await diary.tapText('Give up on the video');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.discarded, isEmpty);
    expect(find.text('Try again'), findsOneWidget);

    await diary.tapText('Give up on the video');
    await tester.tap(find.widgetWithText(TextButton, 'Give up on the video'));
    await tester.pumpAndSettle();
    expect(store.discarded, ['/tmp/REC.mp4']);
    expect(find.text('Try again'), findsNothing);
    expect((await diary.onlyEpisode()).isOpen, isTrue);
  });

  testWidgets('друг екран не трие незаписаното: чака в „Днес“ и в пристъпа', (
    tester,
  ) async {
    final diary = await failedSave(tester, VideoProblem.cannotSave);
    // Както при докоснато известие.
    await diary.go('/today');
    expect(store.discarded, isEmpty);
    expect(find.text('There is an unsaved video'), findsOneWidget);
    await diary.push(EpisodeRoutes.live);
    expect(find.text('There is an unsaved video'), findsOneWidget);

    await diary.tapText('Try again');
    expect(await videosOf(diary), isEmpty);
    expect(find.text('There is an unsaved video'), findsOneWidget);

    store.problem = null;
    await diary.tapText('Try again');
    expect(await videosOf(diary), hasLength(1));
    expect(store.discarded, ['/tmp/REC.mp4']);
    expect(find.text('There is an unsaved video'), findsNothing);
  });

  testWidgets('„Назад“ оставя видеото да чака, а отказът е и от „Днес“', (
    tester,
  ) async {
    final diary = await failedSave(tester, VideoProblem.cannotSave);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(store.discarded, isEmpty);
    await tester.pump(const Duration(seconds: 7));
    await diary.go('/today');
    await diary.tapText('Give up on the video');
    await tester.tap(find.widgetWithText(TextButton, 'Give up on the video'));
    await tester.pumpAndSettle();
    expect(store.discarded, ['/tmp/REC.mp4']);
    expect(find.text('There is an unsaved video'), findsNothing);
  });

  void leaveAndReturn(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  testWidgets('връщането в приложението опитва пак само', (tester) async {
    final diary = await failedSave(tester, VideoProblem.noSpace);
    await diary.go('/today');
    store.problem = null;
    leaveAndReturn(tester);
    await settle(tester);
    expect(await videosOf(diary), hasLength(1));
    expect(find.text('There is an unsaved video'), findsNothing);
  });

  testWidgets('изтрит пристъп: причината се казва, видеото чака един ден', (
    tester,
  ) async {
    final diary = await failedSave(tester, VideoProblem.noSpace);
    store.problem = null;
    final episode = await diary.onlyEpisode();
    final episodes = diary.container.read(episodesRepositoryProvider);
    await diary.go('/today');
    await episodes.remove(episode.id);
    await tester.pumpAndSettle();
    await diary.tapText('Try again');
    expect(find.textContaining('The episode has been deleted'), findsWidgets);
    expect(await videosOf(diary), isEmpty);
    leaveAndReturn(tester);
    await settle(tester);
    expect(store.discarded, isEmpty);

    // Докато чака, „Отмени“ още го спасява.
    await episodes.restore(episode.id);
    leaveAndReturn(tester);
    await settle(tester);
    expect(await videosOf(diary), hasLength(1));
  });

  testWidgets('окончателно изтрит пристъп отнася и чакащото видео', (
    tester,
  ) async {
    final diary = await failedSave(tester, VideoProblem.noSpace);
    store.problem = null;
    final episode = await diary.onlyEpisode();
    await diary.go('/today');
    await diary.container.read(episodesRepositoryProvider).remove(episode.id);
    clock.forward(const Duration(days: 1, minutes: 1));
    leaveAndReturn(tester);
    await settle(tester);
    expect(store.discarded, ['/tmp/REC.mp4']);
    expect(await videosOf(diary), isEmpty);
    expect(find.text('There is an unsaved video'), findsNothing);
  });

  testWidgets('жив, върнат или връщаем пристъп: чакащото видео остава', (
    tester,
  ) async {
    final undo = MemoryUndoStore();
    store.problem = VideoProblem.noSpace;
    final diary = await pumpDiary(
      tester,
      children: ['child-1'],
      clock: clock.call,
      overrides: [
        ...videoOverrides(store, camera: camera, device: device),
        undoStoreProvider.overrideWithValue(undo),
      ],
    );
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    await diary.tapText('Stop and save');
    await diary.go('/today');
    final unsaved = diary.container.read(unsavedVideosProvider.notifier);
    int waiting() => diary.container.read(unsavedVideosProvider).videos.length;

    // Записът казва „изтрит“, а пристъпът междувременно е върнат.
    store.problem = VideoProblem.episodeDeleted;
    clock.forward(const Duration(days: 3));
    await unsaved.retryAll();
    expect(waiting(), 1);

    // Изтрит отдавна, но от последното внасяне, което може да се отмени.
    store.problem = null;
    await diary.container.read(episodesRepositoryProvider).remove(id);
    clock.forward(const Duration(days: 3));
    await undo.prepare(
      ImportUndo(
        importedAt: testNow,
        author: null,
        sync: const SyncState(),
        entries: [
          (table: 'episodes', before: {'id': id}, after: {'id': id}),
        ],
      ),
    );
    await undo.commit();
    await unsaved.retryAll();
    expect(waiting(), 1);

    await undo.clear();
    await unsaved.retryAll();
    expect(waiting(), 0);
    expect(store.discarded, ['/tmp/REC.mp4']);
  });

  testWidgets('един опит на файл; отказът чака текущия и после трие', (
    tester,
  ) async {
    for (final succeeds in [false, true]) {
      store.discarded.clear();
      final diary = await failedSave(tester, VideoProblem.noSpace);
      await diary.go('/today');
      final unsaved = diary.container.read(unsavedVideosProvider.notifier);
      final video = diary.container.read(unsavedVideosProvider).videos.single;
      final tries = store.acceptedNewKey.length;
      final gate = store.saving = Completer();
      if (succeeds) store.problem = null;
      final first = unsaved.save(video);
      final second = unsaved.retry(video);
      final dropped = unsaved.discard(video);
      await tester.pump();
      expect(store.discarded, isEmpty, reason: 'опитът още върви');
      gate.complete();
      await tester.pumpAndSettle();
      expect(await first, succeeds ? isNull : VideoProblem.noSpace);
      expect(await second, await first);
      await dropped;
      expect(store.acceptedNewKey, hasLength(tries + 1));
      expect(store.discarded, contains('/tmp/REC.mp4'));
      expect(store.files, isEmpty);
      expect(await videosOf(diary), isEmpty);
      expect(await videoEvents(diary), isEmpty);
      expect(diary.container.read(unsavedVideosProvider).videos, isEmpty);
      store.saving = null;
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('изгубен ключ не се сменя при тихия опит', (tester) async {
    final diary = await failedSave(tester, VideoProblem.keyLost);
    await diary.go('/today');
    final tries = store.acceptedNewKey.length;
    leaveAndReturn(tester);
    await settle(tester);
    expect(store.acceptedNewKey, hasLength(tries));
    store.problem = null;
    await diary.tapText('Try again');
    expect(store.acceptedNewKey.last, isTrue);
    expect(await videosOf(diary), hasLength(1));
  });

  testWidgets('спряно приложение: следващото отваряне казва за видеото', (
    tester,
  ) async {
    // Белегът остава и когато спирането е по време на снимане.
    for (final duringRecording in [false, true]) {
      final database = memoryDatabase();
      store.problem = VideoProblem.cannotSave;
      Future<TestDiary> start(List<String> children) => pumpDiary(
        tester,
        children: children,
        existing: database,
        clock: clock.call,
        overrides: videoOverrides(store, camera: camera, device: device),
      );
      final diary = await start(['child-1']);
      final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
      await diary.push(VideoRoutes.record(id));
      await diary.tapText('Start recording');
      if (!duringRecording) await diary.tapText('Stop and save');
      final values = diary.container.read(localValuesProvider);
      expect(await values.get<bool>('video.unsaved'), isTrue);

      // Нов процес: същата база, нищо в паметта. Старият контейнер се затваря
      // пръв: докато държи поток от базата, тя не може да се затвори.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      diary.container.dispose();
      final next = await start(const []);
      expect(find.text('A video was not saved'), findsOneWidget);
      await tester.ensureVisible(find.text('Understood'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Understood'));
      await tester.pumpAndSettle();
      expect(find.text('A video was not saved'), findsNothing);
      final left = next.container.read(localValuesProvider);
      expect(await left.get<bool>('video.unsaved'), isNull);
      await tester.pumpWidget(const SizedBox());
      next.container.dispose();
      store.problem = null;
    }
  });

  testWidgets('успешният запис не оставя белег', (tester) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    await diary.tapText('Stop and save');
    final values = diary.container.read(localValuesProvider);
    expect(await values.get<bool>('video.unsaved'), isNull);
  });

  testWidgets('излизане, докато камерата тръгва, не оставя снимане', (
    tester,
  ) async {
    for (final outcome in ['тръгва', 'пада']) {
      camera.starting = Completer();
      final diary = await open(tester);
      final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
      await diary.push(VideoRoutes.record(id));
      await tester.tap(find.text('Start recording'));
      await tester.pump();
      expect(store.recordings, 1);
      await diary.go('/today');
      final cleaned = store.cleaned;
      outcome == 'тръгва'
          ? camera.starting!.complete()
          // Не само CameraFailure: пакетът хвърля и друго.
          : camera.starting!.completeError(StateError('disposed'));
      await tester.pumpAndSettle();
      expect(store.recordings, 0, reason: outcome);
      expect(store.cleaned, greaterThan(cleaned), reason: outcome);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('камера, която спира с грешка, стига до екрана и се чисти', (
    tester,
  ) async {
    camera.stopFails = true;
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    final cleaned = store.cleaned;
    await diary.tapText('Stop and save');
    expect(rich('The camera stopped'), findsOneWidget);
    expect(store.cleaned, greaterThan(cleaned));
    expect(store.recordings, 0);
    expect(device.calls.last, 'off');
    expect(await videosOf(diary), isEmpty);
    camera.stopFails = false;
    await diary.tapText('Try again');
    expect(find.text('Start recording'), findsOneWidget);
  });

  testWidgets('прекъсване по време на снимане пази заснетото дотук', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    await diary.tapText('Start recording');
    clock.forward(const Duration(seconds: 7));
    camera.failure.complete();
    await settle(tester);
    expect((await videosOf(diary)).single.durationSeconds, 7);
  });

  testWidgets('прекъсване преди снимане се казва', (tester) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    camera.failure.complete();
    await settle(tester);
    expect(rich('The camera did not start.'), findsOneWidget);
    expect(find.text('Start recording'), findsNothing);
  });

  testWidgets('границата следва свободното място към момента', (tester) async {
    var free = 50 * 1000 * 1000;
    final diary = await pumpDiary(
      tester,
      children: ['child-1'],
      clock: clock.call,
      overrides: [
        ...videoOverrides(store, camera: camera, device: device)..removeLast(),
        freeSpaceProvider.overrideWithValue(() => free),
      ],
    );
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    expect(find.text('Start recording'), findsNothing);
    free = 200 * 1000 * 1000;
    await diary.tapText('Try again');
    expect(rich('Little free space'), findsOneWidget);
    expect(find.text('Start recording'), findsOneWidget);
  });

  testWidgets('отказан микрофон: „Без звук“ преди и по време на снимане', (
    tester,
  ) async {
    camera.hasSound = false;
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    expect(find.textContaining('No sound'), findsOneWidget);
    await diary.tapText('Start recording');
    expect(find.textContaining('No sound'), findsOneWidget);
  });

  testWidgets('изгубен ключ: казва се преди снимането и новият е приет', (
    tester,
  ) async {
    store.keyLost = true;
    final diary = await open(tester);
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await diary.push(VideoRoutes.record(id));
    expect(
      rich('The key for the videos and photos saved so far'),
      findsOneWidget,
    );
    await diary.tapText('Start recording');
    await diary.tapText('Stop and save');
    expect(store.acceptedNewKey, [true]);
  });

  group('включено заключване', () {
    late FakeDeviceAuth phone;
    setUp(() => phone = FakeDeviceAuth(answers: [DeviceAuthResult.passed]));

    Future<TestDiary> locked(WidgetTester tester) async {
      final diary = await pumpDiary(
        tester,
        children: ['child-1'],
        clock: clock.call,
        settings: {AppLock.enabledKey: true},
        overrides: [
          ...videoOverrides(store, camera: camera, device: device),
          deviceAuthProvider.overrideWithValue(phone),
          pinStoreProvider.overrideWithValue(
            PinStore(MemorySecret(), const QuickHasher(), () => clock.now),
          ),
        ],
      );
      return diary;
    }

    Future<void> move(WidgetTester tester, List<AppLifecycleState> to) async {
      for (final state in to) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await settle(tester);
    }

    const away = [AppLifecycleState.inactive, AppLifecycleState.hidden];
    const back = [AppLifecycleState.inactive, AppLifecycleState.resumed];

    testWidgets('нищо не се отваря и не се пуска зад заключения екран', (
      tester,
    ) async {
      final diary = await locked(tester);
      await filmed(diary);
      final video = (await videosOf(diary)).single;
      await diary.push(VideoRoutes.play(video.id));
      await settle(tester);
      expect(store.opened, hasLength(1));
      expect(player.calls, contains('play'));

      await move(tester, away);
      // Копието е изтрито още при скриването.
      expect(store.closed, hasLength(1));
      player.calls.clear();
      await move(tester, back);
      expect(diary.container.read(appLockProvider).isOpen, isFalse);
      expect(store.opened, hasLength(1));
      expect(player.calls, isNot(contains('play')));

      phone.answers.add(DeviceAuthResult.passed);
      await diary.container.read(appLockProvider.notifier).unlockWithDevice();
      await settle(tester);
      expect(store.opened, hasLength(2));
      // След връщане видеото е на пауза.
      expect(player.calls, isNot(contains('play')));
      expect(find.text('Play'), findsOneWidget);
    });

    testWidgets('камерата не тръгва зад заключения екран', (tester) async {
      final diary = await locked(tester);
      final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
      await diary.push(VideoRoutes.record(id));
      camera.calls.clear();
      await move(tester, away);
      await move(tester, back);
      expect(camera.calls, ['close']);
      phone.answers.add(DeviceAuthResult.passed);
      await diary.container.read(appLockProvider.notifier).unlockWithDevice();
      await settle(tester);
      expect(camera.calls, ['close', 'open']);
      expect(find.text('Start recording'), findsOneWidget);
    });
  });

  testWidgets('плъзгачът има име и екранът е буден само при гледане', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final diary = await open(tester);
    await filmed(diary);
    await diary.push(VideoRoutes.play((await videosOf(diary)).single.id));
    expect(find.bySemanticsLabel('Position in the video'), findsOneWidget);
    final theme = SliderTheme.of(tester.element(find.byType(Slider)));
    expect(theme.inactiveTrackColor, isNotNull);
    expect(device.calls, ['on']);
    await diary.tapText('Pause');
    expect(device.calls, ['on', 'off']);
    semantics.dispose();
  });

  testWidgets('гледане: копието се трие при излизане и на заден план', (
    tester,
  ) async {
    final diary = await open(tester);
    await filmed(diary);
    final video = (await videosOf(diary)).single;
    await diary.push(VideoRoutes.play(video.id));
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('0:00 / 1:05'), findsOneWidget);
    expect(store.opened, hasLength(1));

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(store.closed, hasLength(1));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    expect(store.opened, hasLength(2));

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(store.closed, hasLength(2));
    await settle(tester);
    expect(player.calls.last, 'dispose');
  });

  testWidgets('повреден и липсващ файл: пристъпът си остава', (tester) async {
    final diary = await open(tester);
    final id = await filmed(diary);
    final video = (await videosOf(diary)).single;
    store.problem = VideoProblem.damaged;
    await diary.push(VideoRoutes.play(video.id));
    expect(find.textContaining('damaged', findRichText: true), findsOneWidget);
    store.files.clear();
    await diary.push(EpisodeRoutes.details(id));
    expect(find.text('The file is not on this phone.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('изтриване пита и маха файла', (tester) async {
    final diary = await open(tester);
    await filmed(diary);
    await diary.push(EpisodeRoutes.live);
    final delete = find.byIcon(Icons.delete_outline);
    await diary.tap(delete);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(store.files, hasLength(1));
    await diary.tap(delete);
    await tester.tap(find.text('Delete video'));
    await tester.pumpAndSettle();
    expect(store.files, isEmpty);
    expect(await videosOf(diary), isEmpty);
    expect(await videoEvents(diary), isEmpty);
    expect((await diary.onlyEpisode()).isOpen, isTrue);
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      testWidgets('200 % и ширина 320: ${language.code}, ${theme.name}', (
        tester,
      ) async {
        final diary = await open(
          tester,
          language: language,
          theme: theme,
          textScale: 2,
          size: const Size(320, 640),
          freeSpace: 200 * 1000 * 1000,
        );
        final id = await filmed(diary);
        final video = (await videosOf(diary)).single;
        for (final screen in [
          VideoRoutes.record(id),
          VideoRoutes.play(video.id),
          EpisodeRoutes.live,
          EpisodeRoutes.details(id),
        ]) {
          await diary.push(screen);
          expect(tester.takeException(), isNull, reason: screen);
          if (screen.startsWith('/video')) expectWholeWords(tester, screen);
          if (screen.startsWith('/video/record')) {
            // Камерата се вижда, без да се превърта.
            final picture = find.byWidgetPredicate(
              (w) => w is AspectRatio && w.aspectRatio == 9 / 16,
            );
            expect(tester.getTopLeft(picture).dy, lessThan(300));
          }
        }
        camera.problem = CameraProblem.denied;
        await diary.push(VideoRoutes.record(id));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
