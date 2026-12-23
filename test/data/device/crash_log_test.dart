// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ahc_diary/data/device/crash_log.dart';
import 'package:ahc_diary/data/device/crash_log_exits.dart';
import 'package:ahc_diary/data/device/crash_log_frames.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/sofia_zone.dart';

/// 22.12.2026, 14:20 софийско време.
final testNow = DateTime.utc(2026, 12, 22, 12, 20);

const _facts = DeviceFacts(
  version: '0.1.0',
  system: 'Android 16',
  model: 'Pixel 8',
  language: 'bg',
  textPercent: 100,
);

/// Грешка, чието съобщение носи данни от дневника.
class _DiaryError implements Exception {
  @override
  String toString() => 'INSERT INTO children VALUES (Измислена, 12.5 mg)';
}

class _FailingBox extends LeafRenderObjectWidget {
  const _FailingBox({required this.painting});

  final bool painting;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFailingBox(painting);
}

class _RenderFailingBox extends RenderBox {
  _RenderFailingBox(this.painting);

  final bool painting;

  @override
  void performLayout() {
    size = constraints.biggest;
    if (!painting) throw StateError('Измислена');
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (painting) throw StateError('Измислена');
  }
}

/// Целият изход, както и да е отпечатан.
void _capturePrints(StringBuffer output, void Function() body) => runZoned(
  body,
  zoneSpecification: ZoneSpecification(
    print: (_, _, _, line) => output.writeln(line),
  ),
);

StackTrace _stackAt(int line) => StackTrace.fromString(
  '#0      ReportPage.build (package:ahc_diary/features/reports/report_page.dart:$line:7)',
);

