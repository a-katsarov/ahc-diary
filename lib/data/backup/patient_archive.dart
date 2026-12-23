// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../domain/enums.dart';
import '../../domain/time.dart';
import '../video/video_store.dart';
import 'archive_content.dart';
import 'diary_rows.dart';
import 'sync_state.dart';

// Едно и също дете може да е и собствено, и пациент: лекар, който е и родител,
// или телефон, ползван и за двете. Пациентът получава свои номера, изведени от
// тези в архива, затова двата дневника никога не се смесват, а по-нов архив
// пак намира същия пациент.

const _namespace = '6f0f1c2e-5d0b-5c6e-9a54-0f1d6b7a3c11';

/// Номерът, под който записът от архив стои при пациентите.
String patientRecordId(String id) => const Uuid().v5(_namespace, id);

/// Името на видеото при пациента: файлът му е отделен от този на родителя.
String patientFileName(String name) => isVideoFileName(name)
    ? videoFileName(patientRecordId(name.substring(0, name.length - 4)))
    : name;

/// Архивът, както влиза в собствения дневник: дете от архив никога не е
/// пациент, дори да е изнесено така.
ArchiveContent asOwnArchive(ArchiveContent file) => _withChildren(
  file,
  file.rows,
  file.sync,
  (_) => const {
    'origin': 'own',
    'archive_date': null,
    'consent_confirmed_at': null,
  },
);

/// Архивът с номерата на пациента. [patients] са вече внесените: датата на
/// архива и съгласието не са промяна, направена от родителя.
ArchiveContent asPatientArchive(
  ArchiveContent file,
  Map<String, Row> patients,
) => _withChildren(
  file,
  {
    for (final MapEntry(key: table, value: rows) in file.rows.entries)
      table: {
        for (final row in rows.values)
          if (_renamed(table, row) case final renamed) renamed.id: renamed,
      },
  },
  SyncState(
    seen: {
      for (final MapEntry(:key, :value) in file.sync.seen.entries)
        patientRecordId(key): value,
    },
    sameAs: {
      for (final MapEntry(:key, :value) in file.sync.sameAs.entries)
        patientRecordId(key): value.map(patientRecordId).toSet(),
    },
  ),
  (id) => {
    'origin': ChildOrigin.patient.name,
    'archive_date': patients[id]?['archive_date'],
    'consent_confirmed_at': patients[id]?['consent_confirmed_at'],
  },
  asPatient: true,
);

/// Редът на пациента след внасяне: по-старият архив не връща датата назад.
Row importedPatient(
  Row child, {
  required Day archiveDay,
  required int consentAt,
}) {
  final known = child['archive_date'] as String?;
  return {
    ...child,
    'archive_date': known == null || Day.parse(known) < archiveDay
        ? archiveDay.iso
        : known,
    'consent_confirmed_at': consentAt,
  };
}

ArchiveContent _withChildren(
  ArchiveContent file,
  DiaryRows rows,
  SyncState sync,
  Map<String, Object?> Function(String id) columns, {
  bool asPatient = false,
}) => ArchiveContent(
  exportedAt: file.exportedAt,
  deviceId: file.deviceId,
  author: file.author,
  sync: sync,
  rows: {
    ...rows,
    childrenTable: {
      for (final row in rows[childrenTable]!.values)
        row.id: {...row, ...columns(row.id)},
    },
  },
  videos: file.videos,
  settings: file.settings,
  // Белезите за изтрити деца са за другия родител, не за лекаря.
  deletedChildren: asPatient ? const {} : file.deletedChildren,
);

/// Сочи ли колоната към друг запис.
bool _isReference(String column) =>
    column == 'id' || (column.endsWith('_id') && column != 'device_id');

Row _renamed(String table, Row row) {
  Object? renamed(String column, Object? value) =>
      _isReference(column) && value is String ? patientRecordId(value) : value;
  final result = {
    for (final MapEntry(:key, :value) in row.entries) key: renamed(key, value),
  };
  switch (table) {
    case 'attachments':
      result['file_name'] = patientFileName(row['file_name']! as String);
    case 'episode_events' when row['type'] == EpisodeEventType.video.name:
      if (row['value'] case final String video) {
        result['value'] = patientRecordId(video);
      }
    case 'day_entries':
      // Решението за деня сочи към записа на другия родител.
      if (row['status_decision'] case final String decision) {
        result['status_decision'] = jsonEncode({
          for (final MapEntry(:key, :value)
              in (jsonDecode(decision) as Map).entries)
            patientRecordId('$key'): value,
        });
      }
    case 'record_changes':
      final before = jsonDecode(row['before']! as String) as Map;
      result['before'] = jsonEncode({
        for (final MapEntry(:key, :value) in before.entries)
          '$key': renamed('$key', value),
      });
  }
  return result;
}
