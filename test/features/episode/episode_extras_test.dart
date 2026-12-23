// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/daily/daily_routes.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/history_link.dart';
import 'package:ahc_diary/features/details/unfilled_days_card.dart';
import 'package:ahc_diary/features/episode/episode_extras.dart';
import 'package:ahc_diary/features/episode/episode_records.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/episode/move_episode.dart';
import 'package:ahc_diary/features/episode/tap_guard.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'support.dart';

/// Полетата по желание към пристъпа (етап I).
void main() {
  setUpAll(loadAppFonts);
  late TestClock clock;
  setUp(() => clock = TestClock());
  final l10n = lookupAppLocalizations(const Locale('en'));
  final all = [
    for (final detail in Detail.values)
      if (detail.group == DetailGroup.episode) detail,
  ];

  Future<void> enable(TestDiary diary, Iterable<Detail> details) => diary
      .container
      .read(childrenRepositoryProvider)
      .patch(
        diary.childId,
        ChildrenCompanion(
          enabledDetails: Value([for (final d in details) d.name]),
        ),
      );

  Future<TestDiary> open(
    WidgetTester tester, [
    Iterable<Detail> details = const [],
  ]) async {
    final diary = await pumpDiary(
      tester,
      children: ['child-1'],
      clock: clock.call,
    );
    await enable(diary, details);
    await tester.pumpAndSettle();
    return diary;
  }

  /// Изборът под даден надпис.
  Finder segment(Detail detail, String value) => find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is SegmentedChoice && w.label == l10n.detail(detail),
    ),
    matching: find.text(value),
  );

  testWidgets('по подразбиране нищо ново не се вижда', (tester) async {
    final diary = await open(tester);
    await diary.tapText('Episode now');
    await diary.tapText('Other');
    final id = (await diary.onlyEpisode()).id;
    for (final screen in [
      EpisodeRoutes.liveOf(id),
      EpisodeRoutes.details(id),
    ]) {
      await diary.go(screen);
      for (final detail in all) {
        expect(find.text(l10n.detail(detail)), findsNothing, reason: screen);
      }
      expect(find.text('What do you call it?'), findsNothing);
      expect(find.byType(NumberStepper), findsNothing);
    }
    // Същият брой плочки, както без етап I.
    await diary.go(EpisodeRoutes.liveOf(id));
    expect(
      find.byType(ChoiceTile),
      findsNWidgets(EpisodeType.values.length + 6),
    );
  });

  testWidgets('изключено поле с отговор остава видимо', (tester) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
    );
    await diary.container
        .read(episodesRepositoryProvider)
        .patch(id, const EpisodesCompanion(stridor: Value(Answer.unknown)));
    await diary.push(EpisodeRoutes.details(id));
    expect(find.text(l10n.detail(Detail.stridor)), findsOneWidget);
    expect(find.text(l10n.detail(Detail.colourChange)), findsNothing);
  });

  testWidgets('признаците са с час: „мина“ и „грешка беше“', (tester) async {
    final diary = await open(tester, all);
    await diary.tapText('Episode now');
    final pause = l10n.detail(Detail.breathingPause);
    await diary.tapText(pause);
    expect((await diary.onlyEpisode()).breathingPause, Answer.yes);
    clock.forward(const Duration(minutes: 3));
    await diary.tapText(pause);
    await diary.tapText('It passed');
    var events = await diary.events();
    expect([for (final e in events) e.value], [null, 'passed']);
    expect(events.last.happenedAt, clock.now);
    expect((await diary.onlyEpisode()).breathingPause, Answer.yes);

    final colour = l10n.detail(Detail.colourChange);
    await diary.tapText(colour);
    await diary.tapText(colour);
    await diary.tapText('It was a mistake');
    events = await diary.events();
    expect(events.map((e) => e.type), {EpisodeEventType.breathingPause});
    expect((await diary.onlyEpisode()).colourChange, isNull);
    await diary.tapText('Undo');
    expect((await diary.onlyEpisode()).colourChange, Answer.yes);
  });

  testWidgets('„реагира ли“ влиза в хода при всяка промяна', (tester) async {
    final diary = await open(tester, [Detail.responds]);
    await diary.tapText('Episode now');
    expect((await diary.onlyEpisode()).responds, isNull);
    await diary.tap(segment(Detail.responds, 'No'));
    clock.forward(const Duration(minutes: 2));
    await diary.tap(segment(Detail.responds, 'Yes'));
    await diary.tap(segment(Detail.responds, 'Yes'));
    final events = await diary.events();
    expect([for (final e in events) e.value], ['no', 'yes']);
    expect((await diary.onlyEpisode()).responds, Answer.yes);
    // Махане от хода връща предишното.
    await diary.actions.removeEvent(events.last);
    expect((await diary.onlyEpisode()).responds, Answer.no);
  });

  testWidgets('свой вид: вижда се навсякъде и се предлага пак', (tester) async {
    final diary = await open(tester, [Detail.ownType]);
    final first = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
      type: EpisodeType.other,
    );
    await diary.push(EpisodeRoutes.details(first));
    final field = find.descendant(
      of: find.byWidgetPredicate(
        (w) =>
            w is TextField && w.decoration?.labelText == 'What do you call it?',
      ),
      matching: find.byType(EditableText),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, 'отнесеност');
    await diary.tapText('Done');
    expect((await diary.onlyEpisode()).ownType, 'отнесеност');
    expect(find.text('отнесеност, 1 h'), findsOneWidget);

    final second = await diary.addEpisode(
      ('2026-12-22', '11:00'),
      ('2026-12-22', '12:00'),
      type: EpisodeType.other,
    );
    await diary.push(EpisodeRoutes.details(second));
    await diary.tap(find.widgetWithText(ChoicePill, 'отнесеност'));
    final saved = await diary.episodes();
    expect({for (final e in saved) e.ownType}, {'отнесеност'});
  });

  testWidgets('свой вид: недописаното не презаписва избора', (tester) async {
    final diary = await open(tester, [Detail.ownType]);
    final first = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
      type: EpisodeType.other,
    );
    final episodes = diary.container.read(episodesRepositoryProvider);
    await episodes.patch(
      first,
      const EpisodesCompanion(ownType: Value('отнесеност')),
    );
    final second = await diary.addEpisode(
      ('2026-12-22', '11:00'),
      ('2026-12-22', '12:00'),
      type: EpisodeType.other,
    );
    await diary.push(EpisodeRoutes.details(second));
    final field = find.descendant(
      of: find.byType(OwnTypeField),
      matching: find.byType(EditableText),
    );
    final pill = find.widgetWithText(ChoicePill, 'отнесеност');
    await tester.ensureVisible(pill);
    await tester.pump(tapGuardTime);
    await tester.enterText(field, 'отн');
    await tester.tap(pill);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect((await episodes.byId(second))!.ownType, 'отнесеност');
    expect(tester.widget<EditableText>(field).controller.text, 'отнесеност');
    // Един ред и най-много 40 знака.
    await tester.enterText(field, 'а' * 60);
    // „Готово“ веднага след писането изчаква и него.
    await diary.refuse('episodes');
    await tester.ensureVisible(find.text('Done'));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(OwnTypeField), findsOneWidget);
    expect(tester.widget<EditableText>(field).controller.text, 'а' * 40);
    expect(tester.widget<EditableText>(field).maxLines, 1);
  });

  testWidgets('спешната карта и „трудно диша“ според признаците', (
    tester,
  ) async {
    final diary = await open(tester, [
      Detail.colourChange,
      Detail.breathingPause,
      Detail.stridor,
    ]);
    await diary.tapText('Episode now');
    expect(find.text(l10n.episodeBreathing), findsOneWidget);
    for (final detail in [
      Detail.colourChange,
      Detail.breathingPause,
      Detail.stridor,
    ]) {
      final tile = find.widgetWithText(ChoiceTile, l10n.detail(detail));
      expect(find.textContaining(l10n.episodeBreathingHint), findsNothing);
      await diary.tap(tile);
      expect(find.textContaining(l10n.episodeBreathingHint), findsOneWidget);
      await diary.tap(tile);
      await diary.tapText('It passed');
    }
    await enable(diary, [Detail.swallowing]);
    await tester.pumpAndSettle();
    await diary.tap(find.widgetWithText(ChoiceTile, l10n.episodeBreathingOnly));
    expect((await diary.onlyEpisode()).breathing, isTrue);
    // В хода остава общият надпис.
    expect(find.text(l10n.episodeBreathing), findsOneWidget);
  });

  testWidgets('серия: един запис с приблизителен брой', (tester) async {
    final diary = await open(tester, [Detail.series]);
    final id = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
    );
    await diary.push(EpisodeRoutes.details(id));
    final more = find.byTooltip('Increase: About how many');
    await diary.tap(more);
    await diary.tap(more);
    expect((await diary.onlyEpisode()).approximateCount, 3);
    expect(find.text('Plegia, series, about 3, 1 h'), findsOneWidget);
    await diary.tapText('Clear: About how many');
    expect((await diary.onlyEpisode()).approximateCount, isNull);
  });

  testWidgets('продължение след сън: решава родителят', (tester) async {
    final diary = await open(tester, [Detail.continuation]);
    final evening = await diary.addEpisode(
      ('2026-12-21', '20:00'),
      ('2026-12-21', '21:00'),
    );
    final morning = await diary.addEpisode(
      ('2026-12-22', '07:00'),
      ('2026-12-22', '07:30'),
    );
    await diary.push(EpisodeRoutes.details(morning));
    expect(countedEpisodes(await diary.episodes()), hasLength(2));
    final option = find.widgetWithText(
      ChoicePill,
      'One episode with: Plegia, 21.12, 20:00 to 21.12, 21:00',
    );
    await diary.tap(option);
    expect(countedEpisodes(await diary.episodes()).single.id, evening);
    await diary.tap(option);
    expect(countedEpisodes(await diary.episodes()), hasLength(2));
    // По-ранният няма какво да продължава.
    await diary.push(EpisodeRoutes.details(evening));
    expect(find.textContaining('No episode ended in the 24'), findsOneWidget);
  });

  testWidgets('място, лекар и „върна ли се“ след тежък', (tester) async {
    final diary = await open(tester, all);
    final id = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
    );
    await diary.push(EpisodeRoutes.questions(id));
    expect(find.text(l10n.detail(Detail.backToUsual)), findsNothing);
    await diary.tapText('Severe');
    await diary.tap(segment(Detail.backToUsual, 'Not sure'));
    await diary.tap(segment(Detail.place, 'Away from home'));
    await diary.tap(segment(Detail.doctorConfirmed, 'Yes'));
    var episode = await diary.onlyEpisode();
    expect(episode.backToUsual, Answer.unknown);
    expect(episode.place, Place.away);
    expect(episode.doctorConfirmed, Answer.yes);
    // Мнението на родителя е отделно.
    expect(episode.seizureOpinion, isNull);
    await diary.tap(segment(Detail.place, 'Away from home'));
    episode = await diary.onlyEpisode();
    expect(episode.place, isNull);
  });

  testWidgets('спрян кислород: причината е само по желание', (tester) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
    );
    final aid = diary.container.read(episodesRepositoryProvider).aid;
    final start = DateTime.utc(2026, 12, 22, 7, 10);
    final given = await aid.add(
      AidGivenTableCompanion(
        episodeId: Value(id),
        childId: Value(diary.childId),
        productName: const Value('Кислород'),
        givenAt: Value(start),
        givenAtOffset: const Value(120),
        endedAt: Value(start.add(const Duration(minutes: 5))),
        endedAtOffset: const Value(120),
      ),
    );
    await diary.push(EpisodeRoutes.details(id));
    expect(find.text(l10n.detailsOxygenStop), findsNothing);
    await enable(diary, [Detail.oxygenAfter]);
    await tester.pumpAndSettle();
    final option = l10n.detailsOxygenStopOptions.split('; ').first;
    await diary.tap(find.widgetWithText(ChoicePill, option));
    expect((await aid.byId(given))?.stopReason, option);
  });

  testWidgets('преместването носи и новите полета', (tester) async {
    final diary = await pumpDiary(
      tester,
      children: ['child-1', 'child-2'],
      clock: clock.call,
    );
    final read = diary.container.read;
    final other = (await read(childrenProvider.future)).last.id;
    final id = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
      type: EpisodeType.other,
    );
    final episodes = read(episodesRepositoryProvider);
    await episodes.patch(
      id,
      const EpisodesCompanion(
        ownType: Value('отнесеност'),
        approximateCount: Value(5),
        place: Value(Place.home),
        doctorConfirmed: Value(Answer.no),
        responds: Value(Answer.no),
        colourChange: Value(Answer.yes),
        breathingPause: Value(Answer.unknown),
        stridor: Value(Answer.yes),
        swallowing: Value(Answer.no),
        backToUsual: Value(Answer.yes),
      ),
    );
    await diary.push(EpisodeRoutes.details(id));
    final record = read(episodeRecordProvider(id)).value!;
    await read(moveEpisodeProvider).move(record, other);
    final moved = (await episodes.forChild(other)).single;
    expect(
      (
        moved.ownType,
        moved.approximateCount,
        moved.place,
        moved.doctorConfirmed,
        moved.responds,
        moved.colourChange,
        moved.breathingPause,
        moved.stridor,
        moved.swallowing,
        moved.backToUsual,
      ),
      (
        'отнесеност',
        5,
        Place.home,
        Answer.no,
        Answer.no,
        Answer.yes,
        Answer.unknown,
        Answer.yes,
        Answer.no,
        Answer.yes,
      ),
    );
  });

  testWidgets('новите фактори са скрити, докато не са избрани', (tester) async {
    final diary = await open(tester);
    await diary.push(DailyRoutes.entry());
    expect(find.text('Bath, water'), findsOneWidget);
    expect(find.text('Alcohol'), findsNothing);
    await diary.container
        .read(childrenRepositoryProvider)
        .patch(
          diary.childId,
          ChildrenCompanion(selectedFactors: Value([Factor.alcohol.name])),
        );
    await tester.pumpAndSettle();
    expect(find.text('Alcohol'), findsOneWidget);
    expect(find.text('Bath, water'), findsNothing);
  });

  testWidgets('„Днес“ брои и дневните полета по желание', (tester) async {
    final diary = await open(tester, [Detail.fatigue]);
    await diary.container
        .read(dayEntriesRepositoryProvider)
        .save(
          diary.childId,
          Day(2026, 12, 22),
          const DayEntriesCompanion(fatigue: Value(StateGrade.mild)),
        );
    await tester.pumpAndSettle();
    expect(find.textContaining('Started. You have not'), findsOneWidget);
    await diary.push(DailyRoutes.entry());
    expect(find.text(l10n.detail(Detail.fatigue)), findsOneWidget);
  });

  testWidgets('гърч без план: общ текст без праг, с план: само планът', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(
      ('2026-12-22', '14:00'),
      null,
      type: EpisodeType.seizure,
    );
    await diary.push(EpisodeRoutes.liveOf(id));
    for (final language in AppLanguage.values) {
      final texts = lookupAppLocalizations(Locale(language.code));
      expect(
        '${texts.episodeSeizureTitle} ${texts.episodeSeizureBody('')}',
        isNot(matches(RegExp(r'\d'))),
      );
    }
    expect(find.textContaining(l10n.episodeSeizureTitle), findsOneWidget);
    expect(find.text(l10n.episodeSeizureAsk), findsOneWidget);
    expect(find.text('Call 112'), findsOneWidget);
    await diary.container
        .read(childrenRepositoryProvider)
        .patch(
          diary.childId,
          const ChildrenCompanion(doctorPlan: Value('измислен план')),
        );
    await tester.pumpAndSettle();
    expect(find.textContaining('измислен план'), findsOneWidget);
    expect(find.textContaining(l10n.episodeSeizureTitle), findsNothing);
    expect(find.text(l10n.episodeSeizureAsk), findsNothing);
    expect(find.text('Call 112'), findsOneWidget);
  });

  testWidgets('непопълнените дни и дневните полета са по места', (
    tester,
  ) async {
    final diary = await open(tester, [Detail.falls]);
    await diary.push(DailyRoutes.entry());
    expect(find.text(l10n.detailsFallsCount), findsOneWidget);
    expect(find.text(l10n.detail(Detail.fatigue)), findsNothing);
    expect(find.byType(HistoryLink), findsOneWidget);

    // Вчера има отговор само за настроението: пак е без отговор за пристъпите.
    final entries = diary.container.read(dayEntriesRepositoryProvider);
    for (final (day, status) in [
      (19, EpisodeDayStatus.none),
      (20, EpisodeDayStatus.none),
      (21, null),
    ]) {
      await entries.save(
        diary.childId,
        Day(2026, 12, day),
        DayEntriesCompanion(
          episodeStatus: Value(status),
          mood: const Value(UsualLevel.usual),
        ),
      );
    }
    await diary.go(TodayRoutes.today);
    expect(find.text(l10n.detailsUnfilledTitle), findsOneWidget);
    // Докато тече пристъп, не се предлагат.
    final id = await diary.addEpisode(('2026-12-22', '14:00'), null);
    await tester.pumpAndSettle();
    expect(find.text(l10n.detailsUnfilledTitle), findsNothing);
    await diary.actions.setEnd(id, at('2026-12-22', '14:10'));
    await tester.pumpAndSettle();
    await diary.tapText('Monday, 21 December');
    expect(find.byType(UnfilledDaysCard), findsNothing);
    await diary.tapText(l10n.dailyStatusNone);
    expect(
      (await entries.forChild(diary.childId))
          .firstWhere((e) => e.day == Day(2026, 12, 21))
          .episodeStatus,
      EpisodeDayStatus.none,
    );
    await diary.go(TodayRoutes.today);
    expect(find.text(l10n.detailsUnfilledTitle), findsNothing);
  });

  for (final language in AppLanguage.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('всичко включено: ${language.code}, '
          '${(scale * 100).round()} %, ширина 320', (tester) async {
        final diary = await pumpDiary(
          tester,
          language: language,
          textScale: scale,
          size: const Size(320, 640),
          children: ['child-1'],
          clock: clock.call,
        );
        await enable(diary, Detail.values);
        final done = await diary.addEpisode(
          ('2026-12-21', '20:00'),
          ('2026-12-21', '21:00'),
          type: EpisodeType.other,
        );
        final next = await diary.addEpisode(
          ('2026-12-22', '07:00'),
          ('2026-12-22', '08:00'),
          type: EpisodeType.other,
        );
        final live = await diary.addEpisode(
          ('2026-12-22', '14:00'),
          null,
          type: EpisodeType.other,
        );
        final episodes = diary.container.read(episodesRepositoryProvider);
        for (final id in [done, next, live]) {
          await episodes.patch(
            id,
            const EpisodesCompanion(
              ownType: Value('отнесеност'),
              approximateCount: Value(12),
              severity: Value(Severity.severe),
            ),
          );
        }
        await tester.pumpAndSettle();
        for (final screen in [
          TodayRoutes.today,
          EpisodeRoutes.liveOf(live),
          EpisodeRoutes.details(live),
          EpisodeRoutes.details(next),
          EpisodeRoutes.questions(next),
          DailyRoutes.entry(),
        ]) {
          await diary.go(screen);
          expect(tester.takeException(), isNull, reason: screen);
          expectWholeWords(tester, screen);
          if (screen.contains('episode')) {
            // Целият екран наведнъж: иначе се мери само горната част.
            final size = tester.view.physicalSize;
            tester.view.physicalSize = Size(size.width, size.height * 14);
            await tester.pumpAndSettle();
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
              reason: screen,
            );
            tester.view.physicalSize = size;
            await tester.pumpAndSettle();
          }
        }
      });
    }
  }
}