void main() {
  late Directory directory;
  setUp(() => directory = Directory.systemTemp.createTempSync('crash_log'));
  tearDown(() {
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  File file() => File('${directory.path}/${CrashLog.fileName}');
  CrashLog load() => CrashLog.load(
    directory,
    facts: () => _facts,
    clock: () => testNow,
    zone: const SofiaZone(),
  );

  test('съобщението с име и доза не оставя нищо в описанието', () {
    try {
      throw _DiaryError();
    } on Object catch (error, stack) {
      load().record(error, stack);
    }
    final saved = file().readAsStringSync();
    for (final secret in ['Измислена', '12.5', 'mg', 'INSERT', 'children']) {
      expect(saved, isNot(contains(secret)));
    }
    // Точно тези полета и никое друго.
    final root = jsonDecode(saved) as Map;
    expect(root.keys, {'exitsUntil', 'reports'});
    final report = (root['reports'] as List).single as Map;
    expect(report.keys, {
      'day',
      'type',
      'frames',
      'facts',
      'stage',
      'brokeScreen',
      'offered',
    });
    expect((report['facts'] as Map).keys, {
      'version',
      'system',
      'model',
      'language',
      'textPercent',
    });
    expect(report['type'], '_DiaryError');
    expect(report['day'], '2026-12-22');
  });

  test('в стека остават само функции, файлове и редове', () {
    final frames = safeFrames(
      StackTrace.fromString(
        [
          'Exception: Измислена, 12.5 mg',
          '#0      ReportPage.build (package:ahc_diary/features/reports/report_page.dart:84:12)',
          '#1      _Foo.save.<anonymous closure> (package:drift/src/runtime/api.dart:10:3)',
          '#2      new Dose.of (dart:core-patch/errors_patch.dart:51:61)',
          '#3      Измислена.build (package:ahc_diary/a.dart:1:1)',
          '#4      main (file:///home/ime/Измислена/a.dart:1:1)',
          '#5      Foo.bar (package:ahc_diary/a.dart:1:1) 12.5 mg',
          '#6      Foo bar 12.5 (package:ahc_diary/a.dart:1:1)',
          '<asynchronous suspension>',
          '#7      List.[] (dart:core-patch/growable_array.dart)',
        ].join('\n'),
      ),
    );
    expect(frames, [
      '#0 ReportPage.build (report_page.dart:84)',
      '#1 _Foo.save.<anonymous closure> (package:drift/api.dart:10)',
      '#2 new Dose.of (dart:core-patch/errors_patch.dart:51)',
      '#7 List.[] (dart:core-patch/growable_array.dart)',
    ]);
    expect(safeType('Измислена 12.5 mg'), 'Error');
  });

  test('истински стек от Dart се разпознава', () {
    try {
      [].first;
    } on Object catch (error, stack) {
      expect(errorType(error), 'StateError');
      expect(safeFrames(stack).first, startsWith('#0 List.first (dart:core'));
    }
  });

  test('пазят се последните три, а размерът има таван', () {
    final log = load();
    final long = StackTrace.fromString(
      [
        for (var i = 0; i < 5000; i++)
          '#$i      ${'A' * 300}.b (package:x/${'c' * 300}.dart:$i:1)',
      ].join('\n'),
    );
    log.record(StateError(''), long);
    expect(log.reports.single.frames, hasLength(maxFrames));
    for (var line = 0; line < 500; line++) {
      log.record(StateError(''), _stackAt(line));
    }
    expect(log.reports, hasLength(CrashLog.maxReports));
    expect(file().lengthSync(), lessThan(16 * 1024));
    expect(load().reports, hasLength(CrashLog.maxReports));
  });

  test('повтаряща се грешка е едно описание и един запис на диска', () {
    final log = load()..record(StateError('първа'), _stackAt(84));
    file().deleteSync();
    for (var i = 0; i < 1000; i++) {
      log.record(StateError('$i'), _stackAt(84));
    }
    expect(log.reports, hasLength(1));
    expect(file().existsSync(), isFalse);
  });

  test('без продължение след грешката следващото отваряне е след срив', () {
    load()
      ..started()
      ..record(StateError(''), _stackAt(84));
    final next = load();
    expect(next.reports.single.stage, CrashStage.stopped);
    expect(next.reports.single.asks, isTrue);
    next.markOffered();
    final later = load().reports.single;
    expect(later.offered, isTrue);
    expect(later.asks, isFalse);
    next.clear();
    expect(file().existsSync(), isFalse);
  });

  testWidgets('грешка, след която се работи, не е спиране', (tester) async {
    final log = load()..started();
    log.record(StateError(''), _stackAt(84));
    await tester.pump(CrashLog.settleTime);
    expect(log.reports.single.stage, CrashStage.continued);
    expect(load().reports.single.stage, CrashStage.continued);
  });

  testWidgets('неотворило се приложение е спиране, колкото и да чака', (
    tester,
  ) async {
    load().record(StateError(''), _stackAt(84));
    await tester.pump(const Duration(minutes: 1));
    expect(load().reports.single.stage, CrashStage.stopped);
  });

  test('непопитаното спиране не се измества от поредица грешки', () {
    load().record(StateError(''), _stackAt(1));
    final log = load();
    for (var line = 2; line < 10; line++) {
      log.record(StateError(''), _stackAt(line));
    }
    const stopped = '#0 ReportPage.build (report_page.dart:1)';
    for (final reports in [log.reports, load().reports]) {
      expect(reports, hasLength(CrashLog.maxReports));
      final kept = reports.singleWhere((r) => r.frames.single == stopped);
      expect(kept.stage, CrashStage.stopped);
      expect(kept.asks, isTrue);
    }
    // От поредицата остават първите: там по-често е причината.
    expect(log.reports.map((r) => r.frames.single), [
      '#0 ReportPage.build (report_page.dart:3)',
      '#0 ReportPage.build (report_page.dart:2)',
      stopped,
    ]);
  });

  testWidgets('екран, заменен от грешка, пита чак при следващото отваряне', (
    tester,
  ) async {
    final onFlutter = FlutterError.onError;
    final onPlatform = PlatformDispatcher.instance.onError;
    final builder = ErrorWidget.builder;
    final log = load()
      ..install(quiet: true)
      ..started();
    await tester.pumpWidget(
      Builder(builder: (_) => throw StateError('Измислена')),
    );
    FlutterError.onError = onFlutter;
    PlatformDispatcher.instance.onError = onPlatform;
    ErrorWidget.builder = builder;
    await tester.pump(CrashLog.settleTime);
    expect(log.reports.single.stage, CrashStage.continued);
    expect(log.reports.single.brokeScreen, isTrue);
    expect(log.reports.single.asks, isFalse);
    expect(load().reports.single.asks, isTrue);
  });

  for (final painting in [false, true]) {
    testWidgets('грешка при ${painting ? 'рисуване' : 'подреждане'} също води '
        'до въпрос', (tester) async {
      final onFlutter = FlutterError.onError;
      final onPlatform = PlatformDispatcher.instance.onError;
      final builder = ErrorWidget.builder;
      final log = load()
        ..install(quiet: true)
        ..started();
      await tester.pumpWidget(_FailingBox(painting: painting));
      FlutterError.onError = onFlutter;
      PlatformDispatcher.instance.onError = onPlatform;
      ErrorWidget.builder = builder;
      await tester.pumpWidget(const SizedBox());
      await tester.pump(CrashLog.settleTime);
      expect(log.reports, isNotEmpty);
      expect(log.reports.last.type, 'StateError');
      expect(log.reports.last.brokeScreen, isTrue);
      expect(load().reports.any((r) => r.asks), isTrue);
    });
  }

  testWidgets('в крайна версия стои спокоен текст, при разработка не', (
    tester,
  ) async {
    final onFlutter = FlutterError.onError;
    final onPlatform = PlatformDispatcher.instance.onError;
    final builder = ErrorWidget.builder;
    final shown = <Widget>[];
    for (final (quiet, placeholder) in [
      (true, () => const SizedBox(key: ValueKey('спокоен'))),
      (false, () => const SizedBox(key: ValueKey('спокоен'))),
      (true, () => throw StateError('')),
    ]) {
      final log = CrashLog.inMemory(facts: () => _facts)
        ..install(quiet: quiet, placeholder: placeholder);
      final details = FlutterErrorDetails(
        exception: StateError(''),
        stack: _stackAt(1),
        library: 'widgets library',
      );
      log.record(details.exception, details.stack);
      shown.add(ErrorWidget.builder(details));
      expect(log.reports.single.brokeScreen, isTrue);
      ErrorWidget.builder = builder;
    }
    FlutterError.onError = onFlutter;
    PlatformDispatcher.instance.onError = onPlatform;
    expect(shown[0].key, const ValueKey('спокоен'));
    expect(shown[1], isA<ErrorWidget>());
    expect(shown[2], isA<ErrorWidget>());
  });

  test('спиранията от телефона се взимат веднъж, и след изтриване', () {
    final exits = [
      PhoneExit('AndroidNotResponding', DateTime.utc(2026, 12, 21, 23, 30)),
      PhoneExit('AndroidNativeCrash', DateTime.utc(2026, 12, 20, 8)),
    ];
    final log = load()..addExits(exits);
    expect(log.reports.map((r) => r.type), [
      'AndroidNotResponding',
      'AndroidNativeCrash',
    ]);
    // Денят е по местно време.
    expect(log.reports.first.day.iso, '2026-12-22');
    expect(log.reports.every((r) => r.asks && r.frames.isEmpty), isTrue);
    log.clear();
    final next = load()..addExits(exits);
    expect(next.reports, isEmpty);
    next.addExits([
      ...exits,
      PhoneExit('AndroidCrash', DateTime.utc(2026, 12, 22, 9)),
    ]);
    expect(next.reports.single.type, 'AndroidCrash');
  });

  testWidgets('от телефона се четат само познатите причини', (tester) async {
    Future<List<PhoneExit>> read(Object? Function() answer) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        phoneExitsChannel,
        (call) async => answer(),
      );
      return (await tester.runAsync(readPhoneExits))!;
    }

    final exits = await read(
      () => [
        {'reason': 'native', 'at': 1797900000000, 'description': 'Измислена'},
        {'reason': 'Измислена', 'at': 1797900000000},
        {'reason': 'crash'},
        'друго',
      ],
    );
    expect(exits.single.type, 'AndroidNativeCrash');
    expect(await read(() => throw StateError('')), isEmpty);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      phoneExitsChannel,
      null,
    );
    // iOS: няма такъв канал.
    expect(await tester.runAsync(readPhoneExits), isEmpty);
  });

  test('кодът за Android не чете описание и trace', () {
    final code = File(
      'android/app/src/main/kotlin/org/ahcbg/diary/PhoneExitsPlugin.kt',
    ).readAsStringSync();
    expect(code, contains(phoneExitsChannel.name));
    expect(code, isNot(contains('.description')));
    expect(code, isNot(contains('traceInputStream')));
  });

  test('таванът е за час, не за цялото отваряне', () {
    var now = testNow;
    final log = CrashLog.inMemory(facts: () => _facts, clock: () => now);
    String newest() => log.reports.first.frames.single;
    for (var line = 0; line < 100; line++) {
      log
        ..record(StateError(''), _stackAt(line))
        ..clear();
    }
    log.record(StateError(''), _stackAt(500));
    expect(log.reports, isEmpty);
    now = now.add(const Duration(hours: 1));
    log.record(StateError(''), _stackAt(501));
    expect(newest(), contains(':501'));
  });

  test('записването никога не хвърля', () {
    final blocked = File('${directory.path}/file')..writeAsStringSync('x');
    final log = CrashLog.load(
      Directory(blocked.path),
      facts: () => _facts,
      clock: () => testNow,
    )..record(StateError(''), null);
    expect(log.reports, hasLength(1));
    CrashLog.inMemory(facts: () => throw StateError(''))
      ..record(StateError(''), null)
      ..clear();
  });

  test('повреден или огромен файл се маха', () {
    for (final content in ['{', '[1]', '[{"day":"x"}]', '"${'a' * 70000}"']) {
      file().writeAsStringSync(content);
      final log = load();
      expect(log.reports, isEmpty);
      // Старите спирания не се повтарят, новите се взимат.
      log.addExits([
        PhoneExit('AndroidCrash', testNow.subtract(const Duration(days: 1))),
      ]);
      expect(log.reports, isEmpty);
      final next = load()
        ..addExits([
          PhoneExit('AndroidCrash', testNow.add(const Duration(hours: 1))),
        ]);
      expect(next.reports, hasLength(1));
    }
  });

  testWidgets('обичайното поведение при грешка остава', (tester) async {
    final onFlutter = FlutterError.onError;
    final onPlatform = PlatformDispatcher.instance.onError;
    final builder = ErrorWidget.builder;
    final seen = <Object>[];
    FlutterError.onError = (details) => seen.add(details.exception);
    PlatformDispatcher.instance.onError = (error, stack) {
      seen.add(error);
      return true;
    };
    final log = load()..install();
    final flutterError = StateError('');
    final otherError = ArgumentError();
    FlutterError.onError!(FlutterErrorDetails(exception: flutterError));
    FlutterError.onError!(
      FlutterErrorDetails(exception: FormatException(), silent: true),
    );
    final handled = PlatformDispatcher.instance.onError!(
      otherError,
      StackTrace.empty,
    );
    FlutterError.onError = onFlutter;
    PlatformDispatcher.instance.onError = onPlatform;
    ErrorWidget.builder = builder;
    expect(handled, isTrue);
    expect(seen, [flutterError, isFormatException, otherError]);
    expect(log.reports.map((r) => r.type), ['ArgumentError', 'StateError']);
  });

  for (final quiet in [true, false]) {
    testWidgets('име в грешка ${quiet ? 'не ' : ''}стига до изхода, '
        '${quiet ? 'крайна версия' : 'разработка'}', (tester) async {
      final onFlutter = FlutterError.onError;
      final onPlatform = PlatformDispatcher.instance.onError;
      final builder = ErrorWidget.builder;
      final output = StringBuffer();
      FlutterError.onError = FlutterError.dumpErrorToConsole;
      PlatformDispatcher.instance.onError = null;
      final log = load()..install(quiet: quiet);
      FlutterError.resetErrorCount();
      _capturePrints(
        output,
        () => FlutterError.onError!(
          FlutterErrorDetails(exception: _DiaryError()),
        ),
      );
      final handled = PlatformDispatcher.instance.onError!(
        ArgumentError('Измислена'),
        StackTrace.empty,
      );
      FlutterError.onError = onFlutter;
      PlatformDispatcher.instance.onError = onPlatform;
      ErrorWidget.builder = builder;
      // При `false` engine печата съобщението, при `true` не.
      expect(handled, quiet);
      expect('$output', quiet ? isEmpty : contains('Измислена'));
      expect(log.reports, hasLength(2));
    });
  }

  testWidgets('работата на заден план също мълчи само в крайна версия', (
    tester,
  ) async {
    final onFlutter = FlutterError.onError;
    final onPlatform = PlatformDispatcher.instance.onError;
    silenceErrors(quiet: false);
    final untouched = FlutterError.onError == onFlutter;
    final output = StringBuffer();
    FlutterError.onError = FlutterError.dumpErrorToConsole;
    silenceErrors(quiet: true);
    FlutterError.resetErrorCount();
    _capturePrints(
      output,
      () =>
          FlutterError.onError!(FlutterErrorDetails(exception: _DiaryError())),
    );
    final handled = PlatformDispatcher.instance.onError!(
      _DiaryError(),
      StackTrace.empty,
    );
    FlutterError.onError = onFlutter;
    PlatformDispatcher.instance.onError = onPlatform;
    expect(untouched, isTrue);
    expect(handled, isTrue);
    expect('$output', isEmpty);
  });

  test('данните за телефона са само познати знаци', () {
    final saved = _facts.toJson()..['model'] = 'Телефонът на Измислена';
    expect(DeviceFacts.fromJson(saved).model, isNull);
    // Тук няма телефон; важното е, че не хвърля.
    expect(readPhone().system, isNull);
  });
}
