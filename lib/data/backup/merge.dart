// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../domain/enums.dart';
import '../../domain/rules/own_record.dart';
import '../../features/treatment/plan_text.dart' show amountKey;
import 'archive_content.dart';
import 'backup_failure.dart';
import 'diary_rows.dart';
import 'moved_episodes.dart';
import 'sync_state.dart';

// Сливане на архив с дневника: чиста функция, без база и без часовник.
//
// Непознат запис се добавя, еднакъв се пропуска. При разлика версията, която
// другият телефон вече е виждал, отстъпва на неговата, и обратно. Когато никой
// не е виждал версията на другия, това е конфликт: изборът по подразбиране е
// еднакъв и на двата телефона, а родителят може да избере другата версия.

/// Чия версия да остане.
enum MergeSide { mine, theirs }

typedef RecordKey = ({String table, String id});

/// Поле от запис: първата колона на групата, към която е.
typedef FieldKey = ({String table, String id, String column});

/// Поле, което двамата са променили различно. Свързаните колони са заедно.
class FieldClash {
  const FieldClash({
    required this.key,
    required this.columns,
    required this.suggested,
    required this.chosen,
  });

  final FieldKey key;
  final List<String> columns;
  final MergeSide suggested;
  final MergeSide chosen;
}

/// Дете от файла и кое е то тук.
class ChildMatch {
  const ChildMatch({
    required this.theirs,
    required this.mine,
    required this.recognized,
  });

  final Row theirs;

  /// `null` значи ново дете.
  final Row? mine;

  /// Разпознато е по `id`; иначе се пита.
  final bool recognized;
}

enum ConflictKind {
  /// Един и същ запис е променен и на двете места.
  edited,

  /// Единият е изтрил записа, а другият го е променил или е добавил към него.
  deleted,

  /// Два отделни записа за един и същ ден или прием с различен отговор.
  sameSlot,
}

/// Двама родители са записали различни неща и трябва да се избере.
class MergeConflict {
  const MergeConflict({
    required this.kind,
    required this.key,
    required this.mine,
    required this.theirs,
    required this.suggested,
    required this.chosen,
    this.fields = const [],
  });

  final ConflictKind kind;

  /// При [ConflictKind.sameSlot] е `id` на записа от файла.
  final RecordKey key;
  final Row mine;
  final Row theirs;

  /// Еднакво е и на двата телефона.
  final MergeSide suggested;
  final MergeSide chosen;

  /// Избира се поле по поле; празно значи, че се избира цялата версия.
  final List<FieldClash> fields;
}

/// Промяна, направена само от другия родител.
typedef MergeChange = ({RecordKey key, Row mine, Row theirs});

/// Два пристъпа, които може да са един и същ.
typedef PossibleDuplicate = ({String mineId, String theirsId});

/// Отговорите на родителя от прегледа.
class MergeAnswers {
  const MergeAnswers({
    this.children = const {},
    this.conflicts = const {},
    this.fields = const {},
    this.sameEpisode = const {},
    this.returnedChildren = const {},
    this.deletedChildren = const {},
  });

  /// `id` на дете от файла и кое е тук; `null` значи „друго дете“.
  final Map<String, String?> children;
  final Map<RecordKey, MergeSide> conflicts;
  final Map<FieldKey, MergeSide> fields;

  /// Без отговор остават и двата пристъпа.
  final Map<PossibleDuplicate, bool> sameEpisode;

  /// Изтритите от този телефон деца, които да се върнат от файла.
  final Set<String> returnedChildren;

  /// Тукашните деца, изтрити от другия телефон, които да се изтрият и тук.
  /// Изтрива ги `childDeletionProvider` след внасянето, не сливането.
  final Set<String> deletedChildren;

  MergeAnswers copyWith({
    Map<String, String?>? children,
    Map<RecordKey, MergeSide>? conflicts,
    Map<FieldKey, MergeSide>? fields,
    Map<PossibleDuplicate, bool>? sameEpisode,
    Set<String>? returnedChildren,
    Set<String>? deletedChildren,
  }) => MergeAnswers(
    children: children ?? this.children,
    conflicts: conflicts ?? this.conflicts,
    fields: fields ?? this.fields,
    sameEpisode: sameEpisode ?? this.sameEpisode,
    returnedChildren: returnedChildren ?? this.returnedChildren,
    deletedChildren: deletedChildren ?? this.deletedChildren,
  );
}

class MergeResult {
  const MergeResult({
    required this.children,
    required this.added,
    required this.unchanged,
    required this.updated,
    required this.deleted,
    required this.conflicts,
    required this.duplicates,
    this.joins = const {},
    required this.sharedDays,
    this.future = 0,
    required this.writes,
    required this.sync,
    this.erasedHere = const [],
    this.erasedThere = const [],
    this.returned = const {},
    this.newMarks = const {},
    this.deletedVideos = 0,
  });

  final List<ChildMatch> children;

  /// Броят се цели записи: пристъпът с хода и частите му е един.
  final int added;
  final int unchanged;
  final List<MergeChange> updated;
  final List<MergeChange> deleted;
  final List<MergeConflict> conflicts;
  final List<PossibleDuplicate> duplicates;

  /// За казаните „един е“: полетата, по които двамата се различават.
  final Map<PossibleDuplicate, MergeConflict> joins;

  /// Дни, попълнени поотделно и от двамата.
  final int sharedDays;

  /// Внасяни записи с час в бъдещето: вероятно сгрешен часовник.
  final int future;

  /// Редовете за запис, вече с тукашните `id` на децата.
  final DiaryRows writes;
  final SyncState sync;

  /// Децата от файла, изтрити завинаги от този телефон.
  final List<Row> erasedHere;

  /// Тукашните деца, изтрити завинаги от другия телефон.
  final List<Row> erasedThere;

  /// Белезите тук, които отпадат: родителят връща детето.
  final Set<String> returned;

  /// Видеата на този телефон, чиито файлове ще изчезнат.
  final int deletedVideos;

  /// Белезите от файла за деца, които тук ги няма.
  final Map<String, int> newMarks;

  /// Няма какво да се внесе при тези отговори.
  bool get isEmpty => total == 0;

  /// Колко записа ще се добавят или променят.
  int get total =>
      added +
      updated.length +
      deleted.length +
      conflicts.where((c) => !_staysDeleted(c)).length;

  /// Изтрито тук дете, което родителят не връща: нищо не се записва.
  static bool _staysDeleted(MergeConflict conflict) =>
      conflict.key.table == childrenTable &&
      conflict.mine.isDeleted &&
      conflict.chosen == MergeSide.mine;
}

enum _Relation { mineIsNewer, theirsIsNewer, conflict }

/// Детето от файла сред [mine]; `null`, ако не се познава.
String? recognizeChild(
  String theirsId,
  Map<String, Row> mine,
  SyncState mySync,
  SyncState theirSync,
) {
  if (mine.containsKey(theirsId)) return theirsId;
  final names = {theirsId, ...?theirSync.sameAs[theirsId]};
  for (final id in mine.keys) {
    if (names.contains(id)) return id;
    if (mySync.sameAs[id]?.any(names.contains) ?? false) return id;
  }
  return null;
}

MergeResult mergeArchive({
  required DiaryRows mine,
  required SyncState mySync,
  required ArchiveContent file,
  required String myDeviceId,
  required DateTime now,
  String? myAuthor,
  Set<String> myEarlierAuthors = const {},
  MergeAnswers answers = const MergeAnswers(),
  Map<String, int> deletedHere = const {},
  bool readOnly = false,
  bool Function(String fileName) hasVideo = _noVideo,
}) => _Merge(
  mine,
  mySync,
  file,
  myDeviceId,
  now,
  answers,
  deletedHere,
  readOnly,
  hasVideo,
  myAuthor,
  myEarlierAuthors,
).run();

bool _noVideo(String fileName) => false;

const _videosTable = 'attachments';

class _Merge {
  _Merge(
    DiaryRows mine,
    this.mySync,
    this.file,
    this.myDeviceId,
    DateTime now,
    this.answers,
    this.deletedHere,
    this.readOnly,
    this.hasVideo,
    this.myAuthor,
    this.myEarlierAuthors,
  ) : now = now.millisecondsSinceEpoch,
      // Своя таблица: в нея влизат и редовете от [_recallVideos].
      mine = {
        for (final MapEntry(key: table, value: rows) in mine.entries)
          table: {...rows},
      };

