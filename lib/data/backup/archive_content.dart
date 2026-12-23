// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../db/database.dart';
import 'archive_videos.dart';
import 'backup_failure.dart';
import 'diary_rows.dart';
import 'sync_state.dart';

/// Настройките, които минават на друг телефон, и какво е вярна стойност.
/// PIN кодът и заключването са на устройството и не се пренасят.
final sharedSettings = <String, bool Function(Object?)>{
  'emergency.number': (value) =>
      value is String && RegExp(r'^\+?\d{2,15}$').hasMatch(value),
  'reminders.daily': (value) => value is bool,
  'reminders.dailyTime': (value) =>
      value is String && RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(value),
  'reminders.dailyRepeat': (value) => value is bool,
};

/// Съдържанието на архива: кой, кога и какво е записал.
class ArchiveContent {
  const ArchiveContent({
    required this.exportedAt,
    required this.deviceId,
    required this.author,
    required this.sync,
    required this.rows,
    this.videos,
    this.deletedChildren = const {},
    this.settings = const {},
  });

  /// Проверява всичко. При съмнение отказва целия файл: частично внасяне няма.
  factory ArchiveContent.fromJson(AppDatabase db, Object? json) {
    Never fail(String what) =>
        throw BackupException(BackupProblem.invalidContent, what);
    if (json is! Map<String, Object?>) fail('payload');
    final version = json['payloadVersion'];
    final schema = json['schemaVersion'];
    if (version is! int || schema is! int || version < 1 || schema < 1) {
      fail('version');
    }
    // Първата версия няма по-стари. След промяна на таблица старите архиви
    // се допълват тук до новата схема.
    if (version > payloadVersion || schema > db.schemaVersion) {
      throw const BackupException(BackupProblem.newerVersion);
    }
    // Непознатото не се пропуска мълчаливо, на никое ниво.
    if (!json.keys.every(_fields.contains)) {
      throw const BackupException(BackupProblem.newerVersion);
    }
    final exportedAt = json['exportedAt'];
    final deviceId = json['deviceId'];
    final author = json['author'];
    if (!isTimestamp(exportedAt)) fail('exportedAt');
    if (deviceId is! String || deviceId.isEmpty || deviceId.length > 100) {
      fail('deviceId');
    }
    if (author is! String? || (author?.length ?? 0) > maxAuthorLength) {
      fail('author');
    }
    final tables = json['tables'];
    if (tables is! Map<String, Object?>) fail('tables');
    if (tables.keys.any((name) => !backupTables.contains(name))) {
      throw const BackupException(BackupProblem.newerVersion);
    }
    final rows = emptyRows();
    for (final name in backupTables) {
      final table = tables[name];
      // По-старият архив не познава таблицата.
      if (table == null) continue;
      if (table is! Map<String, Object?>) fail(name);
      final columns = table['columns'];
      final values = table['rows'];
      if (columns is! List || values is! List) fail(name);
      if (columns.toSet().length != columns.length) fail(name);
      final known = {
        for (final column in tableNamed(db, name).$columns) column.name,
      };
      if (columns.any((column) => !known.contains(column))) {
        throw const BackupException(BackupProblem.newerVersion);
      }
      for (final value in values) {
        if (value is! List || value.length != columns.length) fail(name);
        final row = checkedRow(db, name, {
          // Каквото по-старият архив не познава, е със стойността си по
          // подразбиране или празно.
          for (final column in tableNamed(db, name).$columns)
            if (!columns.contains(column.name))
              column.name: columnDefault(column),
          for (final (index, column) in columns.indexed)
            '$column': value[index],
        });
        if (rows[name]!.containsKey(row.id)) fail('$name.id');
        rows[name]![row.id] = row;
      }
    }
    checkReferences(rows);
    if (rows[childrenTable]!.isEmpty) fail(childrenTable);
    final sync = SyncState.fromJson(json['sync']);
    if (sync.sameAs.values.any((ids) => !ids.every(isRecordId)) ||
        sync.seen.values.any((times) => !times.values.every(isTimestamp))) {
      fail('sync');
    }
    final deleted = json['deletedChildren'];
    if (deleted is! Map<String, Object?> ||
        !deleted.keys.every(isRecordId) ||
        !deleted.values.every(isTimestamp)) {
      fail('deletedChildren');
    }
    final settings = json['settings'] ?? const <String, Object?>{};
    if (settings is! Map<String, Object?>) fail('settings');
    if (!settings.keys.every(sharedSettings.containsKey)) {
      throw const BackupException(BackupProblem.newerVersion);
    }
    for (final MapEntry(:key, :value) in settings.entries) {
      if (!sharedSettings[key]!(value)) fail('settings.$key');
    }
    final videos = ArchiveVideos.fromJson(json['videos']);
    if (videos == null && json['videos'] != null) fail('videos');
    return ArchiveContent(
      exportedAt: DateTime.fromMillisecondsSinceEpoch(
        exportedAt! as int,
        isUtc: true,
      ),
      deviceId: deviceId,
      author: author,
      sync: sync,
      rows: rows,
      videos: videos,
      deletedChildren: deleted.cast<String, int>(),
      settings: settings,
    );
  }

  static const payloadVersion = 1;
  static const _fields = {
    'payloadVersion',
    'schemaVersion',
    'exportedAt',
    'deviceId',
    'author',
    'sync',
    'tables',
    'videos',
    'deletedChildren',
    'settings',
  };
  static const maxAuthorLength = 60;

  final DateTime exportedAt;
  final String deviceId;

  /// Кой е направил архива, например „татко“.
  final String? author;
  final SyncState sync;
  final DiaryRows rows;

  /// Децата, изтрити завинаги от телефона, направил архива: `id` и кога.
  final Map<String, int> deletedChildren;

  /// Настройките от [sharedSettings], които родителят е сменил.
  final Map<String, Object?> settings;

  /// Списъкът и ключът на видеата; `null` за архив без тях.
  final ArchiveVideos? videos;

  Map<String, Object?> toJson(AppDatabase db) => {
    'payloadVersion': payloadVersion,
    'schemaVersion': db.schemaVersion,
    'exportedAt': exportedAt.millisecondsSinceEpoch,
    'deviceId': deviceId,
    'author': author,
    'sync': sync.toJson(),
    'videos': ?videos?.toJson(),
    'deletedChildren': deletedChildren,
    if (settings.isNotEmpty) 'settings': settings,
    'tables': {
      for (final name in backupTables)
        if ([for (final column in tableNamed(db, name).$columns) column.name]
            case final columns)
          name: {
            'columns': columns,
            'rows': [
              for (final row in rows[name]!.values)
                [for (final column in columns) row[column]],
            ],
          },
    },
  };
}
