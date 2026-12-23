// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/device/opened_archive.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/doctor/doctor_page.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_support.dart';
import '../../data/device/device_fakes.dart';
import '../../support/pump_app.dart';
import '../backup/backup_fakes.dart';
import '../episode/support.dart' show Saved;
import '../video/video_fakes.dart';
import 'doctor_support.dart';

final _en = lookupAppLocalizations(const Locale('en'));

/// Лекар, който е и родител: чужд пациент не бива да влезе сред децата му.
void main() {
  setUpAll(loadAppFonts);

  const question = 'Whose diary is in this backup?';
  final mine = _en.settingsArchiveOwn;
  const patients = "A patient's, I am a doctor";
  final consent = _en.doctorConsentCheck;

  late FakeExchange exchange;
  late FakeArrivals phone;
  late Directory folder;
  late AppLocalizations l10n;
  setUp(() {
    exchange = FakeExchange();
    phone = FakeArrivals();
    folder = Directory.systemTemp.createTempSync('owner');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<TestDiary> open(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeChoice theme = ThemeChoice.light,
    double textScale = 1,
    Size size = const Size(390, 844),
    List<String> children = const ['own-1'],
  }) {
    l10n = backupTexts(language);
    return pumpDiary(
      tester,
      language: language,
      theme: theme,
      textScale: textScale,
      size: size,
      children: children,
      overrides: [
        ...backupOverrides(exchange),
        ...videoOverrides(MemoryVideoStore()),
        archiveArrivalsProvider.overrideWithValue(phone),
      ],
    );
  }

  Future<void> enter(TestDiary diary) async {
    await diary.tester.enterText(find.byType(TextField), testPassword);
    await diary.tapText(l10n.backupImportOpen);
  }

  /// До отворен архив: избран от „Внасяне“ или дошъл от поща.
  Future<void> bring(
    TestDiary diary,
    Uint8List bytes, {
    bool fromMail = false,
  }) async {
    if (fromMail) {
      phone.arrive(
        ArrivedArchive.file(
          File('${folder.path}/x.diary')..writeAsBytesSync(bytes),
          'x.diary',
        ),
      );
      for (var i = 0; i < 5; i++) {
        await diary.tester.pump(const Duration(milliseconds: 100));
      }
      await diary.tester.pumpAndSettle();
    } else {
      exchange.incoming = (name: 'x.diary', bytes: bytes);
      await diary.push(BackupRoutes.import);
      await diary.tapText(l10n.backupImportPick);
    }
    await enter(diary);
  }

  Future<List<Child>> all(TestDiary diary) =>
      diary.container.read(childrenRepositoryProvider).allWithDeleted();

  for (final fromMail in [false, true]) {
    testWidgets('родител лекар без пациенти: пита се, от поща: $fromMail', (
      tester,
    ) async {
      final diary = await open(tester);
      final parent = await parentPhone();
      await bring(diary, await parent.phone.export(), fromMail: fromMail);
      expect(find.text(question), findsOneWidget);
      expect(find.text('child-1'), findsOneWidget);
      expect(find.textContaining('If you are not a doctor'), findsOneWidget);

      await diary.tapText(patients);
      await diary.tapText('Import as patient');
      expect(find.text('Confirm the consent first.'), findsOneWidget);
      expect(await all(diary), hasLength(1));
      await diary.tapText(consent);
      await diary.tapText('Import as patient');
      await diary.tapText('Done');
      expect(find.byType(DoctorPage), findsOneWidget);

      final patient = (await diary.patients()).single;
      expect(patient.name, 'child-1');
      expect(patient.consentConfirmedAt, isNotNull);
      final own = await diary.container.read(childrenProvider.future);
      expect([for (final child in own) child.name], ['own-1']);
    });

    testWidgets('собствено дете от другия родител: без въпрос, $fromMail', (
      tester,
    ) async {
      final diary = await open(tester);
      await bring(diary, await fileFromDad(diary), fromMail: fromMail);
      expect(find.text(question), findsNothing);
      expect(find.text('own-1, recognised'), findsOneWidget);
      expect(find.text(consent), findsNothing);
    });

    testWidgets('познат пациент: без въпрос, със съгласие, $fromMail', (
      tester,
    ) async {
      final diary = await open(tester);
      final parent = await parentPhone();
      await diary.importPatient(parent.phone);
      Phone.now = Phone.now.add(const Duration(days: 1));
      await bring(diary, await parent.phone.export(), fromMail: fromMail);
      expect(find.text(question), findsNothing);
      expect(find.text('child-1, recognised'), findsOneWidget);
      expect(find.text(consent), findsOneWidget);
      await diary.tapText('Import as patient');
      expect(find.text('Confirm the consent first.'), findsOneWidget);
    });
  }

  testWidgets('отказ при въпроса: нищо не се внася', (tester) async {
    final diary = await open(tester);
    final parent = await parentPhone();
    final before = await readRowsOf(diary);
    await bring(diary, await parent.phone.export());
    await diary.tapText('Cancel');
    expect(find.text('Choose a file'), findsOneWidget);
    expect(await readRowsOf(diary), before);

    // Отговорът е за един файл: следващият не остава при пациентите.
    await diary.tapText('Choose a file');
    await enter(diary);
    await diary.tapText(patients);
    expect(find.text(consent), findsOneWidget);
    await diary.tapText('Cancel');
    exchange.incoming = (name: 'y.diary', bytes: await fileFromDad(diary));
    await diary.tapText('Choose a file');
    await enter(diary);
    expect(find.text(consent), findsNothing);
    expect(find.text('own-1, recognised'), findsOneWidget);
    expect(await diary.patients(), isEmpty);
  });

  testWidgets('„на моето дете“ пита кое, както и преди', (tester) async {
    final diary = await open(tester);
    final parent = await parentPhone();
    await bring(diary, await parent.phone.export());
    await diary.tapText(mine);
    expect(find.text(_en.backupChildSame('own-1')), findsOneWidget);
    expect(find.text(consent), findsNothing);
  });

  testWidgets('и собствено, и пациент: пита се', (tester) async {
    final diary = await open(tester, children: const []);
    final parent = await parentPhone();
    final service = diary.container.read(backupServiceProvider);
    await service.apply(
      await service.preview(
        await service.open(await parent.phone.export(), testPassword),
      ),
    );
    await diary.importPatient(parent.phone);
    await bring(diary, await parent.phone.export());
    expect(find.text(question), findsOneWidget);
  });

  testWidgets('архив на профил, изтрит тук: свой е и се пита за връщане', (
    tester,
  ) async {
    final diary = await open(tester, children: ['own-1', 'own-2']);
    final file = await fileFromDad(diary);
    final own = await diary.container.read(childrenProvider.future);
    await diary.container
        .read(childrenRepositoryProvider)
        .deleteForever(own.first.id);
    await tester.pumpAndSettle();
    await bring(diary, file);
    expect(find.text(question), findsNothing);
    expect(find.text(consent), findsNothing);
    expect(find.text(l10n.backupErasedHere), findsOneWidget);
    expect([for (final child in await all(diary)) child.name], ['own-2']);
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      testWidgets('въпросът при 200 % и 320: ${language.code}, ${theme.name}', (
        tester,
      ) async {
        final diary = await open(
          tester,
          language: language,
          theme: theme,
          textScale: 2,
          size: const Size(320, 640),
        );
        final parent = await parentPhone();
        await bring(diary, await parent.phone.export());
        expect(find.text(l10n.settingsArchiveWhose), findsOneWidget);
        expect(tester.takeException(), isNull);
        expectWholeWords(tester, 'въпрос');
      });
    }
  }
}
