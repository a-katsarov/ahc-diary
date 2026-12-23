// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/app/diary_app.dart';
import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/video/video_providers.dart';
import 'package:ahc_diary/app/router.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../data/video/video_support.dart';
import '../support/pump_app.dart';

/// Двата бутона на „Дневникът не е намерен“, когато видеата са още тук.
void main() {
  setUpAll(loadAppFonts);
  const names = {
    '01890000-0000-7000-8000-000000000001.vid',
    '01890000-0000-7000-8000-000000000002.vid',
  };

  /// Файловете са истински: редуват се истинско и тестово време.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
  }

  for (final language in AppLanguage.values) {
    for (final import in [false, true]) {
      testWidgets('${import ? 'внасяне' : 'нов дневник'}: видеата остават, '
          'докато родителят не избере, ${language.code}', (tester) async {
        final l10n = lookupAppLocalizations(Locale(language.code));
        final phone = VideoPhone();
        phone.videos.createSync(recursive: true);
        for (final name in names) {
          File('${phone.videos.path}/$name').writeAsBytesSync([1, 2, 3]);
        }
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(320, 640);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(() {
          tester.view.reset();
          tester.platformDispatcher.clearAllTestValues();
        });
        final database = memoryDatabase();
        addTearDown(database.close);
        final container = ProviderContainer(
          overrides: [
            settingsStoreProvider.overrideWithValue(
              SettingsStore.inMemory({
                'app.language': language.code,
                'app.hasDiary': true,
              }),
            ),
            clockProvider.overrideWithValue(() => testNow),
            dataDirectoryProvider.overrideWithValue(phone.videos.parent),
            videoStoreProvider.overrideWithValue(phone.store),
            databaseOpeningProvider.overrideWith(
              (ref) => ref.read(settingsProvider).hasDiary
                  ? throw const DatabaseOpenException(DatabaseProblem.missing)
                  : database,
            ),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const DiaryApp(),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> tapText(String text) async {
          await tester.ensureVisible(find.text(text).last);
          await tester.pumpAndSettle();
          await tester.tap(find.text(text).last);
          await settle(tester);
        }

        if (import) {
          await tapText(l10n.databaseMissingImport);
          expect(find.text(l10n.backupImportTitle), findsOneWidget);
        } else {
          await tapText(l10n.databaseMissingNew);
          await tapText(l10n.databaseMissingNew);
        }
        expect(phone.names(phone.videos), names);
        if (import) return;

        await container
            .read(childrenRepositoryProvider)
            .add(
              ChildrenCompanion(
                name: const Value('child-1'),
                birthDate: Value(Day(2020, 1, 1)),
                avatarColor: const Value(0),
              ),
            );
        await settle(tester);
        expect(find.text(l10n.videoUnlinkedTitle), findsOneWidget);
        expect(find.text(l10n.videoUnlinkedBody(2)), findsOneWidget);
        expectWholeWords(tester, 'видеа без запис');
        await tapText(l10n.videoUnlinkedLater);
        expect(find.text(l10n.videoUnlinkedTitle), findsNothing);
        expect(phone.names(phone.videos), names);

        // В „Архив“ изборът остава.
        container.read(routerProvider).push(BackupRoutes.backup);
        await settle(tester);
        await tapText(l10n.videoUnlinkedDelete);
        expect(find.text(l10n.videoUnlinkedDeleteTitle(2)), findsOneWidget);
        expect(find.text(l10n.videoUnlinkedDeleteBody), findsOneWidget);
        expectWholeWords(tester, 'въпросът');
        await tapText(l10n.commonCancel);
        expect(phone.names(phone.videos), names);
        await tapText(l10n.videoUnlinkedDelete);
        await tapText(l10n.videoUnlinkedDelete);
        expect(phone.names(phone.videos), isEmpty);
        expect(find.text(l10n.videoUnlinkedDeleted), findsOneWidget);
        expect(find.text(l10n.videoUnlinkedTitle), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
