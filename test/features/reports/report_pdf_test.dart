// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale, Rect;

import 'package:ahc_diary/app/formats.dart';
import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/labels.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/children/child_deletion.dart';
import 'package:ahc_diary/features/quick_record/quick_record_controller.dart';
import 'package:ahc_diary/features/reports/chart/diary_chart.dart';
import 'package:ahc_diary/data/backup/export_table.dart';
import 'package:ahc_diary/features/backup/export_sheets.dart';
import 'package:ahc_diary/features/reports/data/diary_index.dart';
import 'package:ahc_diary/features/reports/data/report_labels.dart';
import 'package:ahc_diary/features/reports/report/report_content.dart';
import 'package:ahc_diary/features/reports/report/report_output.dart';
import 'package:ahc_diary/features/reports/report/report_pdf.dart';
import 'package:ahc_diary/features/reports/report_period.dart';
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'sample_diary.dart';

/// Папка за преглед на ръка: REPORT_PDF_DIR=… flutter test …
final _keep = Platform.environment['REPORT_PDF_DIR'];

final bool _hasPoppler = () {
  try {
    return Process.runSync('pdftotext', ['-v']).exitCode == 0;
  } on ProcessException {
    return false;
  }
}();

String _oneLine(String text) => text.replaceAll(RegExp(r'\s+'), ' ');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ReportFonts fonts;
  late Directory folder;

  setUpAll(() async {
    await initializeDateFormatting('bg');
    await initializeDateFormatting('en');
    fonts = await ReportFonts.load(rootBundle);
    folder = Directory.systemTemp.createTempSync('report_pdf_test');
  });
  tearDownAll(() => folder.deleteSync(recursive: true));

  ReportContent content(
    SampleDiary diary,
    String language, {
    List<Day>? days,
    String name = 'Примерно дете',
    Child? child,
  }) {
    final sources = diary.sources;
    return ReportContent(
      child: child ?? diary.child(name: name),
      sources: sources,
      printedOn: Day(2026, 12, 22),
      days: days ?? ReportPeriod.weeks12.days(sources.index),
      formats: Formats(lookupAppLocalizations(Locale(language))),
    );
  }

  Future<File> save(ReportContent content, String name) async {
    final file = File('${_keep ?? folder.path}/$name.pdf');
    await file.writeAsBytes(await buildReportPdf(content, fonts));
    return file;
  }

  String textOf(File file) => _oneLine(
    Process.runSync('pdftotext', ['-layout', file.path, '-']).stdout as String,
  );

  /// Клетка по клетка: за редове, които се пренасят вътре в клетката.
  String cellsOf(File file) => _oneLine(
    Process.runSync('pdftotext', ['-raw', file.path, '-']).stdout as String,
  );
  String firstPageOf(File file) => _oneLine(
    Process.runSync('pdftotext', ['-layout', '-l', '1', file.path, '-']).stdout
        as String,
  );
  String info(File file) =>
      Process.runSync('pdfinfo', [file.path]).stdout as String;
  int pages(File file) =>
      int.parse(RegExp(r'Pages:\s+(\d+)').firstMatch(info(file))![1]!);

  for (final language in ['bg', 'en']) {
    test('$language: числата са от отчета, двете страници са A4', () async {
      final report = content(
        SampleDiary(days: 100, openEpisode: true, products: 5, changes: 3),
        language,
      );
      final file = await save(report, 'obichaen-$language');
      // Основното е на първата страница, допълнителното след него.
      expect(pages(file), 2);
      final front = firstPageOf(file);
      expect(front, contains(report.changeRows.last.text));
      expect(front, isNot(contains(report.l10n.reportsMoreTitle)));
      expect(info(file), contains('A4'));
      final text = textOf(file);
      final l10n = report.l10n;
      expect(text, contains(l10n.reportsReportTitle));
      expect(text, contains(_oneLine(report.heading)));
      for (final fact in report.facts) {
        expect(text, contains(fact.value));
        expect(text, contains(fact.label));
      }
      expect(report.typeRows.length, greaterThan(3));
      for (final row in [...report.typeRows, ...report.aidRows]) {
        // Клетките са на един ред, с празно между тях.
        expect(text, contains(row.join(' ')));
      }
      for (final row in report.treatmentRows) {
        expect(text, contains(row.name));
        for (final line in row.dose.split('\n')) {
          expect(text, contains(line));
        }
        expect(text, contains(row.record));
      }
      for (final row in report.stateRows) {
        expect(text, contains(row.value));
        expect(text, contains(row.detail));
      }
      for (final (index, row) in report.changeRows.indexed) {
        expect(
          text,
          contains('${index + 1}. ${row.date} ${row.name} ${row.text}'),
        );
      }
      expect(text, contains(l10n.reportsReportPage(1, 2)));
      expect(text, contains(l10n.enumStateWeakness));
    }, skip: !_hasPoppler);
  }

  test('името и диагнозата не са в името на файла и в свойствата му', () async {
    final report = content(SampleDiary(days: 40), 'bg');
    final name = reportFileName(report.l10n, report.days);
    expect(name, 'Дневник-2026-11-12-2026-12-21.pdf');
    final english = content(SampleDiary(days: 40), 'en');
    expect(reportFileName(english.l10n, english.days), startsWith('Diary-20'));
    if (!_hasPoppler) return;
    final properties = info(await save(report, 'svoystva'));
    expect(properties, isNot(contains('Примерно')));
    expect(properties, isNot(contains('AHC')));
  });

  test('пет продукта и пет промени: нищо не липсва', () async {
    final report = content(
      SampleDiary(days: 100, openEpisode: true, products: 5, changes: 5),
      'bg',
    );
    if (!_hasPoppler) return;
    final file = await save(report, 'pet-promeni');
    expect(pages(file), 2);
    final cells = cellsOf(file);
    for (final row in report.changeRows) {
      expect(cells, contains(row.text));
    }
  });

  test('три години: още страници, нито един ред не липсва', () async {
    final diary = SampleDiary(
      days: 3 * 365,
      products: 30,
      changes: 70,
      freeAid: 40,
    );
    final sources = diary.sources;
    final report = content(
      diary,
      'bg',
      days: daysBetween(sources.index.firstDay, sources.index.today),
    );
    final watch = Stopwatch()..start();
    final file = await save(report, 'tri-godini');
    // ignore: avoid_print
    print('PDF за три години: ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
    if (!_hasPoppler) return;
    final count = pages(file);
    expect(count, greaterThan(4));
    final text = textOf(file);
    final cells = cellsOf(file);
    for (final (index, row) in report.changeRows.indexed) {
      expect(text, contains('${index + 1}. ${row.date} ${row.name}'));
    }
    for (final row in report.aidRows) {
      expect(text, contains(row.join(' ')));
    }
    for (final row in report.treatmentRows) {
      expect(text, contains(row.name));
      for (final line in row.dose.split('\n')) {
        expect(cells, contains(line));
      }
    }
    expect(text, contains(report.l10n.reportsReportPage(count, count)));
    // На всеки лист пише чий е отчетът.
    expect(RegExp('Примерно дете').allMatches(text).length, count);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('дългият текст не се реже: всяка дума е в PDF', () async {
    final name = [for (var i = 0; i < 700; i++) 'име$i'].join(' ');
    final dose = [for (var i = 0; i < 400; i++) 'доза$i'].join(' ');
    final diary = SampleDiary.blank()
      ..addEntry('2026-12-01', EpisodeDayStatus.none)
      ..addDoseChange(2, '2026-12-10', dose);
    final report = content(diary, 'bg', name: '$name 😀');
    final file = await save(report, 'dalag-tekst');
    if (!_hasPoppler) return;
    final words = textOf(file).split(RegExp(r'[\s,:.]+')).toSet();
    for (var i = 0; i < 700; i++) {
      expect(words, contains('име$i'));
    }
    for (var i = 0; i < 400; i++) {
      expect(words, contains('доза$i'));
    }
  });

  test('знаците извън шрифта са [?], с обяснение под отчета', () async {
    final diary = SampleDiary.blank()
      ..addEntry('2026-12-01', EpisodeDayStatus.none);
    diary.items[2] = _changed(diary.items[2], {'name': 'Капки 💧💧🏽 сутрин'});
    final report = content(diary, 'bg', name: 'Ева 👨‍👩‍👧❤️ Б');
    const note = 'Знаци, които не могат да се отпечатат, са показани като [?].';
    if (!_hasPoppler) return;
    final text = textOf(await save(report, 'emodzhi'));
    // Поредица от знаци е един знак, а останалият текст е цял.
    expect(text, contains('Ева [?] Б, 7 г.'));
    expect(text, contains('Капки [?] сутрин'));
    expect(text, contains(note));
    expect(
      text.indexOf(note),
      greaterThan(text.indexOf('Промени в лечението')),
    );

    final plain = await save(content(diary..items.removeAt(2), 'bg'), 'bez');
    expect(textOf(plain), isNot(contains('[?]')));
  });

  test('повторения, продължителност и страни: ръчно сметнат пример', () async {
    const left = {BodyPart.leftArm, BodyPart.leftLeg};
    const right = {BodyPart.rightArm, BodyPart.rightLeg};
    final diary = SampleDiary.blank();
    // 14.12: 4 ч, от 12:00 дясно. 1 ч след края: 30 мин ляво. После 7 ч без
    // отбелязана страна, 5 ч по-късно. 15.12: гърч 2 мин, без страна в сметката.
    final switched = diary.addEpisode('2026-12-14', '10:00', 240);
    diary.parts[switched.id] = left;
    diary.addSwitch(switched, '2026-12-14', '12:00', right);
    final short = diary.addEpisode('2026-12-14', '15:00', 30);
    diary.parts[short.id] = left;
    diary.addEpisode('2026-12-14', '20:30', 420, type: EpisodeType.dystonia);
    diary.addEpisode('2026-12-15', '10:00', 2, type: EpisodeType.seizure);
    final report = content(diary, 'bg');
    expect(report.recurrenceNotes, [
      'Започнали до 2 часа след края на предишния: 1 от 3, за които краят на '
          'предишния се знае.',
    ]);
    expect(report.durationTitle, 'Пристъпи по времетраене: 4');
    expect(report.durationRows, [
      ['до 1 ч', '2'],
      ['над 1 до 6 ч', '1'],
      ['над 6 до 12 ч', '1'],
      ['над 12 до 24 ч', '0'],
      ['над 24 ч', '0'],
    ]);
    expect(report.sideRows.map((row) => row.skip(1).toList()), [
      ['2', '2 ч 30 мин'],
      ['1', '2 ч'],
      ['0', '0 мин'],
      ['1', '7 ч'],
    ]);
    expect(report.sideRows.last.first, 'страната не е отбелязана');
    if (!_hasPoppler) return;
    final file = await save(report, 'oshte-za-pristapite');
    final text = textOf(file), cells = cellsOf(file);
    expect(text, contains(report.durationTitle));
    expect(cells, contains(report.recurrenceNotes.single));
    for (final row in report.durationRows) {
      expect(cells, contains(row.join(' ')));
    }
    for (final row in report.sideRows) {
      expect(cells, contains(row.join(' ')));
    }
    expect(
      text.indexOf(report.l10n.reportsMoreTitle),
      greaterThan(text.indexOf(report.l10n.reportsChangesTitle)),
    );
  });

  test('серия, пристъп на части и свой вид', () {
    final diary = SampleDiary.blank();
    // 60 + 30 мин от 23:30 до 01:30 са един пристъп от 90 мин на 14.12.
    final first = diary.addEpisode('2026-12-14', '22:30', 60);
    diary
      ..addEpisode('2026-12-15', '01:00', 30, continues: first.id)
      ..addEpisode('2026-12-15', '10:00', 20, approximateCount: 8)
      ..addEpisode('2026-12-16', '10:00', 20, approximateCount: 7);
    for (final day in ['2026-12-17', '2026-12-18']) {
      diary.addEpisode(
        day,
        '10:00',
        10,
        type: EpisodeType.other,
        ownType: 'примерен вид',
      );
    }
    final report = content(diary, 'bg');
    // Медианата е от 20, 20 и 90 мин.
    expect(report.typeRows, [
      ['Плегия', '3', '20 мин', '2 ч 10 мин'],
      ['Друго', '2', '10 мин', '20 мин'],
    ]);
    expect(
      report.typeNotes,
      containsAll([
        'Свършили до 30 мин: 4 от 5 с известен край.',
        'Най-дълъг с известна продължителност: 1 ч 30 мин.',
        'Серии от кратки пристъпи: 2 записа, всеки се брои за един, а в тях са '
            'общо около 15 пристъпа.',
        report.l10n.reportsInParts(1),
        'В „Друго“: примерен вид (2).',
      ]),
    );
    expect(report.recurrenceNotes, [
      'Започнали до 2 часа след края на предишния: 0 от 4, за които краят на '
          'предишния се знае.',
      'Следващи части на същия пристъп, които тук не се броят: 1.',
    ]);
    // В деня на втората част няма нов пристъп от нея.
    final second = content(diary, 'bg', days: [Day(2026, 12, 15)]);
    expect(second.summary.episodes, hasLength(1));
  });

  group('страните при пристъп на части', () {
    const left = {BodyPart.leftArm}, right = {BodyPart.rightLeg};
    ReportContent chain(List<Set<BodyPart>> parts) {
      final diary = SampleDiary.blank();
      String? previous;
      for (final (index, set) in parts.indexed) {
        final part = diary.addEpisode(
          '2026-12-14',
          '${10 + index * 2}:00',
          30,
          continues: previous,
        );
        diary.parts[part.id] = set;
        previous = part.id;
      }
      // Само лицето: страната не е отбелязана.
      final face = diary.addEpisode('2026-12-15', '10:00', 10);
      diary.parts[face.id] = {BodyPart.face};
      return content(diary, 'bg');
    }

    String sides(int count) =>
        'Двустранни: $count от 1 с отбелязана ръка или крак.';

    test('ляво, после дясно не е двустранен', () {
      expect(chain([left, right]).typeNotes, contains(sides(0)));
    });

    test('двете, после ляво е двустранен', () {
      expect(
        chain([
          {...left, ...right},
          left,
        ]).typeNotes,
        contains(sides(1)),
      );
    });

    test('смяна на страната в един запис не е двустранен', () {
      final diary = SampleDiary.blank();
      final one = diary.addEpisode('2026-12-14', '10:00', 60);
      diary.addSwitch(one, '2026-12-14', '10:30', right);
      expect(content(diary, 'bg').typeNotes, contains(sides(0)));
    });

    test('приблизителното начало личи и в часовете по страна', () {
      final report = content(SampleDiary.unknownEnd(approximate: true), 'bg');
      expect(report.sideRows.last.last, startsWith('поне'));
      final day = content(
        SampleDiary.unknownEnd(approximate: true),
        'bg',
        days: [Day(2026, 12, 14)],
      );
      expect(day.sideRows.last.last, 'около 20 мин');
    });
  });

  test('верига от три части: различни видове и изтрита средна', () {
    final diary = SampleDiary.blank();
    final first = diary.addEpisode('2026-12-14', '10:00', 60);
    final second = diary.addEpisode(
      '2026-12-14',
      '13:00',
      30,
      type: EpisodeType.dystonia,
      continues: first.id,
    );
    diary.addEpisode('2026-12-15', '09:00', 30, continues: second.id);
    final report = content(diary, 'bg');
    expect(report.typeRows, [
      ['Плегия', '1', '2 ч', '1 ч 30 мин'],
      ['Дистония', '0', '–', '30 мин'],
    ]);
    expect(
      report.typeNotes,
      contains(
        '1 от пристъпите на части е с части от различен вид: брои се при вида '
        'на първата, а часовете на всяка част са при нейния вид.',
      ),
    );
  });

  test('Excel и отчетът броят еднакво пристъп на части', () {
    final diary = SampleDiary.blank();
    final first = diary.addEpisode('2026-12-14', '23:00', 30);
    final second = diary.addEpisode(
      '2026-12-15',
      '01:00',
      30,
      continues: first.id,
    );
    diary
      ..addEpisode('2026-12-15', '03:00', 30, continues: second.id)
      ..addEpisode('2026-12-15', '12:00', 10);
    final l10n = lookupAppLocalizations(const Locale('bg'));
    // И когато първата част е преди периода.
    for (final (start, total) in [(14, 2), (15, 1)]) {
      final days = daysBetween(Day(2026, 12, start), Day(2026, 12, 21));
      final report = content(diary, 'bg', days: days);
      final sheets = SheetBuilder(l10n, diary.context, first: days.first);
      final records = ChildRecords(
        child: diary.child(),
        episodes: diary.episodes,
      );
      int column(ExportTable table) => table.columns.indexWhere(
        (column) =>
            column.title == l10n.backupColCount ||
            column.title == l10n.backupColStarted,
      );
      final summary = sheets.table(ExportSheet.summary, [records]);
      expect(summary.rows.single[column(summary)], total);
      expect(report.summary.episodes, hasLength(total));
      final byDay = sheets.table(ExportSheet.days, [records]);
      expect(
        byDay.rows.fold<int>(
          0,
          (sum, row) => sum + ((row[column(byDay)] as int?) ?? 0),
        ),
        total,
      );
    }
  });

  test('отговорите от „Подробности“ се броят с дните и пристъпите', () async {
    final diary = SampleDiary.blank()
      ..addChainAndAnswers()
      ..addEntry(
        '2026-12-09',
        EpisodeDayStatus.none,
        fatigue: StateGrade.none,
        falls: 0,
        vomiting: Answer.unknown,
      )
      ..addEntry('2026-12-10', EpisodeDayStatus.none);
    final report = content(diary, 'bg');
    expect(report.dayAnswerRows, [
      (
        label: 'Умора',
        value: 'няма: 1, лека: 1',
        detail: 'отговорено за 2 дни',
      ),
      (label: 'Падания', value: 'общо 2', detail: 'отговорено за 2 дни'),
      (
        label: 'Повръщане',
        value: 'не: 1, не знам: 1',
        detail: 'отговорено за 2 дни',
      ),
    ]);
    // Трите части са един пристъп.
    expect(report.episodeAnswerRows, [
      (
        label: report.l10n.detailsEpisodeResponds,
        value: 'не: 1',
        detail: 'отговорено за 1 пристъп',
      ),
      (
        label: 'Свистене при вдишване (стридор)',
        value: 'да: 1',
        detail: 'отговорено за 1 пристъп',
      ),
      (
        label: report.l10n.detailsEpisodePlace,
        value: '${report.l10n.place(Place.away).toLowerCase()}: 1',
        detail: 'отговорено за 1 пристъп',
      ),
    ]);
    if (!_hasPoppler) return;
    final cells = cellsOf(await save(report, 'otgovori'));
    for (final (title, rows) in report.answerTables) {
      expect(cells, contains(title));
      for (final row in rows) {
        expect(cells, contains('${row.label} ${row.value} ${row.detail}'));
      }
    }
  });

  test('различните отговори за деня са и в PDF; броят не се сменя', () async {
    final diary = SampleDiary.blank()
      ..addEntry(
        '2026-12-14',
        EpisodeDayStatus.none,
        author: 'Татко',
        sleep: 6.5,
        fatigue: StateGrade.mild,
      )
      ..addEntry(
        '2026-12-14',
        EpisodeDayStatus.none,
        device: 'b',
        version: 1,
        sleep: 8,
        fatigue: StateGrade.mild,
      )
      ..addEntry('2026-12-15', EpisodeDayStatus.none, sleep: 8);
    final report = content(diary, 'bg');
    // Първият е без име; умората е еднаква и не се повтаря.
    expect(report.differingRows, [
      (
        date: '14 декември 2026',
        text:
            'Сън: 8,0 ч / Татко – 6,5 ч '
            '(${report.l10n.reportsAnsweredDiffers})',
      ),
    ]);
    expect(report.dayAnswerRows.single.detail, 'отговорено за 1 ден');
    if (!_hasPoppler) return;
    final cells = cellsOf(await save(report, 'razlichni-otgovori'));
    expect(cells, contains(report.l10n.reportsDifferingTitle));
    expect(cells, contains('Татко – 6,5 ч'));
  });

  group('отговор за пристъп на части', () {
    // Една верига с по една част за всеки отговор.
    ReportContent chain(List<({Answer? stridor, Answer? back})> parts) {
      final diary = SampleDiary.blank();
      String? previous;
      for (final (index, part) in parts.indexed) {
        previous = diary
            .addEpisode(
              '2026-12-14',
              '${10 + index * 2}:00',
              30,
              continues: previous,
              stridor: part.stridor,
              backToUsual: part.back,
            )
            .id;
      }
      return content(diary, 'bg');
    }

    for (final (one, other, expected) in [
      (Answer.yes, Answer.no, 'да: 1'),
      (Answer.no, Answer.unknown, 'не знам: 1'),
      (Answer.unknown, Answer.yes, 'да: 1'),
      (Answer.no, Answer.no, 'не: 1'),
    ]) {
      test('${one.name} и ${other.name}', () {
        for (final (first, second) in [(one, other), (other, one)]) {
          final row = chain([
            (stridor: first, back: null),
            (stridor: second, back: null),
          ]).episodeAnswerRows.single;
          expect(row.value, expected);
        }
      });
    }

    test('връщането към обичайното е само от последната част', () {
      expect(
        chain([(stridor: null, back: Answer.yes), (stridor: null, back: null)])
            .episodeAnswerRows,
        isEmpty,
      );
      expect(
        chain([
          (stridor: null, back: Answer.yes),
          (stridor: null, back: Answer.no),
        ]).episodeAnswerRows.single.value,
        'не: 1',
      );
    });
  });

  test('период отпреди дневника: без „0 от“, с началото му', () {
    final diary = SampleDiary.blank()
      ..addDetails()
      ..addEntry('2026-12-18', EpisodeDayStatus.none);
    final report = content(
      diary,
      'bg',
      days: daysBetween(Day(2026, 12, 10), Day(2026, 12, 15)),
    );
    expect(report.facts, isEmpty);
    expect(report.intro.last, startsWith('Дневникът започва на 18 декември'));
    expect(report.detailRows, isNotEmpty);
  });

  test('Excel брои дните от първия запис, както отчетът', () {
    final diary = SampleDiary.blank()
      ..addEntry('2026-12-18', EpisodeDayStatus.none);
    final l10n = lookupAppLocalizations(const Locale('bg'));
    final table = SheetBuilder(l10n, diary.context, first: Day(2026, 12, 1))
        .table(ExportSheet.summary, [
          ChildRecords(child: diary.child(), entries: diary.entries),
        ]);
    // Първата колона е детето.
    expect(table.rows.single[1], Day(2026, 12, 18));
    // От 18 до 22 декември.
    expect(table.rows.single[3], 5);
  });

  test('само „Подробности“: отчетът не е празен', () {
    final report = content(SampleDiary.blank()..addDetails(), 'bg');
    expect(report.isEmpty, isFalse);
    expect(report.facts, isEmpty);
    expect(report.intro.last, 'Още няма дневни записи.');
    expect(report.days.first, Day(2026, 12, 10));
    expect(report.detailRows, hasLength(4));
  });

  test('подробност отпреди дневника не увеличава знаменателя', () {
    final diary = SampleDiary.blank()
      ..addDetails()
      ..addEntry('2026-12-18', EpisodeDayStatus.none);
    final report = content(diary, 'bg');
    expect(report.days.first, Day(2026, 12, 10));
    expect(report.facts.first.value, '1 от 4');
    expect(
      report.intro.last,
      'Дневникът започва на 18 декември 2026. Дните преди това не се броят.',
    );
    expect(report.detailRows.first.what, 'примерна сънливост');
  });

  test('продуктът към проява е с тогавашното си име, и в Excel', () {
    final diary = SampleDiary.blank()
      ..addDetails()
      ..addRename(0, '2026-12-20', 'Старо име');
    final report = content(diary, 'bg');
    expect(report.detailRows.first.more, contains('Старо име'));
    final sheet =
        SheetBuilder(
          lookupAppLocalizations(const Locale('bg')),
          diary.context,
        ).table(ExportSheet.observations, [
          ChildRecords(
            child: diary.child(),
            planItems: diary.items,
            planChanges: diary.planChanges,
            observations: diary.observations,
          ),
        ]);
    expect(sheet.rows.any((row) => row.contains('Старо име')), isTrue);
    expect(sheet.rows.any((row) => row.contains(diary.items[0].name)), isFalse);
  });

  test('неизвестен край и текущ пристъп са отделни редове', () {
    final report = content(
      SampleDiary.unknownEnd(),
      'bg',
      days: [Day(2026, 12, 15), Day(2026, 12, 16)],
    );
    expect(report.durationRows.last, ['с неизвестен край', '1']);
    expect(report.durationTitle, 'Пристъпи по времетраене: 2');
    final running = content(
      SampleDiary(days: 0, changes: 0, openEpisode: true),
      'bg',
      days: [Day(2026, 12, 22)],
    );
    expect(running.durationRows.last, ['още трае', '1']);
  });

  test('подробностите в отчета: проява, процедура и измервания', () async {
    final diary = SampleDiary.blank()
      ..addEntry('2026-12-01', EpisodeDayStatus.none)
      ..addDetails();
    for (final (day, value) in [
      (3, 38.4),
      (4, 37.0),
      (5, 36.4),
      (6, 36.8),
      (7, 38.9),
      (8, 37.2),
      (9, 36.6),
    ]) {
      diary.addObservation(
        ObservationKind.temperature,
        '2026-12-0$day',
        value: value,
      );
    }
    final report = content(diary, 'bg');
    final whats = report.detailRows.map((row) => row.what).toList();
    expect(whats, hasLength(5));
    expect(whats.first, 'примерна сънливост');
    expect(report.detailRows[1].more, contains('примерно усложнение'));
    // Проява без записан край не „продължава“.
    expect(report.detailRows[2].date, contains('краят не е записан'));
    final temperature = report.detailRows[3];
    expect(temperature.what, endsWith(': 7 измервания'));
    expect(
      temperature.more.replaceAll('\u00A0', ' '),
      'от 36,4 °C (5 декември 2026) до 38,9 °C (7 декември 2026); '
      'първо 38,4 °C (3 декември 2026), '
      'последно 36,6 °C (9 декември 2026)',
    );
    expect(whats.last.replaceAll('\u00A0', ' '), endsWith('14,2 кг'));
    // След края си проявата не е в периода.
    expect(
      content(
        diary,
        'bg',
        days: [Day(2026, 12, 13), Day(2026, 12, 14)],
      ).detailRows,
      isEmpty,
    );
    // Без записан край не се знае дали е била и после: отделен ред.
    final later = content(
      diary,
      'bg',
      days: [Day(2026, 12, 17), Day(2026, 12, 18)],
    );
    expect(
      (later.detailRows.single.what, later.detailRows.single.date),
      ('примерен обрив', 'започнала на 15 декември 2026, край не е записан'),
    );
    expect(
      content(diary, 'bg', days: [Day(2026, 12, 12)]).detailRows.single.what,
      'примерна сънливост',
    );
    if (!_hasPoppler) return;
    final cells = cellsOf(await save(report, 'podrobnosti'));
    expect(cells, contains('примерна сънливост'));
    expect(cells, contains('примерно усложнение'));
    expect(cells, contains('Това не показва от какво е.'));
    final empty = await save(content(SampleDiary(days: 30), 'bg'), 'bez-podr');
    expect(textOf(empty), isNot(contains('Подробности')));
  });

  test('неизвестен край: не е 0 минути и не влиза в медианата', () async {
    final report = content(SampleDiary.unknownEnd(), 'bg');
    // Медиана на 20 и 60 мин е 40 мин; с третия като 0 мин би била 20 мин.
    expect(report.typeRows, [
      ['Плегия', '3', '40 мин', 'поне 1 ч 20 мин'],
    ]);
    const notes = [
      'Свършили до 30 мин: 1 от 2 с известен край.',
      'С неизвестен край: 1. Не влизат в медианата и в „до 30 мин“.',
      'Най-дълъг с известна продължителност: 1 ч.',
    ];
    expect(report.typeNotes, containsAll(notes));
    if (!_hasPoppler) return;
    final text = textOf(await save(report, 'neizvesten-kray'));
    expect(text, contains('Плегия 3 40 мин поне 1 ч 20 мин'));
    for (final note in notes) {
      expect(text, contains(note));
    }
  });

  test('приблизителен час: „около“ в медианата и отделен ред', () {
    final diary = SampleDiary.unknownEnd(approximate: true);
    final all = content(diary, 'bg');
    expect(all.typeRows, [
      ['Плегия', '3', 'около 40 мин', 'поне 1 ч 20 мин'],
    ]);
    expect(
      all.typeNotes,
      contains('С приблизителен час на началото или края: 1 от 3.'),
    );
    final day = content(diary, 'bg', days: [Day(2026, 12, 14)]);
    expect(day.typeRows.single.last, 'около 20 мин');
  });

  test('различните количества и избраните дни се изписват', () {
    final diary = SampleDiary.blank()
      ..addEntry('2026-12-01', EpisodeDayStatus.none);
    List<String> doses(String language) => [
      for (final row in content(diary, language).treatmentRows) row.dose,
    ];
    expect(doses('bg'), [
      '08:00 1 табл., 20:00 2 табл.',
      '1 табл., 20:00, пн чт',
      '1 табл., 20:00',
    ]);
    expect(doses('en').first, '08:00 1 tabs., 20:00 2 tabs.');
  });

  group('дозата е тази от периода', () {
    SampleDiary diary() =>
        SampleDiary.blank()..addEntry('2026-09-01', EpisodeDayStatus.none);

    test('днешната промяна не влиза в минал период', () {
      final row = content(
        diary()..addDoseChange(2, '2026-12-22', '250 мг, 20:00'),
        'bg',
      ).treatmentRows.last;
      expect(row.dose, '250 мг, 20:00');
    });

    test('промяна по средата: двата режима с датите си', () async {
      final report = content(
        diary()..addDoseChange(2, '2026-11-01', '250 мг, 20:00'),
        'bg',
      );
      const lines = [
        '29.09–31.10.2026: 250 мг, 20:00',
        '01.11–21.12.2026: 1 табл., 20:00',
      ];
      expect(report.treatmentRows.last.dose, lines.join('\n'));
      if (!_hasPoppler) return;
      final text = textOf(await save(report, 'dva-rezhima'));
      for (final line in lines) {
        expect(text, contains(line));
      }
    });

    test('ново име и доза „от утре“ не влизат в отчета до вчера', () {
      final sample = diary();
      final before = sample.items[2];
      sample.planChanges.add(
        PlanChange(
          id: 'change',
          childId: 'child',
          createdAt: before.createdAt,
          updatedAt: before.updatedAt,
          revision: 1,
          deviceId: 'device',
          planItemId: before.id,
          changedOn: Day(2026, 12, 23),
          type: PlanChangeType.doseChanged,
          before: '250 мг, 20:00',
          previous: jsonEncode({
            ...jsonDecode(takeSnapshot(before)) as Map<String, Object?>,
            'name': 'Старо име',
            'amount': '250 мг',
            'unit': null,
          }),
        ),
      );
      final row = content(sample, 'bg').treatmentRows.last;
      expect((row.name, row.dose), ('Старо име', '250 мг, 20:00'));
    });

    test('друга концентрация при същите милилитри е друг режим', () async {
      final sample = diary();
      final now = _changed(sample.items[2], {'concentration': '100 mg/ml'});
      sample.items[2] = now;
      sample.planChanges.add(
        _change(now, Day(2026, 11, 1), {'concentration': '50 mg/ml'}),
      );
      final report = content(sample, 'bg');
      const lines = [
        '29.09–31.10.2026: 1 табл., 20:00, концентрация 50 mg/ml',
        '01.11–21.12.2026: 1 табл., 20:00, концентрация 100 mg/ml',
      ];
      expect(report.treatmentRows.last.dose, lines.join('\n'));
      if (!_hasPoppler) return;
      final cells = cellsOf(await save(report, 'kontsentratsiya'));
      for (final line in lines) {
        expect(cells, contains(line));
      }
    });

    test('готовата форма, записана на български, е на английски', () {
      final sample = diary();
      final now = _changed(sample.items[2], {'form': 'капсули'});
      sample.items[2] = now;
      sample.planChanges.add(
        _change(now, Day(2026, 11, 1), {'form': 'примерна форма'}),
      );
      final lines = content(sample, 'en').treatmentRows.last.dose.split('\n');
      expect(lines.first, endsWith('примерна форма'));
      expect(lines.last, endsWith('capsules'));
    });

    test('смяна на начина и формата дели периода и се вижда', () {
      final sample = diary();
      final now = _changed(sample.items[2], {'route': 'tube', 'form': 'сироп'});
      sample.items[2] = now;
      sample.planChanges.add(
        _change(now, Day(2026, 11, 1), {'route': 'mouth', 'form': 'таблетка'}),
      );
      final l10n = lookupAppLocalizations(const Locale('bg'));
      expect(content(sample, 'bg').treatmentRows.last.dose.split('\n'), [
        '29.09–31.10.2026: 1 табл., 20:00, '
            '${l10n.givingRoute(GivingRoute.mouth)}, таблетка',
        '01.11–21.12.2026: 1 табл., 20:00, '
            '${l10n.givingRoute(GivingRoute.tube)}, сироп',
      ]);
    });

    test('смяна само на марката не дели периода', () {
      final sample = diary();
      final item = sample.items[2];
      sample.planChanges.add(
        _change(item, Day(2026, 11, 1), {'brandAndBatch': 'друга'}),
      );
      expect(content(sample, 'bg').treatmentRows.last.dose, '1 табл., 20:00');
    });

    test('броене през смяна от един на два приема', () {
      // 14 и 15.12 по веднъж, 16 и 17.12 по два пъти на ден.
      const morning = ClockTime(8, 0), evening = ClockTime(20, 0);
      final sample = SampleDiary.blank()
        ..addDoseChange(0, '2026-12-16', '1 табл., 20:00')
        ..addIntake(0, '2026-12-14', evening, IntakeStatus.given)
        ..addIntake(0, '2026-12-16', morning, IntakeStatus.given)
        ..addIntake(0, '2026-12-16', evening, IntakeStatus.missed);
      final row = content(
        sample,
        'bg',
        days: daysBetween(Day(2026, 12, 14), Day(2026, 12, 17)),
      ).treatmentRows.first;
      expect(row.record, 'дадени 2, пропуснати 1, без запис 3 от 6 дължими');
    });

    test('започнат в периода и започнат отново', () {
      final sample = diary();
      final item = sample.items[2];
      sample.items
        ..[2] = _changed(item, {}, endedOn: Day(2026, 10, 20))
        ..add(
          _changed(
            item,
            {},
            id: 'again',
            startedOn: Day(2026, 11, 10),
            continuesId: item.id,
          ),
        );
      sample.items[1] = _changed(
        sample.items[1],
        {},
        startedOn: Day(2026, 10, 5),
      );
      final rows = content(sample, 'bg').treatmentRows;
      expect(rows.map((row) => row.dose), [
        '08:00 1 табл., 20:00 2 табл.',
        '1 табл., 20:00, пн чт\nот 5 октомври 2026',
        '1 табл., 20:00\nдо 19 октомври 2026',
        '1 табл., 20:00\nзапочнато отново на 10 ноември 2026',
      ]);
    });

    test('без начална дата се брои от първата отметка', () {
      final sample = SampleDiary.blank();
      sample.items[2] = _changed(sample.items[2], {}, noStart: true);
      sample.addIntake(
        2,
        '2026-12-18',
        const ClockTime(20, 0),
        IntakeStatus.given,
      );
      final row = content(
        sample,
        'bg',
        days: daysBetween(Day(2026, 12, 1), Day(2026, 12, 21)),
      ).treatmentRows.last;
      expect(
        row.dose,
        contains(
          'начална дата не е посочена; брои се от първата отметка, '
          '18 декември 2026',
        ),
      );
      // 18, 19, 20 и 21.12, а не всичките 21 дни.
      expect(row.record, 'дадени 1, пропуснати 0, без запис 3 от 4 дължими');
    });

    test('дните от миналия режим са на езика на отчета', () {
      final row = content(
        diary()..addDoseChange(2, '2026-12-22', '250 мг, 20:00, пн чт'),
        'en',
      ).treatmentRows.last;
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(row.dose, '250 мг, 20:00, ${l10n.weekdayNames({1, 4})}');
    });
  });

  test('приемите се броят един по един, а не по дни', () {
    const morning = ClockTime(8, 0), evening = ClockTime(20, 0);
    final diary = SampleDiary.blank()
      // Първият продукт е два пъти на ден: отбелязан е само единият.
      ..addIntake(0, '2026-12-14', morning, IntakeStatus.given)
      ..addIntake(0, '2026-12-15', morning, IntakeStatus.missed)
      // Двамата родители за един и същ прием.
      ..addIntake(2, '2026-12-14', evening, IntakeStatus.missed)
      ..addIntake(
        2,
        '2026-12-14',
        evening,
        IntakeStatus.given,
        device: 'друг',
        version: 1,
      );
    final rows = content(
      diary,
      'bg',
      days: daysBetween(Day(2026, 12, 14), Day(2026, 12, 15)),
    ).treatmentRows;
    expect(rows.map((row) => row.record), [
      'дадени 1, пропуснати 1, без запис 2 от 4 дължими',
      // Понеделник и вторник: дължи се само в понеделник.
      'няма отбелязани приеми',
      'дадени 1, пропуснати 0, без запис 1 от 2 дължими; за 1 прием двамата '
          'са отбелязали различно, брои се по-новото',
    ]);
  });

  test('пациент: към коя дата са данните и кога е отпечатано', () async {
    final diary = SampleDiary.blank()
      ..addEntry('2026-12-01', EpisodeDayStatus.none);
    final own = diary.child();
    final patient = Child(
      id: own.id,
      createdAt: own.createdAt,
      updatedAt: own.updatedAt,
      revision: 1,
      deviceId: 'device',
      name: own.name,
      birthDate: own.birthDate,
      avatarColor: 0,
      origin: ChildOrigin.patient,
      archiveDate: Day(2026, 12, 5),
    );
    final report = content(diary, 'bg', child: patient);
    const line = 'Данни към 5 декември 2026, отпечатано на 22 декември 2026.';
    expect(report.footer, contains(line));
    expect(content(diary, 'bg').footer, isNot(contains('Данни към')));
    if (!_hasPoppler) return;
    expect(textOf(await save(report, 'patsient')), contains(line));
  });

  group('графиката различава неотговореното', () {
    ChartRecorder draw(SampleDiary diary, List<Day> days) {
      final sources = diary.sources;
      final recorder = ChartRecorder();
      DiaryChart(
        days: [for (final day in days) ChartDay.of(sources, day)],
        markers: const [],
        formats: Formats(lookupAppLocalizations(const Locale('bg'))),
        width: 300,
        fontSize: 10,
      ).paint(recorder);
      return recorder;
    }

    final day = Day(2026, 12, 14);

    test('няма отговор, „нямаше“ и непотвърден ден са три различни неща', () {
      // Нищо не е отбелязано: лента за пристъпите и по една за двете състояния.
      final nothing = draw(SampleDiary.blank(), [day]);
      expect((nothing.missing, nothing.frames), (3, 0));

      final none = draw(
        SampleDiary.blank()
          ..addEntry('2026-12-14', EpisodeDayStatus.none)
          ..addState('2026-12-14', StateKind.weakness, StateGrade.none)
          ..addState('2026-12-14', StateKind.stiffness, StateGrade.none),
        [day],
      );
      expect((none.missing, none.frames), (0, 0));

      final unclear = draw(
        SampleDiary.blank()
          ..addEntry('2026-12-14', EpisodeDayStatus.mayHaveMissed)
          ..addState('2026-12-14', StateKind.weakness, StateGrade.none),
        [day],
      );
      expect((unclear.missing, unclear.frames), (1, 1));
    });

    test('гърч и друг вид в един ден: двата знака', () {
      final both = draw(
        SampleDiary.blank()
          ..addEpisode('2026-12-14', '10:00', 2, type: EpisodeType.seizure)
          ..addEpisode('2026-12-14', '15:00', 5, type: EpisodeType.eyes),
        [day],
      );
      expect((both.diamonds, both.squares), (1, 1));
    });

    test('двата знака са обяснени в PDF', () async {
      final report = content(SampleDiary(days: 40), 'bg');
      if (!_hasPoppler) return;
      final text = textOf(await save(report, 'legenda'));
      expect(text, contains(report.l10n.reportsLegendUnclear));
      expect(text, contains(report.l10n.commonNoData));
    });
  });

  test('под 0,1 часа се пишат минути, а не 0,0', () {
    final formats = Formats(lookupAppLocalizations(const Locale('bg')));
    ReportTime time(
      int minutes, {
      bool atLeast = false,
      bool approximate = false,
    }) => (
      total: Duration(minutes: minutes),
      atLeast: atLeast,
      approximate: approximate,
    );
    expect(formats.cellHours(time(2)), '2 мин');
    expect(formats.cellHours(time(2, atLeast: true)), '≥2 мин');
    expect(formats.cellHours(time(6)), '0,1');
    expect(formats.cellHours(time(84, approximate: true)), '~1,4');
    // „Поне“ е по-силно от „около“.
    expect(
      formats.cellHours(time(84, atLeast: true, approximate: true)),
      '≥1,4',
    );
    expect(
      formats.reportHours((
        total: const Duration(minutes: 2),
        atLeast: false,
        approximate: true,
      )),
      'около 2 мин',
    );
    expect(
      formats.reportHours((
        total: const Duration(minutes: 90),
        atLeast: true,
        approximate: false,
      )),
      'поне 1,5 ч',
    );
  });

  test('заглавието на деня казва годината, когато не е тази', () {
    final formats = Formats(lookupAppLocalizations(const Locale('bg')));
    final today = Day(2026, 12, 22);
    expect(formats.dayTitle(today, today), 'вторник, 22 декември');
    expect(
      formats.dayTitle(Day(2025, 12, 22), today),
      'понеделник, 22 декември 2025',
    );
  });

  test('само пристъп с неизвестен край: без измислени числа', () {
    final diary = SampleDiary.unknownEnd();
    final report = content(diary, 'bg', days: [Day(2026, 12, 16)]);
    expect(report.typeRows, [
      ['Плегия', '1', '–', 'с неизвестен край'],
    ]);
    expect(report.typeNotes.join(), isNot(contains('Свършили до 30')));
    expect(report.typeNotes.join(), isNot(contains('Най-дълъг')));
  });

  test('период без пристъп: „нямаше“ само ако е отбелязано', () async {
    final diary = SampleDiary.blank()
      ..addEntry('2026-12-14', EpisodeDayStatus.none)
      ..addEntry('2026-12-15', EpisodeDayStatus.mayHaveMissed);
    final confirmed = content(diary, 'bg', days: [Day(2026, 12, 14)]);
    expect(confirmed.typeRows, isEmpty);
    expect(confirmed.noEpisodesText, 'Нямаше пристъпи, отбелязано изрично.');
    expect(confirmed.unclearNote, isNull);

    final both = content(
      diary,
      'bg',
      days: daysBetween(Day(2026, 12, 14), Day(2026, 12, 15)),
    );
    expect(both.noEpisodesText, startsWith('Няма записани пристъпи.'));
    expect(both.unclearNote, startsWith('В още 1 попълнен ден'));
    if (!_hasPoppler) return;
    final file = await save(both, 'bez-pristap');
    expect(pages(file), 1);
    expect(textOf(file), contains(both.noEpisodesText));
  });

  test('чистят се само нашите файлове', () async {
    final shared = Directory('${folder.path}/share')..createSync();
    final ours = File('${shared.path}/Дневник-2026-11-12-2026-12-21.pdf');
    final other = File('${shared.path}/backup.pdf');
    for (final file in [ours, other]) {
      file.writeAsStringSync('x');
    }
    await SystemReportOutput(
      folders: () async => [shared, Directory('${folder.path}/none')],
    ).cleanUp();
    expect(ours.existsSync(), isFalse);
    expect(other.existsSync(), isTrue);
  });

  group('споделеният файл се трие', () {
    // Всяко чистене пита за папките; истински файлове тук няма.
    for (final fails in [false, true]) {
      testWidgets('10 минути след споделяне${fails ? ', и при грешка' : ''}', (
        tester,
      ) async {
        var cleanings = 0;
        final output = SystemReportOutput(
          folders: () async {
            cleanings++;
            return const [];
          },
          share: (_, _, _) async {
            if (fails) throw const FileSystemException('пълна памет');
          },
        );
        final shared = output.sharePdf(Uint8List(0), 'x.pdf', Rect.zero);
        await (fails
            ? expectLater(shared, throwsA(isA<FileSystemException>()))
            : shared);
        expect(cleanings, 1);
        await tester.pump(const Duration(minutes: 9));
        expect(cleanings, 1);
        await tester.pump(const Duration(minutes: 2));
        expect(cleanings, 2);
      });
    }

    test('при старт и при окончателно изтриване на дете', () async {
      var cleanings = 0;
      final output = SystemReportOutput(
        folders: () async {
          cleanings++;
          return const [];
        },
      );
      await cleanReportFiles(output);
      expect(cleanings, 1);
      // Липсваща папка не бива да спира стартирането.
      await cleanReportFiles(
        SystemReportOutput(
          folders: () => throw const FileSystemException('няма папка'),
        ),
      );

      final container = ProviderContainer(
        overrides: [
          reportOutputProvider.overrideWithValue(output),
          quickRecordCleanupProvider.overrideWithValue((_) async {}),
        ],
      );
      addTearDown(container.dispose);
      for (final hook in container.read(childDeletedHooksProvider).values) {
        try {
          await hook((childId: 'child', attachmentFiles: const []));
        } on Object {
          // Чуждите чистения искат истински настройки; както при изтриване,
          // грешка в едно не спира другите.
          continue;
        }
      }
      expect(cleanings, 2);
    });
  });
}

/// Брои какво е нарисувано, вместо да го рисува.
class ChartRecorder implements ChartCanvas {
  int missing = 0, frames = 0, diamonds = 0, squares = 0;

  @override
  void rect(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink, {
    bool hatched = false,
  }) {
    if (ink == ChartInk.muted) missing++;
  }

  @override
  void frame(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink,
  ) => frames++;

  @override
  void diamond(double x, double y, double radius, ChartInk ink) => diamonds++;

  @override
  void square(double x, double y, double radius, ChartInk ink) => squares++;

  @override
  void noSuchMethod(Invocation invocation) {}
}

/// [item] с други полета, както ги пази историята на лечението.
PlanItem _changed(
  PlanItem item,
  Map<String, Object?> fields, {
  String? id,
  Day? startedOn,
  Day? endedOn,
  String? continuesId,
  bool noStart = false,
}) {
  final then = readSnapshot(item, _snapshot(item, fields));
  return PlanItem(
    id: id ?? item.id,
    childId: item.childId,
    createdAt: item.createdAt,
    updatedAt: item.updatedAt,
    revision: 1,
    deviceId: item.deviceId,
    role: item.role,
    category: item.category,
    name: then.name,
    amount: then.amount,
    unit: then.unit,
    concentration: then.concentration,
    route: then.route,
    form: then.form,
    times: then.times,
    amountsByTime: then.amountsByTime,
    weekdays: then.weekdays,
    reminder: false,
    startedOn: noStart ? null : startedOn ?? item.startedOn,
    endedOn: endedOn,
    continuesId: continuesId,
  );
}

String _snapshot(PlanItem item, Map<String, Object?> fields) => jsonEncode({
  ...jsonDecode(takeSnapshot(item)) as Map<String, Object?>,
  ...fields,
});

/// Промяна на [day], преди която полетата са били [before].
PlanChange _change(PlanItem item, Day day, Map<String, Object?> before) =>
    PlanChange(
      id: 'change-${item.id}',
      childId: item.childId,
      createdAt: item.createdAt,
      updatedAt: item.updatedAt,
      revision: 1,
      deviceId: item.deviceId,
      planItemId: item.id,
      changedOn: day,
      type: PlanChangeType.other,
      previous: _snapshot(item, before),
    );
