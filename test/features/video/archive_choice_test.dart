// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_support.dart';
import '../../support/pump_app.dart';
import '../backup/backup_fakes.dart';
import '../doctor/doctor_support.dart';
import '../episode/support.dart' show Saved;
import 'video_fakes.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final language in AppLanguage.values) {
    testWidgets('архив: видеата са по избор, с размер, ${language.code}', (
      tester,
    ) async {
      final store = MemoryVideoStore();
      final exchange = FakeExchange();
      final diary = await pumpDiary(
        tester,
        language: language,
        textScale: 2,
        size: const Size(320, 640),
        overrides: [...backupOverrides(exchange), ...videoOverrides(store)],
      );
      final (:phone, childId: _) = await parentPhone();
      final service = diary.container.read(backupServiceProvider);
      await service.apply(
        await service.preview(
          await service.open(await phone.export(), testPassword),
        ),
      );
      await tester.pumpAndSettle();
      await diary.push(BackupRoutes.backup);
      // Файлът не е тук: няма какво да се предложи.
      final choice = find.textContaining('34');
      expect(choice, findsNothing);

      store.files.add(videoName);
      await diary.go(BackupRoutes.backup);
      diary.container.invalidate(attachmentsProvider);
      await tester.pumpAndSettle();
      expect(choice, findsOneWidget);
      final tile = find.ancestor(
        of: choice,
        matching: find.byType(CheckboxListTile),
      );
      expect(tester.widget<CheckboxListTile>(tile).value, isFalse);
      await diary.tap(tile);
      expect(tester.widget<CheckboxListTile>(tile).value, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in AppLanguage.values) {
    testWidgets('чуждо изтриване на видео се пита, ${language.code}', (
      tester,
    ) async {
      final l10n = backupTexts(language);
      final store = MemoryVideoStore()..files.add(videoName);
      final exchange = FakeExchange();
      final diary = await pumpDiary(
        tester,
        language: language,
        textScale: 2,
        size: const Size(320, 640),
        overrides: [...backupOverrides(exchange), ...videoOverrides(store)],
      );
      final (:phone, childId: _) = await parentPhone();
      final service = diary.container.read(backupServiceProvider);
      await service.apply(
        await service.preview(
          await service.open(await phone.export(), testPassword),
        ),
      );
      final videos = AttachmentsRepository(phone.db, phone.stamp);
      await videos.remove((await videos.allWithDeleted()).single.id);
      exchange.incoming = (name: 'x.diary', bytes: await phone.export());
      await diary.push(BackupRoutes.import);
      await diary.tapText(l10n.backupImportPick);
      await tester.enterText(find.byType(TextField), testPassword);
      await diary.tapText(l10n.backupImportOpen);
      expect(find.text(l10n.videoConflictBody), findsOneWidget);
      // По подразбиране нищо не се трие.
      expect(find.text(l10n.videoCountDeleted), findsNothing);
      await diary.tapText('мама');
      expect(find.text(l10n.videoCountDeleted), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in AppLanguage.values) {
    testWidgets('изтрит пристъп при изгубена база: казва се за видеото, '
        '${language.code}', (tester) async {
      final l10n = backupTexts(language);
      final exchange = FakeExchange();
      final diary = await pumpDiary(
        tester,
        language: language,
        textScale: 2,
        size: const Size(320, 640),
        overrides: [
          ...backupOverrides(exchange),
          // Тук е останал само файлът, без нито един запис.
          ...videoOverrides(MemoryVideoStore()..files.add(videoName)),
        ],
      );
      final (:phone, childId: _) = await parentPhone();
      final video = (await phone.attachments.allWithDeleted()).single;
      await phone.episodes.remove(video.episodeId!);
      exchange.incoming = (name: 'x.diary', bytes: await phone.export());
      await diary.push(BackupRoutes.import);
      await diary.tapText(l10n.backupImportPick);
      await tester.enterText(find.byType(TextField), testPassword);
      await diary.tapText(l10n.backupImportOpen);
      final own = find.text(l10n.settingsArchiveOwn);
      if (own.evaluate().isNotEmpty) {
        await diary.tapText(l10n.settingsArchiveOwn);
      }
      expect(find.text(l10n.videoConflictEpisode), findsOneWidget);
      expect(find.text(l10n.videoCountDeleted), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('внасяне: без избор видеата не се внасят', (tester) async {
    final exchange = FakeExchange()..pickedVideos = File('/tmp/videos');
    final diary = await pumpDiary(
      tester,
      overrides: [
        ...backupOverrides(exchange),
        ...videoOverrides(MemoryVideoStore()),
      ],
    );
    final (:phone, childId: _) = await parentPhone();
    exchange.incoming = (name: 'x.diary', bytes: await phone.export());
    await diary.push(BackupRoutes.import);
    await diary.tapText('Choose a file');
    await tester.enterText(find.byType(TextField), testPassword);
    await diary.tapText('Open');
    await diary.tapText(backupTexts(AppLanguage.english).settingsArchiveOwn);
    // Архивът няма списък с видеа и изборът не се показва.
    expect(find.text('Import the videos and photos too'), findsNothing);
    expect(exchange.pickedVideos, isNotNull);
    await diary.tap(find.textContaining('Import ').last);
    expect(exchange.pickedVideos, isNull);
  });
}
