// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:ahc_diary/data/backup/backup_failure.dart';
import 'package:ahc_diary/data/device/app_lock.dart';
import 'package:ahc_diary/data/device/device_auth.dart';
import 'package:ahc_diary/data/device/opened_archive.dart';
import 'package:ahc_diary/data/device/pin_store.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/backup/import_page.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/settings/lock_page.dart';
import 'package:ahc_diary/features/settings/opened_archive.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:ahc_diary/features/today/today_page.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/device/device_fakes.dart';
import '../../support/pump_app.dart';
import '../backup/backup_fakes.dart';
import '../episode/support.dart';

void main() {
  setUpAll(loadAppFonts);

  late FakeArrivals phone;
  late FakeExchange exchange;
  late Directory folder;
  late FakeDeviceAuth auth;

  setUp(() {
    phone = FakeArrivals();
    exchange = FakeExchange();
    folder = Directory.systemTemp.createTempSync('opened');
    auth = FakeDeviceAuth(available: false);
  });
  tearDown(() => folder.deleteSync(recursive: true));

  ArrivedArchive archive([String name = 'архив.diary']) => ArrivedArchive.file(
    File('${folder.path}/$name')..writeAsBytesSync(Uint8List(8)),
    name,
  );

  /// Дали тече пристъп се чете от базата, без да се рисува кадър.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  Future<TestDiary> open(
    WidgetTester tester, {
    List<String> children = const ['Първо'],
    double textScale = 1,
    Size size = const Size(390, 844),
    AppLanguage language = AppLanguage.english,
  }) async {
    final diary = await pumpDiary(
      tester,
      children: children,
      textScale: textScale,
      size: size,
      language: language,
      overrides: [
        ...backupOverrides(exchange),
        archiveArrivalsProvider.overrideWithValue(phone),
        deviceAuthProvider.overrideWithValue(auth),
        pinStoreProvider.overrideWithValue(
          PinStore(MemorySecret(), const QuickHasher(), () => testNow),
        ),
      ],
    );
    await settle(tester);
    return diary;
  }

  final askPassword = find.text('Backup password');

  testWidgets('отворен архив: екранът за внасяне пита за паролата', (
    tester,
  ) async {
    await open(tester);
    phone.arrive(archive());
    await settle(tester);
    expect(find.byType(ImportPage), findsOneWidget);
    expect(find.text('File: архив.diary'), findsOneWidget);
    expect(askPassword, findsWidgets);
    expect(exchange.opened, ['архив.diary']);
    // Нищо не е внесено и нищо повече не чака.
    expect(
      ProviderScope.containerOf(tester.element(find.byType(ImportPage)))
          .read(openedArchiveProvider),
      isNull,
    );
  });

  testWidgets('приложението е отворено от самия файл', (tester) async {
    phone.waiting.add(archive());
    await open(tester);
    expect(find.text('File: архив.diary'), findsOneWidget);
  });

  testWidgets('под заключването чака и не издава името', (tester) async {
    auth.available = true;
    phone.waiting.add(archive('Измислено Име.diary'));
    await open(tester);
    expect(find.byType(LockPage), findsOneWidget);
    expect(find.byType(ImportPage, skipOffstage: false), findsNothing);
    expect(find.textContaining('Измислено'), findsNothing);
    auth.answers.add(DeviceAuthResult.passed);
    await tester.tap(find.text('Unlock'));
    await settle(tester);
    expect(find.text('File: Измислено Име.diary'), findsOneWidget);
  });

  testWidgets('дошъл при отворено приложение, после заключено', (tester) async {
    auth
      ..available = true
      ..answers.add(DeviceAuthResult.passed);
    final diary = await open(tester);
    diary.container.read(appLockProvider.notifier).hidden();
    phone.arrive(archive());
    await settle(tester);
    expect(find.byType(ImportPage, skipOffstage: false), findsNothing);
    auth.answers.add(DeviceAuthResult.passed);
    diary.container.read(appLockProvider.notifier).resumed();
    await settle(tester);
    expect(find.byType(ImportPage), findsOneWidget);
  });

  testWidgets('по време на пристъп екранът не се сменя', (tester) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    await settle(tester);
    phone.arrive(archive());
    await settle(tester);
    expect(find.byType(ImportPage), findsNothing);
    expect(find.text('A backup is waiting'), findsOneWidget);
    await tester.tap(find.text('Review'));
    await settle(tester);
    expect(find.text('File: архив.diary'), findsOneWidget);
  });

  final later = find.text('The backup is waiting in Today.');

  testWidgets('на „Днес“ картата се вижда и нищо не закрива бутоните', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    // Нисък екран: картата е под видимата част.
    final diary = await open(tester, size: const Size(390, 520));
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    phone.startCopying();
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SnackBar), findsOneWidget);
    phone.arrive(archive());
    await settle(tester);
    expect(later, findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(
      tester.getSemantics(find.text('A backup is waiting')),
      isSemantics(label: 'A backup is waiting', isLiveRegion: true),
    );
    // Превъртяно е само до картата.
    expect(
      Scrollable.of(tester.element(find.byType(OpenedArchiveCard)))
          .position
          .pixels,
      greaterThan(0),
    );
    expect(find.text('Review').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Do not import').hitTestable());
    await settle(tester);
    expect(find.text('A backup is waiting'), findsNothing);
    semantics.dispose();
  });

  testWidgets('на друг екран по време на пристъп съобщението остава', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    for (final show in [
      () => diary.go(SettingsRoutes.settings),
      () async {
        await diary.go(TodayRoutes.today);
        await diary.push(ChildrenRoutes.add);
      },
    ]) {
      await show();
      phone.arrive(archive());
      await settle(tester);
      expect(find.byType(ImportPage), findsNothing);
      expect(later, findsOneWidget);
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();
      expect(later, findsNothing);
    }
  });

  testWidgets('и под прозорец върху „Днес“', (tester) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    await settle(tester);
    unawaited(
      showDialog<void>(
        context: tester.element(find.byType(TodayPage)),
        builder: (_) => const AlertDialog(title: Text('Прозорец')),
      ),
    );
    await settle(tester);
    phone.arrive(archive());
    await settle(tester);
    expect(later, findsOneWidget);
  });

  testWidgets('отказаният от „Днес“ се изтрива', (tester) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    phone.arrive(archive());
    await settle(tester);
    await tester.ensureVisible(find.text('Do not import'));
    final before = phone.cleaned;
    await tester.tap(find.text('Do not import'));
    await settle(tester);
    expect(find.text('A backup is waiting'), findsNothing);
    expect(phone.cleaned, greaterThan(before));
  });

  testWidgets('отворено внасяне не се сменя мълчаливо', (tester) async {
    final diary = await open(tester);
    await diary.push(BackupRoutes.import);
    phone.arrive(archive());
    await settle(tester);
    expect(find.text('File: архив.diary'), findsNothing);
    expect(find.text('The backup is waiting in Today.'), findsOneWidget);
    expect(diary.container.read(openedArchiveProvider), isNotNull);
  });

  testWidgets('върху формуляр: въведеното остава отдолу', (tester) async {
    final diary = await open(tester);
    await diary.push(ChildrenRoutes.add);
    await tester.enterText(find.byType(TextField).first, 'Недописано');
    phone.arrive(archive());
    await settle(tester);
    expect(find.byType(ImportPage), findsOneWidget);
    await tester.tap(find.byTooltip('Back').last);
    await settle(tester);
    expect(find.text('Недописано'), findsOneWidget);
  });

  testWidgets('първо стартиране: първо паролата, после чий е', (tester) async {
    phone.waiting.add(archive());
    await open(tester, children: []);
    expect(find.text('File: архив.diary'), findsOneWidget);
    expect(askPassword, findsWidgets);
    expect(find.text('Whose diary is in this backup?'), findsNothing);
  });

  testWidgets('отказ преди паролата: нищо не чака', (tester) async {
    phone.waiting.add(archive());
    final diary = await open(tester, children: []);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(diary.container.read(openedArchiveProvider), isNull);
    expect(exchange.opened, ['архив.diary']);
    expect(find.byType(ImportPage), findsNothing);
  });

  testWidgets('чужд, неподаден и повреден файл: ясен текст', (tester) async {
    final diary = await open(tester);
    for (final (problem, text) in [
      (ArrivalProblem.foreign, 'This is not a backup made by the app.'),
      (ArrivalProblem.unreadable, 'did not hand over the file'),
      (ArrivalProblem.noSpace, 'space'),
    ]) {
      phone.arrive(ArrivedArchive.refused(problem));
      await settle(tester);
      expect(find.textContaining(text), findsOneWidget, reason: problem.name);
      expect(askPassword, findsNothing);
      await tester.tap(find.byTooltip('Back').last);
      await settle(tester);
    }
    exchange.failure = const BackupException(BackupProblem.tooLarge);
    phone.arrive(archive());
    await settle(tester);
    expect(find.text('The file is too large.'), findsOneWidget);
    expect(diary.container.read(openedArchiveProvider), isNull);
  });

  testWidgets('голям файл при спряно приложение: чака се и се отваря', (
    tester,
  ) async {
    phone.copying = true;
    await open(tester);
    // На „Днес“ и, понеже е бавно, като съобщение на всеки екран.
    expect(
      find.descendant(
        of: find.byType(OpenedArchiveCard),
        matching: find.text('Opening the file…'),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Opening the file…'), findsNWidgets(2));
    expect(find.byType(ImportPage), findsNothing);
    phone.arrive(archive());
    await settle(tester);
    expect(find.text('File: архив.diary'), findsOneWidget);
    expect(exchange.opened, ['архив.diary']);
  });

  for (final children in [
    <String>[],
    ['Първо'],
  ]) {
    testWidgets('копирането може да се откаже, деца: ${children.length}', (
      tester,
    ) async {
      phone.copying = true;
      await open(tester, children: children);
      final cancel = find.descendant(
        of: find.byType(OpenedArchiveCard),
        matching: find.text('Cancel'),
      );
      await tester.ensureVisible(cancel);
      await tester.tap(cancel);
      await settle(tester);
      expect(phone.cancelled, 1);
      expect(cancel, findsNothing);
      expect(find.byType(ImportPage), findsNothing);
    });
  }

  testWidgets('отказан втори файл не измества добрия', (tester) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    phone.arrive(archive());
    await settle(tester);
    phone.arrive(const ArrivedArchive.refused(ArrivalProblem.foreign));
    await settle(tester);
    expect(diary.container.read(openedArchiveProvider)?.name, 'архив.diary');
    expect(
      diary.container.read(archiveRefusalProvider),
      ArrivalProblem.foreign,
    );
  });

  testWidgets('заключване по средата не го отваря втори път', (tester) async {
    phone.waiting.add(archive());
    auth
      ..available = true
      ..answers.addAll([DeviceAuthResult.passed, DeviceAuthResult.passed]);
    final diary = await open(tester, children: []);
    expect(find.byType(OpenedArchivePage), findsOneWidget);
    diary.container.read(appLockProvider.notifier)
      ..hidden()
      ..resumed();
    await settle(tester);
    expect(find.byType(OpenedArchivePage, skipOffstage: false), findsOneWidget);
    expect(find.text('The backup is waiting in Today.'), findsNothing);
  });

  for (final language in AppLanguage.values) {
    testWidgets('екраните при 200 % и 320 dp, ${language.code}', (
      tester,
    ) async {
      phone.waiting.add(archive());
      final diary = await open(
        tester,
        children: [],
        textScale: 2,
        size: const Size(320, 640),
        language: language,
      );
      expect(find.byType(OpenedArchivePage), findsOneWidget);
      expect(tester.takeException(), isNull);
      expectWholeWords(tester, 'избор');
      await tester.tap(find.byType(IconButton).first);
      await settle(tester);
      expect(diary.container.read(openedArchiveProvider), isNull);
    });
  }

  testWidgets('картата на „Днес“ при 200 % и 320 dp', (tester) async {
    final semantics = tester.ensureSemantics();
    final diary = await open(
      tester,
      textScale: 2,
      size: const Size(320, 640),
      language: AppLanguage.bulgarian,
    );
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    phone.arrive(archive());
    await settle(tester);
    expect(find.byType(OpenedArchiveCard), findsOneWidget);
    await tester.ensureVisible(find.text('Не го внасяй'));
    expect(tester.takeException(), isNull);
    expectWholeWords(tester, 'карта');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    expect(find.byType(SecondaryButton), findsWidgets);
    semantics.dispose();
  });
}
