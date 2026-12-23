// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:ahc_diary/data/backup/archive_format.dart';
import 'package:ahc_diary/data/backup/passphrase.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_page.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/data/device/reminder_settings.dart';
import 'package:ahc_diary/features/emergency/emergency_number.dart';
import 'package:ahc_diary/features/more/more_routes.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_support.dart';
import '../../support/pump_app.dart';
import 'backup_fakes.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  setUpAll(loadAppFonts);
  late FakeExchange exchange;
  setUp(() {
    exchange = FakeExchange();
    // Запомненият файл е от часовника на предишния тест.
    rootBundle.clear();
  });

  Future<TestDiary> start(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.english,
    ThemeChoice theme = ThemeChoice.light,
    double textScale = 1,
    Size size = const Size(390, 844),
    List<String> children = const ['Първо'],
    List<String>? words,
  }) => pumpDiary(
    tester,
    language: language,
    theme: theme,
    textScale: textScale,
    size: size,
    children: children,
    overrides: [
      ...backupOverrides(exchange),
      if (words != null)
        passphraseListProvider.overrideWith((ref) async => words),
    ],
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openFile(WidgetTester tester, String password) async {
    await tap(tester, find.text('Choose a file'));
    await tester.enterText(find.byType(TextField), password);
    await tap(tester, find.text('Open'));
  }

  String suggested(WidgetTester tester) =>
      tester.widget<PassphraseText>(find.byType(PassphraseText)).password;

  testWidgets('архив: паролата се потвърждава и отваря файла', (tester) async {
    final diary = await start(tester, children: ['Първо', 'Второ']);
    await diary.push(BackupRoutes.backup);
    expect(find.textContaining('No backup yet'), findsOneWidget);
    await tap(tester, find.text('Create and share'));
    expect(exchange.shared, isEmpty, reason: 'паролата не е записана');
    expect(
      find.text('Write the password down first and tick here.'),
      findsOneWidget,
    );

    final password = suggested(tester);
    expect(password, matches(r'^[a-z]+(-[a-z]+){5}$'));
    await tap(tester, find.byType(Checkbox));
    await tester.enterText(find.byType(TextField), 'Dad');
    await tap(tester, find.text('Create and share'));
    final file = exchange.shared.single;
    expect(file.name, 'diary-backup-2026-12-22.diary');
    final payload = (await openArchive(file.bytes, password))! as Map;
    expect(payload['author'], 'Dad');
    expect(
      ((payload['tables'] as Map)['children'] as Map)['rows'],
      hasLength(2),
    );
    expect(diary.container.read(settingsProvider).author, 'Dad');
    expect(
      find.textContaining('Last backup for Първо: today.'),
      findsOneWidget,
    );
    // Паролата не остава никъде в настройките.
    final settings = diary.container.read(settingsStoreProvider);
    expect(
      jsonEncode([
        for (final key in ['backup.sync', 'backup.lastByChild', 'app.author'])
          settings.get<Object>(key),
      ]),
      isNot(contains(password)),
    );
  });

  testWidgets('собствената парола е поне 15 знака; едно дете', (tester) async {
    final diary = await start(tester, children: ['Първо', 'Второ']);
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.text('Use my own password'));
    await tester.enterText(find.byType(TextField).first, 'къса парола');
    await tap(tester, find.byType(Checkbox));
    await tap(tester, find.text('Save as a file'));
    expect(exchange.saved, isEmpty);
    await tester.enterText(find.byType(TextField).first, testPassword);
    await tester.pumpAndSettle();
    await tap(tester, find.byType(Checkbox));
    await tap(tester, find.widgetWithText(ChoicePill, 'Второ'));
    await tap(tester, find.text('Save as a file'));
    final payload =
        (await openArchive(exchange.saved.single.bytes, testPassword))! as Map;
    expect(
      ((payload['tables'] as Map)['children'] as Map)['rows'],
      hasLength(1),
    );
  });

  testWidgets('отказано споделяне не се брои за архив', (tester) async {
    exchange.accepts = false;
    final diary = await start(tester);
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.byType(Checkbox));
    await tap(tester, find.text('Create and share'));
    expect(find.textContaining('No backup yet'), findsOneWidget);
    exchange
      ..accepts = true
      ..failure = Exception('диск');
    await tap(tester, find.text('Create and share'));
    expect(find.textContaining('could not be created'), findsOneWidget);
    expect(find.textContaining('No backup yet'), findsOneWidget);
  });

  testWidgets('Excel и CSV: предупреждение и имена без лични данни', (
    tester,
  ) async {
    final diary = await start(tester);
    await fileFromDad(diary);
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.text('Excel'));
    expect(find.textContaining('The file is not protected.'), findsOneWidget);
    expect(find.text('Dystonia'), findsNWidgets(2));
    await tap(tester, find.text('Create and share'));
    expect(exchange.shared.single.name, 'diary-backup-2026-12-22.xlsx');
    expect(exchange.shared.single.bytes.take(2), [0x50, 0x4b]);
    exchange.shared.clear();

    await tap(tester, find.text('CSV'));
    await tap(tester, find.text('Create and share'));
    expect(
      [for (final file in exchange.shared) file.name],
      [for (var i = 1; i <= 4; i++) 'diary-backup-2026-12-22-$i.csv'],
    );
    final bytes = exchange.shared.first.bytes;
    expect(bytes.take(3), [0xef, 0xbb, 0xbf]);
    final episodes = utf8.decode(bytes);
    expect(episodes, startsWith('"${_en.backupColChild}","Date","Start"'));
    expect(episodes, contains('"Първо","2026-12-20","17:05"'));
    // Таблица не е архив: напомнянето остава.
    expect(find.textContaining('No backup yet'), findsOneWidget);
  });

  testWidgets('датата на последния преглед се пита веднъж', (tester) async {
    final diary = await start(tester);
    await fileFromDad(diary);
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.text('Excel'));
    await tap(tester, find.text('Since the last visit'));
    await tap(tester, find.text('Create and share'));
    expect(find.text('Choose a date.'), findsOneWidget);
    expect(exchange.shared, isEmpty);
    await tap(tester, find.text('Date').last);
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Dystonia'), findsOneWidget, reason: '17.12 отпада');
    await diary.go(MoreRoutes.more);
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.text('Excel'));
    await tap(tester, find.text('Since the last visit'));
    expect(find.text('20 December 2026'), findsOneWidget);
    // Пази се в шифрованата база, не във файла с настройките.
    final values = await diary.database
        .select(diary.database.localValues)
        .get();
    expect(values.single.key, startsWith('backup.periodStart.'));
    expect(
      diary.container
          .read(settingsStoreProvider)
          .get<Object>(values.single.key),
      isNull,
    );
  });

  testWidgets('„Още“ показва детето с най-стария архив', (tester) async {
    final diary = await start(tester, children: ['Първо', 'Второ']);
    final last = diary.container.read(lastBackupProvider.notifier);
    final children = await diary.container
        .read(childrenRepositoryProvider)
        .allWithDeleted();
    String idOf(String name) => children.firstWhere((c) => c.name == name).id;
    await last.remember([idOf('Първо')]);
    await diary.go(MoreRoutes.more);
    expect(find.textContaining('No backup yet for Второ.'), findsOneWidget);
    await last.remember([idOf('Второ')]);
    diary.container.read(settingsStoreProvider).set('backup.lastByChild', {
      idOf('Първо'): testNow.millisecondsSinceEpoch,
      idOf('Второ'): testNow
          .subtract(const Duration(days: 9))
          .millisecondsSinceEpoch,
    });
    diary.container.invalidate(lastBackupProvider);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Last backup for Второ: 9 days ago.'),
      findsOneWidget,
    );
  });

  testWidgets('архив само на едно дете не важи за другото', (tester) async {
    final diary = await start(tester, children: ['Първо', 'Второ']);
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.widgetWithText(ChoicePill, 'Първо'));
    await tap(tester, find.byType(Checkbox));
    await tap(tester, find.text('Create and share'));
    expect(exchange.shared, hasLength(1));
    expect(find.textContaining('No backup yet for Второ.'), findsOneWidget);
  });

  testWidgets('архив за едно дете казва за преместените пристъпи', (
    tester,
  ) async {
    final diary = await start(tester, children: ['Първо', 'Второ']);
    final episodes = diary.container.read(episodesRepositoryProvider);
    final children = await diary.container
        .read(childrenRepositoryProvider)
        .allWithDeleted();
    final ids = <String>[];
    for (final child in children) {
      ids.add(
        await episodes.add(
          EpisodesCompanion(
            childId: Value(child.id),
            startedAt: Value(testNow),
            startedAtOffset: const Value(120),
            startPrecision: const Value(StartPrecision.seen),
            type: const Value(EpisodeType.plegia),
          ),
        ),
      );
    }
    final old = children.indexWhere((child) => child.name == 'Първо');
    await episodes.removeMoved(ids[old], to: ids[1 - old]);
    await diary.push(BackupRoutes.backup);
    final notice = find.textContaining(
      '1 episode was moved to another profile',
    );
    expect(notice, findsNothing, reason: 'за всички деца минават');
    await tap(tester, find.widgetWithText(ChoicePill, 'Първо'));
    expect(notice, findsOneWidget);
    await tap(tester, find.widgetWithText(ChoicePill, 'Второ'));
    expect(notice, findsNothing);
  });

  testWidgets('паролата не се сменя при друг формат и важи отметката', (
    tester,
  ) async {
    final diary = await start(tester);
    await diary.push(BackupRoutes.backup);
    final password = suggested(tester);
    await tap(tester, find.byType(Checkbox));
    for (final format in ['Excel', 'CSV', 'Encrypted backup']) {
      await tap(tester, find.text(format).first);
    }
    // Завъртане и връщане от заден план.
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(suggested(tester), password);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tap(tester, find.text('Create and share'));
    expect(
      await openArchive(exchange.shared.single.bytes, password),
      isA<Map<Object?, Object?>>(),
    );
  });

  testWidgets('нова парола иска нова отметка', (tester) async {
    final diary = await start(tester);
    await diary.push(BackupRoutes.backup);
    final first = suggested(tester);
    await tap(tester, find.byType(Checkbox));
    await tap(tester, find.text('Suggest another'));
    expect(suggested(tester), isNot(first));
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    await tap(tester, find.text('Create and share'));
    expect(exchange.shared, isEmpty);
  });

  testWidgets('частично запазени CSV се казват с брой', (tester) async {
    exchange.savesOnly = 2;
    final diary = await start(tester);
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.text('CSV'));
    await tap(tester, find.text('Save as a file'));
    expect(find.text('2 of 4 files were saved.'), findsOneWidget);
  });

  testWidgets('невалиден запис се назовава и се предлага архив без него', (
    tester,
  ) async {
    final diary = await start(tester);
    await fileFromDad(diary);
    await diary.database.customStatement(
      'UPDATE episodes SET started_at_offset = 5000 '
      'WHERE rowid = (SELECT MIN(rowid) FROM episodes)',
    );
    await diary.push(BackupRoutes.backup);
    final password = suggested(tester);
    await tap(tester, find.byType(Checkbox));
    await tap(tester, find.text('Create and share'));
    expect(exchange.shared, isEmpty);
    expect(find.textContaining('• Episode, '), findsOneWidget);
    await tap(tester, find.text('Create without 1 record'));
    final payload =
        (await openArchive(exchange.shared.single.bytes, password))! as Map;
    expect(
      ((payload['tables'] as Map)['episodes'] as Map)['rows'],
      hasLength(1),
    );
  });

  testWidgets('невалидна снимка се назовава „снимка“, а не „видео“', (
    tester,
  ) async {
    final diary = await start(tester);
    final child = diary.container.read(activeChildProvider).value!.id;
    await diary.container
        .read(attachmentsRepositoryProvider)
        .add(
          AttachmentsCompanion(
            childId: Value(child),
            kind: const Value(AttachmentKind.photo),
            fileName: const Value('чуждо име.jpg'),
            byteSize: const Value(5),
            takenAt: Value(testNow),
            takenAtOffset: const Value(120),
          ),
        );
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.byType(Checkbox).first);
    await tap(tester, find.text('Create and share'));
    expect(find.textContaining('• Photo'), findsOneWidget);
    expect(find.textContaining('• Video'), findsNothing);
  });

  testWidgets('настройките се предлагат, заварените не се сменят сами', (
    tester,
  ) async {
    final dad = Phone('Dad');
    await dad.fill();
    await dad.settings.set('emergency.number', '150');
    await dad.settings.set('reminders.dailyTime', '19:00');
    exchange.incoming = (name: 'x.diary', bytes: await dad.export());
    final diary = await start(tester, children: const []);
    await diary.container
        .read(settingsStoreProvider)
        .set('reminders.dailyTime', '21:00');
    diary.container.invalidate(reminderSettingsProvider);
    await diary.push(BackupRoutes.import);
    await openFile(tester, testPassword);
    await tap(tester, find.text(_en.settingsArchiveOwn));
    final boxes = tester.widgetList<CheckboxListTile>(
      find.byType(CheckboxListTile),
    );
    expect([for (final box in boxes) box.value], [true, false]);
    expect(find.text('Now here: Daily reminder at 21:00'), findsOneWidget);
    await tap(tester, find.text('Import 9 records'));
    expect(diary.container.read(emergencyNumberProvider), '150');
    expect(
      '${diary.container.read(reminderSettingsProvider).dailyTime}',
      '21:00',
    );
  });

  testWidgets('на телефон с деца номерът не се отбелязва сам', (tester) async {
    final diary = await start(tester);
    final service = diary.container.read(backupServiceProvider);
    final dad = Phone('Dad')..undo = MemoryUndoStore();
    await dad.import(await service.create(password: testPassword));
    await dad.settings.set('emergency.number', '150');
    await dad.settings.set('reminders.dailyTime', '19:00');
    exchange.incoming = (name: 'x.diary', bytes: await dad.export());
    await diary.push(BackupRoutes.import);
    await openFile(tester, testPassword);
    final boxes = find.byType(CheckboxListTile);
    expect(
      [for (final box in tester.widgetList<CheckboxListTile>(boxes)) box.value],
      [false, false],
    );
    expect(find.text('Now here: 112'), findsOneWidget);
    expect(find.textContaining('Now here: Daily reminder'), findsOneWidget);
    // Само настройките са различни: бутонът идва с отметката.
    expect(find.text('Save'), findsNothing);
    await tap(tester, boxes.first);
    await tap(tester, find.text('Save'));
    expect(diary.container.read(emergencyNumberProvider), '150');
    expect(
      diary.container
          .read(settingsStoreProvider)
          .get<Object>('reminders.dailyTime'),
      isNull,
    );
  });

  testWidgets('дете, оставено извън архива, не получава дата', (tester) async {
    final diary = await start(tester, children: ['Първо', 'Второ']);
    final ids = [
      for (final child in await diary.container.read(childrenProvider.future))
        child.id,
    ];
    await diary.database.customStatement(
      "UPDATE children SET created_at = -3000000000000 WHERE id = ?",
      [ids.last],
    );
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.byType(Checkbox));
    await tap(tester, find.text('Create and share'));
    await tap(tester, find.textContaining(RegExp(r'^Create without \d')));
    expect(exchange.shared, hasLength(1));
    final dates = diary.container.read(lastBackupProvider);
    expect(dates.keys, [ids.first]);
  });

  testWidgets('внасяне: преглед, въпроси, запис и отмяна', (tester) async {
    final diary = await start(tester);
    exchange.incoming = (name: 'x.diary', bytes: await fileFromDad(diary));
    final episodes = diary.container.read(episodesRepositoryProvider);
    final child = diary.container.read(activeChildProvider).value!.id;
    final before = await readRowsOf(diary);
    await diary.push(BackupRoutes.import);
    await openFile(tester, testPassword);

    expect(find.text('Backup from “татко”, 21 December 2026'), findsOneWidget);
    expect(find.text('Първо, recognised'), findsOneWidget);
    expect(find.text('Is this the same episode?'), findsOneWidget);
    expect(
      find.text('On this phone: 20.12, 17:05, dystonia, 40 min'),
      findsOneWidget,
    );
    expect(find.text('татко: 20.12, 17:10, dystonia, 35 min'), findsOneWidget);
    expect(find.text('Severity: Mild'), findsOneWidget);
    expect(find.text('Severity: Moderate'), findsOneWidget);
    expect(await readRowsOf(diary), before, reason: 'прегледът не записва');

    await tap(tester, find.text('Severity: Mild'));
    final button = find.widgetWithText(OutlinedButton, 'Import 4 records');
    expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
    expect(find.text('First answer the possible duplicate.'), findsOneWidget);
    await tap(tester, find.text('Yes, the same'));
    // Различното начало не е избрано от приложението и без него не се внася.
    expect(find.textContaining('You answered differently'), findsOneWidget);
    final submit = find.ancestor(
      of: find.textContaining(RegExp(r'^Import \d')),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.widget<OutlinedButton>(submit).onPressed, isNull);
    final times = find.textContaining(RegExp(r'Start.*17:05'));
    expect(times, findsOneWidget);
    await tap(tester, times);
    expect(tester.widget<OutlinedButton>(submit).onPressed, isNotNull);
    await tap(tester, find.textContaining(RegExp(r'^Import \d')));
    expect(find.textContaining('imported'), findsOneWidget);
    final merged = await episodes.forChild(child);
    expect(merged, hasLength(2));
    expect(merged.last.severity, Severity.mild);

    await tap(tester, find.text('Undo the import'));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Undo the import'),
      ),
    );
    await tester.pumpAndSettle();
    expect(await readRowsOf(diary), before);
    expect(find.text('The import has been undone.'), findsOneWidget);
  });

  testWidgets('грешна парола и чужд файл се обясняват', (tester) async {
    final diary = await start(tester);
    exchange.incoming = (name: 'x.diary', bytes: await fileFromDad(diary));
    final before = await readRowsOf(diary);
    await diary.push(BackupRoutes.import);
    await openFile(tester, 'грешна парола, но дълга');
    expect(find.textContaining('The password is wrong or'), findsOneWidget);
    await tap(tester, find.text('Choose another file'));
    exchange.incoming = (name: 'снимка.jpg', bytes: utf8.encode('друго'));
    await openFile(tester, testPassword);
    expect(find.textContaining('This is not a backup'), findsOneWidget);
    expect(await readRowsOf(diary), before);
  });

  testWidgets('непознато дете: без отговор не се внася', (tester) async {
    final dad = Phone('Dad');
    await dad.fill();
    exchange.incoming = (name: 'x.diary', bytes: await dad.export());
    final diary = await start(tester);
    await diary.push(BackupRoutes.import);
    await openFile(tester, testPassword);
    await tap(tester, find.text(_en.settingsArchiveOwn));
    final button = find.widgetWithText(OutlinedButton, 'Import 9 records');
    expect(tester.widget<OutlinedButton>(button).onPressed, isNull);
    await tap(tester, find.text(_en.backupChildSame('Първо')));
    await tap(tester, find.textContaining(RegExp('^Import .* records')));
    final children = await diary.container.read(childrenProvider.future);
    expect(children, hasLength(1));
  });

  testWidgets('на нов телефон без деца се пита само чие е', (tester) async {
    final dad = Phone('Dad');
    await dad.fill();
    exchange.incoming = (name: 'x.diary', bytes: await dad.export());
    final diary = await start(tester, children: const []);
    await diary.push(BackupRoutes.import);
    await openFile(tester, testPassword);
    await tap(tester, find.text(_en.settingsArchiveOwn));
    await tap(tester, find.text('Import 9 records'));
    expect(await readRowsOf(diary), await dad.rows());
  });

  testWidgets('изтрито дете: пита се, по подразбиране не се връща', (
    tester,
  ) async {
    final diary = await start(tester);
    final service = diary.container.read(backupServiceProvider);
    final file = await service.create(password: testPassword);
    final children = diary.container.read(childrenRepositoryProvider);
    final id = (await children.allWithDeleted()).single.id;
    await children.deleteForever(id);
    exchange.incoming = (name: 'x.diary', bytes: file);
    await diary.push(BackupRoutes.import);
    await openFile(tester, testPassword);
    expect(find.text(_en.backupErasedHere), findsOneWidget);
    expect(find.textContaining(RegExp('^Import 1')), findsNothing);
    await tap(tester, find.text(_en.backupErasedReturn));
    await tap(tester, find.text('Import 1 record'));
    expect((await children.allWithDeleted()).single.id, id);
    expect(await children.deletedForever(), isEmpty);
  });

  testWidgets(
    'дете, изтрито от другия телефон, остава, ако не се избере друго',
    (tester) async {
      final diary = await start(tester);
      final service = diary.container.read(backupServiceProvider);
      final dad = Phone('Dad')..undo = MemoryUndoStore();
      await dad.import(await service.create(password: testPassword));
      final children = diary.container.read(childrenRepositoryProvider);
      final id = (await children.allWithDeleted()).single.id;
      await dad.children.deleteForever(id);
      await dad.addChild('Второ', Day(2022, 1, 1));
      exchange.incoming = (name: 'x.diary', bytes: await dad.export());
      await diary.push(BackupRoutes.import);
      await openFile(tester, testPassword);
      await tap(tester, find.text(_en.backupChildOther));
      await tap(tester, find.text('Yes, delete for good'));
      await tap(tester, find.text('Import 1 record'));
      expect(find.text('Delete for good?'), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(await children.allWithDeleted(), hasLength(1));
      await tap(tester, find.text(_en.backupErasedStay));
      await tap(tester, find.text('Import 1 record'));
      expect(await children.allWithDeleted(), hasLength(2));
    },
  );

  testWidgets('след изтрито дете не се обещава отмяна', (tester) async {
    final diary = await start(tester);
    final service = diary.container.read(backupServiceProvider);
    final dad = Phone('Dad')..undo = MemoryUndoStore();
    await dad.import(await service.create(password: testPassword));
    final children = diary.container.read(childrenRepositoryProvider);
    final id = (await children.allWithDeleted()).single.id;
    await dad.children.deleteForever(id);
    await dad.addChild('Второ', Day(2022, 1, 1));
    exchange.incoming = (name: 'x.diary', bytes: await dad.export());
    await diary.push(BackupRoutes.import);
    await openFile(tester, testPassword);
    await tap(tester, find.text(_en.backupChildOther));
    await tap(tester, find.text('Yes, delete for good'));
    await tap(tester, find.text('Import 1 record'));
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Yes, delete for good'),
      ),
    );
    await tester.pumpAndSettle();
    // Чистенето след изтриване минава и през истински файлове.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
    // Папките на телефона не отговарят в тест: чака се до срока.
    await tester.pump(cleanupLimit);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Deleting a profile is permanent'),
      findsOneWidget,
    );
    expect(find.text('Undo the import'), findsNothing);
    expect(
      [for (final child in await children.allWithDeleted()) child.name],
      ['Второ'],
    );
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('всички състояния: ${language.code}, ${theme.name}, '
            '${(scale * 100).round()} %, ширина 320', (tester) async {
          final semantics = tester.ensureSemantics();
          final diary = await start(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 640),
            children: ['Първо', 'Второ'],
            // Най-дългата дума от списъка, а не случайна.
            words: [longestWord(language)],
          );
          Future<void> check(String where) async {
            expect(tester.takeException(), isNull, reason: where);
            // Бутон, скрит наполовина от превъртането, не е малък бутон.
            for (final scroll in tester.stateList<ScrollableState>(
              find.byType(Scrollable),
            )) {
              if (scroll.position.axis == Axis.vertical) {
                scroll.position.jumpTo(0);
              }
            }
            await tester.pumpAndSettle();
            expectWholeWords(tester, where);
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
          }

          exchange.incoming = (name: 'x', bytes: await fileFromDad(diary));
          final l10n = backupTexts(language);
          await diary.push(BackupRoutes.backup);
          await check('архив');
          await tap(tester, find.text(l10n.backupPasswordMine));
          await tap(tester, find.text(l10n.backupCreateShare));
          await check('собствена парола с грешки');
          await tap(tester, find.text(l10n.backupFormatXlsx));
          await tap(tester, find.text(l10n.backupPeriodVisit));
          await check('Excel');
          await tap(tester, find.text(l10n.backupFormatCsv));
          await check('CSV');

          await diary.push(BackupRoutes.import);
          await check('внасяне');
          await tap(tester, find.text(l10n.backupImportPick));
          await check('парола');
          await tester.enterText(find.byType(TextField), 'грешна парола тук');
          await tap(tester, find.text(l10n.backupImportOpen));
          await check('грешка');
          await tester.enterText(find.byType(TextField), testPassword);
          await tap(tester, find.text(l10n.backupImportOpen));
          expect(find.text(l10n.backupDuplicateTitle), findsOneWidget);
          await check('преглед');
          await tap(tester, find.text(l10n.backupDuplicateYes));
          expect(find.text(l10n.backupDuplicateFields), findsOneWidget);
          await check('един пристъп с различни отговори');
          await tap(tester, find.text(l10n.backupDuplicateNo));
          await tap(tester, find.textContaining(l10n.backupImportRecords(4)));
          await check('внесено');
          semantics.dispose();
        });
      }
    }
  }
}

String longestWord(AppLanguage language) => parseWords(
  File('assets/backup/words_${language.code}.txt').readAsStringSync(),
).reduce((a, b) => a.length >= b.length ? a : b);
