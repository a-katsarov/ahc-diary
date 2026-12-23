// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/time.dart';
import '../video/free_space.dart';
import '../video/video_cipher.dart' show readParts;
import 'archive_format.dart' show ArchiveHeader;
import 'archive_videos.dart';
import 'backup_failure.dart';

/// Файл за споделяне или запазване.
typedef OutgoingFile = ({String name, String mimeType, Uint8List bytes});

/// Избран файл за внасяне.
typedef IncomingFile = ({String name, Uint8List bytes});

/// Името не издава нито детето, нито диагнозата.
String backupFileName(Day day, String extension, [int? number]) =>
    'diary-backup-${day.iso}${number == null ? '' : '-$number'}.$extension';

/// Системните диалози. Отделено е, за да се тества без телефон.
abstract interface class FileExchange {
  /// `false`, ако родителят се е отказал.
  Future<bool> share(List<OutgoingFile> files, {Rect? origin});

  /// Колко файла са запазени: родителят може да се откаже по средата.
  Future<int> save(List<OutgoingFile> files);

  /// `null`, ако нищо не е избрано.
  Future<IncomingFile?> pick();

  /// Чете файл, отворен от друго приложение, със същите граници като [pick],
  /// и трие копието му. [name] е само за показване.
  Future<IncomingFile> open(File file, String name);

  /// Видеата от последно избрания архив, още шифровани; `null`, ако няма.
  File? get pickedVideos;

  /// Маха [pickedVideos], когато внасянето е приключило.
  Future<void> clearPicked();

  /// Място за голям файл, който се пише на парчета, а не в паметта.
  Future<File> newFile(String name);

  /// Споделя или запазва файла от [newFile] и после го маха.
  Future<bool> shareFile(File file, {Rect? origin});

  Future<bool> saveFile(File file);

  /// Маха останалите временни копия.
  Future<void> clean();
}

class SystemFileExchange implements FileExchange {
  SystemFileExchange({
    this.temporaryDirectory = getTemporaryDirectory,
    this.keepShared = const Duration(minutes: 10),
    this.send,
    this.clearPicker = FilePicker.clearTemporaryFiles,
  });

  /// Служебна папка: други приложения и системният архив не я виждат.
  final Future<Directory> Function() temporaryDirectory;

  /// Споделянето не казва кога другото приложение е прочело файла: пощата
  /// често го чете чак при изпращането.
  final Duration keepShared;

  /// Системният прозорец; в тестове се подменя.
  final Future<ShareResult> Function(ShareParams)? send;

  /// Копията на прозореца за избор и запазване: на iOS файлът за „Запази“ е в
  /// негова папка. Файла на отворен прозорец за запазване пакетът не трие.
  final Future<void> Function() clearPicker;

  /// Избраното се чете от копието на прозореца. Общо е: чистенето при старт е
  /// с друг обект.
  static var _picking = 0;

  final _timers = <Timer>[];

  static const _folder = 'diary-export';
  static const _pickedFolder = 'diary-import';
  static const _archiveType = 'application/octet-stream';

  /// Тук пакетът `share_plus` копира файловете на Android.
  static const _shareFolder = 'share_plus';

  @override
  Future<bool> share(List<OutgoingFile> files, {Rect? origin}) async {
    final folder = await _newFolder();
    try {
      final shared = <XFile>[];
      for (final file in files) {
        final path = p.join(folder.path, file.name);
        await File(path).writeAsBytes(file.bytes, flush: true);
        shared.add(XFile(path, mimeType: file.mimeType));
      }
      return await _send(shared, folder, origin);
    } on Object {
      await _deleteQuietly(folder);
      await _deletePluginCopy();
      rethrow;
    }
  }

  /// Отделна папка за всяко споделяне: предишният файл може още да се чете.
  Future<Directory> _newFolder() async {
    final root = await temporaryDirectory();
    final parent = Directory(p.join(root.path, _folder));
    await parent.create(recursive: true);
    return parent.createTemp();
  }

  /// На Android пакетът държи свое копие на последно споделеното и сам го
  /// подменя при следващото споделяне.
  Future<void> _deletePluginCopy() async {
    final root = await temporaryDirectory();
    await _deleteQuietly(Directory(p.join(root.path, _shareFolder)));
  }

  Future<void> _deleteQuietly(Directory folder) async {
    try {
      if (folder.existsSync()) await folder.delete(recursive: true);
    } on FileSystemException {
      // Още е отворен: остава за следващия старт.
    }
  }