  final DiaryRows mine;
  final SyncState mySync;
  final ArchiveContent file;
  final String myDeviceId;
  final int now;
  final MergeAnswers answers;

  /// Кой въвежда на този телефон, ако е попълнено.
  final String? myAuthor;

  /// Старите имена на този телефон.
  final Set<String> myEarlierAuthors;

  /// Пациент: без въпроси. При разлика важи по-новата версия, а подписът
  /// остава на родителя, защото лекарят не е променял нищо.
  final bool readOnly;

  /// Файлът на видеото е на този телефон и би изчезнал с изтриването.
  final bool Function(String fileName) hasVideo;

  /// Окончателно изтритите тук деца: `id` и кога.
  final Map<String, int> deletedHere;
  final erased = <Row>[];
  final returned = <String>{};

  /// Файлът с тукашните `id` на децата.
  final theirs = emptyRows();
  final writes = emptyRows();
  final conflicts = <MergeConflict>[];

  /// Събраните пристъпи и различните отговори за тях.
  final joins = <PossibleDuplicate, MergeConflict>{};

  /// При пациент: решеното без въпрос.
  final settled = <MergeConflict>[];

  /// За запис: номерата на поправките му тук и във файла. По тях се познава
  /// коя версия коя продължава, без да се разчита на часовниците.
  late final myEdits = _editsIn(mine);
  late final theirEdits = _editsIn(theirs);

  static Map<String, Map<String, Row>> _editsIn(DiaryRows rows) {
    final result = <String, Map<String, Row>>{};
    for (final edit in rows[historyTable]!.values) {
      (result[edit['record_id']! as String] ??= {})[edit.id] = edit;
    }
    return result;
  }

  /// Поправките от [edits], които ги няма в [others].
  static List<Row> _missing(
    Map<String, Row>? edits,
    Map<String, Row>? others,
  ) => [
    for (final edit in (edits ?? const <String, Row>{}).values)
      if (!(others?.containsKey(edit.id) ?? false)) edit,
  ];

  /// За дете тук: какво е виждал другият телефон.
  final theirSeen = <String, Map<String, int>>{};
  final linkedChildren = <String>{};

  /// Свързаните сега за пръв път: нямат обща основа и историята им не казва
  /// коя версия коя продължава.
  final freshLinks = <String>{};

  /// Изтритите тук деца: записите им от файла не се връщат.
  final forgotten = <String>{};

  Row? current(String table, String? id) =>
      writes[table]![id] ?? mine[table]![id];

  Iterable<Row> currentRows(String table) sync* {
    for (final id in {...mine[table]!.keys, ...writes[table]!.keys}) {
      yield current(table, id)!;
    }
  }

  void write(String table, Row row) => writes[table]![row.id] = row;

  /// Нова версия на [content] от този телефон, след всички в [after].
  Row edited(Row content, List<Row> after, [Map<String, Object?>? changes]) {
    if (readOnly) return {...content, ...?changes};
    var revision = 0, updatedAt = now;
    for (final row in after) {
      if (row.revision > revision) revision = row.revision;
      // Час от бъдещето (сгрешен часовник) не се наследява.
      if (row.updatedAt == now) updatedAt = now + 1;
    }
    return {
      ...content,
      ...?changes,
      'revision': revision + 1,
      'updated_at': updatedAt,
      'device_id': myDeviceId,
    };
  }

  /// Записва нова версия и поправката към нея. [replaced] е версията, чиито
  /// различни стойности остават в историята.
  void rewrite(
    String table,
    Row content,
    List<Row> after, {
    Map<String, Object?>? changes,
    Row? replaced,
  }) {
    final row = edited(content, after, changes);
    write(table, row);
    if (!readOnly) _log(table, row, after, replaced ?? after.first);
  }

  /// Поправката, направена от сливането. Номерът ѝ се извежда от версиите и
  /// резултата: ако и двата телефона стигнат до същото, тя е една.
  void _log(String table, Row result, List<Row> parents, Row replaced) {
    // Преместеният ред е пълен на единия телефон и празен на другия.
    String version(Row row) {
      final content = row.isDeleted && _isMoved(table, row)
          ? clearedRow(table, row, row['deleted_at']! as int)
          : row;
      return '${row.revision} ${row.deviceId} ${_contentOf(content)}';
    }

    final latest = parents.reduce((a, b) => _compare(a, b) >= 0 ? a : b);
    write(historyTable, {
      'id': const Uuid().v5(
        result.id,
        [
          ...parents.map(version).toList()..sort(),
          _contentOf(result),
        ].join('\n'),
      ),
      'child_id': result.childId,
      'changed_table': table,
      'record_id': result.id,
      'changed_at': latest.updatedAt,
      'device_id': replaced.deviceId,
      'author': replaced['author'],
      // Редът е от сливането, а не поправка на родител.
      'from_import': 1,
      'before': jsonEncode({
        for (final MapEntry(:key, :value) in replaced.entries)
          if (key != 'id' &&
              key != 'child_id' &&
              !envelopeColumns.contains(key) &&
              result[key] != value)
            key: value,
      }),
    });
  }

  String _contentOf(Row row) => jsonEncode({
    for (final key in row.keys.toList()..sort())
      if (!envelopeColumns.contains(key))
        key: key == 'deleted_at' ? row.isDeleted : row[key],
  });

  /// Записът е на този родител: по автора, а без автор по телефона.
  bool _isOwn(Row row) => isOwnSignature(
    writer: row['author'] as String?,
    device: row.deviceId,
    myDeviceId: myDeviceId,
    myNames: {?myAuthor, ...myEarlierAuthors},
  );

  MergeResult run() {
    final (matches, idHere) = _matchChildren();
    _translate(idHere);
    _recallVideos();
    for (final table in backupTables) {
      final rows = theirs[table]!.values;
      if (table != episodesTable) {
        for (final row in rows) {
          _mergeRow(table, row);
        }
        continue;
      }
      // Събраните накрая: дали общият е жив, решава какво става с тях.
      bool isJoined(Row row) =>
          (row['joined_into_id'] ?? mine[table]![row.id]?['joined_into_id']) !=
          null;
      for (final joined in [false, true]) {
        for (final row in rows) {
          if (isJoined(row) == joined) _mergeRow(table, row);
        }
      }
    }
    _followChildren();
    _followEpisodes();
    _followSeverity();
    _followPlanItems();
    _followVideos();
    _writeRecalled();
    if (!readOnly) _compareSlots();
    final duplicates = readOnly
        ? const <PossibleDuplicate>[]
        : _findDuplicates();
    for (final pair in duplicates) {
      if (answers.sameEpisode[pair] ?? false) _joinEpisodes(pair);
    }
    _clearMoved();
    return _summary(matches, duplicates, _learned(idHere));
  }

  (List<ChildMatch>, Map<String, String>) _matchChildren() {
    final matches = <ChildMatch>[];
    final idHere = <String, String>{};
    for (final child in file.rows[childrenTable]!.values) {
      final known = recognizeChild(
        child.id,
        mine[childrenTable]!,
        mySync,
        file.sync,
      );
      if (known == null) {
        final names = {child.id, ...?file.sync.sameAs[child.id]};
        final marks = names.where(deletedHere.containsKey).toSet();
        if (marks.isNotEmpty) {
          erased.add(child);
          if (!answers.returnedChildren.contains(child.id)) {
            forgotten.add(child.id);
            continue;
          }
          returned.addAll(marks);
        }
      }
      final here = known ?? answers.children[child.id];
      if (here != null && !mine[childrenTable]!.containsKey(here)) {
        throw const BackupException(BackupProblem.changedMeanwhile);
      }
      if (idHere.containsValue(here ?? child.id)) {
        throw const BackupException(
          BackupProblem.invalidContent,
          'two children for one',
        );
      }
      idHere[child.id] = here ?? child.id;
      if (here != null && here != child.id) {
        linkedChildren.add(here);
        final isKnown =
            (mySync.sameAs[here]?.contains(child.id) ?? false) ||
            (file.sync.sameAs[child.id]?.contains(here) ?? false);
        if (!isKnown) freshLinks.add(here);
      }
      matches.add(
        ChildMatch(
          theirs: child,
          mine: here == null ? null : mine[childrenTable]![here],
          recognized: known != null || erased.contains(child),
        ),
      );
    }
    return (matches, idHere);
  }

