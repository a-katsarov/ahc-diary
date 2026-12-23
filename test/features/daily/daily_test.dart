// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/days_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/features/daily/daily_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../episode/support.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<TestDiary> daily(WidgetTester tester, {Day? day}) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    await diary.push(DailyRoutes.entry(day));
    return diary;
  }

  /// Изборът под даден надпис: „По-зле“ го има няколко пъти.
  Finder segment(String label, String value) => find.descendant(
    of: find.byWidgetPredicate((w) => w is SegmentedChoice && w.label == label),
    matching: find.text(value),
  );

  testWidgets('всеки отговор се пази веднага и се връща на празен', (
    tester,
  ) async {
    final diary = await daily(tester);
    expect(await diary.entry(), isNull);
    await diary.tapText('All are recorded');
    await diary.tapText('Much better');
    await diary.tap(segment('Walking', 'Worse'));
    await diary.tap(segment('Mood', 'Usual'));
    var entry = await diary.entry();
    expect(entry?.episodeStatus, EpisodeDayStatus.allRecorded);
    expect(entry?.overall, OverallState.muchBetter);
    expect(entry?.walking, UsualLevel.worse);
    expect(entry?.mood, UsualLevel.usual);
    // Без отговор е различно от „обичайно“.
    expect(entry?.speech, isNull);

    await diary.tapText('All are recorded');
    await diary.tapText('Much better');
    await diary.tap(segment('Walking', 'Worse'));
    entry = await diary.entry();
    expect(entry?.episodeStatus, isNull);
    expect(entry?.overall, isNull);
    expect(entry?.walking, isNull);
  });

  testWidgets('сън и събуждания: бързите докосвания се броят', (tester) async {
    final diary = await daily(tester);
    final more = find.byTooltip('Increase: Hours of sleep');
    await tester.ensureVisible(more);
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.tap(more);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect((await diary.entry())?.sleepHours, 10);
    await diary.tap(find.byTooltip('Increase: Wake-ups'));
    expect((await diary.entry())?.awakenings, 0);
    await diary.tapText('Clear: Wake-ups');
    expect((await diary.entry())?.awakenings, isNull);
    expect((await diary.entry())?.sleepHours, 10);
  });

  for (final (language, text) in [
    (AppLanguage.english, '0 h'),
    (AppLanguage.bulgarian, '0 ч'),
  ]) {
    testWidgets('нощ без сън е „$text“, а не „0,0“', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        children: ['child-1'],
      );
      await diary.container
          .read(dayEntriesRepositoryProvider)
          .save(
            diary.childId,
            Day(2026, 12, 22),
            const DayEntriesCompanion(sleepHours: Value(0)),
          );
      await diary.push(DailyRoutes.entry());
      expect(find.text(text), findsOneWidget);
      expect(find.textContaining(RegExp('0[.,]0')), findsNothing);
    });
  }

  testWidgets('слабостта е отделно от пристъпите', (tester) async {
    final diary = await daily(tester);
    await diary.tapText('Moderate');
    await diary.tapText('Left side');
    await diary.tapText('Morning');
    await diary.tapText('Evening');
    var state = await diary.state(StateKind.weakness);
    expect(state?.grade, StateGrade.moderate);
    expect(state?.parts, BodySide.left.limbs);
    expect(state?.dayParts, {DayPart.morning, DayPart.evening});
    expect(await diary.state(StateKind.stiffness), isNull);
    expect(await diary.episodes(), isEmpty);

    await diary.tapText('All day');
    await diary.tapText('Afternoon');
    state = await diary.state(StateKind.weakness);
    expect(state?.dayParts, {DayPart.afternoon});

    // Второ докосване връща „няма данни“, а „Отмени“ връща и частите.
    await diary.tapText('Moderate');
    expect(await diary.state(StateKind.weakness), isNull);
    await diary.tapText('Undo');
    state = await diary.state(StateKind.weakness);
    expect(state?.parts, BodySide.left.limbs);

    await diary.tap(find.widgetWithText(ChoiceTile, 'None').first);
    state = await diary.state(StateKind.weakness);
    expect(state?.grade, StateGrade.none);
    expect(state?.parts, isEmpty);
  });

  testWidgets('минал ден се попълва отделно от днешния', (tester) async {
    final diary = await daily(tester, day: Day(2026, 12, 20));
    expect(find.text('Sunday, 20 December'), findsOneWidget);
    await diary.tap(segment('Episodes today', 'None'));
    await diary.tapText('Travel, change');
    expect(
      (await diary.entry('2026-12-20'))?.episodeStatus,
      EpisodeDayStatus.none,
    );
    expect(await diary.entry(), isNull);
    final exposure =
        (await diary.container
                .read(exposuresRepositoryProvider)
                .forChild(diary.childId))
            .single;
    expect(exposure.day, Day(2026, 12, 20));

    await diary.tap(find.byTooltip('Next day'));
    await diary.tap(find.byTooltip('Next day'));
    expect(find.text('Today, 22 December'), findsWidgets);
    final next = tester.widget<IconButton>(
      find.ancestor(
        of: find.byIcon(Icons.chevron_right),
        matching: find.byType(IconButton),
      ),
    );
    expect(next.onPressed, isNull);
  });

  testWidgets('„нямаше“ и записан пристъп: показва се, нищо не се сменя', (
    tester,
  ) async {
    final diary = await daily(tester);
    await diary.tap(segment('Episodes today', 'None'));
    await diary.addEpisode(('2026-12-22', '09:00'), ('2026-12-22', '09:20'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The two do not match.'), findsOneWidget);
    expect((await diary.entry())?.episodeStatus, EpisodeDayStatus.none);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Please check.'), findsOneWidget);

    await diary.push(DailyRoutes.entry());
    await diary.tapText('All are recorded');
    expect(find.textContaining('The two do not match.'), findsNothing);
    expect(segment('Episodes today', 'None'), findsNothing);
  });

  testWidgets('бележката е за своя ден и се пази при смяна', (tester) async {
    final diary = await daily(tester);
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'спокоен ден');
    await tester.tap(find.byTooltip('Previous day'));
    await tester.pumpAndSettle();
    expect((await diary.entry())?.note, 'спокоен ден');
    expect(await diary.entry('2026-12-21'), isNull);
    expect(find.text('спокоен ден'), findsNothing);
  });

  testWidgets('записът на другия родител се вижда, но не се пипа', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    final stamp = RecordStamp(
      deviceId: 'other-phone',
      author: 'Татко',
      clock: () => testNow,
    );
    final day = Day(2026, 12, 22);
    final entries = DayEntriesRepository(diary.database, stamp);
    await entries.save(
      diary.childId,
      day,
      const DayEntriesCompanion(
        episodeStatus: Value(EpisodeDayStatus.none),
        overall: Value(OverallState.better),
        note: Value('от татко'),
      ),
    );
    await DayStatesRepository(diary.database, stamp).save(
      diary.childId,
      day,
      StateKind.weakness,
      grade: StateGrade.mild,
      parts: BodySide.left.limbs,
    );
    await ExposuresRepository(
      diary.database,
      stamp,
    ).setFactor(diary.childId, day, Factor.water.name, present: true);
    await diary.push(DailyRoutes.entry());

    expect(find.text('Татко: Better'), findsOneWidget);
    expect(find.text('Татко: от татко'), findsOneWidget);
    expect(find.text('Татко: Mild, left side'), findsOneWidget);
    expect(find.text('Татко: Bath, water'), findsOneWidget);
    // Чуждата бележка не влиза в своето поле.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, isEmpty);

    // Избрано е само своето: дотук нищо.
    bool selected(String label) => tester
        .widget<ChoiceTile>(find.widgetWithText(ChoiceTile, label).first)
        .selected;
    bool marked(String label) => tester
        .widget<ChoicePill>(find.widgetWithText(ChoicePill, label))
        .selected;
    expect(selected('Better'), isFalse);
    expect(selected('Mild'), isFalse);
    expect(marked('Bath, water'), isFalse);

    // Съгласие със същия отговор: чуждият ред вече е излишен.
    await diary.tapText('Bath, water');
    expect(marked('Bath, water'), isTrue);
    expect(find.text('Татко: Bath, water'), findsNothing);

    // Своят отговор се избира, а изчистването му оставя само чуждия.
    await diary.tapText('Worse');
    expect(selected('Worse'), isTrue);
    expect(find.text('Татко: Better'), findsOneWidget);
    await diary.tapText('Worse');
    expect(selected('Worse'), isFalse);
    expect((await diary.entry())?.overall, OverallState.better);
    await diary.tap(find.widgetWithText(ChoiceTile, 'Severe').first);
    expect(find.text('Татко: Mild, left side'), findsOneWidget);

    await diary.tapText('All are recorded');
    expect(find.byType(DayStatusConflict), findsOneWidget);
    expect(find.textContaining('Татко: '), findsWidgets);

    final his = (await entries.forChild(diary.childId)).firstWhere(stamp.signs);
    expect(his.episodeStatus, EpisodeDayStatus.none);
    expect(his.overall, OverallState.better);
    expect(his.note, 'от татко');
    expect(his.revision, 1);
  });

  testWidgets('„Денят е записан“ не се казва, ако бележката не е', (
    tester,
  ) async {
    final diary = await daily(tester);
    await diary.tapText('All are recorded');
    await tester.ensureVisible(find.byType(TextField));
    await diary.refuse('day_entries');
    await tester.enterText(find.byType(TextField), 'бележка');
    // Веднага, преди бележката да се е записала сама.
    await tester.ensureVisible(find.text('Done'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('The day is saved.'), findsNothing);
    expect(find.textContaining('or leave with “Back”'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('„Готово“ веднага след писане чака бележката', (tester) async {
    final diary = await daily(tester);
    await diary.tapText('All are recorded');
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'спокоен ден');
    await tester.ensureVisible(find.text('Done'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('The day is saved.'), findsOneWidget);
    expect((await diary.entry())?.note, 'спокоен ден');
  });

  testWidgets('„Готово“ казва, ако денят е непотвърден', (tester) async {
    final diary = await daily(tester);
    await diary.tapText('Better');
    await diary.tapText('Done');
    expect(find.textContaining('stays unconfirmed'), findsOneWidget);
    expect(find.textContaining('Started. You have not'), findsOneWidget);
  });
}
