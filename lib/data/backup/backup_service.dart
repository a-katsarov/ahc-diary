// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;

import '../../domain/enums.dart';
import '../../domain/time.dart';
import '../db/database.dart';
import '../settings.dart';
import '../repositories/local_values.dart';
import '../settings_store.dart';
import 'archive_content.dart';
import 'archive_format.dart';
import 'archive_videos.dart';
import 'backup_failure.dart';
import 'diary_rows.dart';
import 'merge.dart';
import 'moved_episodes.dart';
import 'patient_archive.dart';
import 'sync_state.dart';
import 'undo_store.dart';

/// Отворен и проверен архив заедно с това, което би се променило.
class ImportPreview {
  const ImportPreview({
    required this.file,
    required this.answers,
    required this.result,
    required this.mine,
    required this.fingerprint,
    this.deletedHere = const {},
    this.asPatient = false,
  });

  final ArchiveContent file;
  final MergeAnswers answers;
  final MergeResult result;

  /// Дневникът към прегледа.
  final DiaryRows mine;
  final String fingerprint;

  /// Децата, изтрити завинаги от този телефон.
  final Map<String, int> deletedHere;

  /// Внася се при пациентите: [file] е вече с техните номера.
  final bool asPatient;
}

/// Какво не е станало, след като записите вече са внесени.
enum ImportTrouble { undo, settings, videos, deletion }

/// Създаване, преглед, внасяне и отмяна.
class BackupService {
  const BackupService({
    required this.db,
    required this.settings,
    required this.deviceId,
    required this.clock,
    required this.undo,
    required this.run,
    this.hasVideo = _noVideo,
    this.deleteVideo,
    this.zone = const DeviceZone(),
    this.cost = defaultKdfCost,
  });

  final AppDatabase db;
  final SettingsStore settings;
  final String deviceId;
  final DateTime Function() clock;
  final UndoStore undo;
  final BackgroundRunner run;
  final DayZone zone;

  /// Дали файлът на видеото е на този телефон.
  final bool Function(String fileName) hasVideo;

  /// Трие файла, ако никой жив запис не сочи към него.
  final Future<void> Function(String fileName)? deleteVideo;

  static bool _noVideo(String fileName) => false;
  final KdfCost cost;

  /// Шифрован архив с всичко за [childIds], и с изтритото; без тях са всички.
  Future<Uint8List> create({
    required String password,
    Set<String>? childIds,
    String? author,
    ArchiveVideos? videos,
    bool withoutInvalid = false,
  }) async {
    // Пациентите са на родителите си и не се изнасят оттук.
    final (full, marks) = await db.transaction(() async {
      final all = await readRows(db, origin: ChildOrigin.own);
      final ids = all[childrenTable]!.keys;
      final everyone = childIds == null || childIds.containsAll(ids);
      return (
        everyone
            ? all
            : await readRows(db, childIds: childIds, origin: ChildOrigin.own),
        // Архив само на едно дете не казва нищо за другите.
        everyone ? await readDeletedChildren(db) : const <String, int>{},
      );
    });
    final moved = clearedRows(full, movedAway(full[episodesTable]!.values));
    final all = {
      for (final MapEntry(key: table, value: records) in full.entries)
        table: {...records, ...moved[table]!},
    };
    // Каквото не може да се внесе обратно, не е архив: невалидните записи се
    // назовават и излизат само със съгласие.
    final invalid = await run(_checking(all));
    if (invalid.all.isNotEmpty && !withoutInvalid) {
      throw InvalidRecordsException(invalid.records, total: invalid.all.length);
    }
    final rows = {
      for (final MapEntry(key: table, value: records) in all.entries)
        table: {
          for (final row in records.values)
            if (!invalid.all.contains((table, row.id))) row.id: row,
        },
    };
    final now = clock().toUtc();
    var sync = const SyncState();
    final known = SyncState.read(settings);
    for (final id in rows[childrenTable]!.keys) {
      sync = sync.plus(
        id,
        seen: {...?known.seen[id], ..._myLatest(rows, id)},
        sameAs: known.sameAs[id] ?? const {},
      );
    }
    final content = ArchiveContent(
      exportedAt: now,
      deviceId: deviceId,
      author: author,
      sync: sync,
      rows: rows,
      videos: videos,
      deletedChildren: marks,
      settings: {
        for (final key in sharedSettings.keys) key: ?settings.get<Object>(key),
      },
    );
    return run(_sealing(content, password, cost));
  }

