// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:ui';

import 'package:ahc_diary/data/settings.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/features/children/first_run_page.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

const _bg = Locale('bg', 'BG');
const _en = Locale('en', 'GB');

void main() {
  final original = phoneLocales;
  tearDown(() => phoneLocales = original);

  for (final (locales, expected) in [
    ([const Locale('bg')], AppLanguage.bulgarian),
    ([_bg], AppLanguage.bulgarian),
    ([_en], AppLanguage.english),
    ([const Locale('de')], AppLanguage.english),
    ([const Locale('de'), const Locale('bg')], AppLanguage.bulgarian),
    ([_en, _bg], AppLanguage.english),
    (<Locale>[], AppLanguage.english),
  ]) {
    test('телефон $locales: ${expected.code}', () {
      expect(AppLanguage.of(locales), expected);
    });
  }

  SettingsStore store([Map<String, Object?> values = const {}]) =>
      SettingsStore.inMemory({'app.deviceId': 'device', ...values});

  test('записаният избор е над телефона', () {
    phoneLocales = () => [_bg];
    final read = SettingsNotifier.readSaved(store({'app.language': 'en'}))!;
    expect((read.language, read.languageChosen), (AppLanguage.english, true));
  });

  test('на заден план без списък важи последно видяният език', () {
    phoneLocales = () => [];
    final seen = store({'app.phoneLanguage': 'bg'});
    expect(SettingsNotifier.readSaved(seen)!.language, AppLanguage.bulgarian);
    phoneLocales = () => [_en];
    expect(SettingsNotifier.readSaved(seen)!.language, AppLanguage.english);
  });

  testWidgets('следва телефона до избора, после не', (tester) async {
    void phone(Locale locale) {
      phoneLocales = () => [locale];
      tester.platformDispatcher.localesTestValue = [locale];
    }

    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    phone(_bg);
    final diary = await pumpDiary(tester, settings: {'app.language': null});
    final store = diary.container.read(settingsStoreProvider);
    AppLocalizations shown() =>
        AppLocalizations.of(tester.element(find.byType(FirstRunPage)));
    AppLanguage language() => diary.container.read(settingsProvider).language;
    // Първият екран показва вече избрания от телефона език.
    expect((shown().localeName, language()), ('bg', AppLanguage.bulgarian));
    expect(store.get<String>('app.language'), isNull);
    expect(store.get<String>('app.phoneLanguage'), 'bg');

    phone(_en);
    await tester.pumpAndSettle();
    expect(shown().localeName, 'en');
    expect(store.get<String>('app.phoneLanguage'), 'en');

    await tester.tap(find.text(shown().settingsLanguageBulgarian));
    await tester.pumpAndSettle();
    expect(shown().localeName, 'bg');
    phone(_bg);
    await tester.pumpAndSettle();
    phone(_en);
    await tester.pumpAndSettle();
    expect(shown().localeName, 'bg');
    expect(store.get<String>('app.language'), 'bg');
  });
}
