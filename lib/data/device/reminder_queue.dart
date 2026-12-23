// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import 'reminder_plan.dart';

/// Ключалката вече е на друг.
class LockLost implements Exception {
  const LockLost();
}

enum ReminderActionType { given, snooze }

/// Докоснат бутон в известие.
class ReminderAction {
  const ReminderAction(this.type, this.slot, this.at);

  final ReminderActionType type;
  final ReminderSlot slot;

  /// Кога е докоснат, в UTC.
  final DateTime at;

  /// При отлагане: кога да дойде пак.
  DateTime get snoozedUntil =>
      at.add(slot.kind == ReminderKind.daily ? dailySnooze : dosesSnooze);
}

/// Докоснатите бутони, преди да са стигнали до базата.
///
/// Всяко докосване е отделен файл, записан наведнъж: приложението може да е
/// спряно, а базата да не се отваря. Вътре са само вътрешни номера, ден и
/// час. „Дадено“ чака до запис в базата, „след 15 мин“ стои, докато трае.
class ReminderQueue {
  ReminderQueue(this.directory);

  final Directory directory;

  Future<void> add(ReminderAction action) async {
    await directory.create(recursive: true);
    final name = '${const Uuid().v7()}.json';
    final temporary = File(p.join(directory.path, '$name.tmp'));
    await temporary.writeAsString(
      jsonEncode({
        'type': action.type.name,
        'at': action.at.millisecondsSinceEpoch,
        'slot': action.slot.toJson(),
      }),
      flush: true,
    );
    await temporary.rename(p.join(directory.path, name));
  }

  /// По реда на докосване. Развален файл се преименува и не пречи на другите.
  Future<List<(File, ReminderAction)>> read() async => _readAll('.json');

  List<(File, ReminderAction)> _readAll(String extension) {
    if (!directory.existsSync()) return const [];
    final files = [
      for (final file in directory.listSync().whereType<File>())
        if (p.extension(file.path) == extension) file,
    ]..sort((a, b) => a.path.compareTo(b.path));
    final actions = <(File, ReminderAction)>[];
    for (final file in files) {
      try {
        final json = (jsonDecode(file.readAsStringSync()) as Map)
            .cast<String, Object?>();
        actions.add((
          file,
          ReminderAction(
            ReminderActionType.values.byName(json['type'] as String),
            ReminderSlot.fromJson(
              (json['slot'] as Map).cast<String, Object?>(),
            ),
            DateTime.fromMillisecondsSinceEpoch(json['at'] as int, isUtc: true),
          ),
        ));
      } on PathNotFoundException {
        // Другата страна вече го е обработила.
      } on Object {
        try {
          file.renameSync('${file.path}.bad');
        } on FileSystemException {
          // Файлът вече го няма.
        }
      }
    }
    return actions;
  }

  Future<void> remove(File file) => _quietly(file.delete);

  /// Колко докосвания не се четат. Може да е било „Дадено“, затова един ден
  /// се казва на родителя; после файлът се изтрива.
  Future<int> unreadable(DateTime now) async {
    if (!directory.existsSync()) return 0;
    var count = 0;
    for (final file in directory.listSync().whereType<File>()) {
      if (p.extension(file.path) != '.bad') continue;
      final age = now.difference(file.lastModifiedSync());
      if (age > const Duration(days: 1)) {
        await remove(file);
      } else {
        count++;
      }
    }
    return count;
  }

  /// „Дадено“, за което не е ясно за кой ден е. Чака родителят да отбележи.
  Future<void> setUnclear(File file) =>
      _quietly(() => file.rename(p.setExtension(file.path, '.unclear')));

  /// Неясните докосвания, по реда си.
  List<(File, ReminderAction)> readUnclear() => _readAll('.unclear');

  File get _missed => File(p.join(directory.path, 'missed.txt'));

  /// За кои часове вече е казано, че не са отбелязани, и кога. Така смяна на
  /// часа на телефона не повтаря едно и също.
  Map<String, DateTime> readMissed() {
    try {
      final json = (jsonDecode(_missed.readAsStringSync()) as Map)
          .cast<String, int>();
      return {
        for (final MapEntry(:key, :value) in json.entries)
          key: DateTime.fromMillisecondsSinceEpoch(value, isUtc: true),
      };
    } on Object {
      // Няма го или е развален: най-много едно излишно известие.
      return const {};
    }
  }

  void writeMissed(Map<String, DateTime> missed) {
    if (missed.isEmpty && !_missed.existsSync()) return;
    directory.createSync(recursive: true);
    File('${_missed.path}.tmp')
      ..writeAsStringSync(
        jsonEncode({
          for (final MapEntry(:key, :value) in missed.entries)
            key: value.millisecondsSinceEpoch,
        }),
        flush: true,
      )
      ..renameSync(_missed.path);
  }