  // Отделни функции: иначе към другия isolate тръгва и отворената база.
  static Future<Uint8List> Function() _sealing(
    ArchiveContent content,
    String password,
    KdfCost cost,
  ) => () async {
    final db = schemaOnly();
    final payload = content.toJson(db);
    try {
      ArchiveContent.fromJson(db, payload);
    } on BackupException catch (error) {
      throw BackupException(BackupProblem.cannotCreate, error.detail);
    }
    return sealArchive(payload, password, cost: cost);
  };

  static Future<({List<InvalidRecord> records, Set<(String, String)> all})>
  Function()
  _checking(DiaryRows rows) =>
      () async => findInvalid(schemaOnly(), rows);

  static Future<ArchiveContent> Function() _opening(
    Uint8List bytes,
    String password,
  ) =>
      () async => ArchiveContent.fromJson(
        schemaOnly(),
        await openArchive(bytes, password),
      );

  /// Най-новият тукашен запис в архива. Часът на създаване не става: при
  /// преместен часовник той би обещал и записи, които още ги няма.
  Map<String, int> _myLatest(DiaryRows rows, String childId) {
    int? latest;
    for (final table in rows.values) {
      for (final row in table.values) {
        if (row.childId == childId && row.deviceId == deviceId) {
          latest = math.max(latest ?? row.updatedAt, row.updatedAt);
        }
      }
    }
    return {deviceId: ?latest};
  }

  /// Отваря и проверява файла. Нищо не записва.
  Future<ArchiveContent> open(Uint8List bytes, String password) async {
    // Чужд или твърде голям файл се отказва още тук, без тежка работа.
    if (bytes.length > maxArchiveBytes) {
      throw const BackupException(BackupProblem.tooLarge);
    }
    ArchiveHeader.parse(bytes);
    return run(_opening(bytes, password));
  }

  /// Какво би станало при тези отговори. Нищо не записва.
  Future<ImportPreview> preview(
    ArchiveContent file, [
    MergeAnswers answers = const MergeAnswers(),
  ]) => _look(file, answers, asPatient: false);

  /// Същото, но при пациентите: отделен дневник, само за четене.
  Future<ImportPreview> previewPatient(
    ArchiveContent file, [
    MergeAnswers answers = const MergeAnswers(),
  ]) => _look(file, answers, asPatient: true);

  Future<ImportPreview> _look(
    ArchiveContent archive,
    MergeAnswers answers, {
    required bool asPatient,
  }) => db.transaction(() async {
    final mine = await readRows(
      db,
      origin: asPatient ? ChildOrigin.patient : ChildOrigin.own,
    );
    final file = asPatient
        ? asPatientArchive(archive, mine[childrenTable]!)
        : asOwnArchive(archive);
    // Белезите са само за собствените деца.
    final deleted = asPatient ? const <String, int>{} : await _deletedHere();
    final result = _merge(mine, file, answers, deleted, asPatient: asPatient);
    await _refuseForeign(result.writes, asPatient: asPatient);
    return ImportPreview(
      file: file,
      answers: answers,
      deletedHere: deleted,
      result: result,
      mine: mine,
      fingerprint: await _fingerprint(),
      asPatient: asPatient,
    );
  });

  /// Собственото дете и пациентът са отделни дневници. Файл с номер, който
  /// вече е в другия, би презаписал чужд запис и се отказва целият.
  Future<void> _refuseForeign(
    DiaryRows writes, {
    required bool asPatient,
  }) async {
    final others = await readRows(
      db,
      origin: asPatient ? ChildOrigin.own : ChildOrigin.patient,
    );
    for (final table in backupTables) {
      if (writes[table]!.keys.any(others[table]!.containsKey)) {
        throw BackupException(BackupProblem.invalidContent, '$table.id');
      }
    }
  }

  Future<Map<String, int>> _deletedHere() => readDeletedChildren(db);

