// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:ahc_diary/main.dart' as app;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Истинският `main()`: останал от споделяне отчет изчезва при старт.
void main() {
  testWidgets('стартирането трие забравен отчет', (tester) async {
    final folder = Directory.systemTemp.createTempSync('startup');
    addTearDown(() => folder.deleteSync(recursive: true));
    final shared = Directory('${folder.path}/share')..createSync();
    final report = File('${shared.path}/Diary-2026-09-29-2026-12-21.pdf')
      ..writeAsStringSync('x');
    final other = File('${shared.path}/other.pdf')..writeAsStringSync('x');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => folder.path,
    );
    // main() си слага свои обработчици на грешки; тестът ги връща.
    final onError = FlutterError.onError;
    final errorBuilder = ErrorWidget.builder;
    final platformError = PlatformDispatcher.instance.onError;
    await tester.runAsync(() async {
      await app.main();
      for (var i = 0; i < 100 && report.existsSync(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    FlutterError.onError = onError;
    ErrorWidget.builder = errorBuilder;
    PlatformDispatcher.instance.onError = platformError;
    // Затваря приложението, за да спрат таймерите му.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    expect(report.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });
}
