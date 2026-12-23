// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/episode/episode_times.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Tolerance;

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import 'support.dart';

void main() {
  setUpAll(loadAppFonts);
  late TestClock clock;
  setUp(() => clock = TestClock());

  Future<TestDiary> open(WidgetTester tester) =>
      pumpDiary(tester, children: ['child-1'], clock: clock.call);

  Future<TestDiary> started(WidgetTester tester) async {
    final diary = await open(tester);
    await diary.tapText('Episode now');
    return diary;
  }

  testWidgets('едно докосване записва часа веднага', (tester) async {
    final diary = await open(tester);
    await tester.tap(find.text('Episode now'));
    await tester.tap(find.text('Episode now'));
    await tester.pumpAndSettle();
    final episode = await diary.onlyEpisode();
    expect(episode.startedAt, testNow);
    expect(episode.startedAtOffset, 120);
    expect(episode.isOpen, isTrue);
    expect(find.text('Started 14:20'), findsOneWidget);
    expect(find.text('child-1: episode'), findsOneWidget);
  });

  testWidgets('случайното докосване се отменя и връща', (tester) async {
    final diary = await started(tester);
    await diary.tapText('Undo');
    expect(await diary.episodes(), isEmpty);
    expect(find.text('Episode now'), findsOneWidget);
    await diary.tapText('Undo');
    expect((await diary.onlyEpisode()).isOpen, isTrue);
    expect(find.text('Episode in progress'), findsOneWidget);
  });

  testWidgets('времето преживява затваряне и нова база от файла', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('diary');
    addTearDown(() => folder.deleteSync(recursive: true));
    AppDatabase fromFile() => AppDatabase(
      DatabaseConnection(
        NativeDatabase(File('${folder.path}/diary.db')),
        closeStreamsSynchronously: true,
      ),
    );
    final first = fromFile();
    final diary = await pumpDiary(
      tester,
      children: ['child-1'],
      clock: clock.call,
      existing: first,
    );
    await diary.tapText('Episode now');
    await tester.pumpWidget(const SizedBox());
    diary.container.dispose();
    await first.close();

    clock.forward(const Duration(hours: 26, minutes: 3, seconds: 7));
    final again = await pumpDiary(
      tester,
      clock: clock.call,
      existing: fromFile(),
    );
    expect(find.text('Episode in progress'), findsOneWidget);
    expect(find.text('26:03:07'), findsOneWidget);
    expect(find.text('Is it still going?'), findsOneWidget);
    clock.forward(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('26:03:09'), findsOneWidget);
    expect((await again.onlyEpisode()).startedAt, testNow);
  });

  testWidgets('смяната на вида остава в хода и се маха', (tester) async {
    final diary = await started(tester);
    await diary.tapText('Plegia');
    clock.forward(const Duration(minutes: 10));
    await diary.tapText('Dystonia');
    expect((await diary.onlyEpisode()).type, EpisodeType.dystonia);
    expect(
      [for (final e in await diary.events()) e.value],
      ['plegia', 'dystonia'],
    );
    expect(find.text('Type: plegia'), findsOneWidget);
    expect(find.text('Changed to: dystonia'), findsOneWidget);

    await diary.tap(find.byTooltip('Remove: Changed to: dystonia'));
    expect((await diary.onlyEpisode()).type, EpisodeType.plegia);
    await diary.tapText('Undo');
    expect((await diary.onlyEpisode()).type, EpisodeType.dystonia);
  });

  testWidgets('части и смяна на страната', (tester) async {
    final diary = await started(tester);
    await diary.tapText('Switched sides');
    expect(find.text('First mark which side is affected.'), findsOneWidget);
    await diary.tapText('Left side');
    expect(await diary.parts(), BodySide.left.limbs);
    clock.forward(const Duration(minutes: 5));
    await diary.tapText('Switched sides');
    expect(await diary.parts(), BodySide.right.limbs);
    expect(find.text('Affected: left side'), findsOneWidget);
    expect(find.text('Switched sides: right side'), findsOneWidget);
  });

  testWidgets('сън, събуждане и как е след съня', (tester) async {
    final diary = await started(tester);
    await diary.tapText('Fell asleep');
    clock.forward(const Duration(minutes: 40));
    await diary.tapText('Woke up');
    expect(find.text('How is it after sleep?'), findsOneWidget);
    clock.forward(const Duration(minutes: 1));
    await diary.tapText('Gone');
    expect(find.text('How is it after sleep?'), findsNothing);
    expect(find.textContaining('If it has passed'), findsOneWidget);
    expect((await diary.onlyEpisode()).isOpen, isTrue);
    expect(
      [for (final e in await diary.events()) e.type],
      [
        EpisodeEventType.fellAsleep,
        EpisodeEventType.wokeUp,
        EpisodeEventType.afterSleep,
      ],
    );
  });

  testWidgets('болка и дишане: второ докосване е поправка', (tester) async {
    final diary = await started(tester);
    await diary.tapText('In pain');
    await diary.tapText('Trouble breathing or swallowing');
    var episode = await diary.onlyEpisode();
    expect((episode.pain, episode.breathing), (true, true));
    expect(
      find.text('The emergency card is at the top right.'),
      findsOneWidget,
    );
    await diary.tap(find.widgetWithText(ChoiceTile, 'In pain'));
    await diary.tapText('It was a mistake');
    episode = await diary.onlyEpisode();
    expect(episode.pain, isNull);
    expect((await diary.events()).single.type, EpisodeEventType.breathing);
  });

  testWidgets('лекарството се записва веднага, количеството се потвърждава', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.addPlanItem();
    await diary.tapText('Episode now');
    clock.forward(const Duration(minutes: 12));
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 3 ml');
    var given = (await diary.aid()).single;
    expect(given.givenAt, clock.now);
    expect(given.actualAmount, isNull);
    expect(find.textContaining('amount not confirmed'), findsOneWidget);

    await diary.tapText('Yes, 3 ml');
    expect((await diary.aid()).single.actualAmount, '3 ml');

    await diary.tapText('Change');
    await tester.enterText(find.byType(TextField), '2 ml');
    await diary.tapText('Save');
    given = (await diary.aid()).single;
    expect(given.actualAmount, '2 ml');
    expect(find.text('Given: Примерен продукт, 2 ml'), findsOneWidget);
  });

  testWidgets('без план: свободен текст и връзка към добавяне', (tester) async {
    final diary = await started(tester);
    await diary.tapText('Gave something for it');
    expect(
      find.text('Nothing has been entered for episodes yet.'),
      findsOneWidget,
    );
    expect(find.text('Add treatment'), findsOneWidget);
    await diary.tapText('Something else');
    expect((await diary.aid()).single.givenAt, testNow);
    await diary.tapText('Save');
    expect(find.text('Enter what you gave.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'музика');
    await diary.tapText('Save');
    expect((await diary.aid()).single.freeText, 'музика');
  });

  testWidgets('кислород: пускане, спиране, поносимост', (tester) async {
    final diary = await open(tester);
    await diary.addPlanItem(
      name: 'Кислород',
      category: PlanCategory.oxygen,
      amount: null,
      unit: null,
      flow: '4',
      minutes: '10',
    );
    await diary.tapText('Episode now');
    await diary.tapText('Gave something for it');
    await diary.tapText('Start oxygen, 4 L/min');
    expect(find.text('Per the plan: 10 min'), findsOneWidget);
    clock.forward(const Duration(minutes: 9));
    await diary.tapText('Oxygen stopped');
    await diary.tapText('Partly');
    final given = (await diary.aid()).single;
    expect(given.endedAt!.difference(given.givenAt).inMinutes, 9);
    expect(given.tolerance, Tolerance.partly);

    await diary.tapText('Gave something for it');
    await diary.tapText('Not at hand');
    expect(find.text('Oxygen not given. Not at hand'), findsOneWidget);
  });

  testWidgets('краят се пази и се отменя', (tester) async {
    final diary = await started(tester);
    clock.forward(const Duration(minutes: 25));
    await diary.tapText('Episode ended');
    expect((await diary.onlyEpisode()).endedAt, clock.now);
    expect(find.text('A few more questions'), findsOneWidget);
    await diary.tapText('It is still going');
    final episode = await diary.onlyEpisode();
    expect(episode.isOpen, isTrue);
    expect(episode.startedAt, testNow);
    expect(find.text('25:00'), findsOneWidget);
  });

  testWidgets('по-рано, заварено и друг час', (tester) async {
    final diary = await started(tester);
    await diary.tapText('15 min earlier');
    var episode = await diary.onlyEpisode();
    expect(testNow.difference(episode.startedAt).inMinutes, 15);
    expect(episode.startPrecision, StartPrecision.approximate);
    expect(find.text('15:00'), findsOneWidget);
    await diary.tapText('Found like this');
    episode = await diary.onlyEpisode();
    expect(episode.startPrecision, StartPrecision.found);
    expect(find.text('Start unknown, found at 14:05'), findsOneWidget);
  });

  testWidgets('два отворени пристъпа се виждат и отварят поотделно', (
    tester,
  ) async {
    final diary = await open(tester);
    final older = await diary.addEpisode(('2026-12-21', '20:00'), null);
    final newer = await diary.addEpisode(
      ('2026-12-22', '14:00'),
      null,
      type: EpisodeType.dystonia,
    );
    await tester.pumpAndSettle();
    expect(find.text('Episode in progress'), findsNWidgets(2));
    expect(find.text('Episode now'), findsNothing);
    await diary.go(EpisodeRoutes.liveOf(newer));
    await diary.tapText('Another episode is in progress');
    expect(find.text('Started 21.12, 20:00'), findsOneWidget);
    await diary.tapText('Episode ended');
    final left = (await diary.episodes()).where((e) => e.isOpen);
    expect(left.single.id, newer);
    expect(older, isNot(newer));
  });

  testWidgets('забравен пристъп: истинският час', (tester) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-21', '20:00'), null);
    await tester.pumpAndSettle();
    await diary.tapText('No, it has ended');
    await diary.tapText('Save the end');
    expect(find.text('Choose a time.'), findsOneWidget);
    expect((await diary.onlyEpisode()).isOpen, isTrue);
    // Полето се попълва направо, без въртене на часовника.
    tester
        .widgetList<TimeField>(find.byType(TimeField))
        .last
        .onChanged(at('2026-12-21', '21:30').time);
    await tester.pumpAndSettle();
    await diary.tapText('Save the end');
    final episode = await diary.onlyEpisode();
    expect(episode.end, at('2026-12-21', '21:30'));
    await diary.tapText('Done');
    expect(find.text('Episode now'), findsOneWidget);
  });

  testWidgets('забравен пристъп: „не знам кога“ не измисля край', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '01:00'), null);
    await tester.pumpAndSettle();
    await diary.tapText('No, it has ended');
    await diary.tapText("I don't know when it ended");
    final episode = await diary.onlyEpisode();
    expect(episode.isOpen, isFalse);
    expect(episode.isEndUnknown, isTrue);
    expect(episode.endedAt, episode.startedAt);
    expect(episode.ending, EpisodeEnding.notSeen);
    expect(find.text('Plegia, end not known'), findsOneWidget);
    // После може да се сетят за часа.
    expect(find.text('Save the end'), findsOneWidget);
  });

  testWidgets('„Още ли трае?“ се потвърждава, без да се затваря', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '01:00'), null);
    await tester.pumpAndSettle();
    await diary.tapText('Yes, still going');
    expect(find.text('Is it still going?'), findsNothing);
    expect((await diary.onlyEpisode()).isOpen, isTrue);
    clock.forward(const Duration(hours: 13));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Is it still going?'), findsOneWidget);
  });

  testWidgets('бутонът за видео е свързан', (tester) async {
    await started(tester);
    final tile = find.widgetWithText(ChoiceTile, 'Record video');
    expect(tester.widget<ChoiceTile>(tile).onTap, isNotNull);
    expect(find.text('This part is not ready yet.'), findsNothing);
  });

  testWidgets('количеството се показва на езика, а се пази както е въведено', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.addPlanItem(amount: '2,5', unit: DoseUnit.drops);
    await diary.tapText('Episode now');
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 2.5 drops');
    await diary.tapText('Yes, 2.5 drops');
    final stored = (await diary.aid()).single.actualAmount;
    expect(stored, startsWith('2,5 '));
    expect(find.text('Given: Примерен продукт, 2.5 drops'), findsOneWidget);
    // Поправка само на часа не пипа количеството.
    await diary.tapText('Change');
    await diary.tapText('Save');
    expect((await diary.aid()).single.actualAmount, stored);
  });
}
