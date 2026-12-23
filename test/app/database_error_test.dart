// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/diary_app.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final language in AppLanguage.values) {
    testWidgets('неотворена база: думите са цели при 320 dp и 200 %, '
        '${language.code}', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 640);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearAllTestValues();
      });
      for (final problem in DatabaseProblem.values) {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              settingsStoreProvider.overrideWithValue(
                SettingsStore.inMemory({'app.language': language.code}),
              ),
              databaseOpeningProvider.overrideWith(
                (ref) => throw DatabaseOpenException(problem),
              ),
            ],
            child: const DiaryApp(),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectWholeWords(tester, problem.name);
      }
    });
  }
}
