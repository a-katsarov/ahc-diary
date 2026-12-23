// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/data/backup/backup_support.dart';
import '../test/features/backup/backup_fakes.dart';
import '../test/support/pump_app.dart';

// Снимки на архива и внасянето. Пуска се с:
// flutter test --update-goldens tool/snimki_arhiv_test.dart

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    debugDisableShadows = false;
    rootBundle.clear();
  });

  for (final (language, theme) in [
    (AppLanguage.bulgarian, ThemeChoice.light),
    (AppLanguage.english, ThemeChoice.dark),
  ]) {
    testWidgets('архив ${language.code} ${theme.name}', (tester) async {
      final exchange = FakeExchange();
      final isBulgarian = language == AppLanguage.bulgarian;
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        size: const Size(390, 1500),
        children: isBulgarian ? ['Пример', 'Проба'] : ['Example', 'Sample'],
        overrides: backupOverrides(exchange),
      );
      Future<void> shoot(String name) => expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          '../build/screenshots/arhiv-$name-${language.code}-${theme.name}.png',
        ),
      );
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      exchange.incoming = (
        name: 'diary-backup-2026-12-21.diary',
        bytes: await fileFromDad(diary, author: isBulgarian ? 'Татко' : 'Dad'),
      );
      final l10n = backupTexts(language);
      await diary.push(BackupRoutes.backup);
      await shoot('parola');
      await tap(find.text(l10n.backupFormatXlsx));
      await shoot('excel');
      await tap(find.text(l10n.backupFormatCsv));
      await shoot('csv');
      await diary.push(BackupRoutes.import);
      await shoot('vnasyane');
      await tap(find.text(l10n.backupImportPick));
      await tester.enterText(find.byType(TextField), testPassword);
      await tester.pumpAndSettle();
      await shoot('vnasyane-parola');
      await tap(find.text(l10n.backupImportOpen));
      await shoot('pregled');
      await tap(find.text(l10n.backupDuplicateYes));
      await shoot('edin-pristap');
      await tap(find.text(l10n.backupDuplicateNo));
      await tap(find.textContaining(l10n.backupImportRecords(4)));
      await shoot('vneseno');
      debugDisableShadows = true;
    });
  }
}
