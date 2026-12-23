// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_records.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/episode/episode_times.dart';
import 'package:ahc_diary/features/episode/move_episode.dart';
import 'package:ahc_diary/features/episode/tap_guard.dart';
import 'package:ahc_diary/features/treatment/plan_actions.dart';
import 'package:ahc_diary/features/video/unsaved_videos.dart';
import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at, zone;
import '../treatment/plan_support.dart' show planDraft;
import 'support.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));
final _bg = lookupAppLocalizations(const Locale('bg'));

/// По един тест за всяка точка от независимия преглед на записването.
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

  Future<void> set(WidgetTester tester, String label, Object value) async {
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

  group('1. неизвестен край и поправено начало', () {
    for (final (name, start) in [('по-рано', '08:00'), ('по-късно', '11:00')]) {
      testWidgets('$name: няма измислена продължителност', (tester) async {
        final diary = await open(tester);
        final id = await diary.actions.start(
          diary.childId,
          at('2026-12-22', '10:00'),
          endPrecision: EndPrecision.unknown,
        );
        await diary.actions.setStart(id, at('2026-12-22', start));
        final episode = await diary.onlyEpisode();
        expect(episode.endedAt, episode.startedAt);
        expect(episode.isDurationUnknown, isTrue);
      });
    }

    testWidgets('по-късно събитие остава последното известно', (tester) async {
      final diary = await started(tester);
      final id = (await diary.onlyEpisode()).id;
      clock.forward(const Duration(minutes: 30));
      await diary.actions.addEvent(id, EpisodeEventType.fellAsleep);
      await diary.actions.endUnknown(id);
      await diary.actions.setStart(id, at('2026-12-22', '14:00'));
      expect((await diary.onlyEpisode()).endedAt, clock.now);
    });
  });

  group('2. при гърч', () {
    testWidgets('без план: общият текст с избрания номер', (tester) async {
      final diary = await pumpDiary(
        tester,
        children: ['child-1'],
        settings: {'emergency.number': '911'},
      );
      await diary.tapText('Episode now');
      await diary.tapText('Seizure');
      expect(find.textContaining('call 911 without waiting'), findsOneWidget);
      expect(find.text('Call 911'), findsOneWidget);
      expect(find.textContaining('112'), findsNothing);
    });

    testWidgets('с план от лекаря: само той и набирането', (tester) async {
      final diary = await open(tester);
      await diary.container
          .read(childrenRepositoryProvider)
          .patch(
            diary.childId,
            const ChildrenCompanion(doctorPlan: Value('план-пример')),
          );
      await diary.tapText('Episode now');
      await diary.tapText('Seizure');
      expect(find.textContaining('план-пример'), findsOneWidget);
      expect(find.textContaining('5 minutes'), findsNothing);
      expect(find.text('Call 112'), findsOneWidget);
    });
  });

  group('3. второ докосване на „Боли“', () {
    testWidgets('„мина“ остава в хода с часа си', (tester) async {
      final diary = await started(tester);
      await diary.tapText('In pain');
      clock.forward(const Duration(minutes: 20));
      await diary.tapText('In pain');
      await diary.tapText('It passed');
      final events = await diary.events();
      expect([for (final e in events) e.value], [null, 'passed']);
      expect(events.last.happenedAt, clock.now);
      expect((await diary.onlyEpisode()).pain, isTrue);
      expect(find.text('In pain: passed'), findsOneWidget);
      final tile = find.widgetWithText(ChoiceTile, 'In pain');
      expect(tester.widget<ChoiceTile>(tile).selected, isFalse);
      // И пак може да заболи.
      clock.forward(const Duration(minutes: 5));
      await diary.tap(tile);
      expect(await diary.events(), hasLength(3));
    });

    testWidgets('„грешка беше“ маха реда, с „Отмени“', (tester) async {
      final diary = await started(tester);
      await diary.tapText('Trouble breathing or swallowing');
      await diary.tapText('Trouble breathing or swallowing');
      await diary.tapText('It was a mistake');
      expect(await diary.events(), isEmpty);
      expect((await diary.onlyEpisode()).breathing, isNull);
      await diary.tapText('Undo');
      expect(await diary.events(), hasLength(1));
      expect((await diary.onlyEpisode()).breathing, isTrue);
      expect(find.text('Undo'), findsNothing);
    });
  });

  testWidgets('4. махане от хода връща частите от последното останало', (
    tester,
  ) async {
    final diary = await started(tester);
    await diary.tapText('Left side');
    clock.forward(const Duration(minutes: 5));
    await diary.tapText('Switched sides');
    await diary.tap(find.byTooltip('Remove: Switched sides: right side'));
    expect(await diary.parts(), BodySide.left.limbs);
    await diary.tapText('Undo');
    expect(await diary.parts(), BodySide.right.limbs);
    await diary.tap(find.byTooltip('Remove: Switched sides: right side'));
    await diary.tap(find.byTooltip('Remove: Affected: left side'));
    expect(await diary.parts(), isEmpty);
  });

  testWidgets('4. след края поправените отделно части не се пипат', (
    tester,
  ) async {
    final diary = await started(tester);
    await diary.tapText('Left side');
    await diary.tapText('Episode ended');
    final episode = await diary.onlyEpisode();
    await diary.actions.changeParts(episode.id, BodySide.left.limbs, {
      BodyPart.face,
    }, log: false);
    await diary.actions.removeEvent((await diary.events()).single);
    expect(await diary.parts(), {BodyPart.face});
  });

  testWidgets('5. неуспешна бележка се казва и след затворен екран', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(
      ('2026-12-22', '10:00'),
      ('2026-12-22', '11:00'),
    );
    await tester.pumpAndSettle();
    await diary.push(EpisodeRoutes.details(id));
    await tester.ensureVisible(find.byType(TextField));
    await diary.refuse('episodes');
    await tester.enterText(find.byType(TextField), 'бележка');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Episode now'), findsOneWidget);
    expect(find.textContaining('could not be saved'), findsOneWidget);
  });

  testWidgets('5. „Готово“ не излиза при незаписана бележка', (tester) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(
      ('2026-12-22', '10:00'),
      ('2026-12-22', '11:00'),
    );
    await diary.push(EpisodeRoutes.details(id));
    await tester.ensureVisible(find.byType(TextField));
    await diary.refuse('episodes');
    await tester.enterText(find.byType(TextField), 'бележка');
    // Веднага, преди бележката да се е записала сама.
    await tester.ensureVisible(find.text('Done'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.textContaining('or leave with “Back”'), findsOneWidget);
  });

  testWidgets('6. скорошен край: „още продължава“ с „Отмени“', (tester) async {
    final diary = await started(tester);
    clock.forward(const Duration(minutes: 25));
    await diary.tapText('Episode ended');
    final end = clock.now;
    clock.forward(const Duration(minutes: 5));
    await diary.tapText('It is still going');
    expect((await diary.onlyEpisode()).isOpen, isTrue);
    await diary.tapText('Undo');
    final episode = await diary.onlyEpisode();
    expect(episode.endedAt, end);
    expect(episode.endPrecision, EndPrecision.exact);
    // Екранът на текущ пристъп води към затворения.
    await diary.tapText('Open');
    expect(find.text('Save the end'), findsNothing);
    expect(find.text('It is still going'), findsOneWidget);
  });

  testWidgets('6. край преди повече от час се потвърждава', (tester) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
    );
    await diary.push(EpisodeRoutes.details(id));
    await diary.tapText('It is still going');
    expect(find.textContaining('The end at 10:00'), findsOneWidget);
    await diary.tapText('Cancel');
    expect((await diary.onlyEpisode()).isOpen, isFalse);
    await diary.tapText('It is still going');
    await tester.tap(find.widgetWithText(TextButton, 'It is still going'));
    await tester.pumpAndSettle();
    expect((await diary.onlyEpisode()).isOpen, isTrue);
  });

  testWidgets('7. датата на края следва началото, докато не е избрана', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.tapText('Add a past episode');
    await set(tester, 'Time', const ClockTime(10, 0));
    await diary.tapText('I know when it ended');
    await set(tester, 'End time', const ClockTime(9, 0));
    // Началото се мести преди края: денят на края пак е същият.
    await set(tester, 'Time', const ClockTime(8, 0));
    await diary.tapText('Save');
    final episode = await diary.onlyEpisode();
    expect(episode.end, at('2026-12-22', '09:00'));
  });

  testWidgets('7. над 24 часа се пита и може да се поправи', (tester) async {
    final diary = await open(tester);
    await diary.tapText('Add a past episode');
    await set(tester, 'Date', Day(2026, 12, 19));
    await set(tester, 'Time', const ClockTime(10, 0));
    await diary.tapText('I know when it ended');
    await set(tester, 'End date', Day(2026, 12, 21));
    await set(tester, 'End time', const ClockTime(11, 0));
    await diary.tapText('Save');
    expect(find.text('Longer than 24 hours?'), findsOneWidget);
    await diary.tapText('Correct it');
    expect(await diary.episodes(), isEmpty);
    await diary.tapText('Save');
    await diary.tapText('Yes');
    expect((await diary.onlyEpisode()).end, at('2026-12-21', '11:00'));
  });

  testWidgets('7. поправка над 24 часа: отказът връща записаното', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(
      ('2026-12-20', '10:00'),
      ('2026-12-20', '11:00'),
    );
    await diary.push(EpisodeRoutes.details(id));
    await set(tester, 'End date', Day(2026, 12, 22));
    await diary.tapText('Correct it');
    expect((await diary.onlyEpisode()).end, at('2026-12-20', '11:00'));
    final field = tester
        .widgetList<DateField>(find.byType(DateField))
        .firstWhere((f) => f.label == 'End date');
    expect(field.value, Day(2026, 12, 20));
  });

  testWidgets('8. изминалото време се отрязва надолу', (tester) async {
    final diary = await open(tester);
    await diary.addPlanItem();
    await diary.tapText('Episode now');
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 3 ml');
    clock.forward(const Duration(minutes: 1, seconds: 50));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('1 min ago'), findsOneWidget);
  });

  testWidgets('9. „Не съм го дал“ е видимо и се отменя', (tester) async {
    final diary = await open(tester);
    await diary.addPlanItem();
    await diary.tapText('Episode now');
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 3 ml');
    expect(find.text('Yes, 3 ml'), findsOneWidget);
    await diary.tapText('I did not give it');
    expect(await diary.aid(), isEmpty);
    await diary.tapText('Undo');
    expect(await diary.aid(), hasLength(1));
  });

  testWidgets('10. „Заварих го така“ връща предишната точност', (tester) async {
    final diary = await started(tester);
    await diary.tapText('5 min earlier');
    await diary.tapText('Found like this');
    await diary.tapText('Found like this');
    expect(
      (await diary.onlyEpisode()).startPrecision,
      StartPrecision.approximate,
    );
  });

  testWidgets('10. поправка на приблизителен край остава приблизителна', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.actions.start(
      diary.childId,
      at('2026-12-22', '09:00'),
      end: at('2026-12-22', '10:00'),
      endPrecision: EndPrecision.approximate,
    );
    await diary.actions.setEnd(id, at('2026-12-22', '10:20'));
    expect((await diary.onlyEpisode()).endPrecision, EndPrecision.approximate);
  });

  testWidgets('11. „Нищо особено“ и фактор стоят заедно, с бележка', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addEpisode(
      ('2026-12-22', '09:00'),
      ('2026-12-22', '10:00'),
    );
    await diary.push(EpisodeRoutes.details(id));
    await diary.tapText('Nothing special');
    expect(find.textContaining('Both stay'), findsNothing);
    await diary.tapText('Bath, water');
    expect(find.textContaining('there is also: Bath, water'), findsOneWidget);
    // Нищо не изтрива другото.
    final exposures = await diary.container
        .read(exposuresRepositoryProvider)
        .forChild(diary.childId);
    expect(exposures, hasLength(1));
    expect((await diary.onlyEpisode()).beforeAnswer, BeforeAnswer.nothing);
  });

  testWidgets('поправка от подробностите на текущ пристъп влиза в хода', (
    tester,
  ) async {
    final diary = await started(tester);
    await diary.push(EpisodeRoutes.details((await diary.onlyEpisode()).id));
    await diary.tapText('Left side');
    await diary.tapText('Plegia');
    expect(
      [for (final e in await diary.events()) e.type],
      [EpisodeEventType.partsChanged, EpisodeEventType.typeChanged],
    );
  });

  testWidgets('13. точен край маха „Не видях“ от неизвестния', (tester) async {
    final diary = await started(tester);
    final id = (await diary.onlyEpisode()).id;
    clock.forward(const Duration(hours: 1));
    await diary.actions.endUnknown(id);
    expect((await diary.onlyEpisode()).ending, EpisodeEnding.notSeen);
    await diary.actions.setEnd(id, at('2026-12-22', '14:50'));
    expect((await diary.onlyEpisode()).ending, isNull);
  });

  testWidgets('13. смяна на страната при засегнати и двете', (tester) async {
    final diary = await started(tester);
    await diary.tapText('Both sides');
    await diary.tapText('Switched sides');
    expect(find.text('Both sides are already affected.'), findsOneWidget);
    expect(find.text('First mark which side is affected.'), findsNothing);
  });

  testWidgets('13. втори отворен пристъп се потвърждава', (tester) async {
    final diary = await open(tester);
    await diary.addEpisode(('2026-12-22', '14:00'), null);
    await tester.pumpAndSettle();
    await diary.tapText('Add a past episode');
    await diary.tapText('An hour ago');
    await diary.tapText('Still going');
    await diary.tapText('Save');
    expect(find.textContaining('It started at 14:00'), findsOneWidget);
    await diary.tapText('Cancel');
    expect(await diary.episodes(), hasLength(1));
    await diary.tapText('Save');
    await diary.tapText('Save a second one');
    expect(await diary.episodes(), hasLength(2));
  });

  testWidgets('13. край преди вече записано събитие', (tester) async {
    final diary = await started(tester);
    final id = (await diary.onlyEpisode()).id;
    clock.forward(const Duration(minutes: 30));
    await diary.actions.addEvent(id, EpisodeEventType.fellAsleep);
    await diary.actions.setEnd(id, at('2026-12-22', '14:40'));
    await diary.push(EpisodeRoutes.details(id));
    expect(
      find.textContaining('Recorded after the end: Fell asleep.'),
      findsOneWidget,
    );
  });

  testWidgets('14. второто от две бързи докосвания не стига до бутон', (
    tester,
  ) async {
    final diary = await open(tester);
    final button = tester.getRect(find.byType(BigActionButton));
    await tester.tapAt(button.center);
    // Екранът вече е отворен, а пръстът още е на същото място.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    for (final spot in [
      button.center,
      button.centerLeft + const Offset(40, 0),
      button.centerRight - const Offset(40, 0),
    ]) {
      await tester.tapAt(spot);
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
    final episode = await diary.onlyEpisode();
    expect(episode.startedAt, testNow);
    expect(episode.startPrecision, StartPrecision.seen);
    // „Отмени“ не застава там, където е бил големият бутон.
    final undo = tester.getRect(find.text('Undo'));
    expect(undo.overlaps(button), isFalse);
    // След изчакването екранът работи.
    await tester.pump(tapGuardTime);
    await tester.tap(find.text('5 min earlier'));
    await tester.pumpAndSettle();
    expect((await diary.onlyEpisode()).startedAt, isNot(testNow));
  });

  testWidgets('15. двойно докосване на лекарство не потвърждава дозата', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.addPlanItem();
    await diary.tapText('Episode now');
    await diary.tapText('Gave something for it');
    await tester.pump(tapGuardTime);
    final spot = tester.getCenter(find.text('Примерен продукт, 3 ml'));
    await tester.tapAt(spot);
    await tester.pump(const Duration(milliseconds: 100));
    final confirm = find.text('Yes, 3 ml');
    await tester.tap(confirm, warnIfMissed: false);
    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    expect((await diary.aid()).single.actualAmount, isNull);
    await diary.tap(confirm);
    expect((await diary.aid()).single.actualAmount, '3 ml');
  });

  testWidgets('два вида в хода: „Смесен“ и в кратките въпроси', (tester) async {
    final diary = await started(tester);
    await diary.tapText('Plegia');
    await diary.tapText('Dystonia');
    await diary.tapText('Episode ended');
    expect(find.text('A few more questions'), findsOneWidget);
    expect(find.textContaining('choose “Mixed”'), findsOneWidget);
  });

  testWidgets('промяна „от утре“: днес старата доза, утре новата', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addPlanItem();
    final items = diary.container.read(planItemsRepositoryProvider);
    await diary.container
        .read(planActionsProvider)
        .change(
          lookupAppLocalizations(const Locale('en')),
          (await items.byId(id))!,
          planDraft(amount: '5', unit: DoseUnit.ml, times: ''),
          changedOn: Day(2026, 12, 23),
          startedOn: null,
        );
    await diary.tapText('Episode now');
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 3 ml');
    await diary.tapText('Yes, 3 ml');
    expect((await diary.aid()).single.actualAmount, '3 ml');

    clock.forward(const Duration(days: 1));
    diary.container.invalidate(todayProvider);
    await tester.pumpAndSettle();
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 5 ml');
    await diary.tapText('Yes, 5 ml');
    expect(
      {for (final given in await diary.aid()) given.actualAmount},
      {'3 ml', '5 ml'},
    );
  });

  testWidgets('по-късна поправка в плана не сменя вече даденото', (
    tester,
  ) async {
    final diary = await open(tester);
    final id = await diary.addPlanItem();
    await diary.tapText('Episode now');
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 3 ml');
    await diary.container
        .read(planItemsRepositoryProvider)
        .patch(
          id,
          const PlanItemsCompanion(name: Value('Ново име'), amount: Value('9')),
        );
    await tester.pumpAndSettle();
    expect(find.text('Yes, 3 ml'), findsOneWidget);
    expect(find.text('Given: Примерен продукт'), findsOneWidget);
    expect(find.textContaining('9 ml'), findsNothing);
  });

  testWidgets('двусмислено число в дадено количество се пита', (tester) async {
    final diary = await open(tester);
    await diary.addPlanItem();
    await diary.tapText('Episode now');
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 3 ml');
    await diary.tapText('I gave a different amount');
    await tester.enterText(find.byType(TextField), '1,000 ml');
    await diary.tapText('Save');
    expect((await diary.aid()).single.actualAmount, isNull);
    expect(find.textContaining('can be read in two ways'), findsWidgets);
    await diary.tap(
      find
          .byType(ChoicePill)
          .at(
            tester
                .widgetList<ChoicePill>(find.byType(ChoicePill))
                .toList()
                .indexWhere((pill) => pill.label == '1000'),
          ),
    );
    await diary.tapText('Save');
    expect((await diary.aid()).single.actualAmount, '1000 ml');
  });

  testWidgets('изтриване и „Отмени“ връщат всичко към пристъпа', (
    tester,
  ) async {
    final diary = await open(tester);
    await diary.addPlanItem();
    await diary.tapText('Episode now');
    await diary.tapText('Left side');
    await diary.tapText('Fell asleep');
    await diary.tapText('Gave something for it');
    await diary.tapText('Примерен продукт, 3 ml');
    final before = (
      {for (final e in await diary.events()) e.id},
      await diary.parts(),
      {for (final a in await diary.aid()) a.id},
    );
    expect(before.$1, hasLength(2));
    await diary.tapText('Delete record');
    expect(await diary.episodes(), isEmpty);
    expect(await diary.events(), isEmpty);
    expect(await diary.parts(), isEmpty);
    expect(await diary.aid(), isEmpty);
    await diary.tapText('Undo');
    expect(await diary.episodes(), hasLength(1));
    expect({for (final e in await diary.events()) e.id}, before.$1);
    expect(await diary.parts(), before.$2);
    expect({for (final a in await diary.aid()) a.id}, before.$3);
  });

  group('преместване при друго дете', () {
    Future<(TestDiary, String, String)> recorded(WidgetTester tester) async {
      final diary = await pumpDiary(
        tester,
        children: ['child-1', 'child-2'],
        clock: clock.call,
      );
      final other = (await diary.container.read(childrenProvider.future)).last;
      await diary.addPlanItem();
      await diary.tapText('Episode now');
      await diary.tapText('Left side');
      await diary.tapText('Gave something for it');
      await diary.tapText('Примерен продукт, 3 ml');
      await diary.tapText('Yes, 3 ml');
      final episode = await diary.onlyEpisode();
      final attachments = AttachmentsRepository(
        diary.database,
        diary.container.read(recordStampProvider),
      );
      final video = await attachments.add(
        AttachmentsCompanion(
          childId: Value(episode.childId),
          episodeId: Value(episode.id),
          kind: const Value(AttachmentKind.video),
          fileName: const Value('video-1'),
          byteSize: const Value(10),
          takenAt: Value(clock.now),
          takenAtOffset: const Value(120),
        ),
      );
      await diary.actions.addEvent(episode.id, EpisodeEventType.video, video);
      await diary.container
          .read(exposuresRepositoryProvider)
          .setFactor(
            episode.childId,
            episode.start.day,
            Factor.water.name,
            present: true,
          );
      await diary.push(EpisodeRoutes.details(episode.id));
      return (diary, episode.childId, other.id);
    }

    testWidgets('всичко към пристъпа отива, денят остава', (tester) async {
      final (diary, first, second) = await recorded(tester);
      final old = await diary.onlyEpisode();
      await diary.tapText(_en.episodeMove);
      expect(find.textContaining('are not moved'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      expect(find.text('Moved to child-2.'), findsOneWidget);

      final read = diary.container.read;
      final episodes = read(episodesRepositoryProvider);
      final attachments = AttachmentsRepository(
        diary.database,
        read(recordStampProvider),
      );
      expect(await episodes.forChild(first), isEmpty);
      expect(await episodes.events.forChild(first), isEmpty);
      expect(await episodes.aid.forChild(first), isEmpty);
      expect(await attachments.forChild(first), isEmpty);

      final moved = (await episodes.forChild(second)).single;
      expect(moved.startedAt, old.startedAt);
      expect(moved.isOpen, isTrue);
      expect({
        for (final row in await episodes.parts.forChild(second)) row.part,
      }, BodySide.left.limbs);
      final given = (await episodes.aid.forChild(second)).single;
      expect(given.planItemId, isNull);
      expect(given.productName, 'Примерен продукт');
      expect(given.doseAmount, '3');
      expect(given.freeText, isNull);
      expect(given.actualAmount, '3 ml');
      final video = (await attachments.forChild(second)).single;
      expect(video.fileName, 'video-1');
      expect(video.episodeId, moved.id);
      final events = await episodes.events.forChild(second);
      expect(
        events.firstWhere((e) => e.type == EpisodeEventType.video).value,
        video.id,
      );
      // Факторът за деня не се мести.
      final exposures = read(exposuresRepositoryProvider);
      expect(await exposures.forChild(first), hasLength(1));
      expect(await exposures.forChild(second), isEmpty);

      // Текущ пристъп: избира се другото дете и се отваря неговият запис.
      expect(find.text('child-2: episode'), findsOneWidget);
      expect(read(settingsProvider).activeChildId, second);

      await diary.tapText('Undo');
      expect(await episodes.forChild(second), isEmpty);
      expect((await episodes.forChild(first)).single.id, old.id);
      expect(await episodes.events.forChild(first), hasLength(2));
      expect((await episodes.aid.forChild(first)).single.planItemId, isNotNull);
      expect(await attachments.forChild(first), hasLength(1));
      expect(find.text('child-1: episode'), findsOneWidget);
      expect(read(settingsProvider).activeChildId, first);
    });

    testWidgets('„Отмени“ след нови записи ги връща с пристъпа', (
      tester,
    ) async {
      final (diary, first, second) = await recorded(tester);
      await diary.tapText(_en.episodeMove);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      await diary.tapText('Fell asleep');
      await diary.tapText('Undo');
      final episodes = diary.container.read(episodesRepositoryProvider);
      expect(await episodes.forChild(second), isEmpty);
      expect(await episodes.forChild(first), hasLength(1));
      expect([
        for (final e in await episodes.events.forChild(first)) e.type,
      ], contains(EpisodeEventType.fellAsleep));
      expect(await episodes.aid.forChild(first), hasLength(1));
    });

    testWidgets('две бързи „Отмени“ след нов запис: един пристъп', (
      tester,
    ) async {
      final (diary, first, second) = await recorded(tester);
      await diary.tapText(_en.episodeMove);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      await diary.tapText('Fell asleep');
      await tester.pump(tapGuardTime);
      await tester.ensureVisible(find.text('Undo'));
      await tester.pumpAndSettle();
      final undo = tester.getCenter(find.text('Undo'));
      await tester.tapAt(undo);
      await tester.tapAt(undo);
      await tester.pumpAndSettle();
      final episodes = diary.container.read(episodesRepositoryProvider);
      expect(await episodes.forChild(first), hasLength(1));
      expect(await episodes.forChild(second), isEmpty);
    });

    testWidgets('повторено връщане не възкресява стария запис', (tester) async {
      final (diary, first, second) = await recorded(tester);
      final read = diary.container.read;
      final episodes = read(episodesRepositoryProvider);
      final mover = read(moveEpisodeProvider);
      final old = await diary.onlyEpisode();
      final record = read(episodeRecordProvider(old.id)).value!;
      final moved = await mover.move(record, second);
      final before = await mover.trace(moved);
      await diary.actions.addEvent(moved, EpisodeEventType.fellAsleep);
      // И поправеният час не заблуждава.
      await diary.actions.startEarlier(moved, 5);
      Future<String> undo() => mover.undo(
        moved: moved,
        originalId: old.id,
        originalChild: first,
        before: before,
      );
      final back = await undo();
      expect(await undo(), back);
      expect((await episodes.forChild(first)).single.id, back);
      expect(back, isNot(old.id));
    });

    void leaveVideo(TestDiary diary, Episode episode) =>
        diary.container
            .read(unsavedVideosProvider.notifier)
            .state = UnsavedVideosState(
          videos: [
            UnsavedVideo(
              episode: episode,
              file: File('няма-такъв.mp4'),
              takenAt: episode.start,
              duration: const Duration(seconds: 5),
            ),
          ],
        );

    testWidgets('незаписано видео спира местенето', (tester) async {
      final (diary, first, second) = await recorded(tester);
      leaveVideo(diary, await diary.onlyEpisode());
      await tester.pump();
      await diary.tapText(_en.episodeMove);
      expect(find.textContaining('Save the video first'), findsOneWidget);
      final episodes = diary.container.read(episodesRepositoryProvider);
      expect(await episodes.forChild(first), hasLength(1));
      expect(await episodes.forChild(second), isEmpty);
    });

    testWidgets('незаписано видео спира и „Отмени“', (tester) async {
      final (diary, first, second) = await recorded(tester);
      await diary.tapText(_en.episodeMove);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      final episodes = diary.container.read(episodesRepositoryProvider);
      leaveVideo(diary, (await episodes.forChild(second)).single);
      await tester.pump();
      await diary.tapText('Undo');
      expect(find.textContaining('Save the video first'), findsOneWidget);
      expect(await episodes.forChild(second), hasLength(1));
      expect(await episodes.forChild(first), isEmpty);
      expect(find.text('Moved to child-2.'), findsOneWidget);
    });

    testWidgets('„Назад“ след местене през „Друг час“ води до „Днес“', (
      tester,
    ) async {
      final diary = await pumpDiary(
        tester,
        children: ['child-1', 'child-2'],
        clock: clock.call,
      );
      await diary.tapText('Episode now');
      await diary.tapText('Another time');
      await diary.tapText(_en.episodeMove);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      expect(find.text('child-2: episode'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('No episode in progress'), findsNothing);
      expect(find.text('Episode in progress'), findsOneWidget);
    });

    testWidgets('бутонът е и на екрана на текущия пристъп', (tester) async {
      final (diary, first, second) = await recorded(tester);
      await diary.go(EpisodeRoutes.liveOf((await diary.onlyEpisode()).id));
      await diary.tapText(_en.episodeMove);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      expect(find.text('child-2: episode'), findsOneWidget);
      expect(first, isNot(second));
    });

    testWidgets('непотвърдено количество се иска преди местене', (
      tester,
    ) async {
      final diary = await pumpDiary(
        tester,
        children: ['child-1', 'child-2'],
        clock: clock.call,
      );
      await diary.addPlanItem();
      await diary.tapText('Episode now');
      await diary.tapText('Gave something for it');
      await diary.tapText('Примерен продукт, 3 ml');
      await diary.tapText(_en.episodeMove);
      expect(
        find.textContaining('First confirm how much you gave: Примерен'),
        findsOneWidget,
      );
      expect(find.textContaining('are not moved'), findsNothing);
      expect((await diary.onlyEpisode()).isOpen, isTrue);
    });

    testWidgets('наблюденията се местят без връзка към чуждия план', (
      tester,
    ) async {
      final (diary, first, second) = await recorded(tester);
      final observations = ObservationsRepository(
        diary.database,
        diary.container.read(recordStampProvider),
      );
      final item =
          (await diary.container
                  .read(planItemsRepositoryProvider)
                  .forChild(first))
              .single;
      await observations.add(
        ObservationsCompanion(
          childId: Value(first),
          episodeId: Value((await diary.onlyEpisode()).id),
          planItemId: Value(item.id),
          day: Value(Day(2026, 12, 22)),
          kind: const Value(ObservationKind.temperature),
          numericValue: const Value(37),
        ),
      );
      await diary.tapText(_en.episodeMove);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      final moved = (await observations.forChild(second)).single;
      expect(moved.planItemId, isNull);
      expect(moved.numericValue, 37);
      expect(await observations.forChild(first), isEmpty);
    });

    testWidgets('преместеното има отделни име и количество', (tester) async {
      final (diary, _, second) = await recorded(tester);
      await diary.tapText(_en.episodeMove);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      expect(find.text('Примерен продукт, 3 ml'), findsWidgets);
      await diary.tapText('Change');
      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(2));
      await tester.enterText(fields.first, 'Друго име');
      await tester.enterText(fields.last, '2 ml');
      await diary.tapText('Save');
      final given =
          (await diary.container
                  .read(episodesRepositoryProvider)
                  .aid
                  .forChild(second))
              .single;
      expect((given.productName, given.actualAmount), ('Друго име', '2 ml'));
    });

    for (final (language, move, stop, on, start) in [
      (
        AppLanguage.english,
        _en.episodeMove,
        'Oxygen stopped',
        'Started: Oxygen, 4 L/min',
        'Episode now',
      ),
      (
        AppLanguage.bulgarian,
        _bg.episodeMove,
        'Спрях кислорода',
        'Пуснат: Кислород, 4 л/мин',
        'Пристъп сега',
      ),
    ]) {
      testWidgets('кислородът остава кислород: ${language.code}', (
        tester,
      ) async {
        final diary = await pumpDiary(
          tester,
          language: language,
          children: ['child-1', 'child-2'],
          clock: clock.call,
        );
        final item = await diary.addPlanItem(
          name: 'Oxygen',
          category: PlanCategory.oxygen,
          amount: null,
          unit: null,
          flow: '4',
          minutes: '10',
        );
        await diary.tapText(start);
        final episode = await diary.onlyEpisode();
        final read = diary.container.read;
        final product = await read(planItemsRepositoryProvider).byId(item);
        final given = await diary.actions.give(
          episode,
          episode.start,
          item: product,
        );
        final aid = read(episodesRepositoryProvider).aid;
        await aid.patch(
          given,
          AidGivenTableCompanion(
            actualAmount: Value(
              language == AppLanguage.english ? '4 L/min' : '4 л/мин',
            ),
          ),
        );
        await tester.pumpAndSettle();
        await diary.tapText(move);
        await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
        await tester.pumpAndSettle();
        expect(find.text(on), findsOneWidget);
        clock.forward(const Duration(minutes: 6));
        await diary.tapText(stop);
        final moved = (await aid.forChild(diary.childId)).single;
        expect(moved.endedAt, clock.now);
        expect(moved.planItemId, isNull);
      });
    }

    testWidgets('с едно дете няма бутон', (tester) async {
      final diary = await started(tester);
      final id = (await diary.onlyEpisode()).id;
      await diary.push(EpisodeRoutes.details(id));
      expect(find.text(_en.episodeMove), findsNothing);
    });

    testWidgets('при отказ нищо не е преместено наполовина', (tester) async {
      final (diary, first, second) = await recorded(tester);
      await diary.refuse('aid_given');
      await diary.tapText(_en.episodeMove);
      await tester.tap(find.widgetWithText(OutlinedButton, 'child-2'));
      await tester.pumpAndSettle();
      final episodes = diary.container.read(episodesRepositoryProvider);
      expect(await episodes.forChild(second), isEmpty);
      expect(await episodes.forChild(first), hasLength(1));
      expect(find.textContaining('could not be saved'), findsOneWidget);
    });
  });

  testWidgets('отказан край: пристъпът остава текущ', (tester) async {
    final diary = await started(tester);
    await diary.refuse('episodes');
    await diary.tapText('Episode ended');
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect((await diary.onlyEpisode()).isOpen, isTrue);
    expect(find.text('child-1: episode'), findsOneWidget);
  });

  test('пролетна смяна: несъществуващият час и продължителността', () {
    // 29.03.2026: в 03:00 става 04:00.
    final start = at('2026-03-29', '02:30');
    final end = pickedMoment(
      zone,
      Day(2026, 3, 29),
      const ClockTime(4, 30),
      notBefore: start.utc,
    );
    expect(end.utc.difference(start.utc), const Duration(hours: 1));
    final missing = pickedMoment(
      zone,
      Day(2026, 3, 29),
      const ClockTime(3, 30),
      notBefore: start.utc,
    );
    expect(missing.time, const ClockTime(4, 30));
    expect(missing.utc.isAfter(start.utc), isTrue);
  });
}
