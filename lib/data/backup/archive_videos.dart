// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:sodium/sodium_sumo.dart';

import '../db/database_key.dart';
import '../video/video_cipher.dart';
import '../video/video_store.dart';
import 'archive_format.dart';
import 'backup_failure.dart';
import 'undo_store.dart' show BackgroundRunner;

// Архив с видеа, версия 2 на файла:
//
//   DIARYBK\0 | версия u16 = 2 | дължина на архива u64 | архив версия 1 | видеа
//
// Архивът вътре е същият като без видеа и се отваря по същия начин. В него,
// под паролата, са случайният ключ на видеата и списъкът им; всяко видео е
// отделен поток. Така файлът се прави и чете на парчета, а не в паметта.
// Архив без видеа остава версия 1.

const archiveWithVideosVersion = 2;
const _prefixLength = 18;

/// Какви видеа носи архивът и с какъв ключ са.
class ArchiveVideos {
  const ArchiveVideos({required this.key, required this.files});

  /// `null` при всяко съмнение: името става път до файл.
  static ArchiveVideos? fromJson(Object? json) {
    if (json is! Map) return null;
    final key = json['key'], files = json['files'];
    if (key is! String || !isDatabaseKey(key) || files is! List) return null;
    final result = <StoredVideo>[];
    final names = <String>{};
    for (final file in files) {
      if (file is! List || file.length != 2) return null;
      final name = file[0], size = file[1];
      if (name is! String || !isVideoFileName(name) || !names.add(name)) {
        return null;
      }
      if (size is! int || size <= 0 || size > maxVideoBytes) return null;
      result.add((fileName: name, byteSize: size));
    }
    return ArchiveVideos(key: key, files: result);
  }

  /// Нищо заснето в приложението не стига дотук.
  static const maxVideoBytes = 1 << 31;

  final String key;
  final List<StoredVideo> files;

  int get byteSize => files.fold(0, (sum, file) => sum + file.byteSize);

  Map<String, Object?> toJson() => {
    'key': key,
    'files': [
      for (final file in files) [file.fileName, file.byteSize],
    ],
  };
}

/// Кои от [names] се отварят и колко са наистина големи. Повреденото и
/// липсващото се пропускат: едно лошо видео не бива да спре архива.
Future<({List<StoredVideo> files, int skipped})> checkedVideos({
  required Iterable<String> names,
  required VideoStore store,
  required BackgroundRunner run,
}) async {
  // Повторено име би сложило видеото два пъти и файлът не би се отворил.
  final all = {...names};
  if (all.isEmpty) return (files: const <StoredVideo>[], skipped: 0);
  final files = <StoredVideo>[];
  for (final name in all) {
    final file = store.file(name);
    try {
      final length = await file.length();
      final key = await store.keyFor(name);
      await run(_checking(file.path, 0, length, name, key));
      files.add((fileName: name, byteSize: plainVideoLength(length)!));
    } on Object {
      // Брои се като пропуснато.
    }
  }
  return (files: files, skipped: all.length - files.length);
}

Future<void> Function() _checking(
  String path,
  int start,
  int length,
  String name,
  String key,
) =>
    () => withVideoKey(
      key,
      (sodium, key) => openVideo(
        sodium,
        key,
        File(path),
        name,
        start: start,
        length: length,
      ).drain<void>(),
    );

/// Пише в [target] архива [main] и видеата, прешифровани с ключа на архива.
Future<void> writeArchiveWithVideos({
  required File target,
  required Uint8List main,
  required ArchiveVideos videos,
  required VideoStore store,
  required BackgroundRunner run,
}) async {
  final prefix = Uint8List(_prefixLength);
  prefix.setAll(0, archiveMagic);
  ByteData.sublistView(prefix)
    ..setUint16(8, archiveWithVideosVersion, Endian.little)
    ..setUint32(10, main.length, Endian.little);
  final sources = [
    for (final file in videos.files)
      (
        path: store.file(file.fileName).path,
        name: file.fileName,
        key: await store.keyFor(file.fileName),
      ),
  ];
  await run(_writing(target.path, prefix, main, sources, videos.key));
  // Каквото не може да се внесе обратно, не е архив.
  try {
    var start = _prefixLength + main.length;
    for (final (:fileName, :byteSize) in videos.files) {
      final length = sealedVideoLength(byteSize);
      await run(_checking(target.path, start, length, fileName, videos.key));
      start += length;
    }
    if (await target.length() != start) throw const FormatException('length');
  } on Object {
    if (target.existsSync()) await target.delete();
    throw const BackupException(BackupProblem.cannotCreate);
  }
}

