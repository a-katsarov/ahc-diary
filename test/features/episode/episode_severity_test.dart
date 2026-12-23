// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/features/episode/aid_panel.dart';
import 'package:ahc_diary/features/episode/episode_fields.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'support.dart';

/// Степента на пристъпа, докато тече.
void main() {
  setUpAll(loadAppFonts);
  late TestClock clock;
  setUp(() => clock = TestClock());

  Future<(TestDiary, String)> live(
    WidgetTester tester, {
    EpisodeType type = EpisodeType.dystonia,
  }) async {
    final diary = await pumpDiary(
      tester,
      children: ['Пример'],
      clock: clock.call,
    );
    final id = await diary.addEpisode(
      ('2026-12-22', '14:00'),
      null,
      type: type,
    );
    await diary.push(EpisodeRoutes.liveOf(id));
    return (diary, id);
  }

  Finder grade(String text) => find.descendant(
    of: find.byType(SeverityNow),
    matching: find.descendant(
      of: find.byType(SegmentedChoice<Severity>),
      matching: find.text(text),
    ),
  );
  Future<List<String?>> course(TestDiary diary) async => [
    for (final event in await diary.events())
      if (event.type == EpisodeEventType.severity) event.value,
  ];
  Future<Severity?> saved(TestDiary diary) async =>
      (await diary.onlyEpisode()).severity;
  Severity? shown(WidgetTester tester) => tester
      .widget<SegmentedChoice<Severity>>(find.byType(SegmentedChoice<Severity>))
      .selected;

  testWidgets('всяка промяна е с час, остава най-тежкото', (tester) async {
    final (diary, _) = await live(tester);
    expect(await saved(diary), isNull);
    for (final text in ['Mild', 'Severe', 'Moderate']) {
      clock.forward(const Duration(minutes: 5));
      await diary.tap(grade(text));
    }
    expect(await course(diary), ['mild', 'severe', 'moderate']);
    expect((await diary.events()).last.happenedAt, clock.now);
    expect(await saved(diary), Severity.severe);
    expect(shown(tester), Severity.moderate);
    // Тежест и болка са отделни, а лекарство не се отваря.
    expect((await diary.onlyEpisode()).pain, isNull);
    expect(find.byType(AidPanel), findsNothing);
    expect(find.textContaining('can do some usual things'), findsOneWidget);
  });

  testWidgets('избраното пак се маха, а „Отмени“ го връща', (tester) async {
    final (diary, _) = await live(tester);
    await diary.tap(grade('Mild'));
    clock.forward(const Duration(minutes: 5));
    await diary.tap(grade('Severe'));
    await diary.tap(grade('Severe'));
    expect(await course(diary), ['mild']);
    expect((await saved(diary), shown(tester)), (Severity.mild, Severity.mild));
    await diary.tapText('Undo');
    expect(await course(diary), ['mild', 'severe']);
    expect(await saved(diary), Severity.severe);
    await diary.tap(grade('Severe'));
    await diary.tap(grade('Mild'));
    expect(await course(diary), isEmpty);
    expect((await saved(diary), shown(tester)), (null, null));
  });

  testWidgets('грешно докосване, поправено веднага, не остава', (tester) async {
    final (diary, _) = await live(tester);
    await diary.tap(grade('Severe'));
    clock.forward(const Duration(seconds: 5));
    await diary.tap(grade('Mild'));
    expect(await course(diary), ['mild']);
    expect(await saved(diary), Severity.mild);
    clock.forward(const Duration(minutes: 5));
    await diary.tap(grade('Severe'));
    clock.forward(const Duration(seconds: 5));
    await diary.tap(grade('Mild'));
    expect(await course(diary), ['mild']);
    expect(await saved(diary), Severity.mild);
  });

  testWidgets('поправката след края не се презаписва', (tester) async {
    final (diary, id) = await live(tester);
    await diary.tap(grade('Moderate'));
    clock.forward(const Duration(minutes: 5));
    await diary.actions.setEnd(id, at('2026-12-22', '14:20'));
    await diary.go(EpisodeRoutes.details(id));
    expect(await saved(diary), Severity.moderate);
    await diary.tap(find.widgetWithText(ChoiceTile, 'Mild'));
    expect(await saved(diary), Severity.mild);
    // Ходът остава, какъвто е бил; махането на ред не пипа поправката.
    expect(await course(diary), ['moderate']);
    final event = (await diary.events()).last;
    final undo = await diary.actions.removeEvent(event);
    expect(await saved(diary), Severity.mild);
    await undo();
    expect(await saved(diary), Severity.mild);
    // Продължен пристъп: вдига я само по-тежко ново отбелязване.
    await diary.actions.reopen(id);
    await diary.actions.chooseSeverity(id, Severity.mild);
    expect(await saved(diary), Severity.mild);
    clock.forward(const Duration(minutes: 5));
    await diary.actions.chooseSeverity(id, Severity.severe);
    expect(await saved(diary), Severity.severe);
  });

  testWidgets('при очи не се пита, но записаното остава видимо', (
    tester,
  ) async {
    final (diary, id) = await live(tester, type: EpisodeType.eyes);
    expect(find.byType(SeverityNow), findsNothing);
    await diary.tapText('Dystonia');
    await diary.tap(grade('Mild'));
    await diary.tapText('Eyes');
    expect(find.byType(SeverityNow), findsOneWidget);
    await diary.tap(grade('Mild'));
    expect(find.byType(SeverityNow), findsNothing);
    // Изборът се скрива, но „Отмени“ остава.
    await diary.tapText('Undo');
    expect(find.byType(SeverityNow), findsOneWidget);
    expect(await saved(diary), Severity.mild);
    await diary.tap(grade('Mild'));
    await diary.actions.setEnd(id, at('2026-12-22', '14:20'));
    await diary.go(EpisodeRoutes.questions(id));
    expect(find.byType(SeverityTiles), findsNothing);
    await diary.tapText('Correct the time, type or place');
    expect(find.byType(SeverityTiles), findsOneWidget);
  });

  testWidgets('от подробностите на текущ пристъп влиза в хода', (tester) async {
    final (diary, id) = await live(tester);
    await diary.push(EpisodeRoutes.details(id));
    await diary.tap(find.widgetWithText(ChoiceTile, "Can't tell"));
    expect(await course(diary), ['cannotTell']);
    expect(await saved(diary), Severity.cannotTell);
    expect(find.text("Severity: can't tell"), findsOneWidget);
    clock.forward(const Duration(minutes: 5));
    await diary.tap(find.widgetWithText(ChoiceTile, 'Mild'));
    expect(await saved(diary), Severity.mild);
  });

  /// Свършва пристъпа, поправя степента с [manual] и отваря подробностите му.
  Future<void> correct(TestDiary diary, String id, String manual) async {
    clock.forward(const Duration(minutes: 5));
    await diary.actions.setEnd(id, at('2026-12-22', '14:20'));
    await diary.go(EpisodeRoutes.details(id));
    clock.forward(const Duration(minutes: 1));
    await diary.tap(find.widgetWithText(ChoiceTile, manual));
    clock.forward(const Duration(minutes: 1));
  }

  for (final (marks, manual, corrected) in [
    (['Mild', 'Severe'], 'Mild', Severity.mild),
    (['Severe'], 'Severe', null),
  ]) {
    testWidgets('„Отмени“ в хода пази поправката: $corrected', (tester) async {
      final (diary, id) = await live(tester);
      for (final mark in marks) {
        clock.forward(const Duration(minutes: 2));
        await diary.tap(grade(mark));
      }
      await correct(diary, id, manual);
      expect(await saved(diary), corrected);
      await diary.tap(find.byTooltip('Remove: Severe'));
      expect(await saved(diary), corrected);
      clock.forward(const Duration(seconds: 5));
      await diary.tapText('Undo');
      expect(await saved(diary), corrected);
      expect((await course(diary)).last, 'severe');
    });
  }

  for (final fix in ['Mild', 'Severe']) {
    testWidgets('продължен пристъп: ръчното е долна граница, $fix', (
      tester,
    ) async {
      final (diary, id) = await live(tester);
      await diary.tap(grade('Mild'));
      await correct(diary, id, 'Moderate');
      await diary.actions.reopen(id);
      await diary.go(EpisodeRoutes.liveOf(id));
      clock.forward(const Duration(minutes: 1));
      await diary.tap(grade('Severe'));
      expect(await saved(diary), Severity.severe);
      clock.forward(const Duration(seconds: 5));
      await diary.tap(grade(fix));
      expect(await saved(diary), Severity.moderate);
      expect(await course(diary), ['mild']);
      // И по-късно: по-лекото не я сваля, по-тежкото я вдига.
      clock.forward(const Duration(minutes: 5));
      await diary.tap(grade('Severe'));
      clock.forward(const Duration(minutes: 5));
      await diary.tap(grade('Moderate'));
      final severe = (await diary.events()).firstWhere(
        (e) => e.value == 'severe',
      );
      clock.forward(const Duration(minutes: 1));
      await diary.actions.removeEvent(severe);
      expect(await saved(diary), Severity.moderate);
    });
  }

  testWidgets('махнатата от подробностите се връща с „Отмени“', (tester) async {
    final (diary, id) = await live(tester);
    await diary.tap(grade('Severe'));
    clock.forward(const Duration(minutes: 1));
    await diary.push(EpisodeRoutes.details(id));
    await diary.tap(find.widgetWithText(ChoiceTile, 'Severe'));
    expect(await saved(diary), isNull);
    clock.forward(const Duration(seconds: 5));
    await diary.tapText('Undo');
    expect(await saved(diary), Severity.severe);
    expect(await course(diary), ['severe']);
  });

  testWidgets('степен без ред в хода също се връща', (tester) async {
    final (diary, id) = await live(tester);
    await correct(diary, id, 'Moderate');
    await diary.actions.reopen(id);
    await diary.go(EpisodeRoutes.liveOf(id));
    clock.forward(const Duration(minutes: 1));
    await diary.tap(grade('Moderate'));
    expect(await saved(diary), isNull);
    clock.forward(const Duration(seconds: 5));
    await diary.tapText('Undo');
    expect(await saved(diary), Severity.moderate);
    expect(await course(diary), isEmpty);
  });

  testWidgets('съобщението за неуспешен запис е 6 секунди', (tester) async {
    final (diary, _) = await live(tester);
    await diary.refuse('episode_events');
    await diary.tap(grade('Mild'));
    expect(
      tester.widget<SnackBar>(find.byType(SnackBar)).duration,
      const Duration(seconds: 6),
    );
  });

  for (final ongoing in [false, true]) {
    testWidgets('минал пристъп, още тече: $ongoing', (tester) async {
      final diary = await pumpDiary(tester, children: ['Пример']);
      await diary.tapText('Add a past episode');
      await diary.tapText('Yesterday');
      await diary.tapText(ongoing ? 'Still going' : '1–6 h');
      await diary.tap(find.widgetWithText(ChoiceTile, 'Severe'));
      await diary.tapText('Save');
      expect(await saved(diary), Severity.severe);
      expect(await course(diary), ongoing ? ['severe'] : isEmpty);
    });
  }

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      testWidgets('200 %, 320 dp: ${language.code}, ${theme.name}', (
        tester,
      ) async {
        final diary = await pumpDiary(
          tester,
          language: language,
          theme: theme,
          textScale: 2,
          size: const Size(320, 640),
          children: ['Пример'],
        );
        final id = await diary.addEpisode(
          ('2026-12-22', '14:00'),
          null,
          type: EpisodeType.dystonia,
        );
        await diary.actions.chooseSeverity(id, Severity.severe);
        for (final screen in [
          EpisodeRoutes.liveOf(id),
          EpisodeRoutes.details(id),
          EpisodeRoutes.past,
        ]) {
          await diary.go(screen);
          tester.view.physicalSize = const Size(320, 9000);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: screen);
          expectWholeWords(tester, screen);
          await expectLater(
            tester,
            meetsGuideline(androidTapTargetGuideline),
            reason: screen,
          );
          tester.view.physicalSize = const Size(320, 640);
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
