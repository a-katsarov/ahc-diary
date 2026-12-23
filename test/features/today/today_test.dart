// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/daily/daily_routes.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/intakes_card.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import '../episode/support.dart';

/// Пълен ден: пристъпи, отворен, помощ, слабост и лечение.
Future<(String, String)> fillDay(TestDiary diary) async {
  await diary.addPlanItem(name: 'Примерен продукт с дълго име');
  await diary.addPlanItem(
    name: 'Кислород',
    category: PlanCategory.oxygen,
    amount: null,
    unit: null,
    flow: '4',
    minutes: '10',
  );
  await diary.addPlanItem(
    role: PlanRole.ongoing,
    times: const [ClockTime(8, 0)],
  );
  final done = await diary.addEpisode(
    ('2026-12-21', '23:10'),
    ('2026-12-22', '00:40'),
    parts: BodySide.left.limbs,
  );
  final open = await diary.addEpisode(
    ('2026-12-22', '01:00'),
    null,
    type: EpisodeType.seizure,
    parts: {BodyPart.face, BodyPart.rightArm},
  );
  final actions = diary.actions;
  await actions.addEvent(open, EpisodeEventType.fellAsleep);
  await actions.addEvent(open, EpisodeEventType.wokeUp);
  await actions.startSign(open, EpisodeEventType.breathing);
  final items = await diary.container
      .read(planItemsRepositoryProvider)
      .forChild(diary.childId);
  for (final id in [done, open]) {
    final episode = (await diary.episodes()).firstWhere((e) => e.id == id);
    for (final item in items.where((i) => i.role == PlanRole.duringEpisode)) {
      await actions.give(episode, actions.now(), item: item);
    }
  }
  for (final kind in StateKind.values) {
    await diary.container
        .read(dayStatesRepositoryProvider)
        .save(
          diary.childId,
          Day(2026, 12, 22),
          kind,
          grade: StateGrade.moderate,
          parts: BodySide.left.limbs,
        );
  }
  return (done, open);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('празен ден: няма запис не е „нямаше“', (tester) async {
    await pumpDiary(tester, children: ['child-1']);
    expect(find.textContaining('No episodes recorded.'), findsOneWidget);
    expect(find.textContaining('Not filled in yet.'), findsOneWidget);
    for (final cell in tester.widgetList<DayCell>(find.byType(DayCell))) {
      expect(cell.level, HeatLevel.noData);
    }
  });

  testWidgets('пристъп от вчера се вижда и в двата дни', (tester) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    await diary.addEpisode(('2026-12-21', '23:10'), ('2026-12-22', '00:40'));
    await tester.pumpAndSettle();
    expect(find.text('Plegia, 1 h 30 min'), findsOneWidget);
    expect(find.textContaining('21.12, 23:10'), findsOneWidget);
    final cells = tester.widgetList<DayCell>(find.byType(DayCell)).toList();
    expect(cells[5].value, '0.8');
    expect(cells[6].value, '0.7');
  });

  testWidgets('непотвърден ден е с въпросителна, а не нула', (tester) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    await diary.push(DailyRoutes.entry());
    await diary.tapText('I may have missed some');
    await diary.tapText('Done');
    final cells = tester.widgetList<DayCell>(find.byType(DayCell)).toList();
    expect(cells[6].value, '?');
    expect(find.textContaining('Complete.'), findsOneWidget);
  });

  testWidgets('приемите от плана са в „Днес“ и в дневния запис', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    expect(find.byType(IntakesCard), findsOneWidget);
    expect(find.text('Примерен продукт'), findsNothing);
    await diary.addPlanItem(
      role: PlanRole.ongoing,
      times: const [ClockTime(8, 0)],
    );
    await tester.pumpAndSettle();
    expect(find.text('Примерен продукт'), findsOneWidget);
    await diary.push(DailyRoutes.entry());
    expect(find.text('Примерен продукт'), findsOneWidget);
  });

  testWidgets('седмицата: „поне“, „около“ и неизвестен край имат знак', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    Future<void> add(String day, EndPrecision precision, {bool end = true}) =>
        diary.actions.start(
          diary.childId,
          at(day, '08:00'),
          end: end ? at(day, '10:00') : null,
          endPrecision: precision,
        );
    await add('2026-12-19', EndPrecision.exact);
    await add('2026-12-20', EndPrecision.approximate);
    await add('2026-12-21', EndPrecision.unknown, end: false);
    await diary.addEpisode(('2026-12-22', '12:20'), null);
    await tester.pumpAndSettle();
    final cells = tester.widgetList<DayCell>(find.byType(DayCell)).toList();
    expect(
      [for (final cell in cells.sublist(3, 7)) cell.value],
      ['2.0', '~2.0', '>0', '≥2.0'],
    );
    expect(cells[4].semanticLabel, contains('about 2 h'));
    expect(cells[6].semanticLabel, contains('at least 2 h'));
    expect(find.textContaining('≥ at least, ~ about'), findsOneWidget);
  });

  for (final (width, least) in [(320.0, 45.7), (340.0, 48.0), (390.0, 48.0)]) {
    testWidgets('клетките на седмицата при ${width.round()} dp', (
      tester,
    ) async {
      await pumpDiary(tester, size: Size(width, 800), children: ['child-1']);
      for (final cell in tester.widgetList(find.byType(DayCell))) {
        final size = tester.getSize(find.byWidget(cell));
        expect(size.width, greaterThanOrEqualTo(least));
        expect(size.height, greaterThanOrEqualTo(48));
      }
      expect(find.byType(DayCell), findsNWidgets(14));
      // Останалото стои на 16 от ръба.
      expect(tester.getTopLeft(find.byType(BigActionButton)).dx, 16);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('кратък пристъп в седмицата е в минути, а не 0,0', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    await diary.addEpisode(
      ('2026-12-21', '09:00'),
      ('2026-12-21', '09:02'),
      type: EpisodeType.seizure,
    );
    await tester.pumpAndSettle();
    final cell = tester.widgetList<DayCell>(find.byType(DayCell)).elementAt(5);
    expect(cell.value, '2 min');
    expect(cell.semanticLabel, contains('2 min'));
  });

  testWidgets('отказан запис: „Пристъп сега“ казва, че не е записано', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    await diary.refuse('episodes');
    await diary.tapText('Episode now');
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(find.text('Episode now'), findsOneWidget);
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('записването с данни: ${language.code}, ${theme.name}, '
            '${(scale * 100).round()} %, ширина 320', (tester) async {
          final diary = await pumpDiary(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 640),
            children: ['child-1', 'child-2'],
          );
          final (done, open) = await fillDay(diary);
          await tester.pumpAndSettle();
          final l10n = lookupLabels(language);
          for (final screen in [
            TodayRoutes.today,
            EpisodeRoutes.liveOf(open),
            EpisodeRoutes.details(open),
            EpisodeRoutes.details(done),
            EpisodeRoutes.questions(done),
            EpisodeRoutes.past,
            DailyRoutes.entry(),
          ]) {
            await diary.go(screen);
            expect(tester.takeException(), isNull, reason: screen);
            expectWholeWords(tester, screen);
            final gave = find.widgetWithText(ChoiceTile, l10n);
            if (gave.evaluate().isNotEmpty) {
              await diary.tap(gave);
              expect(tester.takeException(), isNull, reason: '$screen, помощ');
              expectWholeWords(tester, '$screen, помощ');
            }
          }
        });
      }
    }
  }

  testWidgets('докосваемото е поне 48 dp и има надпис', (tester) async {
    final semantics = tester.ensureSemantics();
    final diary = await pumpDiary(
      tester,
      size: const Size(390, 6000),
      children: ['child-1'],
    );
    final (done, open) = await fillDay(diary);
    await tester.pumpAndSettle();
    for (final screen in [
      TodayRoutes.today,
      EpisodeRoutes.liveOf(open),
      EpisodeRoutes.details(done),
      EpisodeRoutes.past,
      DailyRoutes.entry(),
    ]) {
      await diary.go(screen);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    semantics.dispose();
  });
}

/// Плочката, която отваря панела за дадена помощ.
String lookupLabels(AppLanguage language) => switch (language) {
  AppLanguage.english => 'Gave something for it',
  AppLanguage.bulgarian => 'Дадох нещо за пристъпа',
};
