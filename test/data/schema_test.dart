// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../drift/diary/generated/schema.dart';

void main() {
  test('таблиците съвпадат с изнесената схема в drift_schemas', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final database = AppDatabase(await verifier.startAt(1));
    addTearDown(database.close);
    await verifier.migrateAndValidate(database, database.schemaVersion);
  });

  test('новосъздадена база има точно изнесената схема', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    final database = AppDatabase(schema.newConnection());
    addTearDown(database.close);
    await database.validateDatabaseSchema();
    expect(database.allTables.map((t) => t.actualTableName).toSet(), {
      'children',
      'episodes',
      'episode_events',
      'episode_parts',
      'aid_given',
      'day_entries',
      'day_states',
      'exposures',
      'plan_items',
      'plan_changes',
      'intakes',
      'observations',
      'attachments',
      'record_changes',
      'deleted_children',
      'local_values',
    });
  });
}
