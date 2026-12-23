// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:typed_data';

import 'package:excel_plus/excel_plus.dart';

import '../../domain/time.dart';
import 'backup_failure.dart';
import 'export_table.dart';

/// Единственото място, което познава пакета за Excel.
///
/// Въведеното от родителя е винаги текстова клетка, никога формула.
Uint8List writeXlsx(List<ExportTable> tables) {
  final excel = Excel.createExcel();
  final first = excel.getDefaultSheet()!;
  excel.rename(first, tables.first.name);
  final header = CellStyle(bold: true, verticalAlign: VerticalAlign.Top);
  final wrapped = CellStyle(
    textWrapping: TextWrapping.WrapText,
    verticalAlign: VerticalAlign.Top,
  );
  final number = CellStyle(verticalAlign: VerticalAlign.Top);
  final date = CellStyle(
    verticalAlign: VerticalAlign.Top,
    numberFormat: NumFormat.custom(formatCode: 'yyyy-mm-dd'),
  );
  final time = CellStyle(
    verticalAlign: VerticalAlign.Top,
    numberFormat: NumFormat.custom(formatCode: 'hh:mm'),
  );
  for (final table in tables) {
    final sheet = excel[table.name]..freezePanes(rows: 1);
    void put(int column, int row, CellValue value, CellStyle style) =>
        sheet.updateCell(
          CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row),
          value,
          cellStyle: style,
        );
    for (final (column, (:title, description: _)) in table.columns.indexed) {
      put(column, 0, TextCellValue(title), header);
      sheet.setColumnWidth(column, _widthOf(table, column));
    }
    for (final (index, row) in table.rows.indexed) {
      for (final (column, value) in row.indexed) {
        switch (value) {
          case null:
            break;
          case int():
            put(column, index + 1, IntCellValue(value), number);
          case double():
            put(column, index + 1, DoubleCellValue(value), number);
          case Day():
            put(
              column,
              index + 1,
              DateCellValue(
                year: value.year,
                month: value.month,
                day: value.day,
              ),
              date,
            );
          case ClockTime():
            put(
              column,
              index + 1,
              TimeCellValue(hour: value.hour, minute: value.minute),
              time,
            );
          default:
            put(column, index + 1, TextCellValue(_fitting('$value')), wrapped);
        }
      }
    }
  }
  excel.setDefaultSheet(tables.first.name);
  final bytes = excel.encode();
  if (bytes == null) throw const BackupException(BackupProblem.cannotCreate);
  return Uint8List.fromList(bytes);
}

/// Excel отказва файла, ако в клетка има повече знаци.
String _fitting(String text) {
  const limit = 32767;
  return text.length <= limit ? text : '${text.substring(0, limit - 2)}…';
}

double _widthOf(ExportTable table, int column) {
  var longest = table.columns[column].title.length;
  for (final row in table.rows.take(200)) {
    final length = '${row[column] ?? ''}'.length;
    if (length > longest) longest = length;
  }
  return (longest + 2).clamp(10, 50).toDouble();
}
