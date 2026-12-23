// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../domain/time.dart';

/// Таблица за човек: един лист в Excel или един файл CSV.
///
/// Стойностите са `null` (празно), `int`, `double`, [Day], [ClockTime] или
/// `String`. „Няма запис“ е `null`, никога нула.
class ExportTable {
  const ExportTable({
    required this.name,
    required this.columns,
    required this.rows,
  });

  final String name;
  final List<ExportColumn> columns;
  final List<List<Object?>> rows;
}

typedef ExportColumn = ({String title, String description});