  void _translate(Map<String, String> idHere) {
    for (final table in backupTables) {
      final column = table == childrenTable ? 'id' : 'child_id';
      for (final row in file.rows[table]!.values) {
        if (forgotten.contains(row.childId)) continue;
        final copy = {...row, column: idHere[row.childId]};
        if (table == historyTable) {
          if (row['changed_table'] == childrenTable) {
            copy['record_id'] = idHere[row['record_id']] ?? row['record_id'];
          }
        } else if (!readOnly) {
          // Сгрешен часовник не бива да прави чуждия запис вечно най-нов.
          for (final name in const ['created_at', 'updated_at']) {
            if ((copy[name]! as int) > now) copy[name] = now;
          }
        }
        theirs[table]![copy.id] = copy;
      }
    }
    for (final MapEntry(:key, :value) in idHere.entries) {
      theirSeen[value] = file.sync.seen[key] ?? const {};
    }
  }

  /// Редове, които ги няма тук, а файлът на видеото им е на телефона: базата е
  /// изгубена и се връща от архива на другия.
  final _recalled = <RecordKey>{};

  /// Другият е изтрил видео или пристъп с видео, а тук е останал само файлът.
  /// Редът се приема за жив отпреди изтриването: така се пита същото като при
  /// цяла база. Без това файлът би имал само изтрит ред и би се изчистил.
  void _recallVideos() {
    if (readOnly) return;
    void recall(String table, Row row) {
      if (mine[table]!.containsKey(row.id) || !row.isDeleted) return;
      mine[table]![row.id] = {
        ...row,
        'deleted_at': null,
        'revision': row.revision > 1 ? row.revision - 1 : 1,
      };
      _recalled.add((table: table, id: row.id));
    }

    for (final video in [...theirs[_videosTable]!.values]) {
      final fileName = video['file_name']! as String;
      if (mine[_videosTable]!.containsKey(video.id) ||
          !hasVideo(fileName) ||
          _liveFiles.any(
            (file) => file.$1 == fileName && file.$2 != video.id,
          )) {
        continue;
      }
      final id = video['episode_id'] as String?;
      final episode = theirs[episodesTable]![id];
      final known = mine[episodesTable]![id];
      if (episode != null && episode.isDeleted) {
        if (known != null && known.isDeleted) continue;
        recall(episodesTable, episode);
        // Изтритото заедно с пристъпа се връща с него.
        for (final table in episodeTables) {
          for (final row in theirs[table]!.values) {
            if (row['episode_id'] == id &&
                row['deleted_at'] == episode['deleted_at']) {
              recall(table, row);
            }
          }
        }
      }
      if (!video.isDeleted) {
        // Живият ред се записва и без въпрос; тук само пази пристъпа си.
        if (episode?.isDeleted ?? false) {
          mine[_videosTable]![video.id] = {...video};
          _recalled.add((table: _videosTable, id: video.id));
        }
        continue;
      }
      recall(_videosTable, video);
      for (final event in theirs['episode_events']!.values) {
        if (event['type'] == EpisodeEventType.video.name &&
            event['value'] == video.id) {
          recall('episode_events', event);
        }
      }
    }
  }

  /// Приетите за тукашни редове още ги няма в базата: пише се каквото е
  /// останало от сливането.
  void _writeRecalled() {
    for (final (:table, :id) in _recalled) {
      if (!writes[table]!.containsKey(id)) write(table, theirs[table]![id]!);
    }
  }

  void _mergeRow(String table, Row row) {
    if (forgotten.contains(row.childId)) return;
    final here = current(table, row.id);
    if (here == null) return write(table, row);
    // Историята само се допълва.
    if (table == historyTable) return;
    // Един и същ `id` при друго дете не може да е истински запис.
    if (here.childId != row.childId) {
      throw BackupException(BackupProblem.invalidContent, '$table.child_id');
    }
    if (_sameContent(here, row)) {
      // Двамата са стигнали до едно и също поотделно: остава по-новият подпис.
      if (_compare(row, here) > 0) write(table, row);
      return;
    }
    var relation = _relation(table, here, row);
    if (here.isDeleted && row.isDeleted && _isMoved(table, row)) {
      // Едната версия може да е празната отметка: няма какво да се избира.
      if (relation == _Relation.theirsIsNewer ||
          here['moved_to_id'] == null && row['moved_to_id'] != null) {
        write(table, row);
      }
      return;
    }
    var unseen = false;
    if (here.isDeleted != row.isDeleted) {
      // Към събран пристъп новото отива при общия, ако той е жив.
      final gone = here.isDeleted ? here : row;
      unseen =
          _dependents.containsKey(table) &&
          _joinedInto(gone) == null &&
          _hasUnseenWork(table, relation, here, row);
      // Изтриването на дете винаги се пита, а на пристъп и продукт, ако
      // другият е добавил към него нещо, което изтрилият не е виждал.
      if (table == childrenTable ||
          unseen ||
          (relation != _Relation.mineIsNewer &&
              _losesVideo(table, here, row))) {
        relation = _Relation.conflict;
      }
    }
    switch (relation) {
      case _Relation.mineIsNewer:
        break;
      case _Relation.theirsIsNewer:
        write(table, row);
      case _Relation.conflict:
        if (!readOnly && here.isDeleted == row.isDeleted) {
          return _mergeVersions(table, here, row);
        }
        final key = (table: table, id: row.id);
        final suggested = _suggest(table, here, row);
        final chosen = readOnly
            // Дадено лекарство не изчезва с изтрит пристъп: по-добре да остане
            // излишен запис.
            ? unseen
                  ? (here.isDeleted ? MergeSide.theirs : MergeSide.mine)
                  : _newest(table, here, row)
            : answers.conflicts[key] ?? suggested;
        (readOnly ? settled : conflicts).add(
          MergeConflict(
            kind: here.isDeleted == row.isDeleted
                ? ConflictKind.edited
                : ConflictKind.deleted,
            key: key,
            mine: here,
            theirs: row,
            suggested: suggested,
            chosen: chosen,
          ),
        );
        if (table == childrenTable &&
            here.isDeleted &&
            chosen == MergeSide.mine) {
          forgotten.add(here.id);
          return;
        }
        final (kept, other) = chosen == MergeSide.mine
            ? (here, row)
            : (row, here);
        rewrite(
          table,
          // Здравни данни на детето не бива да изчезват, защото другият
          // родител не ги е попълвал.
          table == childrenTable ? _filled(table, kept, other) : kept,
          [here, row],
          replaced: other,
        );
    }
  }

  /// Двете версии на един запис са променени независимо.
  void _mergeVersions(String table, Row here, Row row) {
    final suggested = _compare(here, row) >= 0
        ? MergeSide.mine
        : MergeSide.theirs;
    final key = (table: table, id: row.id);
    // Изтрито и на двете места: няма какво да се избира.
    if (here.isDeleted) {
      final (kept, other) = suggested == MergeSide.mine
          ? (here, row)
          : (row, here);
      return rewrite(table, kept, [here, row], replaced: other);
    }
    // Доза, план и прием не се смесват от две версии: избира се цялата.
    if (!_mergedByField.contains(table)) {
      final chosen = answers.conflicts[key] ?? suggested;
      conflicts.add(
        MergeConflict(
          kind: ConflictKind.edited,
          key: key,
          mine: here,
          theirs: row,
          suggested: suggested,
          chosen: chosen,
        ),
      );
      final (kept, other) = chosen == MergeSide.mine
          ? (here, row)
          : (row, here);
      return rewrite(table, kept, [here, row], replaced: other);
    }
    final (merged, clashes) = _mergeFields(table, here, row, suggested);
    if (clashes.isNotEmpty) {
      conflicts.add(
        MergeConflict(
          kind: ConflictKind.edited,
          key: key,
          mine: here,
          theirs: row,
          suggested: suggested,
          chosen: suggested,
          fields: clashes,
        ),
      );
    }
    // В историята остават отхвърлените отговори, подписани еднакво и на
    // двата телефона.
    final older = suggested == MergeSide.mine ? row : here;
    final discarded = {...merged};
    for (final clash in clashes) {
      final other = clash.chosen == MergeSide.mine ? row : here;
      for (final column in clash.columns) {
        discarded[column] = other[column];
      }
    }
    rewrite(
      table,
      merged,
      [here, row],
      replaced: {
        ...discarded,
        for (final column in envelopeColumns) column: older[column],
      },
    );
  }

