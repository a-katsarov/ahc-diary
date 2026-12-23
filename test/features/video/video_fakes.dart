// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:ahc_diary/data/video/video_device.dart';
import 'package:ahc_diary/data/video/video_failure.dart';
import 'package:ahc_diary/data/video/video_store.dart';
import 'package:ahc_diary/features/video/video_camera.dart';
import 'package:ahc_diary/features/video/video_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

/// Видеата в паметта: в екранен тест няма истински файлове.
class MemoryVideoStore implements VideoStore {
  final files = <String>{};
  final opened = <String>[];
  final closed = <String>[];
  VideoProblem? problem;

  /// Задържа записа, за да се види екранът „Записва се“.
  Completer<void>? saving;
  int _next = 0;

  bool keyLost = false;
  final acceptedNewKey = <bool>[];
  final discarded = <String>[];
  int recordings = 0;
  int cleaned = 0;

  @override
  Future<bool> isKeyLost() async => keyLost;

  @override
  int? sizeOf(String fileName) => has(fileName) ? 34 * 1000 * 1000 : null;

  @override
  void beginRecording() => recordings++;

  @override
  void endRecording([File? recording]) => recordings--;

  @override
  Future<void> discard(File recording) async => discarded.add(recording.path);

  @override
  bool has(String fileName) => files.contains(fileName);

  @override
  Future<StoredVideo> save(
    File recording, {
    bool replaceLostKey = false,
  }) async {
    await saving?.future;
    acceptedNewKey.add(replaceLostKey);
    if (problem case final problem?) throw VideoException(problem);
    final name = videoFileName(
      '01900000-0000-7000-8000-${'${_next++}'.padLeft(12, '0')}',
    );
    files.add(name);
    return (fileName: name, byteSize: 34 * 1000 * 1000);
  }

  @override
  void settle(Iterable<String> fileNames) {}

  @override
  Future<File> openCopy(String fileName) async {
    if (problem case final problem?) throw VideoException(problem);
    opened.add(fileName);
    return File('/tmp/$fileName.mp4');
  }

  @override
  Future<void> closeCopy(File copy) async => closed.add(copy.path);

  @override
  Future<void> delete(String fileName) async => files.remove(fileName);

  @override
  Future<void> cleanTemporary() async => cleaned++;

  @override
  Future<List<File>> settled() async => const [];

  @override
  Future<int> keepOnly(Set<String> keep, List<File> files) async => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCamera implements VideoCamera {
  CameraProblem? problem;

  /// Спирането се проваля, както при прекъсната камера.
  bool stopFails = false;
  final calls = <String>[];
  Completer<void> failure = Completer();

  @override
  bool hasSound = true;

  @override
  Future<void> get failed => failure.future;

  @override
  Future<void> open() async {
    calls.add('open');
    if (problem case final problem?) throw CameraFailure(problem);
  }

  @override
  Widget preview() => const AspectRatio(
    aspectRatio: 9 / 16,
    child: ColoredBox(color: Colors.black),
  );

  /// Задържа тръгването, за да се излезе по средата.
  Completer<void>? starting;

  @override
  Future<void> start() async {
    calls.add('start');
    await starting?.future;
  }

  @override
  Future<File> stop() async {
    calls.add('stop');
    if (stopFails) throw const CameraFailure(CameraProblem.unavailable);
    return File('/tmp/REC.mp4');
  }

  @override
  Future<void> close() async => calls.add('close');
}

/// Помни кога екранът е държан буден и кога е искано време за запис.
class FakeVideoDevice implements VideoDevice {
  final calls = <String>[];

  @override
  Future<void> keepScreenOn(bool on) async => calls.add(on ? 'on' : 'off');

  @override
  Future<void> whileSaving(Future<void> Function() save) async {
    calls.add('saving');
    await save();
    calls.add('saved');
  }
}

/// Плейър, който веднага е готов с видео от 65 секунди.
class FakeVideoPlatform extends VideoPlayerPlatform {
  final calls = <String>[];

  @override
  Future<void> init() async {}

  @override
  Future<int?> create(DataSource dataSource) async => 1;

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async => 1;

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 65),
      size: const Size(720, 1280),
    ),
  );

  @override
  Future<void> dispose(int playerId) async => calls.add('dispose');

  @override
  Future<void> play(int playerId) async => calls.add('play');

  @override
  Future<void> pause(int playerId) async => calls.add('pause');

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildView(int playerId) => const ColoredBox(color: Colors.black);

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const ColoredBox(color: Colors.black);
}

List<Override> videoOverrides(
  MemoryVideoStore store, {
  FakeCamera? camera,
  FakeVideoDevice? device,
  int? freeSpace,
}) => [
  videoDeviceProvider.overrideWithValue(device ?? FakeVideoDevice()),
  videoStoreProvider.overrideWithValue(store),
  videoCameraProvider.overrideWithValue(() => camera ?? FakeCamera()),
  freeSpaceProvider.overrideWithValue(() => freeSpace),
];
