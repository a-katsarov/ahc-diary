// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/video/video_device.dart';
import '../../data/video/video_failure.dart';
import '../../data/video/video_service.dart';
import '../../data/video/video_store.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../backup/backup_providers.dart';
import 'video_providers.dart';

/// Заснето видео, което още не е записано. Незащитеният файл стои във
/// временната папка, докато стане или родителят се откаже.
class UnsavedVideo {
  const UnsavedVideo({
    required this.episode,
    required this.file,
    required this.takenAt,
    required this.duration,
    this.problem,
  });

  final Episode episode;
  final File file;
  final Moment takenAt;
  final Duration duration;

  /// Защо последният опит не е станал; `null`, докато се записва.
  final VideoProblem? problem;

  UnsavedVideo withProblem(VideoProblem? problem) => UnsavedVideo(
    episode: episode,
    file: file,
    takenAt: takenAt,
    duration: duration,
    problem: problem,
  );
}

class UnsavedVideosState {
  const UnsavedVideosState({this.videos = const [], this.lost = false});

  final List<UnsavedVideo> videos;

  /// Приложението е било спряно, преди видеото да се запише.
  final bool lost;
}

/// Докато приложението работи, „Отмени“ за изтрит пристъп се смята възможно
/// толкова време.
const undoWindow = Duration(days: 1);

final unsavedVideosProvider =
    NotifierProvider<UnsavedVideos, UnsavedVideosState>(UnsavedVideos.new);

/// Държи заснетото извън екрана: известие или друг екран не го губят.
class UnsavedVideos extends Notifier<UnsavedVideosState> {
  /// Само „да“, без нищо за детето или пристъпа.
  static const _key = 'video.unsaved';

  int _recordings = 0;

  /// Текущият опит за всеки файл: втори не тръгва успоредно.
  final _running = <String, Future<VideoProblem?>>{};

  /// Записаните в това отваряне: отказът може да дойде, след като тихият опит
  /// вече е успял.
  final _saved = <String, String>{};

  @override
  UnsavedVideosState build() => const UnsavedVideosState();

  VideoStore get _store => ref.read(videoStoreProvider);
  VideoService get _videos => ref.read(videoServiceProvider);
  VideoDevice get _device => ref.read(videoDeviceProvider);

  /// При отваряне: останало ли е нещо от спряно приложение.
  Future<void> checkLost() async {
    if (state.videos.isNotEmpty || _recordings > 0) return;
    final lost = await ref.read(localValuesProvider).get<bool>(_key) ?? false;
    if (lost) state = UnsavedVideosState(videos: state.videos, lost: true);
  }

  Future<void> forgetLost() async {
    state = UnsavedVideosState(videos: state.videos);
    await _mark();
  }

  void recordingStarted() {
    _recordings++;
    _store.beginRecording();
    unawaited(_mark());
  }

  /// Камерата е спряла; без [file] няма какво да се пази.
  void recordingEnded([File? file]) {
    if (_recordings > 0) _recordings--;
    _store.endRecording(file);
    if (file == null) unawaited(_mark());
  }

  /// Записва заснетото. `null` значи успех; иначе видеото чака нов опит.
  /// С [awake] времето на заден план вече е поискано от този, който вика.
  /// Ако за файла вече върви опит, чака него.
  Future<VideoProblem?> save(
    UnsavedVideo video, {
    bool newKey = false,
    bool awake = false,
  }) {
    final path = video.file.path;
    return _running[path] ??= _attempt(video, newKey: newKey, awake: awake)
        .whenComplete(() {
          // Без връщане на стойност: remove дава самия опит и той би чакал себе
          // си.
          _running.remove(path);
        });
  }

  Future<VideoProblem?> _attempt(
    UnsavedVideo video, {
    required bool newKey,
    required bool awake,
  }) async {
    _put(video.withProblem(null));
    VideoProblem? problem;
    Future<void> attempt() async {
      try {
        _saved[video.file.path] = await _videos.add(
          video.episode,
          video.file,
          takenAt: video.takenAt,
          duration: video.duration,
          replaceLostKey: newKey,
        );
      } on VideoException catch (exception) {
        problem = exception.problem;
      } on Object {
        problem = VideoProblem.cannotSave;
      }
    }

    awake ? await attempt() : await _device.whileSaving(attempt);
    problem == null ? _remove(video) : _put(video.withProblem(problem));
    await _mark();
    return problem;
  }

  /// Опитът от екрана: причината вече е прочетена, затова може и нов ключ.
  Future<VideoProblem?> retry(UnsavedVideo video) =>
      save(video, newKey: video.problem == VideoProblem.keyLost);

  /// Тих опит при връщане в приложението. Изгубеният ключ чака родителя.
  Future<void> retryAll() async {
    for (final video in [...state.videos]) {
      final problem = video.problem;
      if (problem == null || problem == VideoProblem.keyLost) continue;
      if (await save(video) == VideoProblem.episodeDeleted) {
        await _dropIfFinal(video);
      }
    }
  }

  /// Изтриването на пристъпа вече не може да се отмени: видеото си отива с
  /// него, както и записаните към него.
  Future<void> _dropIfFinal(UnsavedVideo video) async {
    final undo = await ref.read(undoStoreProvider).read();
    final waits = await _videos.mayStillSave(
      video.episode.id,
      undoWindow: undoWindow,
      restorable: restorableIn(undo, 'episodes'),
    );
    if (!waits) await discard(video);
  }

  /// Изчаква текущия опит и после трие, дори той да е успял: отказът е за
  /// самото видео.
  Future<void> discard(UnsavedVideo video) async {
    await _running[video.file.path];
    if (_saved.remove(video.file.path) case final id?) {
      final saved = await ref.read(attachmentsRepositoryProvider).byId(id);
      if (saved != null) await _videos.remove(saved);
    }
    _remove(video);
    await _store.discard(video.file);
    await _mark();
  }

  /// След окончателно изтриване на дете.
  Future<void> forgetChild(String childId) async {
    for (final video in [...state.videos]) {
      if (video.episode.childId == childId) await discard(video);
    }
  }

  void _put(UnsavedVideo video) {
    final known = state.videos.any((v) => v.file.path == video.file.path);
    state = UnsavedVideosState(
      lost: state.lost,
      videos: [
        for (final other in state.videos)
          if (other.file.path == video.file.path) video else other,
        if (!known) video,
      ],
    );
  }

  void _remove(UnsavedVideo video) => state = UnsavedVideosState(
    lost: state.lost,
    videos: [
      for (final other in state.videos)
        if (other.file.path != video.file.path) other,
    ],
  );

  Future<void> _mark() async {
    final waiting = _recordings > 0 || state.videos.isNotEmpty || state.lost;
    try {
      await ref.read(localValuesProvider).set(_key, waiting ? true : null);
    } on Object {
      // Белегът е само за съобщението при следващото отваряне.
    }
  }
}
