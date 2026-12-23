// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:typed_data';
import 'dart:ui';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/history_link.dart';
import 'package:ahc_diary/features/reports/chart/chart_view.dart';
import 'package:ahc_diary/features/reports/report/report_output.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/reports/timeline_tab.dart';
import 'package:ahc_diary/features/reports/widgets/report_widgets.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import 'sample_diary.dart';

import 'package:ahc_diary/l10n/app_localizations.dart';

final _en = lookupAppLocalizations(const Locale('en'));

class _FakeOutput implements ReportOutput {
  final sent = <String>[];
  Uint8List? bytes;

  @override
  Future<void> printPdf(Uint8List bytes, String fileName) async {
    this.bytes = bytes;
    sent.add('print $fileName');
  }

  @override
  Future<void> sharePdf(Uint8List bytes, String fileName, Rect origin) async {
    this.bytes = bytes;
    sent.add('share $fileName');
  }

  @override
  Future<void> cleanUp() async {}
}

Future<(TestDiary, SampleDiary)> pumpSample(
  WidgetTester tester, {
  int days = 100,
  bool openEpisode = false,
  AppLanguage language = AppLanguage.english,
  ThemeChoice theme = ThemeChoice.light,
  double textScale = 1,
  Size size = const Size(390, 844),
  ReportOutput? output,
  bool details = false,
}) async {
  final diary = await pumpDiary(
    tester,
    language: language,
    theme: theme,
    textScale: textScale,
    size: size,
    children: ['Първо'],
    // Истинският изход търси служебни папки и плъгин.
    overrides: [
      reportOutputProvider.overrideWithValue(output ?? _FakeOutput()),
    ],
  );
  final child = (await diary.container.read(childrenProvider.future)).single;
  final sample = SampleDiary(
    days: days,
    childId: child.id,
    openEpisode: openEpisode,
  );
  if (details) {
    sample
      ..addDetails()
      ..addChainAndAnswers()
      ..addGivenDetails();
  }
  await sample.saveTo(diary.database);
  await tester.pumpAndSettle();
  return (diary, sample);
}

/// Дневник само с посочените записи.
Future<TestDiary> pumpWith(
  WidgetTester tester,
  SampleDiary Function(String childId) build,
) async {
  final diary = await pumpDiary(
    tester,
    children: ['Първо'],
    overrides: [reportOutputProvider.overrideWithValue(_FakeOutput())],
  );
  final child = (await diary.container.read(childrenProvider.future)).single;
  await build(child.id).saveTo(diary.database);
  await tester.pumpAndSettle();
  return diary;
}

/// Хранилището не допуска промяна на пациент; внасянето пише направо.
Future<String> _addPatient(TestDiary diary) async {
  const id = 'patient-1';
  await diary.database
      .into(diary.database.children)
      .insert(
        ChildrenCompanion.insert(
          id: id,
          createdAt: testNow,
          updatedAt: testNow,
          revision: 1,
          deviceId: 'device',
          name: 'Пациент',
          birthDate: Day(2022, 1, 1),
          avatarColor: 1,
          origin: const Value(ChildOrigin.patient),
          archiveDate: Value(Day(2026, 12, 20)),
        ),
      );
  return id;
}

