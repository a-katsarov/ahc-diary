// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/video/video_failure.dart';
import 'package:ahc_diary/data/video/video_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class MemoryVideoKeys implements DatabaseKeyStore {
  String? key;
  Object? failure;

  @override
  Future<String?> read() async {
    if (failure case final failure?) throw failure;
    return key;
  }

  @override
  Future<void> write(String key) async => this.key = key;
}

/// Папките на един телефон, изтрити след теста.
class VideoPhone {
  VideoPhone() {
    root = Directory.systemTemp.createTempSync('video_test');
    addTearDown(() => root.deleteSync(recursive: true));
    temporary = Directory(p.join(root.path, 'cache'))..createSync();
    videos = Directory(p.join(root.path, 'diary', 'video'));
    store = VideoStore(
      directory: videos,
      temporaryFolders: () async => [temporary],
      keys: keys,
      nextKeys: nextKeys,
      run: <T>(work) => work(),
    );
  }

  late final Directory root;
  late final Directory temporary;
  late final Directory videos;
  final keys = MemoryVideoKeys();
  final nextKeys = MemoryVideoKeys();
  late final VideoStore store;

  /// Измислено „видео“: разпознаваеми байтове, а не истински запис.
  static Uint8List content([int length = 200000]) =>
      Uint8List.fromList([for (var i = 0; i < length; i++) (i * 31 + 7) & 255]);

  /// Файл, какъвто оставя камерата.
  File recording([List<int>? bytes, String name = 'REC1.mp4']) =>
      File(p.join(temporary.path, name))..writeAsBytesSync(bytes ?? content());

  Set<String> names(Directory folder) => folder.existsSync()
      ? {for (final entry in folder.listSync()) p.basename(entry.path)}
      : const {};

  /// Незащитени файлове в цялата папка на приложението.
  List<String> get plain => [
    for (final entry in root.listSync(recursive: true))
      if (entry is File && entry.path.endsWith('.mp4')) p.basename(entry.path),
  ];
}

Matcher failsWithVideo(VideoProblem problem) =>
    throwsA(isA<VideoException>().having((e) => e.problem, 'problem', problem));
