// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/device/crash_log.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/features/feedback/startup_error.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../support/pump_app.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final language in ['bg', 'en', 'de']) {
    for (final brightness in Brightness.values) {
      testWidgets('неуспешно отваряне: $language, ${brightness.name}, 200 %', (
        tester,
      ) async {
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(320, 640);
        tester.platformDispatcher
          ..textScaleFactorTestValue = 2
          ..localesTestValue = [Locale(language)]
          ..platformBrightnessTestValue = brightness;
        addTearDown(() {
          tester.view.reset();
          tester.platformDispatcher.clearAllTestValues();
        });
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = (call.arguments as Map)['text'] as String;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        final log = CrashLog.inMemory(clock: () => testNow);
        var fails = true;
        Widget? shown;
        await openOrExplain(
          log: log,
          open: () async => fails
              ? throw const FileSystemException('Измислена', '/home/ime')
              : const SizedBox(key: ValueKey('дневник')),
          run: (app) => shown = app,
        );
        await tester.pumpWidget(shown!);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectWholeWords(tester, 'неуспешно отваряне');
        final bg = language == 'bg';
        expect(
          find.text(bg ? 'Нищо не е изтрито.' : 'Nothing has been deleted.'),
          findsOneWidget,
        );

        final copy = find.text(bg ? 'Копирай описанието' : 'Copy the details');
        await tester.ensureVisible(copy);
        await tester.tap(copy);
        await tester.pumpAndSettle();
        expect(copied, contains('FileSystemException'));
        expect(copied, isNot(contains('Измислена')));
        expect(copied, isNot(contains('/home/ime')));

        fails = false;
        final retry = find.text(bg ? 'Опитай пак' : 'Try again');
        await tester.ensureVisible(retry);
        await tester.tap(retry);
        // Отвореното приложение отбелязва грешката като преживяна.
        await tester.pump(CrashLog.settleTime);
        await tester.pump(CrashLog.settleTime);
        expect(log.reports.single.stage, CrashStage.continued);
        expect(shown!.key, const ValueKey('дневник'));
      });
    }
  }

  test('файлът с настройки остава, когато не може да се прочете', () async {
    final directory = Directory.systemTemp.createTempSync('startup');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File(p.join(directory.path, SettingsStore.fileName))
      ..writeAsStringSync('{повреден');
    await SettingsStore.load(directory);
    expect(File('${file.path}.bad').readAsStringSync(), '{повреден');
  });
}