  /// Тежестта от отбелязаното в хода, по пристъпи, тук и във файла. Без нито
  /// един ред, и изтрит, пристъпът го няма: тогава стойността е ръчна.
  late final _courseHere = _severityOf(mine['episode_events']!.values);
  late final _courseThere = _severityOf(theirs['episode_events']!.values);

  static Map<String, Severity?> _severityOf(Iterable<Row> events) {
    final result = <String, Severity?>{};
    for (final row in events) {
      if (row['type'] != EpisodeEventType.severity.name) continue;
      final id = row['episode_id']! as String;
      result[id] = Severity.heavier(
        result[id],
        row.isDeleted ? null : Severity.values.asNameMap()[row['value']],
      );
    }
    return result;
  }

  static bool _isFromCourse(Row? episode, Map<String, Severity?> course) =>
      episode != null &&
      course.containsKey(episode.id) &&
      course[episode.id]?.name == episode['severity'];

  /// Никой от двамата не е поправял тежестта на ръка: няма какво да се пита.
  bool _bothFromCourse(String id) =>
      _isFromCourse(mine[episodesTable]![id], _courseHere) &&
      _isFromCourse(theirs[episodesTable]![id], _courseThere);

  /// Тежестта е най-тежкото от събрания ход на двамата.
  void _followSeverity() {
    if (readOnly) return;
    final ids = _courseHere.keys.where(_bothFromCourse).toList();
    if (ids.isEmpty) return;
    final merged = _severityOf(currentRows('episode_events'));
    for (final id in ids) {
      final row = current(episodesTable, id)!;
      final severity = merged[id]?.name;
      if (row.isDeleted || row['severity'] == severity) continue;
      rewrite(episodesTable, row, [row], changes: {'severity': severity});
    }
  }

  /// Взима от всяка версия това, което само тя е променила. Каквото и двете
  /// са променили различно, се пита.
  (Row, List<FieldClash>) _mergeFields(
    String table,
    Row here,
    Row row,
    MergeSide newest,
  ) {
    Set<String> changedBy(List<Row> edits) => {
      for (final edit in edits)
        ...(jsonDecode(edit['before']! as String) as Map).keys.cast<String>(),
    };
    // Две отделно добавени деца нямат обща основа, с която да се сравнят.
    final linked = table == childrenTable && freshLinks.contains(here.id);
    final mineChanged = linked
        ? const <String>{}
        : changedBy(_missing(myEdits[row.id], theirEdits[row.id]));
    final theirsChanged = linked
        ? const <String>{}
        : changedBy(_missing(theirEdits[row.id], myEdits[row.id]));
    final sides = <List<String>, MergeSide>{};
    final clashes = <FieldClash>[];
    void clash(List<String> columns) {
      final key = (table: table, id: row.id, column: columns.first);
      clashes.add(
        FieldClash(
          key: key,
          columns: columns,
          suggested: newest,
          chosen: answers.fields[key] ?? newest,
        ),
      );
    }

    for (final columns in _fieldsOf(table, here)) {
      if (columns.every((column) => here[column] == row[column])) continue;
      if (columns.first == 'enabled_details') continue;
      if (columns.first == 'severity' &&
          table == episodesTable &&
          _bothFromCourse(row.id)) {
        // Не по-новото, а по-тежкото: и двете са се случили.
        sides[columns] =
            _heavierName(here['severity'], row['severity']) == here['severity']
            ? MergeSide.mine
            : MergeSide.theirs;
        continue;
      }
      final byMe = columns.any(mineChanged.contains);
      final byThem = columns.any(theirsChanged.contains);
      final MergeSide side;
      if (byMe != byThem) {
        side = byMe ? MergeSide.mine : MergeSide.theirs;
      } else if (!byMe && columns.every((c) => _isBlank(here[c]))) {
        // Без обща основа празното не е отговор.
        side = MergeSide.theirs;
      } else if (!byMe && columns.every((c) => _isBlank(row[c]))) {
        side = MergeSide.mine;
      } else if (_quietColumns.contains(columns.first) ||
          _looksSame(columns, here, row)) {
        side = newest;
      } else {
        clash(columns);
        continue;
      }
      sides[columns] = side;
    }
    Row build() => {
      ...here,
      for (final MapEntry(key: columns, value: side) in [
        ...sides.entries,
        for (final clash in clashes) MapEntry(clash.columns, clash.chosen),
      ])
        for (final column in columns)
          column: (side == MergeSide.mine ? here : row)[column],
      // Включените от двамата подробности остават всички.
      if (table == childrenTable)
        'enabled_details': _union(
          here['enabled_details'],
          row['enabled_details'],
        ),
    };
    var merged = build();
    if (table == episodesTable && _endsBeforeStart(merged)) {
      // Началото от единия и краят от другия не вървят заедно: избира се
      // цялото време.
      sides.removeWhere((columns, _) => _isTime(columns));
      clashes.removeWhere((clash) => _isTime(clash.columns));
      clash([..._startColumns, ..._endColumns]);
      merged = build();
    }
    return (merged, clashes);
  }

  bool _isTime(List<String> columns) =>
      columns.first == _startColumns.first ||
      columns.first == _endColumns.first;

  /// Коя версия продължава другата. Гледат се самите поправки, а не часът
  /// им: преместен часовник не може да скрие промяна.
  _Relation _relation(String table, Row here, Row row) {
    if (table == childrenTable && freshLinks.contains(here.id)) {
      return _Relation.conflict;
    }
    final byMe = _missing(myEdits[row.id], theirEdits[row.id]).isNotEmpty;
    final byThem = _missing(theirEdits[row.id], myEdits[row.id]).isNotEmpty;
    if (byMe != byThem) {
      return byMe ? _Relation.mineIsNewer : _Relation.theirsIsNewer;
    }
    final order = here.revision.compareTo(row.revision);
    if (byMe || order == 0) return _Relation.conflict;
    return order > 0 ? _Relation.mineIsNewer : _Relation.theirsIsNewer;
  }

  /// Към какво сочат записите, чиято поява спира едно изтриване.
  static const _dependents = {
    episodesTable: (column: 'episode_id', tables: episodeTables),
    'plan_items': (
      column: 'plan_item_id',
      tables: ['intakes', 'aid_given', 'observations', 'attachments'],
    ),
  };

  /// Изтриването е по-ново от записа, но не и от всичко към него.
  bool _hasUnseenWork(String owner, _Relation relation, Row here, Row row) {
    final deletionWins =
        relation ==
        (here.isDeleted ? _Relation.mineIsNewer : _Relation.theirsIsNewer);
    // При пациент няма кого да се пита и при спорно изтриване.
    if (!deletionWins && !(readOnly && relation == _Relation.conflict)) {
      return false;
    }
    final live = here.isDeleted ? theirs : mine;
    final other = here.isDeleted ? mine : theirs;
    final (:column, :tables) = _dependents[owner]!;
    for (final table in tables) {
      for (final work in live[table]!.values) {
        if (work[column] != here.id || work.isDeleted) continue;
        final version = other[table]![work.id];
        if (version == null) return true;
        if (_sameContent(work, version)) continue;
        final known = here.isDeleted
            ? _relation(table, version, work) == _Relation.mineIsNewer
            : _relation(table, work, version) == _Relation.theirsIsNewer;
        if (!known) return true;
      }
    }
    return false;
  }

