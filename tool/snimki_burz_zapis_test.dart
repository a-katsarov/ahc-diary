// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/device/quick_record_device.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/features/quick_record/quick_record_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/quick_record/support.dart';
import '../test/support/pump_app.dart';

// Екранът „Заключен екран“. Самият widget се рисува от телефона и не е тук.
// Пуска се с: flutter test --update-goldens tool/snimki_burz_zapis_test.dart

void main() {
  setUpAll(loadAppFonts);
  setUp(() => debugDisableShadows = false);

  for (final (name, language, theme, platform, scale, size) in [
    (
      'bg-light',
      AppLanguage.bulgarian,
      ThemeChoice.light,
      TargetPlatform.android,
      1.0,
      const Size(390, 1900),
    ),
    (
      'en-dark',
      AppLanguage.english,
      ThemeChoice.dark,
      TargetPlatform.android,
      1.0,
      const Size(390, 1900),
    ),
    (
      'ios-bg-light',
      AppLanguage.bulgarian,
      ThemeChoice.light,
      TargetPlatform.iOS,
      1.0,
      const Size(390, 1900),
    ),
    (
      '200-bg-light',
      AppLanguage.bulgarian,
      ThemeChoice.light,
      TargetPlatform.android,
      2.0,
      const Size(320, 4600),
    ),
  ]) {
    testWidgets(name, (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        textScale: scale,
        size: size,
        children: language == AppLanguage.bulgarian
            ? ['Пример', 'Проба']
            : ['Example', 'Sample'],
        overrides: [quickRecordDeviceProvider.overrideWithValue(fakeDevice())],
      );
      await diary.push(QuickRecordRoutes.lockScreen);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../build/screenshots/zaklyuchen-ekran-$name.png'),
      );
      debugDisableShadows = true;
    }, variant: TargetPlatformVariant.only(platform));
  }

  for (final (name, language, theme) in [
    ('bg-light', AppLanguage.bulgarian, ThemeChoice.light),
    ('en-dark', AppLanguage.english, ThemeChoice.dark),
  ]) {
    testWidgets('въпроси $name', (tester) async {
      final device = fakeDevice();
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        size: const Size(390, 2100),
        children: language == AppLanguage.bulgarian
            ? ['Пример', 'Проба']
            : ['Example', 'Sample'],
        overrides: [quickRecordDeviceProvider.overrideWithValue(device)],
      );
      await askEverything(diary, device);
      await diary.push(QuickRecordRoutes.lockScreen);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../build/screenshots/burz-zapis-vaprosi-$name.png'),
      );
      debugDisableShadows = true;
    });
  }
}
