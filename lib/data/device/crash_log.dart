// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../domain/time.dart';
import 'crash_log_exits.dart';
import 'crash_log_facts.dart';
import 'crash_log_frames.dart';

export 'crash_log_exits.dart' show PhoneExit, readPhoneExits;
export 'crash_log_facts.dart';

/// Какво е станало с приложението след грешката.
enum CrashStage {
  /// Още не се знае.
  open,

  /// Приложението е продължило да работи.
  continued,

  /// Приложението не е продължило: спряло е или не се е отворило.
  stopped,
}

/// Описание на една грешка. Други полета не се добавят без преглед: всичко
/// тук може да стигне до писмото.
@immutable
class CrashReport {
  const CrashReport({
    required this.day,
    required this.type,
    required this.frames,
    required this.facts,
    this.stage = CrashStage.open,
    this.brokeScreen = false,
    this.offered = false,
    this.earlier = false,
  });

  factory CrashReport.fromJson(Map<String, Object?> json) => CrashReport(
    day: Day.parse(json['day']! as String),
    type: safeType(json['type']! as String),
    frames: List.from(json['frames']! as List),
    facts: DeviceFacts.fromJson((json['facts']! as Map).cast()),
    stage: CrashStage.values.byName(json['stage']! as String),
    brokeScreen: json['brokeScreen'] == true,
    offered: json['offered'] == true,
    earlier: true,
  );

  final Day day;
  final String type;
  final List<String> frames;
  final DeviceFacts facts;
  final CrashStage stage;

  /// Екран или част от него не се е показала, а приложението е продължило.
  final bool brokeScreen;

  /// Картата на „Днес“ вече е показана за това.
  final bool offered;

  /// От предишно отваряне. Не се записва.
  final bool earlier;

  /// Родителят го е усетил и още не е попитан.
  bool get _waits => !offered && (stage == CrashStage.stopped || brokeScreen);

  /// Да се пита ли сега: чак при следващото отваряне.
  bool get asks => earlier && _waits;

  Map<String, Object?> toJson() => {
    'day': day.iso,
    'type': type,
    'frames': frames,
    'facts': facts.toJson(),
    'stage': stage.name,
    'brokeScreen': brokeScreen,
    'offered': offered,
  };

  CrashReport _with({CrashStage? stage, bool? brokeScreen, bool? offered}) =>
      CrashReport(
        day: day,
        type: type,
        frames: frames,
        facts: facts,
        stage: stage ?? this.stage,
        brokeScreen: brokeScreen ?? this.brokeScreen,
        offered: offered ?? this.offered,
        earlier: earlier,
      );

  /// Базата не се е отворила; видът е в скобите.
  bool get isDatabase => type.startsWith(_databaseType);

  bool _sameErrorAs(CrashReport other) =>
      type == other.type &&
      facts.version == other.facts.version &&
      listEquals(frames, other.frames);
}

const _databaseType = 'DatabaseOpenException<';

/// В `main` се подменя с дневника на грешките върху файл.
final crashLogProvider = Provider<CrashLog>((ref) => CrashLog.inMemory());

/// За работата без отворено приложение, където описание не се пази: в крайната
/// версия грешка не се печата, защото текстът ѝ може да носи здравни данни.
void silenceErrors({bool quiet = kReleaseMode}) {
  if (!quiet) return;
  FlutterError.onError = (_) {};
  PlatformDispatcher.instance.onError = (_, _) => true;
}

/// Последните грешки, само на този телефон. Файлът е в папката на базата,
/// която е извън системния архив; в архива на приложението не влиза.
///
/// Хваща грешките в Dart. За срив извън Dart и за „не отговаря“ Android 11 и
/// по-нов казва само причината и кога; iOS не казва нищо.
class CrashLog {
  CrashLog._(this._file, this._facts, this._clock, this._zone);

  /// За тестове и докато `main` не е подал истинския: без файл.
  factory CrashLog.inMemory({
    DeviceFacts Function()? facts,
    DateTime Function()? clock,
    List<CrashReport> reports = const [],
  }) {
    const unknown = DeviceFacts(version: '0', language: 'en', textPercent: 100);
    return CrashLog._(
      null,
      facts ?? () => unknown,
      clock ?? DateTime.now,
      const DeviceZone(),
    ).._reports.addAll(reports);
  }

  /// Чете записаното при предишното отваряне. Не хвърля.
  factory CrashLog.load(
    Directory directory, {
    required DeviceFacts Function() facts,
    required DateTime Function() clock,
    DayZone zone = const DeviceZone(),
  }) {
    final log = CrashLog._(
      File(p.join(directory.path, fileName)),
      facts,
      clock,
      zone,
    );
    log._guarded(log._read);
    return log;
  }