void main() {
  setUpAll(loadAppFonts);

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('екраните с данни: ${language.code}, ${theme.name}, '
            '${(scale * 100).round()} % текст, ширина 320', (tester) async {
          final (diary, _) = await pumpSample(
            tester,
            openEpisode: true,
            details: true,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 640),
          );
          void check(String where) {
            expect(tester.takeException(), isNull, reason: where);
            expectWholeWords(tester, where);
          }

          await diary.go(ReportsRoutes.reports);
          check('календар');
          final tabs = find.byType(Tab);
          for (final index in [1, 2]) {
            await tester.ensureVisible(tabs.at(index));
            await tester.tap(tabs.at(index));
            await tester.pumpAndSettle();
            check('раздел $index');
            if (index == 1) {
              final change = find.byIcon(Icons.expand_more).first;
              await tester.ensureVisible(change);
              await tester.tap(change);
              await tester.pumpAndSettle();
              expect(find.byType(BeforeAfterCard), findsOneWidget);
              check('преди и след');
            }
          }
          await diary.go(ReportsRoutes.doctorReport);
          check('отчет');
          for (final day in [Day(2026, 12, 22), Day(2026, 12, 1)]) {
            await diary.go(ReportsRoutes.day(day));
            check('ден $day');
          }
        });
      }
    }
  }

  testWidgets('календарът различава ден без запис от ден без пристъп', (
    tester,
  ) async {
    final (diary, sample) = await pumpSample(tester, openEpisode: true);
    await diary.go(ReportsRoutes.reports);
    final index = sample.sources.index;
    final month = daysBetween(Day(2026, 12, 1), Day(2026, 12, 22));
    final cells = tester.widgetList<DayCell>(find.byType(DayCell)).toList();
    expect(cells, hasLength(22));
    for (final (number, day) in month.indexed) {
      final cell = cells[number];
      expect(
        cell.level == HeatLevel.noData,
        index.category(day) == DayCategory.noData,
        reason: '$day',
      );
      if (index.category(day) == DayCategory.withoutEpisode) {
        expect(cell.value, '0');
        expect(cell.semanticLabel, contains('no episodes, confirmed'));
      }
    }
    expect(cells.where((c) => c.level == HeatLevel.noData), isNotEmpty);
    expect(cells.last.value, startsWith('≥'));
    expect(cells.last.semanticLabel, contains('at least'));
    final counts = index.counts(month);
    expect(find.text('${counts.withData} of 22'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    await tester.tap(find.text('Weakness through the day').first);
    await tester.pumpAndSettle();
    final states = tester.widgetList<DayCell>(find.byType(DayCell)).toList();
    for (final (number, cell) in states.indexed) {
      final state = index.stateOn(
        Day(2026, 11, 1 + number),
        StateKind.weakness,
      );
      expect(cell.level, HeatLevel.ofState(state?.grade));
    }
  });

  testWidgets('ден без запис: „нямаше“ се записва и се отменя', (tester) async {
    final (diary, sample) = await pumpSample(tester);
    final index = sample.sources.index;
    final missing = daysBetween(
      index.firstDay,
      Day(2026, 12, 21),
    ).firstWhere((day) => index.category(day) == DayCategory.noData);
    await diary.push(ReportsRoutes.day(missing));
    expect(find.text('No episode data for this day'), findsOneWidget);
    await tester.tap(find.text('I remember: no episodes'));
    await tester.pumpAndSettle();
    expect(find.text(_en.reportsDayNoneConfirmed), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('No episode data for this day'), findsOneWidget);
  });

  testWidgets('приемите за деня са поотделно по часове', (tester) async {
    final (diary, sample) = await pumpSample(tester);
    final item = sample.items.first;
    // Ден, в който единият прием е пропуснат, а другият е даден.
    final missed = sample.intakes.firstWhere(
      (i) =>
          i.planItemId == item.id &&
          i.status == IntakeStatus.missed &&
          sample.intakes.any(
            (o) =>
                o.planItemId == item.id &&
                o.day == i.day &&
                o.status == IntakeStatus.given,
          ),
    );
    await diary.push(ReportsRoutes.day(missed.day));
    for (final time in item.times) {
      expect(
        find.textContaining(
          '${item.name}, $time, ${time.hour == 8 ? 1 : 2} tabs.: '
          '${time == missed.plannedTime ? 'missed' : 'given'}',
          findRichText: true,
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('ден, в който продуктът не се дължи, е без ред за него', (
    tester,
  ) async {
    final (diary, _) = await pumpSample(tester);
    final second = find.textContaining(
      'Примерен продукт 2',
      findRichText: true,
    );
    // Дължи се в понеделник и четвъртък.
    await diary.push(ReportsRoutes.day(Day(2026, 12, 21)));
    expect(second, findsOneWidget);
    await diary.go(ReportsRoutes.day(Day(2026, 12, 22)));
    expect(second, findsNothing);
  });

  testWidgets('неизвестен край: отчет, календар, графика и ден', (
    tester,
  ) async {
    final diary = await pumpDiary(
      tester,
      children: ['Първо'],
      overrides: [reportOutputProvider.overrideWithValue(_FakeOutput())],
    );
    final child = (await diary.container.read(childrenProvider.future)).single;
    await SampleDiary.unknownEnd(childId: child.id).saveTo(diary.database);
    await tester.pumpAndSettle();

    await diary.push(ReportsRoutes.doctorReport);
    expect(find.text('40 min'), findsOneWidget);
    // Общо по вид и часовете по страна: и двете са „поне“.
    expect(find.text('at least 1 h 20 min'), findsNWidgets(2));
    expect(
      find.text('Ended within 30 min: 1 of 2 with a known end.'),
      findsOneWidget,
    );
    expect(find.textContaining('With an unknown end: 1.'), findsOneWidget);

    await diary.go(ReportsRoutes.reports);
    final cell = tester
        .widgetList<DayCell>(find.byType(DayCell))
        .firstWhere((cell) => cell.top == '16');
    expect(cell.value, '>0');
    expect(cell.level, HeatLevel.one);
    expect(cell.semanticLabel, contains('end not known'));
    expect(find.text('at least 1.3 h'), findsOneWidget);

    await diary.push(ReportsRoutes.day(Day(2026, 12, 16)));
    expect(find.text('Plegia, end not known'), findsOneWidget);
  });

  testWidgets('днес без запис не може да се затвори като „нямаше“', (
    tester,
  ) async {
    final (diary, _) = await pumpSample(tester);
    await diary.push(ReportsRoutes.day(Day(2026, 12, 22)));
    expect(find.text('No episode data for this day'), findsOneWidget);
    expect(find.text('I remember: no episodes'), findsNothing);
  });

  testWidgets('„преди и след“: само бройките от правилото, без проценти', (
    tester,
  ) async {
    final (diary, sample) = await pumpSample(tester);
    await diary.go(ReportsRoutes.reports);
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    final change = sample.planChanges.last;
    final tile = find.byIcon(Icons.expand_more).last;
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    final expected = countBeforeAfter(
      change.changedOn,
      records: sample.records,
      context: sample.context,
    );
    final card = find.byType(BeforeAfterCard);
    final texts = tester
        .widgetList<Text>(
          find.descendant(of: card, matching: find.byType(Text)),
        )
        .map((text) => text.data ?? '')
        .toList();
    void row(String label, int before, int after) {
      final at = texts.indexOf(label);
      expect(at, isNot(-1), reason: label);
      expect(texts.sublist(at + 1, at + 3), ['$before', '$after']);
    }

    row('Days in period', expected.before.days, expected.after.days);
    row('Episodes', expected.before.episodes, expected.after.episodes);
    void share(String label, String before, String after) {
      final at = texts.indexOf(label);
      expect(at, isNot(-1), reason: label);
      expect(texts.sublist(at + 1, at + 3), [before, after]);
    }

    share(
      'Days with a missed dose',
      '${expected.before.missedIntakeDays} of '
          '${expected.before.markedIntakeDays}',
      '${expected.after.missedIntakeDays} of '
          '${expected.after.markedIntakeDays}',
    );
    // Предишната промяна е 25 дни по-рано: казва се, без извод.
    expect(
      texts.any((t) => t.startsWith('In this period there is also another')),
      isTrue,
    );
    expect(texts.any((t) => t.startsWith('Illness and travel are')), isTrue);
    expect(expected.afterIsShort, isTrue);
    expect(texts.any((t) => t.contains('less than 4 weeks')), isTrue);
    expect(texts.any((t) => t.contains('%')), isFalse);
  });

  testWidgets('„преди и след“ без нито една отметка: няма данни, не нула', (
    tester,
  ) async {
    final diary = await pumpWith(
      tester,
      (childId) => SampleDiary.blank(childId: childId)
        ..addEntry('2026-11-01', EpisodeDayStatus.none)
        ..addDoseChange(2, '2026-12-01', '2 табл., 20:00'),
    );
    await diary.go(ReportsRoutes.reports);
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    final tile = find.byIcon(Icons.expand_more).first;
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    // Пропуснати приеми, слабост и скованост, преди и след.
    expect(
      find.descendant(
        of: find.byType(BeforeAfterCard),
        matching: find.text('no data'),
      ),
      findsNWidgets(6),
    );
  });

  testWidgets('дневникът намалява, докато се гледа стар период', (
    tester,
  ) async {
    final (diary, _) = await pumpSample(tester, days: 200);
    await diary.go(ReportsRoutes.reports);
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Earlier period'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Earlier period'));
    await tester.pumpAndSettle();
    final db = diary.database;
    for (final name in [
      'aid_given',
      'episode_parts',
      'episodes',
      'day_entries',
      'day_states',
      'exposures',
      'intakes',
    ]) {
      final table = db.allTables.firstWhere((t) => t.actualTableName == name);
      await db.delete(table).go();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: name);
    }
    expect(find.textContaining('22 December 2026 to'), findsOneWidget);
  });

  testWidgets('двама родители: един прием и видим знак', (tester) async {
    const morning = ClockTime(8, 0), evening = ClockTime(20, 0);
    final diary = await pumpWith(
      tester,
      (childId) => SampleDiary.blank(childId: childId)
        ..addIntake(0, '2026-12-14', morning, IntakeStatus.given)
        ..addIntake(0, '2026-12-14', morning, IntakeStatus.given, device: 'b')
        ..addIntake(0, '2026-12-14', evening, IntakeStatus.given)
        ..addIntake(
          0,
          '2026-12-14',
          evening,
          IntakeStatus.missed,
          device: 'b',
          version: 1,
        )
        ..addState('2026-12-14', StateKind.weakness, StateGrade.mild)
        ..addState(
          '2026-12-14',
          StateKind.weakness,
          StateGrade.severe,
          device: 'b',
          version: 1,
        ),
    );
    await diary.push(ReportsRoutes.day(Day(2026, 12, 14)));
    Finder line(String text) => find.textContaining(text, findRichText: true);
    expect(line('08:00, 1 tabs.: given (recorded by two'), findsOneWidget);
    expect(
      line('20:00, 2 tabs.: missed (two people recorded different'),
      findsOneWidget,
    );
    expect(
      line('Weakness through the day: severe / mild (two people answered'),
      findsOneWidget,
    );
  });

  testWidgets('пациент: различните отговори на двамата се виждат', (
    tester,
  ) async {
    final (diary, _) = await pumpSample(tester, days: 0);
    final id = await _addPatient(diary);
    final sample = SampleDiary.blank(childId: id, prefix: 'two')
      ..addEpisode('2026-12-09', '10:00', 40)
      ..addEntry(
        '2026-12-09',
        EpisodeDayStatus.allRecorded,
        author: 'Татко',
        sleep: 6.5,
        falls: 1,
        fatigue: StateGrade.mild,
      )
      ..addEntry(
        '2026-12-09',
        EpisodeDayStatus.mayHaveMissed,
        author: 'Мама',
        device: 'b',
        version: 1,
        sleep: 8,
        falls: 2,
        fatigue: StateGrade.mild,
      )
      ..addState(
        '2026-12-09',
        StateKind.weakness,
        StateGrade.mild,
        author: 'Татко',
      )
      ..addState(
        '2026-12-09',
        StateKind.weakness,
        StateGrade.severe,
        author: 'Мама',
        device: 'b',
        version: 1,
      );
    await sample.saveTo(diary.database);
    await tester.pumpAndSettle();
    await diary.push(ReportsRoutes.day(Day(2026, 12, 9), childId: id));
    for (final text in [
      'Answer about episodes: Мама – I may have missed some / '
          'Татко – All are recorded',
      'Weakness through the day: Мама – severe / Татко – mild',
      'Falls: Мама – 2 / Татко – 1',
      'Мама – 8.0 h / Татко – 6.5 h',
    ]) {
      expect(
        find.textContaining(text, findRichText: true),
        findsOneWidget,
        reason: text,
      );
    }
    // Еднаквото не се повтаря.
    expect(find.text('Fatigue: mild', findRichText: true), findsOneWidget);

    await diary.push(ReportsRoutes.doctorReportFor(id));
    for (final text in [
      'Мама – I may have missed some / Татко – All are recorded',
      'Weakness through the day: Мама – severe / Татко – mild',
      'Мама – 8.0 h / Татко – 6.5 h',
    ]) {
      expect(find.textContaining(text), findsOneWidget, reason: text);
    }
    expect(find.textContaining('mild / '), findsNothing);
  });

  group('двама за един ден', () {
    Future<void> open(
      WidgetTester tester,
      void Function(SampleDiary sample) fill,
    ) async {
      final (diary, _) = await pumpSample(tester, days: 0);
      final id = await _addPatient(diary);
      final sample = SampleDiary.blank(childId: id, prefix: 'pair');
      fill(sample);
      await sample.saveTo(diary.database);
      await tester.pumpAndSettle();
      await diary.push(ReportsRoutes.day(Day(2026, 12, 9), childId: id));
    }

    Finder line(String text) => find.textContaining(text, findRichText: true);

    testWidgets('„нямаше“ и „всички са записани“, без пристъп', (tester) async {
      await open(
        tester,
        (sample) => sample
          ..addEntry(
            '2026-12-09',
            EpisodeDayStatus.allRecorded,
            author: 'Татко',
          )
          ..addEntry(
            '2026-12-09',
            EpisodeDayStatus.none,
            author: 'Мама',
            device: 'b',
            version: 1,
          ),
      );
      expect(line('Мама – None / Татко – All are recorded'), findsOneWidget);
    });

    testWidgets('„нямаше“ и „може да съм пропуснал“: първи е броеният', (
      tester,
    ) async {
      await open(
        tester,
        (sample) => sample
          ..addEntry(
            '2026-12-09',
            EpisodeDayStatus.mayHaveMissed,
            author: 'Татко',
          )
          ..addEntry(
            '2026-12-09',
            EpisodeDayStatus.none,
            author: 'Мама',
            device: 'b',
            version: 1,
          ),
      );
      // По-нов е отговорът на Мама, а се брои пропуснатото.
      expect(
        line('Татко – I may have missed some / Мама – None'),
        findsOneWidget,
      );
      expect(line('the first one is counted'), findsOneWidget);
    });

    testWidgets('стар и нов телефон на един човек са един отговор', (
      tester,
    ) async {
      await open(
        tester,
        (sample) => sample
          ..addEntry('2026-12-09', null, author: 'Мама', sleep: 6, falls: 1)
          ..addEntry(
            '2026-12-09',
            null,
            author: 'мама ',
            device: 'b',
            version: 1,
            sleep: 8,
          ),
      );
      expect(line('Sleep: 8.0 h'), findsOneWidget);
      expect(line('6.0 h'), findsNothing);
      // Отговореното само на стария телефон остава.
      expect(line('Falls: 1'), findsOneWidget);
      expect(line('the first one is counted'), findsNothing);
    });

    testWidgets('два записа без име не са един човек', (tester) async {
      await open(
        tester,
        (sample) => sample
          ..addEntry('2026-12-09', null, sleep: 6)
          ..addEntry('2026-12-09', null, device: 'b', version: 1, sleep: 8),
      );
      expect(line('8.0 h / 6.0 h'), findsOneWidget);
    });

    testWidgets('бележките са с името на написалия', (tester) async {
      await open(
        tester,
        (sample) => sample
          ..addEntry('2026-12-09', null, author: 'Татко', note: 'падна')
          ..addEntry(
            '2026-12-09',
            null,
            author: 'Мама',
            device: 'b',
            version: 1,
            note: 'спа добре',
          ),
      );
      expect(find.text('Татко: падна\nМама: спа добре'), findsOneWidget);
    });
  });

  for (final (width, cell) in [(390.0, 48.0), (360.0, 48.0), (320.0, 45.7)]) {
    testWidgets('клетката на календара при ширина ${width.round()}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final (diary, _) = await pumpSample(tester, size: Size(width, 900));
      await diary.go(ReportsRoutes.reports);
      final day = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^1 December 2026')),
      );
      expect(day.rect.width, greaterThanOrEqualTo(cell));
      expect(day.rect.height, greaterThanOrEqualTo(48));
      if (width >= 336) {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
      expect(tester.takeException(), isNull);
      // Самият край на клетката, извън цветното поле, също отваря деня.
      final box = tester.getRect(find.byType(DayCell).first);
      await tester.tapAt(box.centerLeft - const Offset(1, 0));
      await tester.pumpAndSettle();
      expect(find.text('Tuesday, 1 December'), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('денят от друга година го казва; сън 0 часа е „0 h“', (
    tester,
  ) async {
    final diary = await pumpWith(
      tester,
      (childId) =>
          SampleDiary.blank(childId: childId)
            ..addEntry('2025-12-22', EpisodeDayStatus.none, sleep: 0),
    );
    await diary.push(ReportsRoutes.day(Day(2025, 12, 22)));
    expect(find.text('Monday, 22 December 2025'), findsOneWidget);
    expect(find.text('Sleep: 0 h', findRichText: true), findsOneWidget);
  });

  testWidgets('приблизителен час: „~“ в клетката, „about“ за четеца', (
    tester,
  ) async {
    final diary = await pumpWith(
      tester,
      (childId) => SampleDiary.unknownEnd(childId: childId, approximate: true),
    );
    await diary.go(ReportsRoutes.reports);
    final cells = {
      for (final cell in tester.widgetList<DayCell>(find.byType(DayCell)))
        cell.top: cell,
    };
    expect(cells['14']!.value, '~0.3');
    expect(
      cells['14']!.semanticLabel,
      '14 December 2026: about 20 min in episodes',
    );
    expect(cells['15']!.value, '1.0');
    expect(find.textContaining('~ about'), findsOneWidget);
  });

  testWidgets('пристъп на части и серия: календар и ден', (tester) async {
    final diary = await pumpWith(tester, (childId) {
      final sample = SampleDiary.blank(childId: childId);
      final first = sample.addEpisode('2026-12-14', '10:00', 60);
      return sample
        ..addEpisode('2026-12-14', '12:00', 30, continues: first.id)
        ..addEpisode('2026-12-15', '10:00', 20, approximateCount: 8)
        // Видът е сменен, след като е бил „Друго“ със свое име.
        ..addEpisode('2026-12-15', '14:00', 20, ownType: 'старо име')
        ..addEpisode(
          '2026-12-15',
          '16:00',
          20,
          type: EpisodeType.other,
          ownType: 'свое име',
        );
    });
    await diary.go(ReportsRoutes.reports);
    expect(
      find.textContaining('1 record, counted as one, with about 8 episodes'),
      findsOneWidget,
    );
    expect(
      find.textContaining('1 episode is recorded in parts'),
      findsOneWidget,
    );
    await diary.push(ReportsRoutes.day(Day(2026, 12, 14)));
    expect(find.textContaining('part 1 of 2'), findsOneWidget);
    expect(find.textContaining('part 2 of 2'), findsOneWidget);
    await diary.push(ReportsRoutes.day(Day(2026, 12, 15)));
    expect(find.textContaining('series, about 8'), findsOneWidget);
    expect(find.textContaining('старо име'), findsNothing);
    expect(find.textContaining('свое име'), findsOneWidget);
  });

  testWidgets('кратък гърч: минути в клетката и за екранния четец', (
    tester,
  ) async {
    final diary = await pumpWith(
      tester,
      (childId) =>
          SampleDiary.blank(childId: childId)
            ..addEpisode('2026-12-14', '10:00', 2, type: EpisodeType.seizure),
    );
    await diary.go(ReportsRoutes.reports);
    final cell = tester
        .widgetList<DayCell>(find.byType(DayCell))
        .firstWhere((cell) => cell.top == '14');
    expect(cell.value, '2 min');
    expect(cell.semanticLabel, '14 December 2026: 2 min in episodes');
    expect(find.text('0.0'), findsNothing);
  });

  testWidgets('факторите: числата, непотвърдените дни и един цвят', (
    tester,
  ) async {
    final diary = await pumpWith(tester, (childId) {
      final sample = SampleDiary.blank(childId: childId);
      // Десет дни: вода в първите шест, пристъп в три от тях и в един друг.
      for (var day = 1; day <= 10; day++) {
        final date = '2026-12-${day < 10 ? '0$day' : day}';
        sample.addEntry(
          date,
          day == 9 ? EpisodeDayStatus.mayHaveMissed : EpisodeDayStatus.none,
        );
        if (day <= 6) sample.addFactor(date, Factor.water);
        if (const {1, 2, 3, 8}.contains(day)) {
          sample.addEpisode(date, '10:00', 20);
        }
      }
      return sample;
    });
    await diary.go(ReportsRoutes.reports);
    // Плочките са с един цвят: зелено и червено биха били оценка.
    final tiles = tester.widgetList<DecoratedBox>(
      find.descendant(
        of: find.byType(FactGrid),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(tiles, hasLength(6));
    expect({
      for (final tile in tiles) (tile.decoration as BoxDecoration).color,
    }, hasLength(1));
    await tester.tap(find.text('Factors'));
    await tester.pumpAndSettle();
    expect(find.text('Bath, water'), findsOneWidget);
    expect(find.text('Days with this: episode on 3 of 6'), findsOneWidget);
    expect(find.text('Other days: episode on 1 of 4'), findsOneWidget);
    expect(
      find.textContaining('No record does not mean the factor was not'),
      findsOneWidget,
    );
    expect(
      find.textContaining('On 1 of the completed days it is not confirmed'),
      findsOneWidget,
    );
  });

  testWidgets('графиката: докосване и екранен четец казват деня', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final (diary, _) = await pumpSample(tester);
    await diary.go(ReportsRoutes.reports);
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    final chart = find.byType(ChartView);
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp('Hours of plegia')),
    );
    expect(node.label, contains('No data for'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.increase), isTrue);
    await tester.tapAt(tester.getTopLeft(chart) + const Offset(180, 60));
    await tester.pumpAndSettle();
    expect(find.text('Open this day'), findsOneWidget);
    expect(find.textContaining('Weakness through the day:'), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('отчетът: числата на екрана, печат и споделяне', (tester) async {
    final output = _FakeOutput();
    final (diary, sample) = await pumpSample(tester, output: output);
    await diary.push(ReportsRoutes.doctorReport);
    final index = sample.sources.index;
    final days = daysBetween(Day(2026, 9, 29), Day(2026, 12, 21));
    final counts = index.counts(days);
    expect(find.text('${counts.withData} of 84'), findsOneWidget);
    expect(find.text('${counts.withEpisode}'), findsWidgets);

    for (final (label, prefix) in [
      ('Print or save as PDF', 'print'),
      ('Share the PDF', 'share'),
    ]) {
      await tester.ensureVisible(find.text(label));
      await tester.runAsync(() async {
        await tester.tap(find.text(label));
        for (var i = 0; i < 100 && output.sent.isEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pumpAndSettle();
      expect(output.sent, ['$prefix Diary-2026-09-29-2026-12-21.pdf']);
      expect(String.fromCharCodes(output.bytes!.take(5)), '%PDF-');
      output.sent.clear();
    }

    await tester.ensureVisible(find.text('4 weeks'));
    await tester.tap(find.text('4 weeks'));
    await tester.pumpAndSettle();
    final month = index.counts(daysBetween(Day(2026, 11, 24), days.last));
    expect(find.text('${month.withData} of 28'), findsOneWidget);
  });

  testWidgets('отчет за друго дете: негови данни и само за четене', (
    tester,
  ) async {
    final (diary, _) = await pumpSample(tester);
    final other = await diary.container
        .read(childrenRepositoryProvider)
        .add(
          ChildrenCompanion(
            name: const Value('Друго'),
            birthDate: Value(Day(2022, 1, 1)),
            avatarColor: const Value(1),
          ),
        );
    final sample = SampleDiary(
      days: 50,
      childId: other,
      seed: 3,
      products: 0,
      changes: 0,
    );
    await sample.saveTo(diary.database);
    await diary.push(ReportsRoutes.doctorReportFor(other));
    expect(find.textContaining('Друго, 4 years'), findsOneWidget);
    final index = sample.sources.index;
    final counts = index.counts(daysBetween(index.firstDay, Day(2026, 12, 21)));
    expect(find.text('${counts.withData} of ${counts.days}'), findsOneWidget);
    expect(find.text('Other formats'), findsNothing);
    expect(diary.container.read(activeChildProvider).value?.name, 'Първо');

    for (final day in daysBetween(index.firstDay, Day(2026, 12, 21))) {
      if (index.category(day) != DayCategory.noData) continue;
      await diary.push(ReportsRoutes.day(day, childId: other));
      expect(find.text('No episode data for this day'), findsOneWidget);
      expect(find.text('I remember: no episodes'), findsNothing);
      expect(find.text('Fill in or change the day'), findsNothing);
      break;
    }
  });

  testWidgets('пациент: данните са към архива, отпечатаното е днес', (
    tester,
  ) async {
    final (diary, _) = await pumpSample(tester);
    // Хранилището не допуска промяна на пациент; внасянето пише направо.
    const patient = 'patient-1';
    await diary.database
        .into(diary.database.children)
        .insert(
          ChildrenCompanion.insert(
            id: patient,
            createdAt: testNow,
            updatedAt: testNow,
            revision: 1,
            deviceId: 'device',
            name: 'Пациент',
            birthDate: Day(2022, 1, 1),
            avatarColor: 1,
            origin: const Value(ChildOrigin.patient),
            archiveDate: Value(Day(2026, 12, 5)),
          ),
        );
    final sample = SampleDiary.blank(childId: patient)
      ..addEntry('2026-12-01', EpisodeDayStatus.none)
      ..addEntry('2026-12-04', EpisodeDayStatus.none);
    await sample.saveTo(diary.database);
    await tester.pumpAndSettle();
    await diary.push(ReportsRoutes.doctorReportFor(patient));
    expect(
      find.textContaining(
        'Data as of 5 December 2026, printed on 22 December 2026',
      ),
      findsOneWidget,
    );
    // Дните след архива не са „непопълнени“: периодът е 01–04.12.
    expect(find.text('2 of 4'), findsOneWidget);
    await diary.push(ReportsRoutes.reportsFor(patient));
    expect(find.textContaining('5 December 2026'), findsWidgets);
    expect(find.text('2 of 5'), findsOneWidget);
  });

  for (final patient in [false, true]) {
    testWidgets('записаното от „Подробности“ се вижда и при изключено поле'
        '${patient ? ', и в режима за лекар' : ''}', (tester) async {
      final (diary, _) = await pumpSample(tester);
      var id = (await diary.container.read(childrenProvider.future)).single.id;
      if (patient) id = await _addPatient(diary);
      // Нито едно поле не е включено.
      final child = await diary.container
          .read(childrenRepositoryProvider)
          .byId(id);
      expect(child!.enabledDetails, isEmpty);
      final details = SampleDiary.blank(childId: id, prefix: 'details')
        ..addDetails();
      await details.saveTo(diary.database);
      await tester.pumpAndSettle();
      final other = patient ? id : null;

      await diary.push(ReportsRoutes.day(Day(2026, 12, 11), childId: other));
      // В средата на проявата, в деня на процедурата.
      expect(find.text('примерна сънливост'), findsOneWidget);
      expect(find.textContaining('примерна процедура'), findsOneWidget);
      expect(find.text('примерен обрив'), findsNothing);
      await diary.push(ReportsRoutes.day(Day(2026, 12, 16), childId: other));
      // Без записан край не се показва като продължаваща.
      expect(find.text('примерен обрив'), findsNothing);

      await diary.go(
        patient ? ReportsRoutes.reportsFor(id) : ReportsRoutes.reports,
      );
      await tester.tap(find.text('Timeline'));
      await tester.pumpAndSettle();
      expect(find.text('примерна сънливост'), findsOneWidget);
      expect(find.text('примерен обрив'), findsOneWidget);
      expect(find.textContaining('примерна процедура'), findsNothing);
      expect(
        find.textContaining('This does not show what caused it'),
        findsOneWidget,
      );

      await diary.push(
        patient
            ? ReportsRoutes.doctorReportFor(id)
            : ReportsRoutes.doctorReport,
      );
      expect(find.text('примерна сънливост'), findsOneWidget);
      expect(find.textContaining('примерно усложнение'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('само „Подробности“: стига се до тях отвсякъде', (tester) async {
    // Дневник без нито един запис за деня; проявата е от предишния месец.
    final diary = await pumpWith(
      tester,
      (childId) => SampleDiary.blank(childId: childId)
        ..addObservation(
          ObservationKind.symptom,
          '2026-11-20',
          text: 'примерен обрив',
        ),
    );
    await diary.go(ReportsRoutes.reports);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('There are no daily records yet.'), findsOneWidget);
    expect(find.textContaining('0 of'), findsNothing);
    await tester.tap(find.bySemanticsLabel(RegExp('^20 November 2026')));
    await tester.pumpAndSettle();
    expect(find.text('примерен обрив'), findsOneWidget);
    expect(find.text('This does not show what caused it.'), findsOneWidget);

    await diary.go(ReportsRoutes.reports);
    await tester.tap(find.text('Timeline'));
    await tester.pumpAndSettle();
    expect(find.text('примерен обрив'), findsOneWidget);

    await diary.push(ReportsRoutes.doctorReport);
    expect(find.text('Nothing is recorded in this period'), findsNothing);
    expect(find.text('There are no daily records yet.'), findsOneWidget);
    expect(find.textContaining('0 of'), findsNothing);
    expect(find.text('примерен обрив'), findsOneWidget);
  });

  for (final patient in [false, true]) {
    testWidgets('отговорите от „Подробности“ в деня'
        '${patient ? ' на пациент, с всичко записано' : ''}', (tester) async {
      final (diary, _) = await pumpSample(tester, days: 0);
      var id = (await diary.container.read(childrenProvider.future)).single.id;
      if (patient) id = await _addPatient(diary);
      final sample = SampleDiary.blank(childId: id, prefix: 'answers')
        ..addChainAndAnswers();
      await sample.saveTo(diary.database);
      await tester.pumpAndSettle();
      await diary.push(
        ReportsRoutes.day(Day(2026, 12, 8), childId: patient ? id : null),
      );
      Finder rich(String text) => find.textContaining(text, findRichText: true);
      expect(rich('Fatigue: mild'), findsOneWidget);
      expect(rich('Falls: 2'), findsOneWidget);
      expect(rich('Vomiting: no'), findsOneWidget);
      expect(find.textContaining('part 3 of 3'), findsOneWidget);
      expect(find.byType(HistoryLink), findsOneWidget);
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(
        find.textContaining('${l10n.detailsEpisodeResponds}: no'),
        findsOneWidget,
      );
      expect(
        find.textContaining('${l10n.detailsEpisodeStridor}: yes'),
        findsOneWidget,
      );
      expect(
        find.textContaining('примерна бележка за пристъпа'),
        patient ? findsOneWidget : findsNothing,
      );
      await diary.push(
        patient
            ? ReportsRoutes.doctorReportFor(id)
            : ReportsRoutes.doctorReport,
      );
      expect(find.text('Answers about the days'), findsOneWidget);
      expect(find.text('Answers about the episodes'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final patient in [false, true]) {
    testWidgets('помощта и приемите с всичко записано'
        '${patient ? ', и за пациент' : ''}', (tester) async {
      final (diary, _) = await pumpSample(tester, days: 0);
      var id = (await diary.container.read(childrenProvider.future)).single.id;
      if (patient) id = await _addPatient(diary);
      final sample = SampleDiary.blank(childId: id, prefix: 'given')
        ..addGivenDetails()
        // Другият родител е записал за същия прием друго.
        ..addIntake(
          0,
          '2026-12-09',
          const ClockTime(20, 0),
          IntakeStatus.given,
          device: 'other',
          version: 1,
        );
      await sample.saveTo(diary.database);
      await tester.pumpAndSettle();
      await diary.push(
        ReportsRoutes.day(Day(2026, 12, 9), childId: patient ? id : null),
      );
      final l10n = lookupAppLocalizations(const Locale('en'));
      for (final text in [
        'Примерен кислород: 10:05–10:20',
        'Did they tolerate the mask? no',
        // Записаното на български е на езика на екрана.
        'Why was the oxygen stopped? the mask could not be tolerated',
        'What did you notice after the oxygen? cough, sleepiness, примерна мисъл',
        'given, at 08:25',
        '08:00, 3 ml (1 mg/ml)',
        'Примерна помощ, 2 ml (5 mg/ml): 10:22',
        'Per the plan: 2 ml (5 mg/ml), amount not confirmed',
        '(09:30)',
        'Who gave the dose: примерна баба',
        'the other record: missed',
        '${l10n.detailsMissedReason}: was vomiting',
      ]) {
        expect(
          find.textContaining(text, findRichText: true),
          findsOneWidget,
          reason: text,
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  for (final (status, text) in [
    (EpisodeDayStatus.mayHaveMissed, 'I may have missed some'),
    (EpisodeDayStatus.allRecorded, 'All are recorded'),
    (null, 'No answer'),
  ]) {
    testWidgets('пациент: отговорът за пристъпите е ${status?.name}', (
      tester,
    ) async {
      final (diary, _) = await pumpSample(tester, days: 0);
      final id = await _addPatient(diary);
      final sample = SampleDiary.blank(childId: id, prefix: 'status')
        ..addEpisode('2026-12-09', '10:00', 40)
        ..addEntry('2026-12-09', status, sleep: 8);
      await sample.saveTo(diary.database);
      await tester.pumpAndSettle();
      await diary.push(ReportsRoutes.day(Day(2026, 12, 9), childId: id));
      expect(
        find.textContaining('Answer about episodes: ', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining(text, findRichText: true), findsOneWidget);
    });
  }

  testWidgets('месец само с подробност преди дневника', (tester) async {
    final diary = await pumpWith(
      tester,
      (childId) => SampleDiary.blank(childId: childId)
        ..addEntry('2026-12-10', EpisodeDayStatus.none)
        ..addObservation(
          ObservationKind.symptom,
          '2026-11-20',
          text: 'примерен обрив',
        ),
    );
    await diary.go(ReportsRoutes.reports);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('The diary starts on 10 December 2026'),
      findsOneWidget,
    );
    expect(find.textContaining('0 of'), findsNothing);
  });

  testWidgets('продуктът към проява е с тогавашното си име', (tester) async {
    final diary = await pumpWith(
      tester,
      (childId) => SampleDiary.blank(childId: childId)
        ..addDetails()
        ..addRename(0, '2026-12-20', 'Старо име'),
    );
    await diary.go(ReportsRoutes.reports);
    await diary.push(ReportsRoutes.day(Day(2026, 12, 11)));
    expect(find.textContaining('Recorded with: Старо име'), findsOneWidget);
  });

  testWidgets('празен дневник: трите раздела и отчетът', (tester) async {
    final diary = await pumpDiary(
      tester,
      children: ['Първо'],
      overrides: [reportOutputProvider.overrideWithValue(_FakeOutput())],
    );
    await diary.go(ReportsRoutes.reports);
    expect(tester.takeException(), isNull);
    for (final tab in ['Timeline', 'Factors']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await diary.push(ReportsRoutes.doctorReport);
    expect(find.text('Nothing is recorded in this period'), findsOneWidget);
    expect(find.text('Print or save as PDF'), findsNothing);
  });

  testWidgets('пет години записи се отварят бързо', (tester) async {
    final (diary, _) = await pumpSample(tester, days: 5 * 365);
    final watch = Stopwatch()..start();
    await diary.go(ReportsRoutes.reports);
    // ignore: avoid_print
    print('екран с пет години: ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsed, lessThan(const Duration(seconds: 8)));
    expect(find.text('December 2026'), findsOneWidget);
  });
}
