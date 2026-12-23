// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:ahc_diary/data/backup/archive_format.dart';
import 'package:ahc_diary/data/backup/file_exchange.dart';
import 'package:ahc_diary/data/backup/undo_store.dart';
import 'package:ahc_diary/data/device/device_auth.dart';
import 'package:ahc_diary/data/device/pin_store.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/backup/backup_page.dart';
import 'package:ahc_diary/features/backup/backup_providers.dart';
import 'package:ahc_diary/features/backup/backup_routes.dart';
import 'package:ahc_diary/features/backup/import_page.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:ahc_diary/features/settings/lock_page.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/backup_support.dart';
import '../../data/device/device_fakes.dart';
import '../../support/pump_app.dart';
import 'backup_fakes.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

/// Споделяне, което чака, докато тестът не го пусне.
class _SlowExchange extends FakeExchange {
  final gate = Completer<void>();

  @override
  Future<bool> share(List<OutgoingFile> files, {Rect? origin}) async {
    await gate.future;
    return super.share(files, origin: origin);
  }
}

class _SlowUndo extends MemoryUndoStore {
  final gate = Completer<void>();

  @override
  Future<void> prepare(ImportUndo undo) async {
    await gate.future;
    return super.prepare(undo);
  }
}

/// Чистенето на избрания файл пада след внесените записи.
class _BrokenCleaning extends FakeExchange {
  bool broken = false;

  @override
  Future<void> clearPicked() async {
    if (broken) throw Exception('диск');
    return super.clearPicked();
  }
}

class _BrokenDeletion implements ChildDeletion {
  @override
  Future<void> delete(
    String childId, {
    Iterable<String> unlinked = const [],
  }) async => throw Exception('диск');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Какво става около записа: „Назад“, заключване и грешка след него.
void main() {
  setUpAll(loadAppFonts);
  setUp(rootBundle.clear);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Докосва и рисува само няколко кадъра: лентата за напредък не свършва.
  Future<void> tapAndLeaveWorking(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> openFile(WidgetTester tester) async {
    await tap(tester, find.text('Choose a file'));
    await tester.enterText(find.byType(TextField), testPassword);
    await tap(tester, find.text('Open'));
  }

  testWidgets('„Назад“ не прекъсва създаването на архив', (tester) async {
    final exchange = _SlowExchange();
    final diary = await pumpDiary(
      tester,
      children: ['Първо'],
      overrides: backupOverrides(exchange),
    );
    await diary.push(BackupRoutes.backup);
    await tap(tester, find.byType(Checkbox));
    await tapAndLeaveWorking(tester, find.text('Create and share'));
    await back(tester);
    expect(find.byType(BackupPage), findsOneWidget);
    exchange.gate.complete();
    await tester.pumpAndSettle();
    expect(exchange.shared, hasLength(1));
    // След края „Назад“ пак работи.
    await back(tester);
    await tester.pumpAndSettle();
    expect(find.byType(BackupPage), findsNothing);
  });

  testWidgets('„Назад“ не прекъсва внасянето', (tester) async {
    final undo = _SlowUndo();
    final dad = Phone('Dad');
    await dad.fill();
    final exchange = FakeExchange()
      ..incoming = (name: 'x.diary', bytes: await dad.export());
    final diary = await pumpDiary(
      tester,
      overrides: [...backupOverrides(exchange, undo: undo)],
    );
    await diary.push(BackupRoutes.import);
    await openFile(tester);
    await tap(tester, find.text(_en.settingsArchiveOwn));
    await tapAndLeaveWorking(tester, find.text('Import 9 records'));
    await back(tester);
    expect(find.byType(ImportPage), findsOneWidget);
    undo.gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('9 records imported'), findsOneWidget);
  });

  testWidgets('заключване с PIN не сменя паролата и отметката', (tester) async {
    var now = testNow;
    final pins = PinStore(MemorySecret(), const QuickHasher(), () => now);
    await pins.save('123456');
    final exchange = FakeExchange();
    final diary = await pumpDiary(
      tester,
      children: ['Първо'],
      clock: () => now,
      overrides: [
        ...backupOverrides(exchange),
        deviceAuthProvider.overrideWithValue(FakeDeviceAuth(available: false)),
        pinStoreProvider.overrideWithValue(pins),
      ],
    );
    Future<void> unlock() async {
      expect(find.byType(LockPage), findsOneWidget);
      for (final digit in '123456'.split('')) {
        await tester.tap(find.text(digit).last);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.byType(LockPage), findsNothing);
    }

    await unlock();
    await diary.push(BackupRoutes.backup);
    final password = tester
        .widget<PassphraseText>(find.byType(PassphraseText))
        .password;
    await tap(tester, find.byType(Checkbox));
    [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pump();
    now = now.add(const Duration(minutes: 10));
    [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);
    await tester.pumpAndSettle();
    await unlock();
    expect(
      tester.widget<PassphraseText>(find.byType(PassphraseText)).password,
      password,
    );
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tap(tester, find.text('Create and share'));
    expect(
      await openArchive(exchange.shared.single.bytes, password),
      isA<Map<Object?, Object?>>(),
    );
  });

  testWidgets('грешка при видеата след записа: записите са внесени', (
    tester,
  ) async {
    final dad = Phone('Dad');
    await dad.fill();
    final exchange = _BrokenCleaning()
      ..incoming = (name: 'x.diary', bytes: await dad.export());
    final diary = await pumpDiary(tester, overrides: backupOverrides(exchange));
    await diary.push(BackupRoutes.import);
    await openFile(tester);
    await tap(tester, find.text(_en.settingsArchiveOwn));
    exchange.broken = true;
    await tap(tester, find.text('Import 9 records'));
    exchange.broken = false;
    expect(
      find.textContaining('The records were imported, but the videos'),
      findsOneWidget,
    );
    expect(find.text('9 records imported'), findsOneWidget);
    expect((await readRowsOf(diary))['children'], hasLength(1));
  });

  testWidgets('грешка при изтриването след записа: записите са внесени', (
    tester,
  ) async {
    final exchange = FakeExchange();
    final diary = await pumpDiary(
      tester,
      children: ['Първо'],
      overrides: [
        ...backupOverrides(exchange),
        childDeletionProvider.overrideWithValue(_BrokenDeletion()),
      ],
    );
    final service = diary.container.read(backupServiceProvider);
    final dad = Phone('Dad')..undo = MemoryUndoStore();
    await dad.import(await service.create(password: testPassword));
    final children = diary.container.read(childrenRepositoryProvider);
    await dad.children.deleteForever(
      (await children.allWithDeleted()).single.id,
    );
    await dad.addChild('Второ', Day(2022, 1, 1));
    exchange.incoming = (name: 'x.diary', bytes: await dad.export());
    await diary.push(BackupRoutes.import);
    await openFile(tester);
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
    expect(
      find.textContaining('but the profile could not be deleted'),
      findsOneWidget,
    );
    expect(await children.allWithDeleted(), hasLength(2));
    // Нищо не е изтрито завинаги, затова отмяната остава.
    expect(find.text('Undo the import'), findsOneWidget);
  });
}