  static const fileName = 'crash_log.json';
  static const maxReports = 3;
  static const maxPerHour = 20;

  /// След толкова време без спиране грешката се брои за преживяна.
  static const settleTime = Duration(seconds: 5);
  static const _maxFileBytes = 64 * 1024;

  final File? _file;
  final DeviceFacts Function() _facts;
  final DateTime Function() _clock;
  final DayZone _zone;
  final _reports = <CrashReport>[];

  /// Кога е записвано през последния час.
  final _recorded = <DateTime>[];

  /// Докъде са прочетени спиранията, които помни телефонът.
  DateTime? _exitsUntil;
  bool _busy = false;
  bool _started = false;
  Timer? _settling;

  /// Най-новото е първо.
  List<CrashReport> get reports => List.unmodifiable(_reports);

  /// Данните за телефона сега, за писмо без грешка.
  DeviceFacts get facts => _facts();

  /// Закача се за грешките. При разработка Flutter ги печата както винаги.
  /// В крайната версия ([quiet]) не се печатат: съобщение на SQLite съдържа
  /// заявката с името и бележките, а системният дневник се чете извън
  /// приложението.
  /// Тогава [placeholder] стои на мястото на непоказаната част.
  void install({bool quiet = kReleaseMode, Widget Function()? placeholder}) {
    final onFlutterError = FlutterError.onError;
    FlutterError.onError = (details) {
      // „Тихите“ са очаквани, например незаредена картинка.
      if (!details.silent) {
        record(details.exception, details.stack);
        // Подреждане и рисуване: частта остава празна, без да се вика
        // ErrorWidget.
        if (details.library == 'rendering library') {
          recordBrokenScreen(details.exception, details.stack);
        }
      }
      if (!quiet) onFlutterError?.call(details);
    };
    final dispatcher = PlatformDispatcher.instance;
    final onError = dispatcher.onError;
    dispatcher.onError = (error, stack) {
      record(error, stack);
      // `true` значи „обработена“ и спира печата от engine.
      return quiet || (onError?.call(error, stack) ?? false);
    };
    final buildError = ErrorWidget.builder;
    ErrorWidget.builder = (details) {
      recordBrokenScreen(details.exception, details.stack);
      if (quiet && placeholder != null) {
        try {
          return placeholder();
        } on Object {
          // Остава обикновеното празно поле.
        }
      }
      return buildError(details);
    };
    // Който излиза от приложението, е могъл да работи с него.
    AppLifecycleListener(onHide: _settle);
  }

  /// Първият екран е показан. Грешка преди това значи, че приложението не се
  /// е отворило.
  void started() {
    _started = true;
    _watch();
  }

  /// Записва се веднага и наведнъж: след миг приложението може да го няма.
  void record(Object error, StackTrace? stack) =>
      _guarded(() => _add(_describe(error, stack)));

  /// Базата не се отвори: само видът на пречката и типът на причината.
  void recordDatabaseProblem(String problem, Object? cause) => _guarded(
    () => _add(
      _describeType(
        safeType(
          '$_databaseType$problem'
          '${cause == null ? '' : ', ${errorType(cause)}'}>',
        ),
      ),
    ),
  );

  void _add(CrashReport report) {
    final known = _reports.indexWhere(report._sameErrorAs);
    var brokeScreen = false;
    if (known >= 0) {
      final old = _reports[known];
      // Повторение: вече е описано и чака развръзката си или родителя.
      if (old.stage == CrashStage.open || old.asks) return;
      brokeScreen = old._waits && old.brokeScreen;
    }
    if (!_mayRecord()) return;
    if (known >= 0) _reports.removeAt(known);
    _reports.insert(0, report._with(brokeScreen: brokeScreen));
    _trim();
    _write();
    _watch();
  }

  /// На мястото на екран или част от него стои празно поле. Flutter вече е
  /// подал същата грешка на [record].
  void recordBrokenScreen(Object error, StackTrace? stack) => _guarded(() {
    final known = _reports.indexWhere(_describe(error, stack)._sameErrorAs);
    if (known < 0 || _reports[known].brokeScreen) return;
    _reports[known] = _reports[known]._with(brokeScreen: true);
    _write();
  });

