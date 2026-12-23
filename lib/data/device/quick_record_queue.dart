// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/time.dart';

/// Едно докосване от widget или бутон, което още не е в базата.
class QuickAction {
  const QuickAction({
    required this.id,
    this.childId,
    this.at,
    this.cancelled = false,
    this.started = true,
    this.unassigned = false,
    this.uptime,
  });

  /// Става номер на пристъпа: така повторно прехвърляне не прави втори.
  final String id;

  /// `null`, ако файлът е развален и детето не се знае.
  final String? childId;

  /// `null`, ако и номерът не казва кога е докоснато.
  final Moment? at;
  final bool cancelled;

  /// Файлът с началото е още тук. Без него е останала само отмяната.
  final bool started;

  /// Докоснато е, преди да е избрано дете за бутона.
  final bool unassigned;

  /// Часовникът от включването на телефона при докосването. Не се мести със
  /// сменен час, затова поправя сгрешения.
  final QuickUptime? uptime;
}

/// Милисекунди от включването и кое поред включване е.
typedef QuickUptime = ({int up, int boot});

/// Опашката на бързия запис: папка извън базата, обща с кода на телефона.
///
/// Всяко действие е отделен файл, записан наведнъж: `<номер>.start` или
/// `<номер>.cancel`. Затова развален файл не пречи на другите, а двете страни
/// не пишат в едно и също. Името и диагнозата не влизат тук.
/// Същият вид четат QuickRecordStore.kt и QuickRecordStore.swift; общият
/// пример за трите е в test/fixtures/quick_record.
class QuickRecordQueue {
  const QuickRecordQueue(this.directory);

  final Directory directory;

  static const stateFile = 'state.json';
  static const _start = '.start';
  static const _cancel = '.cancel';

  /// Подредени по час; неизвестният час е последен.
  List<QuickAction> read(int Function(DateTime utc) offsetAt) {
    if (!directory.existsSync()) return const [];
    final files = directory.listSync().whereType<File>().toList();
    Set<String> ids(String extension) => {
      for (final file in files)
        if (p.extension(file.path) == extension)
          p.basenameWithoutExtension(file.path),
    };
    final starts = ids(_start);
    final cancels = ids(_cancel);
    final actions = [
      for (final id in starts) _read(id, cancels.contains(id), offsetAt),
      for (final id in cancels.difference(starts))
        QuickAction(
          id: id,
          at: _momentOf(id, offsetAt),
          cancelled: true,
          started: false,
        ),
    ];
    return actions..sort((a, b) {
      final (first, second) = (a.at, b.at);
      if (first == null || second == null) {
        return (first == null ? 1 : 0) - (second == null ? 1 : 0);
      }
      return first.compareTo(second);
    });
  }

  /// Номерата на всичко, което още чака.
  Set<String> ids() => {
    if (directory.existsSync())
      for (final file in directory.listSync().whereType<File>())
        if (const [_start, _cancel].contains(p.extension(file.path)))
          p.basenameWithoutExtension(file.path),
  };

  QuickAction _read(
    String id,
    bool cancelled,
    int Function(DateTime utc) offsetAt,
  ) {
    try {
      final json = jsonDecode(_file(id, _start).readAsStringSync()) as Map;
      final (child, at, offset) = (
        json['child'] as String,
        json['at'] as int,
        json['offset'] as int,
      );
      if (json['id'] != id || !_idPattern.hasMatch(id)) {
        throw FormatException('Not a quick record', id);
      }
      return QuickAction(
        id: id,
        childId: child.isEmpty ? null : child,
        unassigned: child.isEmpty,
        uptime: _uptimeOf(json),
        at: Moment(
          DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
          offset,
        ),
        cancelled: cancelled,
      );
    } on Object {
      return QuickAction(
        id: id,
        at: _momentOf(id, offsetAt),
        cancelled: cancelled,
      );
    }
  }

  static QuickUptime? _uptimeOf(Map<Object?, Object?> json) =>
      switch ((json['up'], json['boot'])) {
        (final int up, final int boot) => (up: up, boot: boot),
        _ => null,
      };

  static final _idPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  static Moment? _momentOf(String id, int Function(DateTime utc) offsetAt) {
    final at = _timeOf(id);
    return at == null ? null : Moment(at, offsetAt(at));
  }

  /// Номерът е UUIDv7 и започва с часа, затова и развален файл има час.
  static DateTime? _timeOf(String id) => _idPattern.hasMatch(id)
      ? DateTime.fromMillisecondsSinceEpoch(
          int.parse(id.substring(0, 8) + id.substring(9, 13), radix: 16),
          isUtc: true,
        )
      : null;

  /// Маха само прочетеното. Отмяна, дошла след четенето, остава за следващото
  /// прехвърляне. Началото е първо: ако спре по средата, отмяната важи пак.
  void remove(QuickAction action) {
    for (final extension in [_start, if (action.cancelled) _cancel]) {
      final file = _file(action.id, extension);
      if (file.existsSync()) file.deleteSync();
    }
  }

  /// Поправено от родителя докосване: познато дете или друг час. Часовникът
  /// от включването остава, за да се види и след това сгрешен час.
  void rewrite(String id, {required String childId, required Moment at}) {
    final file = _file(id, _start);
    QuickUptime? uptime;
    try {
      uptime = _uptimeOf(jsonDecode(file.readAsStringSync()) as Map);
    } on Object {
      // Няма го или е развален.
    }
    _write(file, {
      'version': 1,
      'id': id,
      'child': childId,
      'at': at.utc.millisecondsSinceEpoch,
      'offset': at.offsetMinutes,
      if (uptime != null) ...{'up': uptime.up, 'boot': uptime.boot},
    });
  }

  /// Връща отменено докосване, което още не е стигнало до базата.
  void uncancel(String id) {
    final file = _file(id, _cancel);
    if (file.existsSync()) file.deleteSync();
  }

  /// Остатъци от прекъснато писане. Новите може още да се пишат.
  void removeOldTemporary(DateTime now) {
    if (!directory.existsSync()) return;
    final limit = now.subtract(const Duration(days: 1));
    for (final file in directory.listSync().whereType<File>()) {
      if (p.extension(file.path) == '.tmp' &&
          file.lastModifiedSync().isBefore(limit)) {
        file.deleteSync();
      }
    }
  }

  /// Маха всичко, в което стои номерът на окончателно изтрито дете, и
  /// прекъснатите записи, и развалените файлове.
  void forgetChild(String childId) {
    if (!directory.existsSync()) return;
    for (final file in directory.listSync().whereType<File>()) {
      if (p.basename(file.path) == stateFile) continue;
      final String content;
      try {
        content = file.readAsStringSync();
      } on Object {
        continue;
      }
      if (!content.contains(childId)) continue;
      file.deleteSync();
      final id = p.basename(file.path).split('.').first;
      final cancel = _file(id, _cancel);
      if (cancel.existsSync()) cancel.deleteSync();
    }
  }

  /// Какво да покаже телефонът, без да отваря базата.
  void writeState(Map<String, Object?> state) {
    directory.createSync(recursive: true);
    _write(File(p.join(directory.path, stateFile)), state);
  }

  void _write(File file, Map<String, Object?> content) =>
      File('${file.path}.tmp')
        ..writeAsStringSync(jsonEncode(content), flush: true)
        ..renameSync(file.path);

  File _file(String id, String extension) =>
      File(p.join(directory.path, '$id$extension'));
}
