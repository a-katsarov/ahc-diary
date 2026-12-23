// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'support.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<(TestDiary, String)> withEpisode(WidgetTester tester) async {
    final diary = await pumpDiary(tester, children: ['child-1']);
    final id = await diary.addEpisode(
      ('2026-12-21', '23:10'),
      ('2026-12-22', '00:40'),
    );
    await tester.pumpAndSettle();
    return (diary, id);
  }

  Future<void> setTime(WidgetTester tester, int index, String time) async {
    tester
        .widgetList<TimeField>(find.byType(TimeField))
        .elementAt(index)
        .onChanged(ClockTime.parse(time));
    await tester.pumpAndSettle();
  }

  testWidgets('отговорите се пазят и се изчистват', (tester) async {
    final (diary, id) = await withEpisode(tester);
    await diary.push(EpisodeRoutes.questions(id));
    expect(find.text('A few more questions'), findsOneWidget);
    expect(find.byType(TimeField), findsNothing);

    await diary.tapText('Severe');
    await diary.tapText('With sleep');
    var episode = await diary.onlyEpisode();
    expect(episode.severity, Severity.severe);
    expect(episode.ending, EpisodeEnding.withSleep);
    await diary.tapText('Severe');
    episode = await diary.onlyEpisode();
    expect(episode.severity, isNull);

    await diary.tapText('Nothing special');
    expect((await diary.onlyEpisode()).beforeAnswer, BeforeAnswer.nothing);

    // Факторът е за деня на началото, както в дневния запис.
    await diary.tapText('Bath, water');
    expect((await diary.onlyEpisode()).beforeAnswer, BeforeAnswer.nothing);
    final exposures = await diary.container
        .read(exposuresRepositoryProvider)
        .forChild(diary.childId);
    expect(exposures.single.factor, 'water');
    expect(exposures.single.day, Day(2026, 12, 21));
  });

  testWidgets('часовете се поправят, грешните не се записват', (tester) async {
    final (diary, id) = await withEpisode(tester);
    await diary.push(EpisodeRoutes.details(id));
    await setTime(tester, 1, '01:15');
    expect((await diary.onlyEpisode()).end, at('2026-12-22', '01:15'));

    await setTime(tester, 1, '15:00');
    expect(
      find.text('The end is in the future. Check the time.'),
      findsOneWidget,
    );
    expect((await diary.onlyEpisode()).end, at('2026-12-22', '01:15'));

    await setTime(tester, 1, '02:00');
    expect((await diary.onlyEpisode()).end, at('2026-12-22', '02:00'));
    await setTime(tester, 0, '22:00');
    expect((await diary.onlyEpisode()).start, at('2026-12-21', '22:00'));

    tester
        .widgetList<DateField>(find.byType(DateField))
        .last
        .onChanged(Day(2026, 12, 21));
    await tester.pumpAndSettle();
    expect(
      find.text('The end is before the start. Check the time.'),
      findsOneWidget,
    );
    expect(find.textContaining('Not saved.'), findsOneWidget);
    expect((await diary.onlyEpisode()).end, at('2026-12-22', '02:00'));
  });

  testWidgets('изтриване с „Отмени“', (tester) async {
    final (diary, id) = await withEpisode(tester);
    await diary.tapText('Plegia, 1 h 30 min');
    await diary.tapText('Delete record');
    expect(await diary.episodes(), isEmpty);
    expect(find.text('The record was deleted.'), findsOneWidget);
    await diary.tapText('Undo');
    expect((await diary.onlyEpisode()).id, id);
    expect(find.text('Plegia, 1 h 30 min'), findsOneWidget);
  });

  testWidgets('бележката се пази при излизане', (tester) async {
    final (diary, id) = await withEpisode(tester);
    await diary.push(EpisodeRoutes.details(id));
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'след басейн');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect((await diary.onlyEpisode()).note, 'след басейн');
  });

  testWidgets('помощ към минал пристъп: часът се поправя', (tester) async {
    final (diary, id) = await withEpisode(tester);
    await diary.addPlanItem();
    await diary.push(EpisodeRoutes.details(id));
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 3 ml');
    final field = tester
        .widgetList<TimeField>(find.byType(TimeField))
        .firstWhere((f) => f.label == 'Time given');
    field.onChanged(const ClockTime(23, 30));
    await tester.pumpAndSettle();
    await diary.tapText('Save');
    final given = (await diary.aid()).single;
    expect(given.start, at('2026-12-21', '23:30'));
    // „Запази“ не потвърждава количеството вместо родителя.
    expect(given.actualAmount, isNull);
    await diary.tapText('eased');
    expect((await diary.onlyEpisode()).aidEffect, AidEffect.eased);
  });

  testWidgets('два вида в хода: родителят решава', (tester) async {
    final (diary, id) = await withEpisode(tester);
    final events = diary.container.read(episodesRepositoryProvider).events;
    for (final (time, type) in [('23:10', 'plegia'), ('23:50', 'dystonia')]) {
      final moment = at('2026-12-21', time);
      await events.add(
        EpisodeEventsCompanion(
          childId: Value(diary.childId),
          episodeId: Value(id),
          happenedAt: Value(moment.utc),
          happenedAtOffset: Value(moment.offsetMinutes),
          type: const Value(EpisodeEventType.typeChanged),
          value: Value(type),
        ),
      );
    }
    await diary.push(EpisodeRoutes.details(id));
    expect(
      find.textContaining('During the episode: plegia, dystonia.'),
      findsOneWidget,
    );
    await diary.tapText('Mixed');
    expect((await diary.onlyEpisode()).type, EpisodeType.mixed);
  });

  testWidgets('липсващ пристъп не е грешка', (tester) async {
    final (diary, _) = await withEpisode(tester);
    await diary.push(EpisodeRoutes.details('id'));
    expect(find.text('This episode is not here'), findsOneWidget);
    await diary.tapText('Back to Today');
    expect(find.text('Episode now'), findsOneWidget);
  });
}