Future<void> Function() _writing(
  String target,
  Uint8List prefix,
  Uint8List main,
  List<({String path, String name, String key})> sources,
  String archiveKey,
) =>
    () => withVideoKey(archiveKey, (sodium, archive) async {
      final locals = <String, SecureKey>{
        for (final key in {for (final source in sources) source.key})
          key: sodium.secureCopy(sodium.hex2bin(key)),
      };
      Stream<Uint8List> parts() async* {
        yield prefix;
        yield main;
        for (final (:path, :name, :key) in sources) {
          final file = File(path);
          yield* sealVideo(
            sodium,
            archive,
            openVideo(
              sodium,
              locals[key]!,
              file,
              name,
              length: await file.length(),
            ),
            name,
          );
        }
      }

      try {
        await writeParts(File(target), parts());
      } finally {
        for (final key in locals.values) {
          key.dispose();
        }
      }
    });

/// Чете избрания файл. Видеата са най-много [maxVideos] байта, колкото е
/// мястото на телефона; `null` е без граница. Архивът е в паметта, а видеата, ако има, отиват
/// шифровани във файла от [videoFile].
Future<({Uint8List archive, File? videos})> readPickedArchive(
  Stream<List<int>> source, {
  required Future<File> Function() videoFile,
  int? maxVideos,
}) async {
  final start = BytesBuilder(copy: false);
  int? mainLength;
  File? file;
  RandomAccessFile? output;
  var done = false;
  var written = 0;
  try {
    await for (final part in source) {
      if (output != null) {
        written += part.length;
        if (maxVideos != null && written > maxVideos) {
          throw const BackupException(BackupProblem.noSpace);
        }
        await output.writeFrom(part);
        continue;
      }
      start.add(part);
      if (mainLength == null && start.length >= _prefixLength) {
        mainLength = _mainLength(start.toBytes());
      }
      final wanted = mainLength == null || mainLength < 0
          ? null
          : _prefixLength + mainLength;
      if (wanted == null && start.length > maxArchiveBytes) {
        throw const BackupException(BackupProblem.tooLarge);
      }
      if (wanted != null && start.length >= wanted) {
        final bytes = start.takeBytes();
        start.add(Uint8List.sublistView(bytes, _prefixLength, wanted));
        file = await videoFile();
        output = await file.open(mode: FileMode.writeOnly);
        written = bytes.length - wanted;
        await output.writeFrom(bytes, wanted);
      }
    }
    if (mainLength != null && mainLength >= 0 && output == null) {
      // Отрязан е още в самия архив.
      throw const BackupException(BackupProblem.cannotOpen);
    }
    await output?.flush();
    done = true;
    return (archive: start.takeBytes(), videos: file);
  } finally {
    await output?.close();
    if (!done && file != null && file.existsSync()) await file.delete();
  }
}

/// Дължината на архива вътре; -1, ако файлът е без видеа или не е наш.
int _mainLength(Uint8List start) {
  for (final (index, byte) in archiveMagic.indexed) {
    if (start[index] != byte) return -1;
  }
  final data = ByteData.sublistView(start);
  if (data.getUint16(8, Endian.little) != archiveWithVideosVersion) return -1;
  final length = data.getUint32(10, Endian.little);
  if (data.getUint32(14, Endian.little) != 0 || length > maxArchiveBytes) {
    throw const BackupException(BackupProblem.tooLarge);
  }
  return length;
}

/// Прибира видеата от [source] в приложението. [names] са исканите: името в
/// архива и името тук. Повредено видео не спира останалите; връща колко не са
/// станали.
Future<int> importArchiveVideos({
  required File source,
  required ArchiveVideos videos,
  required Map<String, String> names,
  required VideoStore store,
  required BackgroundRunner run,
  bool replaceLostKey = false,
}) async {
  if (names.isEmpty) return 0;
  final localKey = await store.keyForImport(replaceLostKey: replaceLostKey);
  var failed = 0;
  var start = 0;
  for (final (:fileName, :byteSize) in videos.files) {
    final length = sealedVideoLength(byteSize);
    if (names[fileName] case final here?) {
      try {
        await store.receive(
          here,
          (target) => run(
            _receiving(
              source.path,
              target.path,
              (start: start, length: length),
              (archive: fileName, here: here),
              (archive: videos.key, here: localKey),
            ),
          ),
        );
      } on Object {
        failed++;
      } finally {
        store.settle([here]);
      }
    }
    start += length;
  }
  return failed;
}

Future<void> Function() _receiving(
  String source,
  String target,
  ({int start, int length}) range,
  ({String archive, String here}) names,
  ({String archive, String here}) keys,
) =>
    () => withVideoKey(
      keys.archive,
      (sodium, archive) => withVideoKey(
        keys.here,
        (_, here) => writeParts(
          File(target),
          sealVideo(
            sodium,
            here,
            openVideo(
              sodium,
              archive,
              File(source),
              names.archive,
              start: range.start,
              length: range.length,
            ),
            names.here,
          ),
        ),
      ),
    );