  static const _staleAfter = Duration(seconds: 20);
  static const _retryEvery = Duration(milliseconds: 50);
  static const _touchEvery = Duration(seconds: 2);

  File get _lock => File(p.join(directory.path, 'lock'));

  /// Какво пише в ключалката, докато е наша; `null`, ако се работи без нея.
  String? _held;
  DateTime Function() _clock = DateTime.now;
  DateTime? _touched;

  /// Само един пренарежда в даден момент: приложението, бутон в известие и
  /// рестартът са в отделни изолати. Системната ключалка на файл не важи
  /// между изолати на един процес, затова ключалката е самият файл.
  ///
  /// Който работи дълго, я подновява с [ensureMine]. Замразен процес не може:
  /// след 20 секунди я взима друг, а той се отказва, щом продължи.
  Future<T> exclusively<T>(
    DateTime Function() clock,
    Future<T> Function() work,
  ) async {
    final id = '$pid ${const Uuid().v4()}';
    String content() => '$id ${clock().millisecondsSinceEpoch}';
    var missing = 0;
    String? held;
    for (var waited = Duration.zero; ; waited += _retryEvery) {
      var mine = false;
      try {
        directory.createSync(recursive: true);
        _lock.createSync(exclusive: true);
        mine = true;
        final text = content();
        _lock.writeAsStringSync(text);
        held = text;
        break;
      } on FileSystemException {
        // Пълен диск: файлът е създаден, но празен. Пак ни пази.
        if (mine) {
          held = '';
          break;
        }
        final text = _read();
        if (text == null) {
          // Другият току-що е отключил или папката не приема файлове. Тогава
          // се работи без ключалка: напомнянето е по-важно, а повторението не
          // вреди.
          if (++missing > 3) break;
          await Future<void>.delayed(_retryEvery);
          continue;
        }
        if (_isStale(text, clock(), waited)) {
          _takeAway(text);
        } else {
          await Future<void>.delayed(_retryEvery);
        }
      }
    }
    _held = held;
    _clock = clock;
    _touched = clock();
    try {
      return await work();
    } finally {
      if (_held case final text? when _read() == text) _unlock();
      _held = null;
    }
  }

  /// Вика се преди всяка промяна в известията. Хвърля [LockLost], ако друг е
  /// взел ключалката: той работи с по-нови записи и насрочване по старите би
  /// подканило за вече дадено лекарство.
  void ensureMine() {
    final held = _held;
    if (held == null) return;
    if (_read() != held) throw const LockLost();
    final now = _clock();
    if (held.isEmpty || now.difference(_touched!).abs() < _touchEvery) return;
    final id = held.substring(0, held.lastIndexOf(' '));
    final text = '$id ${now.millisecondsSinceEpoch}';
    try {
      // С преименуване: никой не бива да прочете наполовина записана ключалка.
      File('${_lock.path}.${id.hashCode}')
        ..writeAsStringSync(text)
        ..renameSync(_lock.path);
      _held = text;
      _touched = now;
    } on FileSystemException {
      // Няма място: остава старият час.
    }
  }

  String? _read() {
    try {
      return _lock.readAsStringSync();
    } on FileSystemException {
      return null;
    }
  }

  void _unlock() {
    try {
      _lock.deleteSync();
    } on FileSystemException {
      // Вече е отключено.
    }
  }

  /// Маха само изоставената ключалка [text]. Ако междувременно друг е взел
  /// новата, тя се връща.
  void _takeAway(String text) {
    final aside = File('${_lock.path}.${const Uuid().v4()}');
    try {
      _lock.renameSync(aside.path);
      if (aside.readAsStringSync() != text && !_lock.existsSync()) {
        aside.renameSync(_lock.path);
      } else {
        aside.deleteSync();
      }
    } on FileSystemException {
      // Друг я е махнал пръв.
    }
  }

  static bool _isStale(String text, DateTime now, Duration waited) {
    final parts = text.split(' ');
    final owner = int.tryParse(parts.first);
    final at = parts.length == 3 ? int.tryParse(parts[2]) : null;
    // Още се записва или е от пълен диск.
    if (text.isEmpty) return waited >= _staleAfter;
    if (owner == null || at == null || owner != pid) return true;
    final age = now.difference(DateTime.fromMillisecondsSinceEpoch(at));
    return age > _staleAfter || age.isNegative;
  }

  static Future<void> _quietly(Future<Object?> Function() action) async {
    try {
      await action();
    } on FileSystemException {
      // Файлът вече го няма.
    }
  }
}
