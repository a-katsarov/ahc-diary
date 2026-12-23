// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../video/video_camera.dart' show CameraFailure, CameraProblem;

/// Камерата за снимка на опаковка. Като при видеото системната не се ползва:
/// тя може да остави копие в галерията.
abstract interface class PhotoCamera {
  /// Пита за разрешение при първото ползване и пуска картината.
  Future<void> open();

  /// Картината на живо; само след [open].
  Widget preview();

  /// Незащитеният файл; получателят веднага го шифрова и трие.
  Future<File> take();

  Future<void> close();
}

/// Нова камера за всяко отваряне на екрана.
final photoCameraProvider = Provider<PhotoCamera Function()>(
  (ref) => DevicePhotoCamera.new,
);

class DevicePhotoCamera implements PhotoCamera {
  CameraController? _controller;
  bool _closed = false;

  @override
  Future<void> open() => _guard(() async {
    final cameras = await availableCameras();
    final chosen =
        cameras
            .where((c) => c.lensDirection == CameraLensDirection.back)
            .firstOrNull ??
        cameras.firstOrNull;
    if (chosen == null) throw const CameraFailure(CameraProblem.unavailable);
    // 1080p: дребният текст на етикета се чете. Без микрофон.
    final controller = CameraController(
      chosen,
      ResolutionPreset.veryHigh,
      enableAudio: false,
    );
    try {
      await controller.initialize();
    } on Object {
      await controller.dispose();
      rethrow;
    }
    // Докато се е чакало разрешението, екранът може да е затворен.
    if (_closed) return controller.dispose();
    _controller = controller;
  });

  @override
  Widget preview() => CameraPreview(_controller!);

  @override
  Future<File> take() =>
      _guard(() async => File((await _controller!.takePicture()).path));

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
