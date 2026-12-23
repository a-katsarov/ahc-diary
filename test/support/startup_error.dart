// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:ahc_diary/app/database_error_page.dart';
import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/main.dart' as app;
import 'package:ahc_diary/widgets/broken_part.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Истинският `main()`, когато дневникът не се отваря: екранът за грешка
/// трябва да се покаже, а не сам да се срине.
///
/// Всеки случай е в свой файл: второ стартиране в същия процес смесва
/// истинското време с тестовото и кадрите се връщат назад.
///
/// С [hasFile] на мястото на базата има нечетим файл, а [key] е ключът в защитеното хранилище.
Future<void> expectDatabaseError(
  WidgetTester tester, {
  required DatabaseProblem problem,
  required bool hasFile,
  String? key,
}) async {
  final folder = Directory.systemTemp.createTempSync('startup');
  addTearDown(() => folder.deleteSync(recursive: true));
  final diary = Directory('${folder.path}/diary')..createSync();
  _settings(diary);
  if (hasFile) _file(diary);
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => folder.path,
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async =>
        call.method == 'read' &&
            (call.arguments as Map)['key'] == 'diary_database_key'
        ? key
        : null,
  );
  // main() си слага свои обработчици на грешки; тестът ги връща.
  final onError = FlutterError.onError;
  final errorBuilder = ErrorWidget.builder;
  final platformError = PlatformDispatcher.instance.onError;
  try {
    await tester.runAsync(app.main);
    for (
      var i = 0;
      i < 100 && find.byType(DatabaseErrorPage).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(milliseconds: 500));
    final page = tester.widget<DatabaseErrorPage>(
      find.byType(DatabaseErrorPage),
    );
    expect(page.problem, problem);
    expect(find.byType(ErrorWidget), findsNothing);
    expect(find.byType(BrokenPart), findsNothing);
    final l10n = lookupAppLocalizations(const Locale('bg'));
    expect(find.text(l10n.commonRetry), findsOneWidget);
    expect(
      find.text(l10n.databaseMissingNew),
      problem == DatabaseProblem.missing ? findsOneWidget : findsNothing,
    );
  } finally {
    FlutterError.onError = onError;
    ErrorWidget.builder = errorBuilder;
    PlatformDispatcher.instance.onError = platformError;
    // Затваря приложението, за да спрат таймерите му.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }
}

void _settings(Directory diary) => File('${diary.path}/settings.json')
    .writeAsStringSync(
      jsonEncode({
        'app.deviceId': 'device',
        'app.language': 'bg',
        'app.hasDiary': true,
      }),
    );
void _file(Directory diary) =>
    File('${diary.path}/$databaseFileName')
        .writeAsBytesSync(List.filled(8192, 7));
