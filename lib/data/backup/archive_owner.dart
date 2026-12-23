// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../domain/enums.dart';
import '../db/database.dart';
import 'archive_content.dart';
import 'diary_rows.dart';
import 'merge.dart';
import 'patient_archive.dart';
import 'sync_state.dart';

/// Чий е дневникът в архива според това, което телефонът вече знае.
enum ArchiveOwner { own, patient, unknown }

/// При [ArchiveOwner.unknown] се пита: пациент, влязъл сред собствените деца,
/// би се редактирал и би заминал с техния архив, без съгласие.
Future<ArchiveOwner> archiveOwner(
  AppDatabase db,
  SyncState known,
  ArchiveContent file,
) async {
  final here = {
    for (final origin in ChildOrigin.values) origin: <String, Row>{},
  };
  for (final row
      in await db.customSelect('SELECT * FROM $childrenTable').get()) {
    final child = {...row.data};
    here[ChildOrigin.values.byName(child['origin']! as String)]![child.id] =
        child;
  }
  final deleted = await readDeletedChildren(db);
  final ids = file.rows[childrenTable]!.keys;

  bool isKnown(ChildOrigin origin, String id, SyncState theirs) =>
      recognizeChild(id, here[origin]!, known, theirs) != null;
  // И детето, изтрито тук или от другия родител, е от семейството.
  final own =
      ids.isEmpty ||
      [
        ...ids,
        ...file.deletedChildren.keys,
      ].any((id) => isKnown(ChildOrigin.own, id, file.sync)) ||
      ids.any((id) => {id, ...?file.sync.sameAs[id]}.any(deleted.containsKey));
  final asPatient = SyncState(
    sameAs: {
      for (final MapEntry(:key, :value) in file.sync.sameAs.entries)
        patientRecordId(key): value.map(patientRecordId).toSet(),
    },
  );
  final patient = ids.any(
    (id) => isKnown(ChildOrigin.patient, patientRecordId(id), asPatient),
  );
  return switch ((own, patient)) {
    (true, false) => ArchiveOwner.own,
    (false, true) => ArchiveOwner.patient,
    _ => ArchiveOwner.unknown,
  };
}