  /// Другият е изтрил видео или пристъп с видео, а файлът е на този телефон:
  /// без въпрос би изчезнал и тук.
  bool _losesVideo(String table, Row here, Row row) {
    if (readOnly || !row.isDeleted) return false;
    bool isHere(Row video) =>
        !video.isDeleted &&
        hasVideo(video['file_name']! as String) &&
        !_livesElsewhere(video);
    return switch (table) {
      // Видео на изтрит пристъп се пита заедно с него.
      _videosTable =>
        isHere(here) &&
            !(theirs[episodesTable]![row['episode_id']]?.isDeleted ?? false),
      // Видео, преместено към друг пристъп при събиране на два, не се губи.
      episodesTable => mine[_videosTable]!.values.any(
        (video) =>
            video['episode_id'] == here.id &&
            isHere(video) &&
            switch (theirs[_videosTable]![video.id]) {
              // Живо към изтрития пристъп също би се изчистило с него.
              final other? => other.isDeleted || other['episode_id'] == here.id,
              null => true,
            },
      ),
      _ => false,
    };
  }

  /// Имената на файловете с живо описание: тук и в архива.
  late final _liveFiles = {
    for (final rows in [mine, theirs])
      for (final video in rows[_videosTable]!.values)
        if (!video.isDeleted) (video['file_name']! as String, video.id),
  };

  /// Пристъпът е преместен при друго дете: файлът е същият, с ново описание.
  bool _livesElsewhere(Row video) => _liveFiles.any(
    (file) => file.$1 == video['file_name'] && file.$2 != video.id,
  );

  /// Запазеното видео остава с реда си „Видео“ в хода, а запазеният пристъп с
  /// видеата си, и когато са били изтрити преди него.
  void _followVideos() {
    for (final conflict in conflicts) {
      if (conflict.chosen != MergeSide.mine || conflict.mine.isDeleted) {
        continue;
      }
      if (conflict.key.table == _videosTable) {
        _keepVideo(conflict.key.id);
      } else if (conflict.key.table == episodesTable &&
          conflict.theirs.isDeleted) {
        for (final video in mine[_videosTable]!.values) {
          if (video['episode_id'] == conflict.key.id &&
              !video.isDeleted &&
              hasVideo(video['file_name']! as String)) {
            _keepVideo(video.id);
          }
        }
      }
    }
  }

  void _keepVideo(String id) {
    void keep(String table, Row row) {
      final after = theirs[table]![row.id];
      if (after != null && current(table, row.id)!.isDeleted) {
        rewrite(table, row, [row, after], replaced: after);
      }
    }

    keep(_videosTable, mine[_videosTable]![id]!);
    for (final event in mine['episode_events']!.values) {
      if (event['type'] == EpisodeEventType.video.name &&
          event['value'] == id &&
          !event.isDeleted) {
        keep('episode_events', event);
      }
    }
  }

  /// По-новата версия. Изтрито с отметка дете не скрива пациента: махането му
  /// е решение на лекаря.
  MergeSide _newest(String table, Row here, Row row) {
    if (table == childrenTable && here.isDeleted != row.isDeleted) {
      return here.isDeleted ? MergeSide.theirs : MergeSide.mine;
    }
    final byTime = here.updatedAt.compareTo(row.updatedAt);
    return (byTime != 0 ? byTime : _compare(here, row)) >= 0
        ? MergeSide.mine
        : MergeSide.theirs;
  }

  MergeSide _suggest(String table, Row here, Row row) {
    // Изтритото тук дете не се връща само, а живото не се трие само.
    if (table == childrenTable && here.isDeleted != row.isDeleted) {
      return MergeSide.mine;
    }
    // Изтриване срещу промяна: по-безопасно е записът да остане.
    if (here.isDeleted != row.isDeleted) {
      return here.isDeleted ? MergeSide.theirs : MergeSide.mine;
    }
    return _compare(here, row) >= 0 ? MergeSide.mine : MergeSide.theirs;
  }

  /// Връщането на дете връща и записите, изтрити заедно с него.
  void _followChildren() {
    for (final conflict in conflicts) {
      if (conflict.key.table != childrenTable ||
          !conflict.mine.isDeleted ||
          conflict.chosen == MergeSide.mine) {
        continue;
      }
      final removedAt = conflict.mine['deleted_at'];
      for (final table in backupTables) {
        if (table == childrenTable) continue;
        for (final row in theirs[table]!.values) {
          final here = mine[table]![row.id];
          if (row.childId == conflict.key.id &&
              !row.isDeleted &&
              here != null &&
              here['deleted_at'] == removedAt) {
            rewrite(table, row, [here, row]);
          }
        }
      }
    }
  }

  /// Отговорите на двама за един ден или прием, които се различават. Остават
  /// и двата записа, а изборът се помни.
  void _compareSlots() {
    const slots = {
      'day_entries': ['child_id', 'day'],
      'day_states': ['child_id', 'day', 'kind'],
      'intakes': ['plan_item_id', 'day', 'planned_time'],
    };
    for (final MapEntry(key: table, value: columns) in slots.entries) {
      final bySlot = <String, List<Row>>{};
      for (final row in currentRows(table)) {
        if (row.isDeleted) continue;
        (bySlot[jsonEncode([for (final column in columns) row[column]])] ??= [])
            .add(row);
      }
      for (final rows in bySlot.values) {
        if (rows.length < 2) continue;
        // Своят запис е пръв: с него се сравнява най-напред.
        rows.sort((a, b) => (_isOwn(a) ? 0 : 1) - (_isOwn(b) ? 0 : 1));
        for (final row in rows) {
          final before = mine[table]![row.id];
          final key = (table: table, id: row.id);
          final isNew =
              theirs[table]!.containsKey(row.id) &&
              (before == null || !_sameContent(before, row));
          if (!isNew || conflicts.any((c) => c.key == key)) continue;
          for (final here in rows) {
            // Който има и двата записа, вече е решил на своя телефон.
            if (here.id == row.id ||
                switch (theirs[table]![here.id]) {
                  // След това и двамата може да са поправили своето.
                  final seen? => _sameContent(seen, here),
                  null => false,
                } ||
                clashingColumns(table, here, row).isEmpty) {
              continue;
            }
            _askSlot(table, here, row, rows);
            break;
          }
        }
      }
    }
  }

  void _askSlot(String table, Row here, Row row, List<Row> rows) {
    final key = (table: table, id: row.id);
    final suggested = _suggestSlot(here, row);
    final chosen = answers.conflicts[key] ?? suggested;
    conflicts.add(
      MergeConflict(
        kind: ConflictKind.sameSlot,
        key: key,
        mine: here,
        theirs: row,
        suggested: suggested,
        chosen: chosen,
      ),
    );
    if (!_alreadyShown(chosen, here, row)) {
      _decide(table, chosen, here, row, rows);
    }
  }

  /// Дали екраните и без друго показват [chosen]: по-новият запис, а при
  /// пристъпите този с „може да съм пропуснал“.
  bool _alreadyShown(MergeSide chosen, Row here, Row row) {
    final (kept, other) = chosen == MergeSide.mine ? (here, row) : (row, here);
    final missed = EpisodeDayStatus.mayHaveMissed.name;
    return kept.updatedAt > other.updatedAt &&
        (other['episode_status'] != missed || kept['episode_status'] == missed);
  }

  /// Изборът се пише в запис на този, който избира. Отговорът на другия
  /// остава негов; без свой запис се прави нов.
  void _decide(
    String table,
    MergeSide chosen,
    Row here,
    Row row,
    List<Row> rows,
  ) {
    final kept = chosen == MergeSide.mine ? here : row;
    final isDay = table == 'day_entries';
    final own = rows.where(_isOwn).firstOrNull;
    final statuses = {
      if (isDay)
        for (final other in [here, row])
          if (other.id != own?.id &&
              other['episode_status'] != null &&
              other['episode_status'] != kept['episode_status'])
            other.id: other['episode_status'],
    };
    final changes = {
      for (final column
          in isDay ? clashingColumns(table, here, row) : _contentColumns(kept))
        column: kept[column],
      if (statuses.isNotEmpty) 'status_decision': jsonEncode(statuses),
    };
    if (own != null) {
      final latest = current(table, own.id)!;
      return rewrite(
        table,
        latest,
        [
          latest,
          for (final other in rows)
            if (other.id != own.id) other,
        ],
        changes: changes,
        replaced: latest,
      );
    }
    write(table, {
      for (final column in kept.keys)
        column: parentColumns.containsKey(column) || column == 'day'
            ? kept[column]
            : null,
      ...changes,
      'id': const Uuid().v5(kept.id, '$myDeviceId ${here.id} ${row.id}'),
      'created_at': now,
      'updated_at': now + 1,
      'revision': 1,
      'device_id': myDeviceId,
      'author': myAuthor,
    });
  }