  Future<bool> _send(List<XFile> files, Directory folder, Rect? origin) async {
    final result = await (send ?? SharePlus.instance.share)(
      ShareParams(files: files, sharePositionOrigin: origin),
    );
    if (result.status == ShareResultStatus.dismissed) {
      await _deleteQuietly(folder);
      await _deletePluginCopy();
      return false;
    }
    late final Timer timer;
    timer = Timer(keepShared, () {
      _timers.remove(timer);
      unawaited(_deleteQuietly(folder));
      // Копието на пакета е на последното споделяне.
      if (_timers.isEmpty) unawaited(_deletePluginCopy());
    });
    _timers.add(timer);
    return true;
  }

  @override
  Future<File> newFile(String name) async {
    return File(p.join((await _newFolder()).path, name));
  }

  @override
  Future<bool> shareFile(File file, {Rect? origin}) async {
    try {
      return await _send(
        [XFile(file.path, mimeType: _archiveType)],
        file.parent,
        origin,
      );
    } on Object {
      await _deleteQuietly(file.parent);
      rethrow;
    }
  }

  @override
  Future<bool> saveFile(File file) async {
    // На iOS запазването е в прозореца за споделяне: пакетът няма друг начин
    // за файл, който не се събира в паметта.
    if (!FilePicker.supportsSaveFileFromStream) return shareFile(file);
    try {
      final saved = await FilePicker.saveFileFromStream(
        fileName: p.basename(file.path),
        data: readParts(file, length: await file.length()),
        mimeType: _archiveType,
      );
      return saved != null;
    } finally {
      await _deleteQuietly(file.parent);
    }
  }

  @override
  Future<int> save(List<OutgoingFile> files) async {
    for (final (index, file) in files.indexed) {
      final saved = await FilePicker.saveFile(
        fileName: file.name,
        bytes: file.bytes,
        mimeType: file.mimeType,
      );
      if (saved == null) return index;
    }
    return files.length;
  }

  @override
  Future<IncomingFile?> pick() async {
    await clearPicked();
    _picking++;
    try {
      // Без филтър по разширение: телефоните не познават нашето.
      final file = await FilePicker.pickFile();
      if (file == null) return null;
      return await _read(file.readAsByteStream(), file.name);
    } finally {
      _picking--;
      await clearPicker();
    }
  }

  @override
  Future<IncomingFile> open(File file, String name) async {
    await clearPicked();
    try {
      final incoming = await _read(file.openRead(), name);
      // Чужд файл и по-нова версия се казват преди въпроса за паролата.
      ArchiveHeader.parse(incoming.bytes);
      return incoming;
    } on FileSystemException {
      throw const BackupException(BackupProblem.unreadable);
    } finally {
      try {
        await file.delete();
      } on FileSystemException {
        // Остава за следващото отваряне; папката е временна.
      }
    }
  }

  Future<IncomingFile> _read(Stream<List<int>> source, String name) async {
    final (:archive, :videos) = await readPickedArchive(
      source,
      videoFile: () async {
        final root = await temporaryDirectory();
        final folder = Directory(p.join(root.path, _pickedFolder));
        await folder.create(recursive: true);
        return File(p.join(folder.path, 'videos'));
      },
      maxVideos: switch (freeSpace(await temporaryDirectory())) {
        final free? => math.max(0, free - 100 * 1000 * 1000),
        null => null,
      },
    );
    _pickedVideos = videos;
    return (name: name, bytes: archive);
  }

  File? _pickedVideos;

  @override
  File? get pickedVideos => _pickedVideos;

  @override
  Future<void> clearPicked() async {
    _pickedVideos = null;
    try {
      await _deleteFolders(const [_pickedFolder]);
    } on FileSystemException {
      // Остава за следващия старт.
    }
  }

  @override
  Future<void> clean() async {
    for (final timer in _timers) {
      timer.cancel();
    }
    _timers.clear();
    try {
      await _deleteFolders(const [_folder, _shareFolder, _pickedFolder]);
    } finally {
      // Изборът в момента чисти след себе си сам.
      if (_picking == 0) await clearPicker();
    }
  }

  Future<void> _deleteFolders(List<String> names) async {
    final root = await temporaryDirectory();
    for (final name in names) {
      final folder = Directory(p.join(root.path, name));
      if (folder.existsSync()) await folder.delete(recursive: true);
    }
  }
}