  MergeResult _merge(
    DiaryRows mine,
    ArchiveContent file,
    MergeAnswers answers,
    Map<String, int> deletedHere, {
    required bool asPatient,
  }) => mergeArchive(
    mine: mine,
    mySync: SyncState.read(settings),
    file: file,
    myDeviceId: deviceId,
    now: clock(),
    answers: answers,
    myAuthor: settings.get<String>('app.author'),
    myEarlierAuthors: SettingsNotifier.earlierAuthorsIn(settings),
    deletedHere: deletedHere,
    readOnly: asPatient,
    hasVideo: hasVideo,
  );

  /// Записва прегледаното в една транзакция: всичко или нищо.
  /// [settings] са избраните от настройките във файла.
  ///
  /// Връща какво не е станало, след като записите вече са внесени: това не е
  /// неуспешно внасяне.
  Future<Set<ImportTrouble>> apply(
    ImportPreview preview, {
    Map<String, Object?> settings = const {},
  }) {
    if (preview.asPatient) throw ArgumentError('applyPatient');
    return _write(preview, chosen: settings);
  }

  /// Същото за пациент. [consentAt] е кога лекарят е потвърдил съгласието за
  /// този файл.
  Future<Set<ImportTrouble>> applyPatient(
    ImportPreview preview, {
    required DateTime consentAt,
  }) {
    if (!preview.asPatient) throw ArgumentError('apply');
    return _write(preview, consentAt: consentAt);
  }

  Future<Set<ImportTrouble>> _write(
    ImportPreview preview, {
    DateTime? consentAt,
    Map<String, Object?> chosen = const {},
  }) async {
    final before = SyncState.read(settings);
    late final SyncState learned;
    try {
      await db.transaction(() async {
        if (await _fingerprint() != preview.fingerprint) {
          throw const BackupException(BackupProblem.changedMeanwhile);
        }
        // Наново, за да са новите версии с часа на записа, а не на прегледа.
        final result = _merge(
          preview.mine,
          preview.file,
          preview.answers,
          preview.deletedHere,
          asPatient: preview.asPatient,
        );
        final writes = result.writes;
        await _refuseForeign(writes, asPatient: preview.asPatient);
        learned = consentAt == null
            ? result.sync
            : _markPatients(preview, result, consentAt);
        await undo.prepare(
          ImportUndo(
            importedAt: clock().toUtc(),
            author: preview.file.author,
            sync: before,
            deletedChildren: await _deletedHere(),
            marksAdded: result.newMarks.keys.toSet(),
            videos: {
              for (final row in writes['attachments']!.values)
                if (row['file_name'] case final String name
                    when !preview.mine['attachments']!.containsKey(row.id) &&
                        !hasVideo(name))
                  name,
            },
            settings: {
              for (final MapEntry(:key, :value) in chosen.entries)
                key: [settings.get<Object>(key), value],
            },
            entries: [
              for (final table in backupTables)
                for (final row in writes[table]!.values)
                  (
                    table: table,
                    before: preview.mine[table]![row.id],
                    after: {for (final name in _signature) name: row[name]},
                  ),
            ],
          ),
        );
        await writeRows(db, writes);
        // Внесено редовно лечение маха отговора „Не приема нищо“.
        final local = LocalValuesStore(db);
        for (final childId in {
          for (final row in writes['plan_items']!.values)
            if (row['role'] == PlanRole.ongoing.name &&
                row['deleted_at'] == null)
              '${row['child_id']}',
        }) {
          await local.setTakesNothing(childId, value: false);
        }
        if (!preview.asPatient) {
          await writeDeletedChildren(
            db,
            {...result.newMarks, ...preview.deletedHere}
              ..removeWhere((id, _) => result.returned.contains(id)),
          );
        }
      });
    } on Object {
      await undo.discard();
      rethrow;
    }
    final trouble = <ImportTrouble>{};
    try {
      await undo.commit();
    } on Object {
      trouble.add(ImportTrouble.undo);
    }
    try {
      await learned.write(settings);
      if (preview.mine[childrenTable]!.isNotEmpty ||
          preview.result.writes[childrenTable]!.isNotEmpty) {
        // Още сега, а не при следващото отваряне.
        await settings.set(SettingsStore.diaryKey, true);
      }
      for (final MapEntry(:key, :value) in chosen.entries) {
        await settings.set(key, value);
      }
    } on Object {
      trouble.add(ImportTrouble.settings);
    }
    return trouble;
  }