  /// „Може да съм пропуснал“ има превес: денят не става „нямаше“, без някой
  /// да го е избрал. Иначе е по-новият отговор.
  MergeSide _suggestSlot(Row here, Row row) {
    final missed = EpisodeDayStatus.mayHaveMissed.name;
    final mineMissed = here['episode_status'] == missed;
    if (mineMissed != (row['episode_status'] == missed)) {
      return mineMissed ? MergeSide.mine : MergeSide.theirs;
    }
    return here.updatedAt >= row.updatedAt ? MergeSide.mine : MergeSide.theirs;
  }

  /// Без номера, връзките, подписа и белега за изтриване.
  Iterable<String> _contentColumns(Row row) => row.keys.where(
    (column) =>
        column != 'id' &&
        column != 'deleted_at' &&
        !envelopeColumns.contains(column) &&
        !parentColumns.containsKey(column),
  );

  /// Изтриването и връщането на пристъп важат и за хода, частите и даденото.
  void _followEpisodes() {
    final byEpisode = <String, List<(String, Row)>>{};
    for (final table in episodeTables) {
      for (final row in currentRows(table)) {
        if (row['episode_id'] case final String episode) {
          byEpisode.putIfAbsent(episode, () => []).add((table, row));
        }
      }
    }
    final kept = {
      for (final conflict in [...conflicts, ...settled])
        if (conflict.key.table == episodesTable &&
            conflict.mine.isDeleted != conflict.theirs.isDeleted)
          conflict.key.id: conflict,
    };
    for (final MapEntry(key: id, value: row)
        in theirs[episodesTable]!.entries) {
      if (forgotten.contains(row.childId)) continue;
      final episode = current(episodesTable, id)!;
      final conflict = kept[id];
      final removedAt = conflict == null
          ? null
          : (conflict.mine['deleted_at'] ?? conflict.theirs['deleted_at']);
      for (final (table, row) in byEpisode[id] ?? const <(String, Row)>[]) {
        if (episode.isDeleted) {
          if (row.isDeleted) continue;
          final target = _joinedInto(episode);
          rewrite(
            table,
            row,
            [row],
            changes: target == null
                ? {'deleted_at': episode['deleted_at']}
                : {'episode_id': target.id},
          );
        } else if (removedAt != null && row['deleted_at'] == removedAt) {
          final versions = [?mine[table]![row.id], ?theirs[table]![row.id]];
          final live = versions.where((v) => !v.isDeleted).firstOrNull;
          // От преместен пристъп е дошла само празна отметка.
          if (live == null && _moved.contains(id)) continue;
          // Изтритото заедно с пристъпа се връща с него, и когато никой няма
          // живата му версия.
          rewrite(
            table,
            live ?? row,
            [...versions, row],
            changes: {'deleted_at': null},
            replaced: row,
          );
        }
      }
    }
  }

  /// Преместените при друго дете, тук или във файла, и събраните с тях.
  late final _moved = {
    ...movedAway(mine[episodesTable]!.values),
    ...movedAway(theirs[episodesTable]!.values),
  };

  bool _isMoved(String table, Row row) =>
      _moved.contains(table == episodesTable ? row.id : row['episode_id']);

  /// Щом местенето стигне дотук, старият запис и историята му се изчистват.
  /// Местеното на този телефон остава цяло, докато може да се отмени. Върнат
  /// пристъп си получава и историята.
  void _clearMoved() {
    if (_moved.isEmpty) return;
    final rows = {
      for (final table in [episodesTable, ...episodeTables, historyTable])
        table: {for (final row in currentRows(table)) row.id: row},
    };
    final moved = movedAway(rows[episodesTable]!.values);
    final owners = {
      for (final table in [episodesTable, ...episodeTables])
        for (final row in rows[table]!.values)
          row.id: table == episodesTable ? row.id : row['episode_id'],
    };
    final changed = {
      for (final table in [episodesTable, ...episodeTables])
        for (final id in writes[table]!.keys) owners[id],
      for (final row in writes[historyTable]!.values) owners[row['record_id']],
    };
    final cleared = clearedRows(rows, moved.intersection(changed));
    for (final MapEntry(key: table, value: all) in cleared.entries) {
      for (final row in all.values) {
        final here = rows[table]![row.id]!;
        if (row.keys.any((key) => row[key] != here[key])) write(table, row);
      }
    }
    for (final row in theirs[historyTable]!.values) {
      final here = mine[historyTable]![row.id];
      if (here != null &&
          here['before'] == clearedHistory &&
          row['before'] != clearedHistory &&
          !moved.contains(owners[row['record_id']])) {
        write(historyTable, row);
      }
    }
  }

  /// Изборът за продукт важи и за каквото върви само с него: историята на
  /// промените и, при изтриване, отметките и снимките му.
  void _followPlanItems() {
    void remove(String table, Row row, Object? at) =>
        rewrite(table, row, [row], changes: {'deleted_at': at});

    for (final conflict in [...conflicts, ...settled]) {
      final id = conflict.key.id;
      if (conflict.key.table != 'plan_items') continue;
      if (conflict.kind == ConflictKind.edited) {
        // Промените на отхвърлената версия биха казвали друга доза от плана.
        final (lost, other) = conflict.chosen == MergeSide.mine
            ? (theirs, mine)
            : (mine, theirs);
        for (final change in lost['plan_changes']!.values) {
          final row = current('plan_changes', change.id)!;
          if (change['plan_item_id'] == id &&
              !row.isDeleted &&
              !other['plan_changes']!.containsKey(change.id)) {
            remove('plan_changes', row, now);
          }
        }
        continue;
      }
      final item = current('plan_items', id)!;
      final removedAt =
          conflict.mine['deleted_at'] ?? conflict.theirs['deleted_at'];
      for (final table in const ['plan_changes', 'intakes', 'attachments']) {
        for (final row in [...currentRows(table)]) {
          if (row['plan_item_id'] != id || row['episode_id'] != null) continue;
          if (item.isDeleted && !row.isDeleted) {
            remove(table, row, item['deleted_at']);
          } else if (!item.isDeleted && row['deleted_at'] == removedAt) {
            remove(table, row, null);
          }
        }
      }
    }
  }

  /// Живият пристъп, с който е събран [episode], ако е събран.
  Row? _joinedInto(Row episode) {
    var row = episode;
    for (var step = 0; step < 100; step++) {
      final id = row['joined_into_id'] as String?;
      final next = current(episodesTable, id) ?? theirs[episodesTable]![id];
      if (next == null) return null;
      if (!next.isDeleted) return next;
      row = next;
    }
    return null;
  }

  List<PossibleDuplicate> _findDuplicates() {
    final result = <PossibleDuplicate>[];
    final local = [
      for (final row in mine[episodesTable]!.values)
        if (!row.isDeleted && !theirs[episodesTable]!.containsKey(row.id)) row,
    ];
    final taken = <String>{};
    for (final row in theirs[episodesTable]!.values) {
      if (row.isDeleted ||
          forgotten.contains(row.childId) ||
          mine[episodesTable]!.containsKey(row.id)) {
        continue;
      }
      final candidates = [
        for (final other in local)
          if (looksLikeSameEpisode(row, other, now)) other,
      ]..sort((a, b) => _apart(row, a).compareTo(_apart(row, b)));
      for (final other in candidates) {
        if (taken.contains(other.id)) continue;
        final pair = (mineId: other.id, theirsId: row.id);
        result.add(pair);
        // След „не“ се предлага следващият близък.
        if (answers.sameEpisode[pair] == false) continue;
        taken.add(other.id);
        break;
      }
    }
    return result;
  }

