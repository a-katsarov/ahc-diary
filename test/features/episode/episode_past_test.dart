// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_times.dart';
import 'package:ahc_diary/features/today/today_page.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SnackBarAction;

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'support.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<TestDiary> form(WidgetTester tester) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    await diary.tapText('Add a past episode');
    return diary;
  }

  Future<void> pick(WidgetTester tester, String label, Object value) async {
    if (value is Day) {
      tester
          .widgetList<DateField>(find.byType(DateField))
          .firstWhere((f) => f.label == label)
          .onChanged(value);
    } else {
      tester
          .widgetList<TimeField>(find.byType(TimeField))
          .firstWhere((f) => f.label == label)
          .onChanged(value as ClockTime);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('бърз избор и интервал', (tester) async {
    final diary = await form(tester);
    await diary.tapText('Save');
    expect(await diary.episodes(), isEmpty);
    expect(find.text('Choose a time.'), findsWidgets);
    await diary.tapText('Yesterday');
    await diary.tapText('1–6 h');
    await diary.tapText('Dystonia');
    await diary.tapText('Right side');
    await diary.tapText('Save');
    final episode = await diary.onlyEpisode();
    expect(episode.start, at('2026-12-21', '15:00'));
    expect(episode.end, at('2026-12-21', '18:00'));
    expect(episode.startPrecision, StartPrecision.approximate);
    expect(episode.type, EpisodeType.dystonia);
    expect(episode.endPrecision, EndPrecision.approximate);
    expect(find.text('Dystonia, about 3 h'), findsOneWidget);
    expect(await diary.parts(), BodySide.right.limbs);
    expect(find.text('A few more questions'), findsOneWidget);
  });

  testWidgets('през полунощ, с точен край и заварено начало', (tester) async {
    final diary = await form(tester);
    await pick(tester, 'Date', Day(2026, 12, 20));
    await pick(tester, 'Time', const ClockTime(23, 40));
    await diary.tapText('Found like this');
    await diary.tapText('I know when it ended');
    await pick(tester, 'End time', const ClockTime(1, 10));
    await diary.tapText('Save');
    final episode = await diary.onlyEpisode();
    expect(episode.start, at('2026-12-20', '23:40'));
    expect(episode.end, at('2026-12-21', '01:10'));
    expect(episode.startPrecision, StartPrecision.found);
    expect(episode.endPrecision, EndPrecision.exact);
  });

  testWidgets('бъдещо начало, обърнат край и невъзможен интервал', (
    tester,
  ) async {
    final diary = await form(tester);
    await diary.tapText('5–30 min');
    await pick(tester, 'Time', const ClockTime(15, 0));
    await diary.tapText('Save');
    expect(
      find.text('The start is in the future. Check the time.'),
      findsWidgets,
    );
    await pick(tester, 'Time', const ClockTime(14, 0));
    await diary.tapText('6–12 h');
    expect(
      find.text('Less time than that has passed since the start.'),
      findsWidgets,
    );
    await diary.tapText('I know when it ended');
    await pick(tester, 'End date', Day(2026, 12, 22));
    await pick(tester, 'End time', const ClockTime(13, 0));
    expect(
      find.text('The end is before the start. Check the time.'),
      findsWidgets,
    );
    await diary.tapText('Save');
    expect(await diary.episodes(), isEmpty);
  });

  testWidgets('незнайна продължителност и още текущ', (tester) async {
    final diary = await form(tester);
    await diary.tapText('Last night');
    await diary.tap(find.widgetWithText(ChoicePill, 'Not sure'));
    await diary.tapText('Save');
    expect((await diary.onlyEpisode()).isEndUnknown, isTrue);
    expect(find.text('Not sure, end not known'), findsOneWidget);

    await diary.tapText('Done');
    expect(find.text('Not sure, end not known'), findsOneWidget);
    expect(find.textContaining('0 min'), findsNothing);
    await diary.tapText('Add a past episode');
    await diary.tapText('An hour ago');
    await diary.tapText('Still going');
    await diary.tapText('Save');
    expect(find.text('1:00:00'), findsOneWidget);
    expect((await diary.episodes()).where((e) => e.isOpen), hasLength(1));
  });

  for (final (length, screen) in [
    ('1–6 h', 'A few more questions'),
    ('Still going', null),
  ]) {
    testWidgets('„Записано.“ с „Отмени“ след $length', (tester) async {
      final diary = await form(tester);
      await diary.tapText('Yesterday');
      await diary.tapText(length);
      await diary.tapText('Dystonia');
      await diary.tapText('Save');
      if (screen != null) expect(find.text(screen), findsOneWidget);
      expect(find.text('Saved.'), findsOneWidget);
      expect(find.text('Undo'), findsOneWidget);
      final id = (await diary.onlyEpisode()).id;
      await diary.tapText('Undo');
      expect(await diary.episodes(), isEmpty);
      expect(find.byType(TodayPage), findsOneWidget);
      // Грешно „Отмени“ също се връща.
      expect(find.text('The record was deleted.'), findsOneWidget);
      await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
      await tester.pumpAndSettle();
      expect((await diary.onlyEpisode()).id, id);
    });
  }

  testWidgets('незапазеното не се губи без въпрос', (tester) async {
    final diary = await form(tester);
    await diary.tapText('Yesterday');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Leave without saving?'), findsOneWidget);
    await diary.tapText('Leave');
    expect(find.text('Episode now'), findsOneWidget);
  });
}
