// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';

import 'export_table.dart';

/// Разделителят върви с десетичния знак на същия вид регионални настройки.
enum CsvStyle {
  semicolon(';', ','),
  comma(',', '.');

  const CsvStyle(this.delimiter, this.decimalMark);

  final String delimiter;
  final String decimalMark;
}

/// UTF-8 с BOM, иначе Excel разваля кирилицата.
Uint8List writeCsv(ExportTable table, CsvStyle style) {
  Object? cell(Object? value) => switch (value) {
    null || int() => value,
    double() => _Number('$value'.replaceAll('.', style.decimalMark)),
    String() => safeCsvText(value),
    _ => '$value',
  };
  final text =
      CsvEncoder(
        fieldDelimiter: style.delimiter,
        quoteMode: QuoteMode.strings,
        addBom: true,
      ).convert([
        [for (final column in table.columns) safeCsvText(column.title)],
        for (final row in table.rows) [for (final value in row) cell(value)],
      ]);
  return Uint8List.fromList(utf8.encode(text));
}

/// Не е `String`, за да не попадне в защитата за текст. При десетична запетая
/// разделителят е точка и запетая, затова кавички не трябват.
class _Number {
  const _Number(this.text);

  final String text;

  @override
  String toString() => text;
}

final _formulaStart = RegExp('^\\s*[=+\\-@\uff1d\uff0b\uff0d\uff20]');
final _controlStart = RegExp(r'^[\t\r\n]');

/// Текст, който програмата за таблици би изпълнила като формула, започва с
/// апостроф. Само за текст: отрицателно число не се променя.
String safeCsvText(String text) =>
    _formulaStart.hasMatch(text) || _controlStart.hasMatch(text)
    ? "'$text"
    : text;