  /// Родителят е казал, че двата записа са един пристъп. Остава по-старото
  /// `id`, и на двата телефона едно и също. Празното се допълва, а за
  /// различните отговори се пита поле по поле.
  void _joinEpisodes(PossibleDuplicate pair) {
    final a = current(episodesTable, pair.mineId)!;
    final b = current(episodesTable, pair.theirsId)!;
    final (kept, other) = a.id.compareTo(b.id) < 0 ? (a, b) : (b, a);
    final conflict = _joinConflict(pair, a, b, kept);
    joins[pair] = conflict;
    // Всяка версия е допълнена от другата; различното е по избор.
    final keptIsMine = identical(kept, a);
    final (own, foreign) = keptIsMine
        ? (conflict.mine, conflict.theirs)
        : (conflict.theirs, conflict.mine);
    final joined = {...own};
    for (final FieldClash(:chosen, :columns) in conflict.fields) {
      // Отпадналото остава в историята на общия или в реда на събрания, откъдето
      // го показва „История“.
      if ((chosen == MergeSide.mine) == keptIsMine) continue;
      for (final column in columns) {
        joined[column] = foreign[column];
      }
    }
    // „Продължение на“ не може да сочи към самия себе си.
    if (joined['continues_episode_id'] == kept.id ||
        joined['continues_episode_id'] == other.id) {
      joined['continues_episode_id'] = null;
    }
    final note = kept['note'], otherNote = other['note'];
    if (note != null && otherNote != null && note != otherNote) {
      joined['note'] = '$note\n$otherNote';
    }
    rewrite(episodesTable, joined, [kept, other], replaced: kept);
    for (final row in [...currentRows(episodesTable)]) {
      if (row['continues_episode_id'] == other.id && row.id != kept.id) {
        rewrite(
          episodesTable,
          row,
          [row],
          changes: {'continues_episode_id': kept.id},
        );
      }
    }
    final removedAt = other.updatedAt == now ? now + 1 : now;
    rewrite(
      episodesTable,
      other,
      [other],
      changes: {'deleted_at': removedAt, 'joined_into_id': kept.id},
    );
    for (final table in episodeTables) {
      final rows = [
        for (final row in currentRows(table))
          if (!row.isDeleted) row,
      ];
      final present = {
        for (final row in rows)
          if (row['episode_id'] == kept.id) _signature(row),
      };
      for (final row in rows) {
        if (row['episode_id'] != other.id) continue;
        final repeated = !present.add(_signature(row));
        rewrite(
          table,
          row,
          [row],
          changes: {
            'episode_id': kept.id,
            if (repeated) 'deleted_at': removedAt,
          },
        );
      }
    }
  }

  /// Какво двамата са отговорили различно за един и същ пристъп.
  MergeConflict _joinConflict(PossibleDuplicate pair, Row a, Row b, Row kept) {
    final mine = _completed(a, b), theirs = _completed(b, a);
    final course = _severityOf(currentRows('episode_events'));
    if (_isFromCourse(a, course) && _isFromCourse(b, course)) {
      mine['severity'] = theirs['severity'] = _heavierName(
        a['severity'],
        b['severity'],
      );
    }
    final keptSide = identical(kept, a) ? MergeSide.mine : MergeSide.theirs;
    final early = (a['started_at']! as int).compareTo(b['started_at']! as int);
    // Началото и краят вървят заедно: иначе пристъпът може да свърши, преди да
    // е започнал.
    const time = [..._startColumns, ..._endColumns];
    final fields = <FieldClash>[];
    for (final columns in [
      time,
      for (final columns in _fieldsOf(episodesTable, a))
        if (!_isTime(columns) && !_joinedAlone.contains(columns.first)) columns,
    ]) {
      if (columns.every((column) => mine[column] == theirs[column])) continue;
      final suggested = columns != time || early == 0
          ? keptSide
          : early < 0
          ? MergeSide.mine
          : MergeSide.theirs;
      if (_looksSame(columns, mine, theirs)) {
        // Разлика само в секундите не се вижда, затова не се пита.
        final (from, to) = suggested == MergeSide.mine
            ? (mine, theirs)
            : (theirs, mine);
        for (final column in columns) {
          to[column] = from[column];
        }
        continue;
      }
      final key = (table: episodesTable, id: kept.id, column: columns.first);
      fields.add(
        FieldClash(
          key: key,
          columns: columns,
          suggested: suggested,
          chosen: answers.fields[key] ?? suggested,
        ),
      );
    }
    return MergeConflict(
      kind: ConflictKind.edited,
      key: (table: episodesTable, id: kept.id),
      mine: mine,
      theirs: theirs,
      suggested: keptSide,
      chosen: keptSide,
      fields: fields,
    );
  }

  /// Пристъпът [row] с това, което само [other] знае.
  Row _completed(Row row, Row other) {
    final result = _filled(episodesTable, row, other);
    // Група, в която [row] само няма отговор, също не е спор.
    for (final columns in _fieldsOf(episodesTable, row)) {
      if (columns.every((c) => _isBlank(row[c]) || row[c] == other[c])) {
        for (final column in columns) {
          result[column] = other[column];
        }
      }
    }
    // Известният край е по-точен от „не знам кога“.
    bool knowsEnd(Row row) =>
        row['ended_at'] != null &&
        row['end_precision'] != EndPrecision.unknown.name;
    if (!knowsEnd(row) && knowsEnd(other)) {
      for (final name in _endColumns) {
        result[name] = other[name];
      }
      result['ending'] = row['ending'] ?? other['ending'];
    }
    if (_endsBeforeStart(result)) {
      for (final name in _endColumns) {
        result[name] = row[name];
      }
    }
    return result;
  }

  /// Съдържанието без `id`, пристъп и подпис: за напълно еднакви редове.
  String _signature(Row row) => jsonEncode({
    for (final MapEntry(:key, :value) in row.entries)
      if (key != 'id' && key != 'episode_id' && !envelopeColumns.contains(key))
        key: value,
  });

  SyncState _learned(Map<String, String> idHere) {
    var sync = mySync;
    for (final MapEntry(key: theirId, value: id) in idHere.entries) {
      sync = sync.plus(
        id,
        seen: theirSeen[id]!,
        sameAs: {if (theirId != id) theirId, ...?file.sync.sameAs[theirId]},
      );
    }
    return sync;
  }

  int _countFuture() {
    // Един час толеранс за дребна разлика между часовниците.
    final latest = now + const Duration(hours: 1).inMilliseconds;
    final tomorrow = DateTime.fromMillisecondsSinceEpoch(
      now,
      isUtc: true,
    ).add(const Duration(days: 1)).toIso8601String().substring(0, 10);
    var count = 0;
    for (final MapEntry(key: table, value: rows) in writes.entries) {
      if (table == historyTable) continue;
      for (final row in rows.values) {
        if (row.isDeleted) continue;
        final hasFutureTime = const [
          'started_at',
          'happened_at',
          'given_at',
          'taken_at',
        ].any((column) => (row[column] as int? ?? 0) > latest);
        final day = row['day'] as String?;
        if (hasFutureTime || (day != null && day.compareTo(tomorrow) > 0)) {
          count++;
        }
      }
    }
    return count;
  }

