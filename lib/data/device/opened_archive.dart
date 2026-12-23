// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../providers.dart';

/// Защо отвореният отвън файл не е приет.
enum ArrivalProblem {
  /// Не е архив от това приложение.
  foreign,

  /// Другото приложение не даде файла.
  unreadable,
  noSpace,
}

/// Файл, отворен от поща, чат или файлове. Копието е в частната временна
/// папка, под случайно име.
class ArrivedArchive {
  const ArrivedArchive.file(File this.file, this.name) : problem = null;

  const ArrivedArchive.refused(ArrivalProblem this.problem)
    : file = null,
      name = '';

  final File? file;

  /// Само за показване: идва от другото приложение и никога не става път.
  final String name;
  final ArrivalProblem? problem;
}

/// Какво е дошло и дали телефонът още копира файл.
typedef Arrival = ({ArrivedArchive? archive, bool copying});

/// Връзката с кода на телефона.
abstract interface class ArchiveArrivals {
  /// Новодошлото; чете се веднъж.
  Future<Arrival> take();

  /// Вика се, когато започне и когато свърши копирането на файл.
  void onArrival(void Function()? listener);

  /// Спира копирането.
  Future<void> cancel();

  /// Маха копията, които не са поети, без [keep] и без това, което телефонът
  /// още копира.
  Future<void> clean({File? keep});
}

final archiveArrivalsProvider = Provider<ArchiveArrivals>(
  (ref) => ChannelArchiveArrivals(clock: ref.watch(clockProvider)),
);

class ChannelArchiveArrivals implements ArchiveArrivals {
  const ChannelArchiveArrivals({
    this.temporaryDirectory = getTemporaryDirectory,
    required this.clock,
  });

  final Future<Directory> Function() temporaryDirectory;
  final DateTime Function() clock;

  static const _channel = MethodChannel('org.ahcbg.diary/archive');

  /// Същото име е в ArchiveOpenPlugin.kt и SceneDelegate.swift.
  static const folderName = 'diary-open';

  Future<Directory> _folder() async =>
      Directory(p.join((await temporaryDirectory()).path, folderName));

  @override
  Future<Arrival> take() async {
    final Map<String, Object?>? answer;
    try {
      answer = await _channel.invokeMapMethod<String, Object?>('take');
    } on MissingPluginException {
      return (archive: null, copying: false);
    } on PlatformException {
      return (
        archive: const ArrivedArchive.refused(ArrivalProblem.unreadable),
        copying: false,
      );
    }
    return (
      archive: answer == null ? null : await _archive(answer),
      copying: answer?['copying'] == true,
    );
  }

  Future<ArrivedArchive?> _archive(Map<String, Object?> answer) async {
    if (answer['problem'] case final String problem) {
      return ArrivedArchive.refused(
        ArrivalProblem.values.asNameMap()[problem] ?? ArrivalProblem.unreadable,
      );
    }
    if (!answer.containsKey('path')) return null;
    final path = answer['path'];
    // Приема се само файл направо в папката, която пълни кодът на телефона.
    if (path is! String ||
        !p.equals(p.dirname(path), (await _folder()).path) ||
        !File(path).existsSync()) {
      return const ArrivedArchive.refused(ArrivalProblem.unreadable);
    }
    return ArrivedArchive.file(File(path), shownFileName(answer['name']));
  }

  /// Старо `.part` е от спряно по средата приложение.
  bool _isCopying(FileSystemEntity file) {
    if (p.extension(file.path) != partialExtension) return false;
    // iOS пренася и часа на промяна на оригинала, затова се гледа и другият.
    final FileStat(:changed, :modified) = file.statSync();
    final last = changed.isAfter(modified) ? changed : modified;
    return clock().difference(last).abs() < const Duration(minutes: 10);
  }

  @override
  void onArrival(void Function()? listener) => _channel.setMethodCallHandler(
    listener == null ? null : (call) async => listener(),
  );

  @override
  Future<void> cancel() async {
    try {
      await _channel.invokeMethod<void>('cancel');
    } on MissingPluginException {
      // Тестове и настолна машина.
    } on PlatformException {
      // Файлът така или иначе не се внася сам.
    }
  }

  @override
  Future<void> clean({File? keep}) async {
    try {
      final folder = await _folder();
      if (!folder.existsSync()) return;
      for (final file in folder.listSync()) {
        if (keep != null && p.equals(file.path, keep.path)) continue;
        if (_isCopying(file)) continue;
        file.deleteSync(recursive: true);
      }
    } on FileSystemException {
      // Остава за следващото отваряне; папката е временна.
    } on MissingPluginException {
      // Тестове и настолна машина: временна папка няма.
    }
  }
}

/// Разширението, докато телефонът копира и докато Dart не поеме файла.
const partialExtension = '.part';

/// Името на чужд файл, годно за екран: без път, без невидими знаци и без
/// знаците, които обръщат посоката на текста и прикриват разширението.
String shownFileName(Object? name) {
  final clean = '${name ?? ''}'
      .split(RegExp(r'[/\\]'))
      .last
      .replaceAll(
        RegExp(
          '[\u0000-\u001f\u007f-\u009f\u00ad\u061c\u200b-\u200f'
          '\u2028-\u202e\u2060-\u206f\ufeff]',
        ),
        '',
      )
      .trim();
  if (clean.isEmpty || clean == '.' || clean == '..') return 'backup.diary';
  final letters = clean.runes;
  return letters.length <= 60
      ? clean
      : '${String.fromCharCodes(letters.take(59))}…';
}
