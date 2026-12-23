// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/backup/undo_store.dart';
import '../../data/db/database_key.dart';
import '../../data/providers.dart';
import '../../data/video/free_space.dart';
import '../../data/video/video_service.dart';
import '../../data/video/video_store.dart';
import '../../domain/models.dart';
import '../backup/backup_providers.dart';
import 'video_camera.dart';

final videoKeyStoreProvider = Provider<DatabaseKeyStore>(
  (ref) => const SecureDatabaseKeyStore('diary_video_key'),
);

/// Вторият, ако първият се изгуби.
final nextVideoKeyStoreProvider = Provider<DatabaseKeyStore>(
  (ref) => const SecureDatabaseKeyStore('diary_video_key_2'),
);

final videoStoreProvider = Provider<VideoStore>(
  (ref) => VideoStore(
    directory: videoFolder(ref.watch(dataDirectoryProvider)),
    temporaryFolders: () async => [
      await getTemporaryDirectory(),
      // На iOS камерата снима в друга временна папка.
      if (Platform.isIOS) Directory.systemTemp,
    ],
    keys: ref.watch(videoKeyStoreProvider),
    nextKeys: ref.watch(nextVideoKeyStoreProvider),
    run: ref.watch(backgroundRunnerProvider),
  ),
);

final videoServiceProvider = Provider<VideoService>(
  (ref) => VideoService(
    db: ref.watch(databaseProvider),
    episodes: ref.watch(episodesRepositoryProvider),
    attachments: ref.watch(attachmentsRepositoryProvider),
    store: ref.watch(videoStoreProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Нова камера за всяко отваряне на екрана.
final videoCameraProvider = Provider<VideoCamera Function()>(
  (ref) => DeviceVideoCamera.new,
);

/// Свободното място за видеа; `null`, ако телефонът не го казва.
final freeSpaceProvider = Provider<int? Function()>(
  (ref) =>
      () => freeSpace(ref.read(dataDirectoryProvider)),
);

/// Ключът на видеата го няма: родителят научава, преди да се направи нов.
final videoKeyLostProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(videoStoreProvider).isKeyLost(),
);

final episodeVideosProvider = StreamProvider.autoDispose
    .family<List<Attachment>, String>(
      (ref, episodeId) =>
          ref.watch(attachmentsRepositoryProvider).watchForEpisode(episodeId),
    );

/// Трие видеата, към които вече нищо не сочи. Каквото последното внасяне може
/// да върне с „Отмени“, остава.
Future<void> sweepVideos(
  VideoService videos,
  UndoStore undoStore, {
  Duration undoWindow = Duration.zero,
  bool keepUnlinked = false,
}) async {
  final undo = await undoStore.read();
  await videos.sweep(
    keepUnlinked: keepUnlinked,
    undoWindow: undoWindow,
    restorable: restorableIn(undo, 'attachments'),
    restorableEpisodes: restorableIn(undo, 'episodes'),
  );
}

/// Почистването при отваряне и връщане. В празна база нищо не сочи към
/// видеата, но те може да са от изчезналия дневник: тогава и след започнат
/// наново дневник файл без запис остава, докато родителят не реши.
final videoSweepProvider = Provider<Future<void> Function(Duration undoWindow)>(
  (ref) => (undoWindow) async {
    final videos = ref.read(videoServiceProvider);
    final undoStore = ref.read(undoStoreProvider);
    final settings = ref.read(settingsProvider.notifier);
    var keep = ref.read(settingsProvider).keepsUnlinkedVideos;
    if (!keep &&
        await videos.isDiaryEmpty() &&
        (await videos.unlinked()).isNotEmpty) {
      // Белегът е пръв: при грешка тук нищо не се трие.
      await settings.setKeepsUnlinkedVideos(true);
      keep = true;
    }
    await sweepVideos(
      videos,
      undoStore,
      undoWindow: undoWindow,
      keepUnlinked: keep,
    );
    if (keep &&
        (await videos.unlinked()).isEmpty &&
        // Отменено внасяне би оставило файловете пак без запис.
        await undoStore.read() == null) {
      await settings.setKeepsUnlinkedVideos(false);
    }
  },
);

/// Имената на видеата и снимките без запис, докато чакат решение.
final unlinkedVideosProvider = StreamProvider.autoDispose<List<String>>((ref) {
  final waits = ref.watch(
    settingsProvider.select((s) => s.keepsUnlinkedVideos),
  );
  if (!waits) return Stream.value(const []);
  final database = ref.watch(databaseProvider);
  final videos = ref.watch(videoServiceProvider);
  return database
      .select(database.attachments)
      .watch()
      .asyncMap((_) => videos.unlinked());
});

/// Записите от [table], които отмяната на последното внасяне би върнала.
Set<String> restorableIn(ImportUndo? undo, String table) => {
  for (final entry in undo?.entries ?? const <UndoEntry>[])
    if (entry.table == table && entry.before != null)
      entry.after['id']! as String,
};
