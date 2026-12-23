// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

enum CameraProblem {
  /// Няма разрешение за камерата или микрофона.
  denied,

  /// Няма камера, заета е или е спряла.
  unavailable,
}

class CameraFailure implements Exception {
  const CameraFailure(this.problem);

  final CameraProblem problem;

  @override
  String toString() => 'CameraFailure(${problem.name})';
}

/// Камерата вътре в приложението. Системната камера не се ползва: тя може да
/// остави копие в галерията, а и часовникът на пристъпа не се вижда.
abstract interface class VideoCamera {
  /// Пита за разрешение при първото ползване и пуска картината.
  Future<void> open();

  /// Картината на живо; само след [open].
  Widget preview();

  /// `false`, когато микрофонът е отказан.
  bool get hasSound;

  /// Приключва, ако камерата спре сама: грешка, друго приложение, прекъсване.
  Future<void> get failed;

  Future<void> start();

  /// Незащитеният файл; получателят веднага го шифрова и трие.
  Future<File> stop();

  Future<void> close();
}

class DeviceVideoCamera implements VideoCamera {
  CameraController? _controller;
  final _failed = Completer<void>();

  @override
  Future<void> get failed => _failed.future;

  @override
  bool get hasSound => _controller?.enableAudio ?? true;

  bool _closed = false;

  /// 720p стигат, за да се види цялото тяло, а три минути са под 70 MB.
  static const videoBitrate = 2500 * 1000;
  static const audioBitrate = 96 * 1000;

  @override
  Future<void> open() => _guard(() async {
    final cameras = await availableCameras();
    final back = cameras
        .where((c) => c.lensDirection == CameraLensDirection.back)
        .firstOrNull;
    final chosen = back ?? cameras.firstOrNull;
    if (chosen == null) throw const CameraFailure(CameraProblem.unavailable);
    CameraController controller;
    try {
      controller = await _initialized(chosen, sound: true);
    } on CameraException catch (error) {
      if (!error.code.startsWith('Audio')) rethrow;
      // Отказан е само микрофонът: видео без звук пак е полезно.
      controller = await _initialized(chosen, sound: false);
    }
    // Докато се е чакало разрешението, екранът може да е затворен.
    if (_closed) return controller.dispose();
    controller.addListener(() {
      if (controller.value.hasError && !_failed.isCompleted) {
        _failed.complete();
      }
    });
    _controller = controller;
  });

  Future<CameraController> _initialized(
    CameraDescription camera, {
    required bool sound,
  }) async {
    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: sound,
      videoBitrate: videoBitrate,
      audioBitrate: audioBitrate,
    );
    try {
      await controller.initialize();
      return controller;
    } on Object {
      await controller.dispose();
      rethrow;
    }
  }

  @override
  Widget preview() => CameraPreview(_controller!);

  @override
  Future<void> start() => _guard(() async {
    await _controller!.prepareForVideoRecording();
    await _controller!.startVideoRecording();
  });

  @override
  Future<File> stop() =>
      _guard(() async => File((await _controller!.stopVideoRecording()).path));

  @override
  Future<void> close() async {
    _closed = true;
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on CameraException catch (error) {
      throw CameraFailure(
        error.code.contains('AccessDenied') ||
                error.code.contains('AccessRestricted')
            ? CameraProblem.denied
            : CameraProblem.unavailable,
      );
    } on PlatformException {
      throw const CameraFailure(CameraProblem.unavailable);
    } on MissingPluginException {
      throw const CameraFailure(CameraProblem.unavailable);
    }
  }
}
