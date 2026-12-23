// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/features/settings/about_page.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

/// „Изходен код“ се отваря извън приложението и само при докосване.
void main() {
  setUpAll(loadAppFonts);

  for (final language in AppLanguage.values) {
    for (final hasBrowser in [true, false]) {
      testWidgets('изходен код, ${hasBrowser ? 'с' : 'без'} браузър: '
          '${language.code}', (tester) async {
        final opened = <Uri>[];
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
        final diary = await pumpDiary(
          tester,
          language: language,
          children: ['Едно'],
          textScale: 2,
          size: const Size(320, 640),
          overrides: [
            browserOpenerProvider.overrideWithValue((uri) async {
              opened.add(uri);
              return hasBrowser;
            }),
          ],
        );
        final l10n = lookupAppLocalizations(Locale(language.code));
        await diary.push(SettingsRoutes.about);
        expect(opened, isEmpty);
        expect(find.text(l10n.settingsAboutSourceHint), findsOneWidget);
        expectWholeWords(tester, 'за приложението');
        await tester.ensureVisible(find.text(l10n.settingsAboutSource));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.settingsAboutSource));
        await tester.pumpAndSettle();
        expect(opened, [Uri.parse('https://github.com/a-katsarov/ahc-diary')]);
        final dialog = find.text(l10n.settingsNoBrowserTitle);
        if (hasBrowser) return expect(dialog, findsNothing);
        expect(dialog, findsOneWidget);
        expect(find.textContaining(sourceCodeAddress), findsOneWidget);
        await tester.tap(find.text(l10n.settingsCopyAddress));
        await tester.pumpAndSettle();
        expect(copied, sourceCodeAddress);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
