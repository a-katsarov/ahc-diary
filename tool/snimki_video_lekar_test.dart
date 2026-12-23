// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:ahc_diary/data/backup/patient_archive.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/video/video_failure.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/doctor/doctor_routes.dart';
import 'package:ahc_diary/features/doctor/patient_emergency.dart';
import 'package:ahc_diary/features/video/unsaved_videos.dart';
import 'package:ahc_diary/features/video/video_camera.dart';
import 'package:ahc_diary/features/video/video_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../test/data/backup/backup_support.dart';
import '../test/features/backup/backup_fakes.dart';
import '../test/features/doctor/doctor_support.dart';
import '../test/features/episode/support.dart' show Saved, TestClock;
import '../test/features/video/video_fakes.dart';
import '../test/support/pump_app.dart';

// Снимките на етап H: flutter test --update-goldens tool/snimki_video_lekar_test.dart
void main() {
  setUpAll(loadAppFonts);

  for (final (language, theme, scale, suffix) in [
    (AppLanguage.bulgarian, ThemeChoice.light, 1.0, 'bg-light'),
    (AppLanguage.english, ThemeChoice.dark, 1.0, 'en-dark'),
    (AppLanguage.bulgarian, ThemeChoice.light, 2.0, 'bg-light-200'),
  ]) {
    testWidgets('снимки $suffix', (tester) async {
      VideoPlayerPlatform.instance = FakeVideoPlatform();
      final store = MemoryVideoStore();
      final camera = FakeCamera();
      final clock = TestClock();
      final exchange = FakeExchange();
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        textScale: scale,
        children: ['Дете 1'],
        clock: clock.call,
        overrides: [
          ...backupOverrides(exchange),
          ...videoOverrides(store, camera: camera),
        ],
      );
      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('../build/screenshots/$name-$suffix.png'),
        );
      }

      final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
      await diary.go(DoctorRoutes.patients);
      await shot('lekar-prazno');
      await diary.push(VideoRoutes.record(id));
      await shot('video-snimane');
      await diary.tap(find.byIcon(Icons.fiber_manual_record));
      clock.forward(const Duration(seconds: 42));
      await tester.pump(const Duration(seconds: 1));
      await shot('video-snima-se');
      store
        ..saving = Completer()
        ..problem = VideoProblem.noSpace;
      await tester.tap(find.byIcon(Icons.stop));
      await tester.pump(const Duration(milliseconds: 400));
      await shot('video-zapisvane');
      store.saving!.complete();
      await shot('video-ne-e-zapisano');
      await diary.go('/today');
      store
        ..saving = null
        ..problem = null;
      await tester.pump(const Duration(seconds: 7));
      await shot('video-chaka-dnes');
      await diary.container
          .read(unsavedVideosProvider.notifier)
          .discard(diary.container.read(unsavedVideosProvider).videos.single);
      camera.hasSound = false;
      await diary.push(VideoRoutes.record(id));
      await shot('video-bez-zvuk');
      camera.hasSound = true;
      store.keyLost = true;
      await diary.push(VideoRoutes.record(id));
      await shot('video-izguben-klyuch');
      store.keyLost = false;
      camera.problem = CameraProblem.denied;
      await diary.push(VideoRoutes.record(id));
      await shot('video-otkazano');

      final parent = await parentPhone(name: 'Дете 2');
      await fillEmergency(parent.phone, parent.childId);
      final patient = await diary.importPatient(parent.phone);
      store.files.add(patientFileName(videoName));
      await diary.go(DoctorRoutes.patients);
      await shot('lekar-spisak');
      await diary.push(DoctorRoutes.patient(patient.id));
      await shot('lekar-patsient');
      await tester.ensureVisible(find.byType(PatientEmergencyCard));
      await shot('lekar-speshna-karta');
      final video =
          (await diary.container
                  .read(attachmentsRepositoryProvider)
                  .forChild(patient.id))
              .single;
      await diary.push(VideoRoutes.play(video.id));
      await shot('video-gledane');

      exchange.incoming = (name: 'x.diary', bytes: await parent.phone.export());
      await diary.push(DoctorRoutes.import);
      await diary.tap(find.byType(OutlinedButton).first);
      await tester.enterText(find.byType(TextField), testPassword);
      await diary.tap(find.byType(OutlinedButton).first);
      await tester.ensureVisible(find.byType(CheckboxListTile).last);
      await shot('lekar-saglasie');

      final own = diary.container.read(backupServiceProvider);
      await own.apply(
        await own.preview(
          await own.open(await parent.phone.export(), testPassword),
        ),
      );
      store.files.add(videoName);
      await diary.go(BackupRoutes.backup);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(CheckboxListTile).last);
      await shot('video-v-arhiva');

      // Майката е изтрила видеото, а файлът е тук.
      final mums = AttachmentsRepository(parent.phone.db, parent.phone.stamp);
      await mums.remove((await mums.allWithDeleted()).single.id);
      exchange.incoming = (name: 'x.diary', bytes: await parent.phone.export());
      await diary.push(BackupRoutes.import);
      await diary.tap(find.byType(OutlinedButton).first);
      await tester.enterText(find.byType(TextField), testPassword);
      await diary.tap(find.byType(OutlinedButton).first);
      final l10n = backupTexts(language);
      // Детето е и собствено, и пациент: затова се пита.
      await diary.tap(find.text(l10n.settingsArchiveOwn));
      await tester.ensureVisible(find.text(l10n.videoConflictBody));
      await shot('video-iztrito-pita');

      // Непознато дете, внесено не от режима за лекар.
      final unknown = await parentPhone(name: 'Дете 4');
      exchange.incoming = (
        name: 'x.diary',
        bytes: await unknown.phone.export(),
      );
      await diary.push(BackupRoutes.import);
      await diary.tap(find.byType(OutlinedButton).first);
      await tester.enterText(find.byType(TextField), testPassword);
      await diary.tap(find.byType(OutlinedButton).first);
      expect(find.text(l10n.settingsArchiveWhose), findsOneWidget);
      await shot('lekar-chiy-arhiv');

      // Друго дете със същата рождена дата.
      final second = await parentPhone(name: 'Дете 3');
      exchange.incoming = (name: 'x.diary', bytes: await second.phone.export());
      await diary.push(DoctorRoutes.import);
      await diary.tap(find.byType(OutlinedButton).first);
      await tester.enterText(find.byType(TextField), testPassword);
      await diary.tap(find.byType(OutlinedButton).first);
      await diary.tap(find.text(l10n.backupChildSame('Дете 2')));
      await shot('lekar-sabirane');
    });
  }
}
