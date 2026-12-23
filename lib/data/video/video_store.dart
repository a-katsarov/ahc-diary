// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../backup/undo_store.dart' show BackgroundRunner;
import '../db/database_key.dart';
import 'video_cipher.dart';
import 'video_failure.dart';

/// Записано видео: името в служебната папка и размерът преди шифроването.
typedef StoredVideo = ({String fileName, int byteSize});

final _name = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\.vid$',
);

/// Името идва и от чужд архив: само наше име може да стане път до файл.
bool isVideoFileName(String name) => _name.hasMatch(name);

/// Папката с видеата е до базата, в [data].
Directory videoFolder(Directory data) => Directory(p.join(data.path, 'video'));

/// Дали в [data] има поне едно запазено видео или снимка.
bool hasStoredVideos(Directory data) {
  final folder = videoFolder(data);
  return folder.existsSync() &&
      folder.listSync().any((entry) => isVideoFileName(p.basename(entry.path)));
}

String videoFileName(String uuid) => '$uuid.vid';

/// Шифрованите видеа. Незащитено копие има само докато се снима и докато се
/// гледа, във временната папка на приложението.
class VideoStore {
  VideoStore({
    required this.directory,
    required this.temporaryFolders,
    required this.keys,
    required this.nextKeys,
    required this.run,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v7;

  /// До базата: извън галерията и извън системните архиви.
  final Directory directory;

  /// Служебната временна папка е първа; камерата може да ползва и друга.
  final Future<List<Directory>> Function() temporaryFolders;
  final DatabaseKeyStore keys;

  /// Вторият ключ, направен след изгубен първи. Първият не се презаписва:
  /// ако се появи пак, старите видеа се отварят с него.
  final DatabaseKeyStore nextKeys;
  final BackgroundRunner run;
  final String Function() _newId;

  static const _playFolder = 'diary-video';

  /// Записани, но още без ред в базата: почистването не ги пипа.
  final _pending = <String>{};

  /// Копията, които в момента се гледат.
  final _playing = <String>{};

  /// Заснети, но още незаписани: чакат родителя да реши.
  final _held = <String>{};

  /// Докато камерата снима, името на файла ѝ не се знае.
  int _recordings = 0;

  File file(String fileName) {
    if (!isVideoFileName(fileName)) {
      throw const VideoException(VideoProblem.missing);
    }
    return File(p.join(directory.path, fileName));
  }

  bool has(String fileName) =>
      isVideoFileName(fileName) && file(fileName).existsSync();

  /// Размерът на видеото според самия файл; `null`, ако го няма или е отрязан.
  int? sizeOf(String fileName) =>
      has(fileName) ? plainVideoLength(file(fileName).lengthSync()) : null;

  /// Камерата започва да снима: временните ѝ файлове не се чистят.
  void beginRecording() => _recordings++;

  /// Камерата е спряла. Заснетото в [recording] се пази до [discard]; без него
  /// каквото е останало, може да се чисти.
  void endRecording([File? recording]) {
    if (_recordings > 0) _recordings--;
    if (recording != null) _held.add(recording.path);
  }

  /// Незащитеното заснето вече не е нужно.
  Future<void> discard(File recording) async {
    _held.remove(recording.path);
    await _delete(recording);
  }

  /// Няма ключ, а има видеа, заключени с него. Старите не могат да се отворят,
  /// но файловете им остават.
  Future<bool> isKeyLost() async {
    try {
      return (await _savedKeys()).isEmpty && await _hasVideos();
    } on Object {
      return false;
    }
  }

  Future<bool> _hasVideos() async =>
      (await _entries(directory))
          .any((entry) => isVideoFileName(p.basename(entry.path)));

  /// Шифрова [recording]. Оригиналът остава, докато не е записано и в базата:
  /// тогава се викат [settle] и [discard]. С [replaceLostKey] на мястото на
  /// изгубен ключ се прави нов, под друго име.
  Future<StoredVideo> save(
    File recording, {
    bool replaceLostKey = false,
  }) async {
    try {
      final byteSize = await recording.length();
      if (byteSize == 0) throw const VideoException(VideoProblem.cannotSave);
      final fileName = videoFileName(_newId());
      final key = await _key(create: true, replaceLost: replaceLostKey);
      await receive(
        fileName,
        (target) =>
            run(_sealing(recording.path, target.path, key, fileName, byteSize)),
      );
      return (fileName: fileName, byteSize: byteSize);
    } on FileSystemException catch (error) {
      throw VideoException(saveProblem(error), error.runtimeType);
    }
  }

  /// Подава временен файл за шифрованото и го слага на мястото му, чак когато
  /// [write] е успял.
  Future<void> receive(
    String fileName,
    Future<void> Function(File target) write,
  ) async {
    final target = file(fileName);
    // Готово видео никога не се презаписва.
    if (target.existsSync()) throw const VideoException(VideoProblem.inUse);
    final part = File('${target.path}$_unfinished');
    _pending.add(fileName);
    try {
      await directory.create(recursive: true);
      await write(part);
      await part.rename(target.path);
    } on Object {
      _pending.remove(fileName);
      await _delete(part);
      rethrow;
    }
  }

  /// Редът в базата е записан или няма да бъде: файлът вече не е защитен от
  /// почистването.
  void settle(Iterable<String> fileNames) => _pending.removeAll(fileNames);

  /// Отворено копие за гледане. Който го е поискал, го връща с [closeCopy].
  Future<File> openCopy(String fileName) async {
    final source = file(fileName);
    if (!source.existsSync()) {
      throw const VideoException(VideoProblem.missing);
    }
    final key = await keyFor(fileName);
    final folder = Directory(
      p.join((await temporaryFolders()).first.path, _playFolder),
    );
    final copy = File(p.join(folder.path, '${_newId()}.mp4'));
    _playing.add(copy.path);
    try {
      await folder.create(recursive: true);
      await run(_opening(source.path, copy.path, key, fileName));
      return copy;
    } on Object catch (error) {
      await closeCopy(copy);
      if (error is FileSystemException) {
        throw VideoException(saveProblem(error), error.runtimeType);
      }
      rethrow;
    }
  }

  Future<void> closeCopy(File copy) async {
    _playing.remove(copy.path);
    await _delete(copy);
  }

  Future<void> delete(String fileName) async {
    if (isVideoFileName(fileName)) await _delete(file(fileName));
  }

  /// Маха незащитените копия, останали от прекъснато снимане или гледане.
  /// Каквото се снима, гледа или чака решение, остава.
  Future<void> cleanTemporary() async {
    for (final (index, folder) in (await temporaryFolders()).indexed) {
      for (final entry in await _entries(folder)) {
        final name = p.basename(entry.path);
        if (entry is Directory) {
          if (index == 0 && name == _playFolder) {
            for (final copy in await _entries(entry)) {
              if (!_playing.contains(copy.path)) await _delete(copy);
            }
          } else if (name == 'camera') {
            // Тук снима пакетът за камерата на iOS.
            await _cleanRecordings(entry);
          }
        } else if ((name.startsWith('REC') && name.endsWith('.mp4')) ||
            (name.startsWith('CAP') && name.endsWith('.jpg'))) {
          // А тук на Android: видео или снимка на опаковка.
          await _deleteRecording(entry);
        }
      }
    }
  }

  Future<void> _cleanRecordings(Directory folder) async {
    for (final entry in await _entries(folder)) {
      entry is Directory
          ? await _cleanRecordings(entry)
          : await _deleteRecording(entry);
    }
  }

  Future<void> _deleteRecording(FileSystemEntity entry) async {
    if (_recordings == 0 && !_held.contains(entry.path)) await _delete(entry);
  }

  /// Видеата и недописаните файлове в папката, без тези, които в момента се
  /// записват. Чужди имена не се връщат.
  Future<List<File>> settled() async => [
    for (final entry in await _entries(directory))
      if (entry is File &&
          isVideoFileName(_finalName(entry)) &&
          !_pending.contains(_finalName(entry)))
        entry,
  ];

  static const _unfinished = '.part';

  String _finalName(File file) {
    final name = p.basename(file.path);
    return name.endsWith(_unfinished)
        ? name.substring(0, name.length - _unfinished.length)
        : name;
  }

  /// Трие тези от [files], чието име не е сред [keep]. Недописаният файл няма
  /// такова име и винаги отпада.
  Future<int> keepOnly(Set<String> keep, List<File> files) async {
    var deleted = 0;
    for (final file in files) {
      if (keep.contains(p.basename(file.path))) continue;
      await _delete(file);
      deleted++;
    }
    return deleted;
  }

  Future<List<FileSystemEntity>> _entries(Directory folder) async =>
      folder.existsSync()
      ? await folder.list(followLinks: false).toList()
      : const [];

  Future<void> _delete(FileSystemEntity entry) async {
    try {
      if (await entry.exists()) await entry.delete(recursive: true);
    } on FileSystemException {
      // Ще се опита пак при следващото почистване.
    }
  }

  /// Наличните ключове, новият първи. Грешка в хранилището хвърля.
  Future<List<String>> _savedKeys() async => [
    for (final store in [nextKeys, keys])
      if (await store.read() case final key? when isDatabaseKey(key)) key,
  ];

  /// Ключът за ново видео, отделен от ключа на базата. Нов се прави само когато
  /// няма нито един; записан ключ никога не се сменя.
  Future<String> _key({required bool create, bool replaceLost = false}) async {
    try {
      final saved = await _savedKeys();
      if (saved.isNotEmpty) return saved.first;
      if (create) {
        final hasVideos = await _hasVideos();
        if (hasVideos && !replaceLost) {
          throw const VideoException(VideoProblem.keyLost);
        }
        final place = hasVideos || await keys.read() != null ? nextKeys : keys;
        if (await place.read() == null) {
          final created = generateDatabaseKey();
          await place.write(created);
          if (await place.read() == created) return created;
        }
      }
    } on VideoException {
      rethrow;
    } on Object catch (error) {
      throw VideoException(VideoProblem.noKey, error.runtimeType);
    }
    throw const VideoException(VideoProblem.noKey);
  }

  /// Ключът, с който се отваря това видео: пробват се всички налични.
  Future<String> keyFor(String fileName) async {
    final List<String> saved;
    try {
      saved = await _savedKeys();
    } on Object catch (error) {
      throw VideoException(VideoProblem.noKey, error.runtimeType);
    }
    if (saved.isEmpty) throw const VideoException(VideoProblem.noKey);
    if (saved.length == 1) return saved.single;
    for (final key in saved) {
      try {
        await run(_probing(file(fileName).path, key, fileName));
        return key;
      } on VideoException {
        // Може да е с другия ключ.
      }
    }
    throw const VideoException(VideoProblem.damaged);
  }

  /// Ключът за внесени видеа.
  Future<String> keyForImport({bool replaceLostKey = false}) =>
      _key(create: true, replaceLost: replaceLostKey);

  // Отделни функции: към другия isolate тръгват само тези стойности.
  static Future<void> Function() _sealing(
    String from,
    String to,
    String key,
    String name,
    int length,
  ) =>
      () => withVideoKey(key, (sodium, key) async {
        final target = File(to);
        final written = await writeParts(
          target,
          sealVideo(sodium, key, readParts(File(from), length: length), name),
        );
        // Оригиналът се трие веднага след това: шифрованото трябва да се отваря.
        await openVideo(
          sodium,
          key,
          target,
          name,
          length: written,
        ).drain<void>();
      });

  static Future<void> Function() _opening(
    String from,
    String to,
    String key,
    String name,
  ) =>
      () => withVideoKey(key, (sodium, key) async {
        final source = File(from);
        await writeParts(
          File(to),
          openVideo(sodium, key, source, name, length: await source.length()),
        );
      });

  /// Стига първото парче: с чужд ключ не се отваря и то.
  static Future<void> Function() _probing(
    String path,
    String key,
    String name,
  ) =>
      () => withVideoKey(key, (sodium, key) async {
        final source = File(path);
        await openVideo(
          sodium,
          key,
          source,
          name,
          length: await source.length(),
        ).first;
      });
}