  MergeResult _summary(
    List<ChildMatch> matches,
    List<PossibleDuplicate> duplicates,
    SyncState sync,
  ) {
    RecordKey subjectOf(String table, Row row) =>
        episodeTables.contains(table) && row['episode_id'] != null
        ? (table: episodesTable, id: row['episode_id']! as String)
        : (table: table, id: row.id);
    final conflicting = <RecordKey>{};
    for (final conflict in conflicts) {
      conflicting
        ..add(subjectOf(conflict.key.table, conflict.mine))
        ..add(subjectOf(conflict.key.table, conflict.theirs));
    }
    final changed = <RecordKey>{};
    for (final table in backupTables) {
      if (table == historyTable) continue;
      for (final row in writes[table]!.values) {
        final before = mine[table]![row.id];
        if (before == null ? !row.isDeleted : !_sameContent(before, row)) {
          changed.add(subjectOf(table, row));
        }
      }
    }
    var added = 0;
    final updated = <MergeChange>[], deleted = <MergeChange>[];
    for (final key in changed) {
      if (conflicting.contains(key)) continue;
      final before = mine[key.table]![key.id];
      final after = current(key.table, key.id)!;
      if (before == null || before.isDeleted) {
        if (!after.isDeleted) added++;
      } else {
        (after.isDeleted ? deleted : updated).add((
          key: key,
          mine: before,
          theirs: after,
        ));
      }
    }
    var unchanged = 0;
    for (final table in backupTables) {
      if (table == historyTable) continue;
      for (final row in theirs[table]!.values) {
        // Каквото е към пристъп, се брои с него.
        if (episodeTables.contains(table) && row['episode_id'] != null) {
          continue;
        }
        final key = (table: table, id: row.id);
        if (!row.isDeleted &&
            !forgotten.contains(row.childId) &&
            !changed.contains(key) &&
            !conflicting.contains(key)) {
          unchanged++;
        }
      }
    }
    Set<(String, Object?)> daysOf(Iterable<Row> rows) => {
      for (final row in rows)
        if (!row.isDeleted) (row.childId, row['day']),
    };
    final days = mine['day_entries']!, theirDays = theirs['day_entries']!;
    final sharedDays =
        daysOf(days.values.where((row) => !theirDays.containsKey(row.id)))
            .intersection(
              daysOf(
                theirDays.values.where((row) => !days.containsKey(row.id)),
              ),
            )
            .length;
    return MergeResult(
      children: matches,
      added: added,
      unchanged: unchanged,
      updated: updated,
      deleted: deleted,
      conflicts: conflicts,
      duplicates: duplicates,
      joins: joins,
      sharedDays: sharedDays,
      future: _countFuture(),
      writes: writes,
      sync: sync,
      erasedHere: erased,
      erasedThere: [
        for (final id in file.deletedChildren.keys)
          if (recognizeChild(id, mine[childrenTable]!, mySync, file.sync)
              case final here?)
            if (!theirs[childrenTable]!.containsKey(here))
              mine[childrenTable]![here]!,
      ],
      returned: returned,
      deletedVideos: writes[_videosTable]!.values.where((row) {
        final before = mine[_videosTable]![row.id];
        return row.isDeleted &&
            before != null &&
            !before.isDeleted &&
            hasVideo(before['file_name']! as String) &&
            !_livesElsewhere(before);
      }).length,
      newMarks: {
        for (final MapEntry(:key, :value) in file.deletedChildren.entries)
          if (recognizeChild(key, mine[childrenTable]!, mySync, file.sync) ==
                  null &&
              !writes[childrenTable]!.containsKey(key))
            key: value,
      },
    );
  }
}

int _apart(Row a, Row b) =>
    ((a['started_at']! as int) - (b['started_at']! as int)).abs();

/// Видът се преценява различно, затова близкото начало и голямото
/// застъпване се питат и при различен вид.
bool looksLikeSameEpisode(Row a, Row b, int now) {
  if (a.childId != b.childId) return false;
  final apart = _apart(a, b);
  if (apart <= const Duration(minutes: 10).inMilliseconds) return true;
  final unsure = {EpisodeType.unknown.name, EpisodeType.mixed.name};
  final sameType =
      a['type'] == b['type'] ||
      unsure.contains(a['type']) ||
      unsure.contains(b['type']);
  if (sameType && apart <= const Duration(minutes: 30).inMilliseconds) {
    return true;
  }
  final endA = a['ended_at'] as int? ?? now;
  final endB = b['ended_at'] as int? ?? now;
  final startA = a['started_at']! as int, startB = b['started_at']! as int;
  final together =
      (endA < endB ? endA : endB) - (startA > startB ? startA : startB);
  final longest = endA - startA > endB - startB ? endA - startA : endB - startB;
  return longest > 0 && together * 2 >= longest;
}

/// Полетата, на които двата записа отговарят различно. Празно не е отговор.
List<String> clashingColumns(String table, Row a, Row b) => [
  for (final column in a.keys)
    if (column != 'id' &&
        column != 'deleted_at' &&
        // Бележките на двамата се показват заедно и не са спор.
        !(table == 'day_entries' &&
            const {'note', 'status_decision'}.contains(column)) &&
        !envelopeColumns.contains(column) &&
        a[column] != null &&
        b[column] != null &&
        !_sameAnswer(column, a[column]!, b[column]!))
      column,
];

/// „5 капки“ и „5 drops“, „2,5 ml“ и „2.5 ml“ са едно количество, както в
/// `intakeMarks`: излишен въпрос не се задава.
bool _sameAnswer(String column, Object a, Object b) =>
    a == b ||
    (const {'actual_amount', 'dose_amount'}.contains(column) &&
        amountKey('$a') == amountKey('$b'));

/// Празният списък, например без контакти, също не е отговор.
bool _isBlank(Object? value) => value == null || value == '[]';

const _startColumns = ['started_at', 'started_at_offset', 'start_precision'];
const _endColumns = ['ended_at', 'ended_at_offset', 'end_precision', 'ending'];

/// Дали на екран двете версии са еднакви: часовете се показват до минута.
bool _looksSame(List<String> columns, Row a, Row b) => columns.every((column) {
  final first = a[column], second = b[column];
  if (first == second) return true;
  const minute = Duration.millisecondsPerMinute;
  return const {'started_at', 'ended_at'}.contains(column) &&
      first is int &&
      second is int &&
      first ~/ minute == second ~/ minute;
});

bool _endsBeforeStart(Row episode) =>
    ((episode['ended_at'] as int?) ?? (episode['started_at']! as int)) <
    (episode['started_at']! as int);

String? _heavierName(Object? a, Object? b) {
  final names = Severity.values.asNameMap();
  return Severity.heavier(names[a], names[b])?.name;
}

/// Записите, в които независимите промени се събират поле по поле.
const _mergedByField = {childrenTable, episodesTable, 'day_entries'};

/// Не се виждат на екран, затова за тях не се пита.
const _quietColumns = {'avatar_color', 'joined_into_id', 'moved_to_id'};

/// При събиране на два пристъпа: бележките остават и двете, а връзките не са
/// отговор.
const _joinedAlone = {
  'note',
  'continues_episode_id',
  'joined_into_id',
  'moved_to_id',
};

/// Двата списъка заедно, в един и същ ред на всеки телефон.
Object? _union(Object? a, Object? b) {
  if (a == b) return a;
  final all = {
    for (final text in [a, b])
      if (text is String) ...(jsonDecode(text) as List).cast<String>(),
  };
  return jsonEncode(all.toList()..sort());
}

/// Колоните, които имат смисъл само заедно.
const _groups = {
  childrenTable: [
    ['qtc_ms', 'qtc_date'],
    ['doctor_plan', 'doctor_plan_changed_on'],
  ],
  episodesTable: [
    _startColumns,
    _endColumns,
    ['type', 'own_type'],
  ],
  'day_entries': [
    ['episode_status', 'status_decision'],
  ],
};

/// Полетата на записа: групите и всяка останала колона поотделно.
List<List<String>> _fieldsOf(String table, Row row) {
  final groups = [
    for (final group in _groups[table] ?? const <List<String>>[])
      [
        for (final column in group)
          if (row.containsKey(column)) column,
      ],
  ];
  final grouped = {for (final group in groups) ...group};
  return [
    ...groups,
    for (final column in row.keys)
      if (column != 'id' &&
          column != 'child_id' &&
          column != 'deleted_at' &&
          !envelopeColumns.contains(column) &&
          !grouped.contains(column))
        [column],
  ];
}

/// Празните полета на [row], допълнени от [other].
Row _filled(String table, Row row, Row other) => {
  ...row,
  for (final columns in _fieldsOf(table, row))
    if (columns.every((column) => _isBlank(row[column])))
      for (final column in columns) column: other[column],
};

/// Еднакво съдържание, без значение кой и кога го е записал.
bool _sameContent(Row a, Row b) {
  for (final MapEntry(:key, :value) in a.entries) {
    if (envelopeColumns.contains(key)) continue;
    if (key == 'deleted_at') {
      if (a.isDeleted != b.isDeleted) return false;
    } else if (b[key] != value) {
      return false;
    }
  }
  return true;
}

/// Пълна подредба на версиите, еднаква на всеки телефон.
int _compare(Row a, Row b) {
  for (final order in [
    a.revision.compareTo(b.revision),
    a.updatedAt.compareTo(b.updatedAt),
    a.deviceId.compareTo(b.deviceId),
  ]) {
    if (order != 0) return order;
  }
  String text(Row row) =>
      jsonEncode({for (final key in row.keys.toList()..sort()) key: row[key]});
  return text(a).compareTo(text(b));
}
