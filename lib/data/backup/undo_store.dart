// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../db/database_key.dart';
import 'archive_format.dart';
import 'backup_failure.dart';
import 'diary_rows.dart';
import 'sync_state.dart';

/// Пуска тежката работа извън главния isolate; в тестове може да е направо.
typedef BackgroundRunner = Future<T> Function<T>(Future<T> Function() work);

/// Какво е било преди последното внасяне.
class ImportUndo {
  const ImportUndo({
    required this.importedAt,
    required this.author,
    required this.sync,
    required this.entries,
    this.deletedChildren = const {},
    this.marksAdded = const {},
    this.videos = const {},
    this.settings = const {},
  });

  factory ImportUndo.fromJson(Map<String, Object?> json) => ImportUndo(
    importedAt: DateTime.fromMillisecondsSinceEpoch(
      json['importedAt']! as int,
      isUtc: true,
    ),
    author: json['author'] as String?,
    sync: SyncState.fromJson(json['sync']),
    deletedChildren: (json['deletedChildren']! as Map).cast<String, int>(),
    marksAdded: (json['marksAdded']! as List).cast<String>().toSet(),
    // В по-старо копие го няма: тогава не се знае и нищо не се трие.
    videos: {...?(json['videos'] as List?)?.cast<String>()},
    settings: (json['settings']! as Map).cast<String, List<Object?>>(),
    entries: [
      for (final entry in (json['entries']! as List).cast<Map>())
        (
          table: entry['table'] as String,
          before: (entry['before'] as Map?)?.cast<String, Object?>(),
          after: (entry['after'] as Map).cast<String, Object?>(),
        ),
    ],
  );

  final DateTime importedAt;
  final String? author;
  final SyncState sync;
  final List<UndoEntry> entries;

  /// Белезите за изтрити деца преди внасянето.
  final Map<String, int> deletedChildren;

  /// Сменените настройки: старата и внесената стойност; `null` за липсваща.
  final Map<String, List<Object?>> settings;

  /// Белезите, дошли с архива.
  final Set<String> marksAdded;

  /// Видеата и снимките, чиито файлове преди внасянето ги е нямало тук. Само те
  /// се трият с отмяната.
  final Set<String> videos;

  Map<String, Object?> toJson() => {
    'importedAt': importedAt.millisecondsSinceEpoch,
    'author': author,
    'sync': sync.toJson(),
    'deletedChildren': deletedChildren,
    'marksAdded': marksAdded.toList(),
    'videos': videos.toList(),
    'settings': settings,
    'entries': [
      for (final entry in entries)
        {'table': entry.table, 'before': entry.before, 'after': entry.after},
    ],
  };
}

/// `before` е `null` за добавен ред. От `after` стигат `id` и подписът.
typedef UndoEntry = ({String table, Row? before, Row after});

/// Копието за отмяна: шифрован файл до базата, само за последното внасяне.
class UndoStore {
  const UndoStore(this.directory, this.keys, this.run);

  static const fileName = 'import-undo.bin';

  final Directory directory;
  final DatabaseKeyStore keys;
  final BackgroundRunner run;

  File get _file => File(p.join(directory.path, fileName));
  File get _next => File('${_file.path}.new');

  /// Пише до стария файл; той се сменя чак с [commit].
  Future<void> prepare(ImportUndo undo) async {
    try {
      final key = await _key();
      final json = undo.toJson();
      final bytes = await run(_sealing(json, key));
      await directory.create(recursive: true);
      await _next.writeAsBytes(bytes, flush: true);
    } on Object catch (error) {
      await discard();
      throw BackupException(BackupProblem.noUndo, '${error.runtimeType}');
    }
  }

  static Future<Uint8List> Function() _sealing(Object json, String key) =>
      () => sealLocal(json, key);

  static Future<Object?> Function() _opening(Uint8List bytes, String key) =>
      () => openLocal(bytes, key);

  Future<void> commit() => _next.rename(_file.path);

  Future<void> discard() => _delete(_next);

  /// `null`, ако няма какво да се отмени или копието не се чете.
  Future<ImportUndo?> read() async {
    try {
      // Приложението е спряло между записа в базата и смяната на файла.
      // Ако записът не е станал, отмяната няма да намери какво да върне.
      if (_next.existsSync()) await commit();
      if (!_file.existsSync()) return null;
      final key = await _key();
      final bytes = await _file.readAsBytes();
      final json = await run(_opening(bytes, key));
      return ImportUndo.fromJson(json! as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  Future<void> clear() async {
    await _delete(_next);
    await _delete(_file);
  }

  Future<void> _delete(File file) async {
    if (file.existsSync()) await file.delete();
  }

  Future<String> _key() async {
    final key = await keys.read();
    if (key == null || !isDatabaseKey(key)) {
      throw const BackupException(BackupProblem.noUndo);
    }
    return key;
  }
}