  /// Спиранията, които е видял самият телефон, без повторение.
  void addExits(List<PhoneExit> exits) => _guarded(() {
    final seen = _exitsUntil;
    final fresh = [
      for (final exit in exits)
        if (seen == null || exit.at.isAfter(seen)) exit,
    ]..sort((a, b) => a.at.compareTo(b.at));
    if (fresh.isEmpty) return;
    for (final exit in fresh) {
      final report = CrashReport(
        day: _zone.dayOf(exit.at),
        type: exit.type,
        frames: const [],
        facts: _facts(),
        stage: CrashStage.stopped,
        earlier: true,
      );
      _reports
        ..removeWhere(report._sameErrorAs)
        ..insert(0, report);
    }
    _exitsUntil = fresh.last.at;
    _trim();
    _write();
  });

  CrashReport _describe(Object error, StackTrace? stack) =>
      _describeType(errorType(error), safeFrames(stack));

  CrashReport _describeType(String type, [List<String> frames = const []]) =>
      CrashReport(
        day: _zone.dayOf(_clock()),
        type: type,
        frames: frames,
        facts: _facts(),
      );

  bool _mayRecord() {
    final now = _clock();
    // И при върнат назад часовник старите не бива да пречат.
    _recorded.removeWhere(
      (at) => now.difference(at).abs() >= const Duration(hours: 1),
    );
    if (_recorded.length >= maxPerHour) return false;
    _recorded.add(now);
    return true;
  }

  /// Което чака родителя, се пази. Маха се първо вече решеното, най-старото;
  /// после най-новата от поредица грешки, защото първата по-често е причината.
  void _trim() {
    while (_reports.length > maxReports) {
      var index = _reports.lastIndexWhere(
        (r) => !r._waits && r.stage != CrashStage.open,
      );
      if (index < 0) index = _reports.indexWhere((r) => !r._waits);
      if (index < 0) {
        index = _reports.indexWhere((r) => r.stage != CrashStage.stopped);
      }
      _reports.removeAt(index < 0 ? _reports.length - 1 : index);
    }
  }

  void markOffered() => _guarded(() {
    for (final (index, report) in _reports.indexed) {
      if (report.asks) _reports[index] = report._with(offered: true);
    }
    _write();
  });

  /// Маха всички описания.
  void clear() => _guarded(() {
    _reports.clear();
    _write();
  });

  void _watch() {
    if (!_started || _settling != null) return;
    if (!_reports.any((r) => r.stage == CrashStage.open)) return;
    _settling = Timer(settleTime, _settle);
  }

  void _settle() {
    if (!_started) return;
    _settling?.cancel();
    _settling = null;
    if (!_reports.any((r) => r.stage == CrashStage.open)) return;
    _guarded(() {
      for (final (index, report) in _reports.indexed) {
        if (report.stage == CrashStage.open) {
          _reports[index] = report._with(stage: CrashStage.continued);
        }
      }
      _write();
    });
  }

  void _read() {
    final file = _file!;
    if (!file.existsSync()) return;
    try {
      if (file.lengthSync() > _maxFileBytes) throw const FormatException();
      final saved = (jsonDecode(file.readAsStringSync()) as Map)
          .cast<String, Object?>();
      final reports = (saved['reports']! as List)
          .take(maxReports)
          .map((json) => CrashReport.fromJson((json as Map).cast()))
          .toList();
      if (saved['exitsUntil'] case final int at) {
        _exitsUntil = DateTime.fromMillisecondsSinceEpoch(at, isUtc: true);
      }
      _reports.addAll(reports);
    } on Object {
      file.deleteSync();
      // Докъде е питано, вече не се знае: старите спирания не се повтарят.
      _exitsUntil = _clock().toUtc();
      _write();
      return;
    }
    if (!_reports.any((r) => r.stage == CrashStage.open)) return;
    for (final (index, report) in _reports.indexed) {
      if (report.stage == CrashStage.open) {
        _reports[index] = report._with(stage: CrashStage.stopped);
      }
    }
    _write();
  }

  void _write() {
    final file = _file;
    if (file == null) return;
    if (_reports.isEmpty && _exitsUntil == null) {
      if (file.existsSync()) file.deleteSync();
      return;
    }
    file.parent.createSync(recursive: true);
    File('${file.path}.tmp')
      ..writeAsStringSync(
        jsonEncode({
          'exitsUntil': _exitsUntil?.millisecondsSinceEpoch,
          'reports': [for (final report in _reports) report.toJson()],
        }),
        flush: true,
      )
      ..renameSync(file.path);
  }

  /// Грешка при описването не бива да предизвика нова грешка.
  void _guarded(void Function() action) {
    if (_busy) return;
    _busy = true;
    try {
      action();
    } on Object {
      // Пълен диск или липсваща папка: описанието остава само в паметта.
    } finally {
      _busy = false;
    }
  }
}
