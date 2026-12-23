// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';
import 'dart:math' show ln2, log;

import 'package:ahc_diary/data/backup/csv_writer.dart';
import 'package:ahc_diary/data/backup/export_table.dart';
import 'package:ahc_diary/data/backup/file_exchange.dart';
import 'package:ahc_diary/data/backup/passphrase.dart';
import 'package:ahc_diary/data/backup/xlsx_writer.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:csv/csv.dart';
import 'package:excel_plus/excel_plus.dart';
import 'package:flutter_test/flutter_test.dart';

/// Текстовете, които програмата за таблици би изпълнила.
const _dangerous = [
  '=1+1',
  '+359 88',
  '-2',
  '@SUM(A1)',
  '\t=1+1',
  '\r=1',
  '\n=1',
  '  =1+1',
  '＝1+1',
  '＋1',
  '－1',
  '＠a',
  '=HYPERLINK("http://example.org";"x")',
];

ExportTable _table(List<List<Object?>> rows) => ExportTable(
  name: 'Пристъпи',
  columns: [
    for (var i = 0; i < rows.first.length; i++)
      (title: 'Колона $i', description: ''),
  ],
  rows: rows,
);

void main() {
  group('CSV', () {
    String text(ExportTable table, [CsvStyle style = CsvStyle.semicolon]) =>
        utf8.decode(writeCsv(table, style));

    test('започва с BOM и пази кирилицата', () {
      final bytes = writeCsv(
        _table([
          ['Плегия, „ляво“'],
        ]),
        CsvStyle.semicolon,
      );
      expect(bytes.take(3), [0xef, 0xbb, 0xbf]);
      expect(utf8.decode(bytes), contains('"Плегия, „ляво“"'));
    });

    test('формула в текст се обезврежда', () {
      for (final value in _dangerous) {
        final csv = text(
          _table([
            [value],
          ]),
        );
        expect(csv, contains('"\'${value.replaceAll('"', '""')}"'));
      }
      expect(safeCsvText('обикновен текст - 5'), 'обикновен текст - 5');
    });

    test('числата, датите и празното не се променят', () {
      final row = [
        -2,
        -1.5,
        7.5,
        Day(2026, 12, 1),
        const ClockTime(8, 5),
        null,
      ];
      expect(
        text(_table([row])).split('\r\n')[1],
        '-2;-1,5;7,5;2026-12-01;08:05;'.replaceAllMapped(
          RegExp('2026-12-01|08:05'),
          (m) => '"${m[0]}"',
        ),
      );
      expect(
        text(_table([row]), CsvStyle.comma).split('\r\n')[1],
        '-2,-1.5,7.5,"2026-12-01","08:05",',
      );
    });

    test('разделител, кавички и нов ред остават в клетката', () {
      const value = 'а;б,в "г"\nд';
      final csv = text(
        _table([
          [value, 1],
        ]),
      );
      final rows = CsvDecoder(fieldDelimiter: ';')
          .convert(csv.replaceFirst('\ufeff', ''));
      expect(rows[1].first, value);
    });
  });

  group('Excel', () {
    test('текстът никога не е формула, типовете са истински', () {
      final long = 'я' * 40000;
      final bytes = writeXlsx([
        _table([
          for (final value in _dangerous) [value, -2, 7.5, null, null],
          ['край', 0, 0.5, Day(2026, 12, 1), const ClockTime(8, 5)],
          [long, null, null, null, null],
        ]),
        _table([
          ['втори'],
        ]).renamed('Дни'),
      ]);
      final excel = Excel.decodeBytes(bytes);
      expect(excel.tables.keys, ['Пристъпи', 'Дни']);
      final rows = excel['Пристъпи'].rows;
      for (final (index, value) in _dangerous.indexed) {
        final cell = rows[index + 1][0]!.value;
        expect(cell, isA<TextCellValue>(), reason: value);
        // Връщане на каретката се уеднаквява от самия XML.
        expect('$cell'.replaceAll('\r', '\n'), value.replaceAll('\r', '\n'));
        expect(rows[index + 1][1]!.value, const IntCellValue(-2));
        expect(rows[index + 1][2]!.value, const DoubleCellValue(7.5));
        expect(rows[index + 1][3]?.value, isNull);
      }
      final last = rows[_dangerous.length + 1];
      expect(
        last[3]!.value,
        const DateCellValue(year: 2026, month: 12, day: 1),
      );
      expect(last[4]!.value, const TimeCellValue(hour: 8, minute: 5));
      expect(
        '${rows[_dangerous.length + 2][0]!.value}'.length,
        lessThanOrEqualTo(32767),
      );
    });

    test('LibreOffice отваря файла и вижда същото', () async {
      final folder = Directory.systemTemp.createTempSync('xlsx_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/diary-backup.xlsx')
        ..writeAsBytesSync(
          writeXlsx([
            _table([
              ['=1+1', -2, 7.5, Day(2026, 12, 1), const ClockTime(8, 5)],
              ['Плегия „ляво“', null, null, null, null],
            ]),
          ]),
        );
      final result = await Process.run('soffice', [
        '-env:UserInstallation=file://${folder.path}/profile',
        '--headless',
        '--convert-to',
        'csv:Text - txt - csv (StarCalc):59,34,76',
        '--outdir',
        folder.path,
        file.path,
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      final lines = File('${folder.path}/diary-backup.csv').readAsLinesSync();
      expect(lines[1], matches(r'^=1\+1;-2;7[.,]5;2026-12-01;08:05$'));
      expect(lines[2], startsWith('Плегия „ляво“'));
    }, skip: _hasLibreOffice ? false : 'няма LibreOffice на тази машина');
  });

  test('имената на файловете са само дата', () {
    final day = Day(2026, 12, 2);
    expect(backupFileName(day, 'diary'), 'diary-backup-2026-12-02.diary');
    expect(backupFileName(day, 'csv', 2), 'diary-backup-2026-12-02-2.csv');
  });

  group('предложената парола', () {
    for (final language in ['bg', 'en']) {
      test('$language: списъкът е чист и стига за 57 бита', () {
        final words = parseWords(
          File('assets/backup/words_$language.txt').readAsStringSync(),
        );
        expect(words.toSet(), hasLength(words.length));
        expect(
          passphraseWords * log(words.length) / ln2,
          greaterThanOrEqualTo(57),
        );
        // Думи, които тежат или обиждат, нямат място до болно дете.
        expect(
          words.toSet().intersection(const {
            'рак', 'магаре', 'маймуна', 'крава', 'коза', 'овца', 'джудже',
            'cancer', 'crab', 'donkey', 'cow', 'dwarf', 'monkey', 'needle', //
          }),
          isEmpty,
        );
        final letters = RegExp(language == 'bg' ? r'^[а-я]+$' : r'^[a-z]+$');
        for (final word in words) {
          // По-дългите не се събират на тесен телефон при 200 % текст.
          expect(word.length, lessThan(10), reason: word);
          expect(word, matches(letters));
        }
      });
    }
  });
}

final _hasLibreOffice = Platform.environment['PATH']!
    .split(':')
    .any((folder) => File('$folder/soffice').existsSync());

extension on ExportTable {
  ExportTable renamed(String name) =>
      ExportTable(name: name, columns: columns, rows: rows);
}
