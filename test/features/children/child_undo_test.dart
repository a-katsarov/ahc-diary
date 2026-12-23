// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/setup/setup_state.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:ahc_diary/domain/time.dart';

final _en = lookupAppLocalizations(const Locale('en'));

/// „Отмени“ след „Детето е добавено“.
void main() {
  setUpAll(loadAppFonts);

  Future<(TestDiary, String)> addChild(
    WidgetTester tester, {
    List<String> children = const ['Едно', 'Две'],
    List<Override> overrides = const [],
  }) async {
    final diary = await pumpDiary(
      tester,
      children: children,
      overrides: overrides,
    );
    Future<void> tapText(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await diary.push(ChildrenRoutes.add);
    await tester.enterText(find.byType(TextField).first, 'Ново');
    await enterBirthDate(tester, Day(2020, 5, 4));
    await tapText('Save');
    expect(find.text(_en.childAdded), findsOneWidget);
    final all = await diary.container.read(childrenProvider.future);
    return (diary, all.singleWhere((child) => child.name == 'Ново').id);
  }

  EpisodesCompanion episodeOf(String childId) => EpisodesCompanion(
    childId: Value(childId),
    startedAt: Value(testNow),
    startedAtOffset: const Value(120),
    startPrecision: const Value(StartPrecision.seen),
    type: const Value(EpisodeType.unknown),
  );

  Future<List<String>> names(TestDiary diary) async => [
    for (final child
        in await diary.container
            .read(childrenRepositoryProvider)
            .allWithDeleted())
      child.name,
  ];

  testWidgets('без записи детето изчезва напълно, без белег', (tester) async {
    final (diary, id) = await addChild(tester);
    // Отвореният от екрана му следващ ход още не е запис.
    await diary.container.read(setupProvider.notifier).start(id, whole: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await names(diary), ['Едно', 'Две']);
    final repository = diary.container.read(childrenRepositoryProvider);
    expect(await repository.deletedForever(), isEmpty);
    expect(
      await diary.database.select(diary.database.recordChanges).get(),
      isEmpty,
    );
    expect(find.byType(SnackBar), findsNothing);
    expect(diary.container.read(setupProvider), isEmpty);
    expect(
      diary.container.read(settingsStoreProvider).get<Object>('setup.children'),
      isNull,
    );
  });

  for (final (what, values) in [
    (
      'телефон',
      const ChildrenCompanion(
        contactList: Value([EmergencyContact(name: 'Близък', phone: '000')]),
      ),
    ),
    ('подробности', const ChildrenCompanion(enabledDetails: Value(['pain']))),
  ]) {
    testWidgets('въведено в профила спира отмяната: $what', (tester) async {
      final (diary, id) = await addChild(tester);
      await diary.container.read(childrenRepositoryProvider).patch(id, values);
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(
        await diary.container.read(childDeletionProvider).discardNew(id),
        isFalse,
      );
      expect(await names(diary), contains('Ново'));
    });
  }

  testWidgets('междувременно избрано дете остава избрано', (tester) async {
    final (diary, _) = await addChild(tester);
    final all = await diary.container.read(childrenProvider.future);
    final second = all.singleWhere((child) => child.name == 'Две').id;
    await diary.container
        .read(settingsProvider.notifier)
        .setActiveChild(second);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await names(diary), ['Едно', 'Две']);
    expect(diary.container.read(settingsProvider).activeChildId, second);
  });

  testWidgets('първият запис маха съобщението', (tester) async {
    final (diary, id) = await addChild(tester);
    await diary.container.read(episodesRepositoryProvider).add(episodeOf(id));
    await tester.pumpAndSettle();
    expect(find.text(_en.childAdded), findsNothing);
    expect(find.text('Undo'), findsNothing);
    expect(await names(diary), contains('Ново'));
  });

  testWidgets('записан пристъп: „Отмени“ отказва и всичко остава', (
    tester,
  ) async {
    final (diary, id) = await addChild(tester);
    // Записът идва отвън (известие, заключен екран): екранът не го научава.
    final episodes = diary.container.read(episodesRepositoryProvider);
    final all = await diary.container.read(childrenProvider.future);
    final other = await episodes.add(episodeOf(all.first.id));
    for (final (sql, values) in [
      (
        'CREATE TEMP TABLE outside AS SELECT * FROM episodes WHERE id = ?',
        [other],
      ),
      ("UPDATE outside SET id = 'outside', child_id = ?", [id]),
      ('INSERT INTO episodes SELECT * FROM outside', <Object?>[]),
    ]) {
      await diary.database.customStatement(sql, values);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('already has records'), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
    expect(await names(diary), contains('Ново'));
    expect((await episodes.byId('outside'))?.childId, id);
    expect(diary.container.read(settingsProvider).activeChildId, id);
  });

  testWidgets('запис, изтрит с отметка, също спира отмяната', (tester) async {
    final (diary, id) = await addChild(tester);
    final episodes = diary.container.read(episodesRepositoryProvider);
    await episodes.remove(await episodes.add(episodeOf(id)));
    expect(
      await diary.container.read(childDeletionProvider).discardNew(id),
      isFalse,
    );
    expect(await names(diary), contains('Ново'));
    await tester.pumpAndSettle();
  });

  group('настройките не се записват', () {
    final broken = [settingsProvider.overrideWith(_BrokenSettings.new)];

    testWidgets('добавеното дете не се обявява за незаписано', (tester) async {
      final (diary, _) = await addChild(tester, overrides: broken);
      expect(await names(diary), ['Едно', 'Две', 'Ново']);
      expect(find.text('Episode now'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await names(diary), ['Едно', 'Две']);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('окончателното изтриване не хвърля', (tester) async {
      final cleaned = <String>[];
      final (diary, id) = await addChild(
        tester,
        overrides: [
          ...broken,
          childDeletedHooksProvider.overrideWithValue({
            'a': (traces) async => cleaned.add(traces.childId),
          }),
        ],
      );
      var done = false;
      diary.container
          .read(childDeletionProvider)
          .delete(id)
          .then((_) => done = true)
          .ignore();
      for (var i = 0; i < 20 && !done; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(done, isTrue);
      await tester.pumpAndSettle();
      expect(cleaned, [id]);
      expect(await names(diary), ['Едно', 'Две']);
    });
  });
}

class _BrokenSettings extends SettingsNotifier {
  @override
  Future<void> setActiveChild(String? childId) async {
    await super.setActiveChild(childId);
    throw StateError('пълен диск');
  }
}
