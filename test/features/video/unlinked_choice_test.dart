// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/doctor/doctor_routes.dart';
import 'package:ahc_diary/features/video/video_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/video/video_support.dart';
import '../../support/pump_app.dart';

const _names = {
  '01890000-0000-7000-8000-000000000001.vid',
  '01890000-0000-7000-8000-000000000002.vid',
};

/// Видеа без запис: къде се вижда изборът и какво пита изтриването.
void main() {
  setUpAll(loadAppFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
  }

  Future<(TestDiary, VideoPhone)> open(
    WidgetTester tester,
    AppLanguage language, {
    List<String> children = const [],
    bool asPatients = false,
  }) async {
    final phone = VideoPhone();
    phone.videos.createSync(recursive: true);
    for (final name in _names) {
      File('${phone.videos.path}/$name').writeAsBytesSync([1, 2, 3]);
    }
    final database = memoryDatabase();
    final diary = await pumpDiary(
      tester,
      language: language,
      existing: database,
      children: children,
      textScale: 2,
      size: const Size(320, 640),
      dataDirectory: phone.videos.parent,
      settings: {'video.keepsUnlinked': true},
      overrides: [videoStoreProvider.overrideWithValue(phone.store)],
    );
    if (asPatients) {
      await database.customUpdate(
        "UPDATE children SET origin = 'patient', archive_date = '2026-12-01', "
        'consent_confirmed_at = 1796083200000',
        updates: {database.children},
      );
    }
    await settle(tester);
    return (diary, phone);
  }

  for (final language in AppLanguage.values) {
    final l10n = lookupAppLocalizations(Locale(language.code));

    testWidgets('картата е и без профил, и само с пациенти: '
        '${language.code}', (tester) async {
      await open(tester, language);
      expect(find.text(l10n.childWelcomeTitle), findsOneWidget);
      expect(find.text(l10n.videoUnlinkedTitle), findsOneWidget);
      expectWholeWords(tester, 'първо стартиране');

      await tester.pumpWidget(const SizedBox());
      final (diary, _) = await open(
        tester,
        language,
        children: ['Пациент'],
        asPatients: true,
      );
      expect(find.text(l10n.videoUnlinkedTitle), findsOneWidget);
      await diary.push(BackupRoutes.backup);
      await settle(tester);
      expect(find.text(l10n.videoUnlinkedTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final too in [false, true]) {
      testWidgets('изтриване на профил ${too ? 'с' : 'без'} видеата без запис: '
          '${language.code}', (tester) async {
        final (diary, phone) = await open(
          tester,
          language,
          children: ['Едно', 'Две'],
        );
        Future<void> tapText(String text) async {
          await tester.ensureVisible(find.text(text).last);
          await tester.pumpAndSettle();
          await tester.tap(find.text(text).last);
          await settle(tester);
        }

        final all = await diary.container.read(childrenProvider.future);
        await diary.push(ChildrenRoutes.edit(all.first.id));
        await tapText(l10n.childDelete);
        expect(find.text(l10n.videoUnlinkedWhose(2)), findsOneWidget);
        expectWholeWords(tester, 'изтриване');
        if (too) await tapText(l10n.videoUnlinkedToo);
        await tapText(l10n.childDeleteForever);
        expect(phone.names(phone.videos), too ? isEmpty : _names);
        expect(
          (await diary.container.read(childrenProvider.future)).single.name,
          'Две',
        );
      });
    }
  }

  testWidgets('изтриване на пациент пита отделно', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('bg'));
    final (diary, phone) = await open(
      tester,
      AppLanguage.bulgarian,
      children: ['Пациент'],
      asPatients: true,
    );
    final patient = (await diary.container.read(patientsProvider.future))
        .single;
    await diary.push(DoctorRoutes.patient(patient.id));
    await settle(tester);
    Future<void> tapText(String text) async {
      await tester.ensureVisible(find.text(text).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(text).last);
      await settle(tester);
    }

    await tapText(l10n.doctorDelete);
    await tapText(l10n.doctorDelete);
    expect(find.text(l10n.videoUnlinkedWhose(2)), findsOneWidget);
    await tapText(l10n.videoUnlinkedToo);
    expect(phone.names(phone.videos), isEmpty);
    expect(await diary.container.read(patientsProvider.future), isEmpty);
  });
}
