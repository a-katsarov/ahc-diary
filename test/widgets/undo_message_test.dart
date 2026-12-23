// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';
import 'widgets_test.dart' show pumpWidgetInApp;

void main() {
  setUpAll(loadAppFonts);

  Future<void> show(
    WidgetTester tester,
    FutureOr<void> Function() onUndo,
  ) async {
    await pumpWidgetInApp(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showMessage(context, 'Изтрито', onUndo: onUndo),
            child: const Text('Изтрий'),
          ),
        ),
      ),
      language: 'bg',
    );
    await tester.tap(find.text('Изтрий'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Отмени'));
    await tester.pumpAndSettle();
  }

  testWidgets('отказваща база: „Отмени“ казва, че не е станало', (
    tester,
  ) async {
    final database = memoryDatabase();
    addTearDown(database.close);
    final children = ChildrenRepository(
      database,
      RecordStamp(deviceId: 'device', clock: () => testNow),
    );
    final id = await children.add(
      ChildrenCompanion(
        name: const Value('Пример'),
        birthDate: Value(Day(2019, 5, 4)),
        avatarColor: const Value(0),
      ),
    );
    await children.remove(id);
    await database.customStatement(
      'CREATE TRIGGER refuse BEFORE UPDATE ON children '
      "BEGIN SELECT RAISE(ABORT, 'refused'); END",
    );
    await show(tester, () => children.restore(id));
    expect(find.text('Записът не стана. Опитайте пак.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // „Отмени“ остава и след пречката свършва работа.
    await tester.pump(const Duration(seconds: 10));
    await database.customStatement('DROP TRIGGER refuse');
    await tester.tap(find.text('Отмени'));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect((await children.byId(id))?.name, 'Пример');
  });

  testWidgets('успешното „Отмени“ не казва нищо', (tester) async {
    var undone = false;
    await show(tester, () async => undone = true);
    expect(undone, isTrue);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('и отмяна без Future се хваща', (tester) async {
    await show(tester, () => throw StateError(''));
    expect(find.text('Записът не стана. Опитайте пак.'), findsOneWidget);
  });

  testWidgets('всяко съобщение се затваря с бутона, без отмяна', (
    tester,
  ) async {
    for (final language in ['bg', 'en']) {
      for (final withUndo in [true, false]) {
        var undone = false;
        await pumpWidgetInApp(
          tester,
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showMessage(
                  context,
                  'Дълъг текст, който на тесен екран минава на няколко реда',
                  onUndo: withUndo ? () => undone = true : null,
                ),
                child: const Text('Покажи'),
              ),
            ),
          ),
          language: language,
        );
        await tester.tap(find.text('Покажи'));
        await tester.pumpAndSettle();
        final close = find.descendant(
          of: find.byType(SnackBar),
          matching: find.byType(IconButton),
        );
        expect(close, findsOneWidget);
        expect(tester.getSize(close).shortestSide, greaterThanOrEqualTo(48));
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing);
        expect(undone, isFalse);
      }
    }
  });

  for (final (withUndo, reader, seconds) in [
    (true, false, 15),
    (false, false, 6),
    (true, true, null),
  ]) {
    testWidgets(
      'изчезва само: „Отмени“ $withUndo, екранен четец $reader, $seconds сек.',
      (tester) async {
        var undone = false;
        await pumpWidgetInApp(
          tester,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(accessibleNavigation: reader),
              child: ScaffoldMessenger(
                child: Scaffold(
                  body: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => showMessage(
                        context,
                        'Изтрито',
                        onUndo: withUndo ? () => undone = true : null,
                      ),
                      child: const Text('Изтрий'),
                    ),
                  ),
                ),
              ),
            ),
          ),
          language: 'bg',
        );
        await tester.tap(find.text('Изтрий'));
        await tester.pumpAndSettle();
        await tester.pump(Duration(seconds: (seconds ?? 121) - 1));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsOneWidget);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(
          find.byType(SnackBar),
          seconds == null ? findsOneWidget : findsNothing,
        );
        expect(undone, isFalse);
      },
    );
  }
}
