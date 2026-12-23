// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/backup/diary_rows.dart' hide Row;
import 'package:ahc_diary/data/backup/patient_archive.dart';
import 'package:ahc_diary/data/backup/sync_state.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:ahc_diary/features/doctor/doctor_routes.dart';
import 'package:ahc_diary/features/doctor/patient_data.dart';
import 'package:ahc_diary/features/more/more_routes.dart';
import 'package:ahc_diary/features/reports/report/report_output.dart';
import 'package:ahc_diary/features/doctor/patient_emergency.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/video/video_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../data/backup/backup_support.dart';
import '../../support/pump_app.dart';
import '../backup/backup_fakes.dart';
import '../episode/support.dart' show Saved;
import '../video/video_fakes.dart';
import 'doctor_support.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  setUpAll(loadAppFonts);

  late FakeExchange exchange;
  late MemoryVideoStore store;
  setUp(() {
    exchange = FakeExchange();
    store = MemoryVideoStore();
    VideoPlayerPlatform.instance = FakeVideoPlatform();
  });

  Future<TestDiary> open(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeChoice theme = ThemeChoice.light,
    double textScale = 1,
    Size size = const Size(390, 844),
    List<String> children = const ['own-1'],
  }) => pumpDiary(
    tester,
    language: language,
    theme: theme,
    textScale: textScale,
    size: size,
    children: children,
    overrides: [...backupOverrides(exchange), ...videoOverrides(store)],
  );

  Future<void> openFile(TestDiary diary, Phone parent) async {
    exchange.incoming = (name: 'x.diary', bytes: await parent.export());
    await diary.push(DoctorRoutes.import);
    await diary.tapText('Choose a file');
    await diary.tester.enterText(find.byType(TextField), testPassword);
    await diary.tapText('Open');
  }

  testWidgets('от „Още“ до внесен пациент, със съгласие', (tester) async {
    final diary = await open(tester);
    await diary.go(MoreRoutes.more);
    await diary.tapText('Doctor mode');
    expect(find.text('No patients yet'), findsOneWidget);
    expect(find.textContaining('doctor is responsible'), findsOneWidget);

    final (:phone, :childId) = await parentPhone();
    exchange.incoming = (name: 'x.diary', bytes: await phone.export());
    await diary.tapText(_en.doctorImport);
    await diary.tapText('Choose a file');
    await tester.enterText(find.byType(TextField), testPassword);
    await diary.tapText('Open');

    // Без съгласие не се внася.
    await diary.tapText('Import as patient');
    expect(find.text('Confirm the consent first.'), findsOneWidget);
    expect(await diary.patients(), isEmpty);
    await diary.tapText(_en.doctorConsentCheck);
    await diary.tapText('Import as patient');
    expect(find.text('The patient has been imported'), findsOneWidget);
    await diary.tapText('Done');

    final patient = (await diary.patients()).single;
    expect(patient.id, patientRecordId(childId));
    expect(find.textContaining('child-1, 7 years'), findsOneWidget);
    expect(find.textContaining('ATP1A3'), findsOneWidget);
    expect(
      find.textContaining('4 of 30 days filled in, 3 episodes'),
      findsOneWidget,
    );
    // Собствените деца не са се променили.
    final own = await diary.container.read(childrenProvider.future);
    expect(own.single.name, 'own-1');
    expect(diary.container.read(activeChildProvider).value!.name, 'own-1');
  });

  testWidgets('по-стар архив предупреждава, по-нов не', (tester) async {
    final diary = await open(tester);
    final (:phone, childId: _) = await parentPhone();
    await diary.importPatient(phone);
    // По-стар само с часове, в същия ден.
    Phone.now = Phone.now.subtract(const Duration(hours: 2));
    await openFile(diary, phone);
    expect(
      find.textContaining('This backup is older', findRichText: true),
      findsOneWidget,
    );

    Phone.now = DateTime.utc(2026, 12, 22, 8);
    await diary.go(MoreRoutes.more);
    await openFile(diary, phone);
    expect(
      find.textContaining('This backup is older', findRichText: true),
      findsNothing,
    );
  });

  testWidgets('съгласието е за един файл: нов избор и „Отмени“ го махат', (
    tester,
  ) async {
    final agreed = _en.doctorConsentCheck;
    bool ticked() => tester
        .widget<CheckboxListTile>(
          find.ancestor(
            of: find.text(agreed),
            matching: find.byType(CheckboxListTile),
          ),
        )
        .value!;
    Future<void> choose(TestDiary diary) async {
      await diary.tapText('Choose a file');
      await tester.enterText(find.byType(TextField), testPassword);
      await diary.tapText('Open');
    }

    final diary = await open(tester);
    final (:phone, childId: _) = await parentPhone();
    await openFile(diary, phone);
    await diary.tapText(agreed);
    expect(ticked(), isTrue);
    await diary.tapText('Cancel');
    await choose(diary);
    expect(ticked(), isFalse);

    await diary.tapText(agreed);
    await diary.tapText('Import as patient');
    final patient = (await diary.patients()).single;
    expect(patient.consentConfirmedAt, testNow);

    await diary.tapText('Undo the import');
    await tester.tap(find.widgetWithText(TextButton, 'Undo the import'));
    await tester.pumpAndSettle();
    expect(await diary.patients(), isEmpty);
    await choose(diary);
    expect(ticked(), isFalse);
    await diary.tapText('Import as patient');
    expect(await diary.patients(), isEmpty);
  });

  testWidgets('непознато дете е друг пациент; събиране само след въпрос', (
    tester,
  ) async {
    final diary = await open(tester);
    final first = await parentPhone();
    await diary.importPatient(first.phone);
    // Друго дете със същата рождена дата, добавено отделно.
    final second = await parentPhone(name: 'child-2');
    await openFile(diary, second.phone);
    expect(find.text(_en.backupChildSame('child-1')), findsOneWidget);
    await diary.tapText(_en.backupChildSame('child-1'));
    expect(find.text('Merge two patients?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    await diary.tapText(_en.doctorConsentCheck);
    await diary.tapText('Import as patient');
    expect(await diary.patients(), hasLength(2));

    // С друга рождена дата не се предлага изобщо.
    final third = Phone('татко')..undo = MemoryUndoStore();
    await third.addChild('child-3', Day(2020, 1, 1));
    await openFile(diary, third);
    expect(find.textContaining('The same person'), findsNothing);
  });

  testWidgets('при лекаря няма „другия родител“', (tester) async {
    final diary = await open(tester);
    final (:phone, childId: _) = await parentPhone();
    await diary.push(DoctorRoutes.import);
    expect(find.textContaining('other phone'), findsNothing);
    await openFile(diary, phone);
    expect(find.textContaining('other phone'), findsNothing);
    expect(find.text(_en.doctorCountUpdated), findsOneWidget);
  });

  testWidgets('пациентът се гледа и нищо не може да се промени', (
    tester,
  ) async {
    final diary = await open(tester);
    final (:phone, childId: _) = await parentPhone();
    final patient = await diary.importPatient(phone);
    store.files.add(patientFileName(videoName));
    await diary.push(DoctorRoutes.patient(patient.id));
    expect(find.textContaining('Read-only'), findsOneWidget);
    expect(find.textContaining('Consent confirmed on'), findsOneWidget);
    expect(find.text('length 1:05, 34 MB'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsNothing);

    final video =
        (await diary.container
                .read(attachmentsRepositoryProvider)
                .forChild(patient.id))
            .single;
    await diary.push(VideoRoutes.play(video.id));
    expect(find.text('Delete video'), findsNothing);

    await diary.push(ReportsRoutes.reportsFor(patient.id));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('December 2026'), findsWidgets);
    await diary.push(ReportsRoutes.day(Day(2026, 12, 18), childId: patient.id));
    expect(find.text('Fill in or change the day'), findsNothing);
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    await diary.push(ReportsRoutes.doctorReportFor(patient.id));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('child-1'), findsWidgets);
  });

  testWidgets('спешната карта: лекарят вижда всичко попълнено', (tester) async {
    final diary = await open(tester);
    final (:phone, :childId) = await parentPhone();
    await fillEmergency(phone, childId);
    final patient = await diary.importPatient(phone);
    await diary.push(DoctorRoutes.patient(patient.id));
    final card = find.byType(PatientEmergencyCard);
    Finder inCard(String text) => find.descendant(
      of: card,
      matching: find.textContaining(text, findRichText: true),
    );
    for (final text in [
      'Backup from 20 December 2026',
      'Продукт А',
      'Продукт Б',
      'Примерен план.\nLast changed: 12 October 2026',
      'Прашец',
      'Epilepsy',
      '410 ms, 3 September 2026',
      'Breathing pauses',
      'Примерна бележка за упойка',
      'Започва с лявата ръка',
      'Тъмнина и тишина',
      'Гъста храна',
      'д-р Примерова, 0000 000 000\nПърво майката',
      _en.doctorEmergencyFilled,
    ]) {
      expect(inCard(text), findsOneWidget, reason: text);
    }
    // Без тегло няма ред, а продуктът без „не се спира“ не е тук.
    expect(inCard('Weight'), findsNothing);
    expect(inCard('Примерен продукт'), findsNothing);
    expect(inCard('nothing entered'), findsNothing);
    // Само за четене.
    expect(
      find.descendant(of: card, matching: find.byType(InkWell)),
      findsNothing,
    );
  });

  testWidgets('спешната карта: без нищо, после само едно поле', (tester) async {
    final diary = await open(tester);
    final (:phone, :childId) = await parentPhone();
    var patient = await diary.importPatient(phone);
    await diary.push(DoctorRoutes.patient(patient.id));
    expect(find.text('nothing entered'), findsOneWidget);
    expect(find.textContaining('are not shown'), findsNothing);

    await phone.children.patch(
      childId,
      const ChildrenCompanion(calming: Value('Тишина')),
    );
    patient = await diary.importPatient(phone);
    expect(find.text('Тишина'), findsOneWidget);
    expect(find.text('Allergies'), findsNothing);
    expect(find.text('nothing entered'), findsNothing);
  });

  testWidgets('за пациента „сега“ е датата на архива', (tester) async {
    final diary = await open(tester);
    final (:phone, :childId) = await parentPhone();
    // Отворен в момента на архива пристъп.
    await phone.addEpisode(
      childId,
      DateTime.utc(2026, 12, 20, 7),
      minutes: null,
    );
    final patient = await diary.importPatient(phone);
    await diary.push(DoctorRoutes.patient(patient.id));
    final rules = diary.container.read(patientContextProvider(patient.id))!;
    expect(rules.today, Day(2026, 12, 20));
    // Точният час на архива, а не на последния запис в него.
    final exportedAt = SyncState.read(
      diary.container.read(settingsStoreProvider),
    ).exportedAt[patient.id]!;
    expect(rules.now.millisecondsSinceEpoch, exportedAt);
    final latest = (await readRows(diary.database, childIds: {patient.id}))
        .values
        .expand((rows) => rows.values)
        .map((row) => row['updated_at'] as int? ?? 0)
        .reduce((a, b) => a > b ? a : b);
    expect(exportedAt, greaterThan(latest));
  });

  testWidgets('повторения и различни отговори се виждат, без въпрос', (
    tester,
  ) async {
    final diary = await open(tester);
    final (:phone, :childId) = await parentPhone();
    final dad = Phone('татко')..undo = MemoryUndoStore();
    await dad.import(await phone.export());
    await dad.addEpisode(childId, DateTime.utc(2026, 12, 19, 10));
    await phone.addEpisode(childId, DateTime.utc(2026, 12, 19, 10, 5));
    for (final (from, status) in [
      (phone, EpisodeDayStatus.allRecorded),
      (dad, EpisodeDayStatus.mayHaveMissed),
    ]) {
      await from.entries.save(
        childId,
        Day(2026, 12, 17),
        DayEntriesCompanion(episodeStatus: Value(status)),
      );
    }
    await diary.importPatient(phone);
    await openFile(diary, dad);
    String count(String label) => tester
        .widgetList<Text>(
          find.descendant(
            of: find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(MergeSemantics),
                )
                .first,
            matching: find.byType(Text),
          ),
        )
        .last
        .data!;
    expect(count('Possible duplicates'), '1');
    expect(count(_en.doctorCountDiffers), '1');
    expect(find.text('Is this the same episode?'), findsNothing);
    await diary.tapText(_en.doctorConsentCheck);
    await diary.tapText('Import as patient');
    final patient = (await diary.patients()).single;
    await diary.push(DoctorRoutes.patient(patient.id));
    expect(
      find.textContaining('1 possible duplicate episode. In 1 place'),
      findsOneWidget,
    );
  });

  testWidgets('собствен и пациент: личи си, че са отделни', (tester) async {
    final diary = await open(tester, children: const []);
    final (:phone, :childId) = await parentPhone();
    final service = diary.container.read(backupServiceProvider);
    final content = await service.open(await phone.export(), testPassword);
    await service.apply(await service.preview(content));
    final patient = await diary.importPatient(phone);
    await diary.push(DoctorRoutes.patient(patient.id));
    expect(find.textContaining('also among your own'), findsOneWidget);
    final own = await diary.container.read(childrenProvider.future);
    expect(own.single.id, childId);
  });

  testWidgets('видеото се трие и когато друго чистене не може да тръгне', (
    tester,
  ) async {
    final diary = await pumpDiary(
      tester,
      children: const ['own-1'],
      overrides: [
        ...backupOverrides(exchange),
        ...videoOverrides(store),
        reportOutputProvider.overrideWith((ref) => throw StateError('x')),
      ],
    );
    final (:phone, childId: _) = await parentPhone();
    final patient = await diary.importPatient(phone);
    store.files.add(patientFileName(videoName));
    final deleted = diary.container
        .read(childDeletionProvider)
        .delete(patient.id);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    await deleted;
    expect(store.files, isEmpty);
    expect(await diary.patients(), isEmpty);
  });

  testWidgets('изтриване: пита, маха записите и видеото', (tester) async {
    final diary = await open(tester);
    final (:phone, childId: _) = await parentPhone();
    final patient = await diary.importPatient(phone);
    store.files.add(patientFileName(videoName));
    await diary.push(DoctorRoutes.patients);
    await diary.push(DoctorRoutes.patient(patient.id));
    await diary.tapText('Delete patient');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await diary.patients(), hasLength(1));
    await diary.tapText('Delete patient');
    await tester.tap(find.widgetWithText(TextButton, 'Delete patient'));
    await tester.pumpAndSettle();
    // Чистенето след изтриване минава и през истински файлове.
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
    expect(await diary.patients(), isEmpty);
    expect(store.files, isEmpty);
    expect(find.text('No patients yet'), findsOneWidget);
    expect(
      await diary.container
          .read(episodesRepositoryProvider)
          .forChild(patient.id),
      isEmpty,
    );
    final own = await diary.container.read(childrenProvider.future);
    expect(own, hasLength(1));
  });

  testWidgets('обикновеното внасяне не прави пациент', (tester) async {
    final diary = await open(tester, children: const []);
    final (:phone, childId: _) = await parentPhone();
    exchange.incoming = (name: 'x.diary', bytes: await phone.export());
    await diary.push(BackupRoutes.import);
    await diary.tapText('Choose a file');
    await tester.enterText(find.byType(TextField), testPassword);
    await diary.tapText('Open');
    await diary.tapText(_en.settingsArchiveOwn);
    expect(find.text(_en.doctorConsentTitle), findsNothing);
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      testWidgets('200 % и ширина 320: ${language.code}, ${theme.name}', (
        tester,
      ) async {
        final diary = await open(
          tester,
          language: language,
          theme: theme,
          textScale: 2,
          size: const Size(320, 640),
        );
        await diary.push(DoctorRoutes.patients);
        expectWholeWords(tester, 'без пациенти');
        final (:phone, :childId) = await parentPhone();
        await fillEmergency(phone, childId);
        final patient = await diary.importPatient(phone);
        for (final screen in [
          DoctorRoutes.patients,
          DoctorRoutes.patient(patient.id),
          DoctorRoutes.import,
          ReportsRoutes.reportsFor(patient.id),
        ]) {
          await diary.push(screen);
          expect(tester.takeException(), isNull, reason: screen);
          expectWholeWords(tester, screen);
        }
      });
    }
  }
}
