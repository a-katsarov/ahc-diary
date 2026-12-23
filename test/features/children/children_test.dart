// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/children/first_run_page.dart';
import 'package:ahc_diary/features/video/video_cleanup.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:ahc_diary/data/backup/file_exchange.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../support/pump_app.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:ahc_diary/domain/time.dart';

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  setUpAll(loadAppFonts);

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  group('първо стартиране', () {
    testWidgets('език, дете или архив, без долно меню', (tester) async {
      await pumpDiary(tester);
      expect(find.text('Welcome'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text(_en.childAdd), findsOneWidget);
      await tapText(tester, 'Български');
      expect(find.text('Добре дошли'), findsOneWidget);
      expect(find.text('Имам архив от друг телефон'), findsOneWidget);
    });

    testWidgets('внасянето се отваря и без нито едно дете', (tester) async {
      await pumpDiary(tester);
      await tapText(tester, 'I have a backup from another phone');
      expect(tester.takeException(), isNull);
      expect(find.text('Import a file'), findsOneWidget);
      expect(find.text(_en.todayNoChildTitle), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(FirstRunPage), findsOneWidget);
    });

    testWidgets('събира се при 200 % на тесен телефон', (tester) async {
      for (final language in AppLanguage.values) {
        await pumpDiary(
          tester,
          language: language,
          textScale: 2,
          size: const Size(320, 640),
        );
        expect(tester.takeException(), isNull);
        expectWholeWords(tester, 'първо стартиране ${language.code}');
      }
    });
  });

  group('избор на дете в „Днес“', () {
    testWidgets('при едно дете го няма', (tester) async {
      await pumpDiary(tester, children: ['Едно']);
      expect(find.byType(ChildSwitcher), findsOneWidget);
      expect(find.byType(ChildAvatar), findsNothing);
    });

    testWidgets('при две се вижда и работи', (tester) async {
      final diary = await pumpDiary(tester, children: ['Едно', 'Две']);
      expect(find.byType(ChildAvatar), findsNWidgets(2));
      await tapText(tester, 'Две');
      expect(diary.container.read(activeChildProvider).value?.name, 'Две');
    });
  });

  testWidgets('„Деца“ е първият ред в „Още“', (tester) async {
    await pumpDiary(tester, children: ['Едно']);
    await tapText(tester, 'More');
    final first = tester.widgetList<AppListRow>(find.byType(AppListRow)).first;
    expect(first.title, _en.moreChildren);
    await tapText(tester, _en.moreChildren);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text(_en.childAdd), findsOneWidget);
  });

  testWidgets('генетичният вариант се пази и се изчиства', (tester) async {
    final diary = await pumpDiary(tester, children: ['Едно']);
    Future<String?> variant() async =>
        (await diary.container.read(childrenProvider.future)).single.variant;
    final id = (await diary.container.read(childrenProvider.future)).single.id;
    for (final (typed, saved) in [(' вариант ', 'вариант'), ('  ', null)]) {
      await diary.push(ChildrenRoutes.edit(id));
      await tester.enterText(find.byType(TextField).last, typed);
      await tapText(tester, 'Save');
      expect(await variant(), saved);
    }
  });

  testWidgets('добавяне: съобщение, „Днес“ и „Отмени“', (tester) async {
    final diary = await pumpDiary(tester, children: ['Едно']);
    Future<List<String>> names() async => [
      for (final child in await diary.container.read(childrenProvider.future))
        child.name,
    ];
    await tapText(tester, 'More');
    await tapText(tester, _en.moreChildren);
    await tapText(tester, _en.childAdd);
    await tester.enterText(find.byType(TextField).first, 'Две');
    await enterBirthDate(tester, Day(2020, 5, 4));
    await tapText(tester, 'Save');
    expect(find.text(_en.childAdded), findsOneWidget);
    expect(find.text('Episode now'), findsOneWidget, reason: 'отваря „Днес“');
    expect(diary.container.read(activeChildProvider).value?.name, 'Две');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await names(), ['Едно']);
    expect(diary.container.read(activeChildProvider).value?.name, 'Едно');
  });

  testWidgets('промяна: „Запазено.“ и „Отмени“ връща старото', (tester) async {
    final diary = await pumpDiary(tester, children: ['Едно']);
    Future<Child> child() async =>
        (await diary.container.read(childrenProvider.future)).single;
    await diary.push(ChildrenRoutes.edit((await child()).id));
    expect(find.text('e.g. ATP1A3, D801N'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Друго');
    await tapText(tester, 'Save');
    expect(find.text('Saved.'), findsOneWidget);
    expect((await child()).name, 'Друго');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await child()).name, 'Едно');
  });

  group('изтриване', () {
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('child_delete'));
    tearDown(() => folder.deleteSync(recursive: true));

    Future<(TestDiary, List<String>)> open(
      WidgetTester tester,
      List<String> names, {
      bool running = false,
      List<Override> overrides = const [],
    }) async {
      final diary = await pumpDiary(
        tester,
        children: names,
        dataDirectory: folder,
        overrides: overrides,
      );
      final all = await diary.container.read(childrenProvider.future);
      final ids = [for (final child in all) child.id];
      if (running) {
        await diary.container
            .read(episodesRepositoryProvider)
            .add(
              EpisodesCompanion(
                childId: Value(ids.first),
                startedAt: Value(testNow),
                startedAtOffset: const Value(120),
                startPrecision: const Value(StartPrecision.seen),
                type: const Value(EpisodeType.unknown),
              ),
            );
      }
      await diary.container
          .read(settingsProvider.notifier)
          .setActiveChild(ids.first);
      await tester.pumpAndSettle();
      await tapText(tester, 'More');
      await tapText(tester, _en.moreChildren);
      await tapText(tester, names.first);
      await tapText(tester, _en.childDelete);
      return (diary, ids);
    }

    /// Триенето работи с истински файлове, затова се редуват истинско и
    /// тестово време.
    Future<void> deleteForever(WidgetTester tester) async {
      await tapText(tester, 'Delete permanently');
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('предупреждава, предлага архив и може да се откаже', (
      tester,
    ) async {
      final (diary, _) = await open(tester, ['Едно', 'Две']);
      expect(find.textContaining('This cannot be undone.'), findsOneWidget);
      expect(find.textContaining('episode is running'), findsNothing);
      await tapText(tester, 'Make a backup');
      expect(find.text('Backup and export'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Cancel');
      expect(find.text('Delete permanently'), findsNothing);
      expect(await diary.container.read(childrenProvider.future), hasLength(2));
    });

    testWidgets('при две деца връща към списъка и избира другото', (
      tester,
    ) async {
      final (diary, ids) = await open(tester, ['Едно', 'Две'], running: true);
      expect(find.textContaining('episode is running'), findsOneWidget);
      // Копието за отмяна пази записи и трябва да изчезне с детето.
      final undo = File(p.join(folder.path, UndoStore.fileName))
        ..writeAsStringSync('x');
      await deleteForever(tester);
      expect(undo.existsSync(), isFalse);
      expect(find.text('Едно'), findsNothing);
      expect(find.text('Две'), findsOneWidget);
      expect(diary.container.read(settingsProvider).activeChildId, ids.last);
      final episodes = diary.container.read(episodesRepositoryProvider);
      expect(await episodes.allWithDeleted(), isEmpty);
    });

    testWidgets('провал в чистенето не казва, че детето не е изтрито', (
      tester,
    ) async {
      final cleaned = <String>[];
      final (diary, ids) = await open(
        tester,
        ['Едно', 'Две'],
        overrides: [
          undoStoreProvider.overrideWithValue(_BrokenUndo()),
          childDeletedHooksProvider.overrideWithValue({
            'a': (_) => throw StateError('веднага'),
            'b': (_) async => throw const FileSystemException('после'),
            'c': (_) => Completer<void>().future,
            'd': (traces) async => cleaned.add(traces.childId),
          }),
        ],
      );
      await deleteForever(tester);
      // Едното чистене не отговаря: чака се само до срока.
      await tester.pump(cleanupLimit);
      await tester.pumpAndSettle();
      expect(cleaned, [ids.first]);
      expect(find.text(_en.childDeleted), findsOneWidget);
      expect(find.text(_en.childDeleteError), findsNothing);
      expect(diary.container.read(settingsProvider).activeChildId, ids.last);
    });

    testWidgets('счупен provider на едно чистене не спира другите', (
      tester,
    ) async {
      final files = _RecordingExchange();
      await open(
        tester,
        ['Едно', 'Две'],
        overrides: [
          fileExchangeProvider.overrideWithValue(files),
          videoCleanupProvider.overrideWith((ref) => throw StateError('няма')),
        ],
      );
      await deleteForever(tester);
      expect(files.cleaned, 1);
      expect(find.text(_en.childDeleted), findsOneWidget);
    });

    testWidgets('изчистват се и споделените файлове, и копието за отмяна', (
      tester,
    ) async {
      final files = _RecordingExchange();
      await open(
        tester,
        ['Едно', 'Две'],
        overrides: [fileExchangeProvider.overrideWithValue(files)],
      );
      File(p.join(folder.path, UndoStore.fileName)).writeAsStringSync('x');
      await deleteForever(tester);
      expect(files.cleaned, 1);
      expect(
        File(p.join(folder.path, UndoStore.fileName)).existsSync(),
        isFalse,
      );
    });

    testWidgets('последното дете връща към първото стартиране', (tester) async {
      final (diary, _) = await open(tester, ['Едно']);
      await deleteForever(tester);
      expect(find.byType(FirstRunPage), findsOneWidget);
      expect(diary.container.read(settingsProvider).activeChildId, isNull);
      await diary.push(BackupRoutes.import);
      expect(tester.takeException(), isNull);
    });
  });
}

class _BrokenUndo implements UndoStore {
  @override
  Future<void> clear() => throw const FileSystemException('зает файл');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RecordingExchange implements FileExchange {
  int cleaned = 0;

  @override
  Future<void> clean() async => cleaned++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
