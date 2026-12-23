// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/backup/archive_format.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/data/backup/backup_support.dart';

// Прави test/data/backup/fixtures/archive-v1.diary: измислени данни и схемата
// преди последните колони, за да се вижда, че старите архиви се отварят.
// Файлът се прави веднъж и после не се сменя:
// flutter test tool/arhiv_v1_test.dart

const _dose = {
  'dose_amount',
  'dose_unit',
  'dose_concentration',
  'dose_flow',
  'dose_minutes',
};

const _newer = {
  'record_changes': {'from_import'},
  'episodes': {'joined_into_id'},
  'intakes': _dose,
  'aid_given': {..._dose, 'product_name', 'product_category'},
  'children': {'do_not_give', 'contact_list', 'doctor_plan_changed_on'},
  'plan_items': {'do_not_stop_abruptly', 'continues_id'},
  'plan_changes': {'previous'},
  'day_entries': {'status_decision'},
  'observations': {'anaesthesia', 'had_complications', 'complications'},
};

void main() {
  test('архив версия 1', () async {
    final file = File('test/data/backup/fixtures/archive-v1.diary');
    if (file.existsSync()) return;
    final phone = Phone('мама');
    await phone.fill();
    final payload =
        (await openArchive(await phone.export(), testPassword))!
            as Map<String, Object?>;
    final tables = payload['tables']! as Map<String, Object?>;
    for (final MapEntry(key: name, value: columns) in _newer.entries) {
      final table = tables[name]! as Map<String, Object?>;
      final names = table['columns']! as List;
      for (final column in columns) {
        final index = names.indexOf(column);
        if (index < 0) continue;
        names.removeAt(index);
        for (final row in table['rows']! as List) {
          (row as List).removeAt(index);
        }
      }
    }
    await file.create(recursive: true);
    await file.writeAsBytes(await sealArchive(payload, testPassword));
  });
}