  /// Датата на архива и съгласието: пишат се и когато друго не е ново.
  SyncState _markPatients(
    ImportPreview preview,
    MergeResult result,
    DateTime consentAt,
  ) {
    var sync = result.sync;
    final children = result.writes[childrenTable]!;
    for (final match in result.children) {
      final id = match.mine?.id ?? match.theirs.id;
      children[id] = importedPatient(
        children[id] ?? match.mine!,
        archiveDay: zone.dayOf(preview.file.exportedAt),
        consentAt: consentAt.toUtc().millisecondsSinceEpoch,
      );
      sync = sync.archived(id, preview.file.exportedAt.millisecondsSinceEpoch);
    }
    return sync;
  }

  static const _signature = ['id', 'revision', 'updated_at', 'device_id'];

  /// Връща дневника преди последното внасяне. Каквото е променено след него,
  /// остава. Връща броя на оставените редове.
  Future<int> undoLast(ImportUndo last) async {
    var kept = 0;
    await db.transaction(() async {
      final rows = await readRows(db);
      final restored = emptyRows();
      final added = <(String, String)>[];
      for (final (:table, :before, :after) in last.entries) {
        final row = rows[table]![after.id];
        if (row == null) continue;
        if (_signature.any((name) => row[name] != after[name])) {
          kept++;
          continue;
        }
        if (before == null) {
          added.add((table, after.id));
        } else {
          restored[table]![after.id] = before;
          rows[table]![after.id] = before;
        }
      }
      await writeRows(db, restored);
      // Децата преди родителите; ред, към който още нещо сочи, остава. Два
      // пристъпа може да са свързани, затова се минава, докато има какво.
      var left = [...added.reversed];
      for (var before = -1; before != left.length;) {
        before = left.length;
        final waiting = <(String, String)>[];
        for (final (table, id) in left) {
          if (_isReferenced(rows, table, id)) {
            waiting.add((table, id));
            continue;
          }
          rows[table]!.remove(id);
          await db.customUpdate(
            'DELETE FROM $table WHERE id = ?',
            variables: [Variable<String>(id)],
            updates: {tableNamed(db, table)},
          );
        }
        left = waiting;
      }
      kept += left.length;
      // Изтрито след внасянето дете остава изтрито.
      await writeDeletedChildren(
        db,
        {
          ...last.deletedChildren,
          for (final MapEntry(:key, :value) in (await _deletedHere()).entries)
            if (last.deletedChildren.containsKey(key) ||
                !last.marksAdded.contains(key))
              key: value,
        }..removeWhere((id, _) => rows[childrenTable]!.containsKey(id)),
      );
    });
    // Дневникът вече е върнат: грешка оттук нататък не значи неуспех.
    try {
      for (final name in last.videos) {
        await deleteVideo?.call(name);
      }
      await last.sync.write(settings);
      for (final MapEntry(:key, :value) in last.settings.entries) {
        final [before, imported] = value;
        // Сменената след внасянето настройка е избор на родителя.
        if (settings.get<Object>(key) == imported) {
          await settings.set(key, before);
        }
      }
      await undo.clear();
    } on Object {
      throw const BackupException(BackupProblem.undoneInPart);
    }
    return kept;
  }

  bool _isReferenced(DiaryRows rows, String table, String id) {
    for (final MapEntry(key: column, value: parent) in parentColumns.entries) {
      if (parent != table) continue;
      for (final others in rows.values) {
        if (others.values.any((row) => row[column] == id)) return true;
      }
    }
    return false;
  }

  /// Сменя се при всеки запис в дневника.
  Future<String> _fingerprint() async {
    final parts = <Object?>[];
    for (final table in backupTables) {
      final row = await db
          .customSelect(
            table == historyTable
                ? 'SELECT COUNT(*) FROM $table'
                : 'SELECT COUNT(*), TOTAL(revision), MAX(updated_at) '
                      'FROM $table',
          )
          .getSingle();
      parts.addAll(row.data.values);
    }
    parts.addAll((await _deletedHere()).keys);
    return parts.join(',');
  }
}
