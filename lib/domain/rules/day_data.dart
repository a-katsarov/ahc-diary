// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../enums.dart';
import '../models.dart';
import '../time.dart';
import 'episode_time.dart';
import 'own_record.dart';

/// Какво се знае за пристъпите през един ден (правило 4).
enum DayCategory {
  /// Няма нито статус, нито пристъп. Не е „ден без пристъп“.
  noData,
  withEpisode,

  /// Родителят изрично е отбелязал „нямаше“ и няма застъпващ пристъп.
  withoutEpisode,

  /// Има статус, но от него не следва, че не е имало пристъп.
  unclear;

  bool get hasData => this != noData;
}

/// Бройки за период. [withData] е знаменателят до всяко число.
typedef DayCounts = ({
  int days,
  int withData,
  int withEpisode,
  int withoutEpisode,
});

/// Общият запис за деня, за показване и броене. След сливане двамата родители
/// може да имат по един; в базата остават отделно.
DayEntry? entryFor(Iterable<DayEntry> entries, Day day) =>
    mergedEntry(entries.where((entry) => entry.day == day));

/// Общ запис от няколко за един и същи ден: празните полета се допълват от
/// другите, при различни отговори важи по-новият, бележките остават всички.
/// Неотговорено и в двата остава `null`. С него не се записва в базата.
///
/// Изключение са пристъпите: щом единият родител може да е пропуснал, денят
/// не става „нямаше“ заради другия, освен ако някой изрично не е решил.
DayEntry? mergedEntry(Iterable<DayEntry> entries) {
  final live = entries.where((entry) => !entry.isDeleted).toList()
    ..sort((a, b) {
      final byTime = b.updatedAt.compareTo(a.updatedAt);
      return byTime != 0 ? byTime : b.id.compareTo(a.id);
    });
  if (live.length < 2) return live.firstOrNull;
  T? answer<T extends Object>(T? Function(DayEntry) field) =>
      live.map(field).nonNulls.firstOrNull;
  final newest = live.first;
  // Най-старата бележка е първа; еднаквите се показват веднъж.
  final notes = {
    for (final entry in live.reversed)
      if (entry.note?.trim() case final note? when note.isNotEmpty) note,
  };
  return DayEntry(
    id: newest.id,
    childId: newest.childId,
    createdAt: newest.createdAt,
    updatedAt: newest.updatedAt,
    revision: newest.revision,
    deviceId: newest.deviceId,
    author: newest.author,
    day: newest.day,
    episodeStatus: _mergedStatus(live),
    overall: answer((e) => e.overall),
    walking: answer((e) => e.walking),
    speech: answer((e) => e.speech),
    eating: answer((e) => e.eating),
    mood: answer((e) => e.mood),
    sleepHours: answer((e) => e.sleepHours),
    awakenings: answer((e) => e.awakenings),
    note: notes.isEmpty ? null : notes.join('\n'),
    fatigue: answer((e) => e.fatigue),
    falls: answer((e) => e.falls),
    choking: answer((e) => e.choking),
    bowelMovement: answer((e) => e.bowelMovement),
    vomiting: answer((e) => e.vomiting),
    pain: answer((e) => e.pain),
  );
}

/// Последният отговор за пристъпите на всеки, който е отговорил за деня,
/// най-новият първи.
List<DayEntry> statusAnswers(Iterable<DayEntry> entries) =>
    latestOfEach(entries, (entry) => entry.episodeStatus != null);

/// Последният отговорен запис на всеки човек, най-новият първи. Човекът се
/// познава по автора, а без него по телефона: стар и нов телефон с едно име са
/// един човек, а два записа без име от различни телефони са двама.
List<T> latestOfEach<T extends DiaryRecord>(
  Iterable<T> records,
  bool Function(T record) isAnswered,
) {
  final answered =
      records
          .where((record) => !record.isDeleted && isAnswered(record))
          .toList()
        ..sort((a, b) {
          final byTime = b.updatedAt.compareTo(a.updatedAt);
          return byTime != 0 ? byTime : b.id.compareTo(a.id);
        });
  final latest = <T>[];
  for (final record in answered) {
    final isKnown = latest.any(
      (other) => isOwnSignature(
        writer: record.author,
        device: record.deviceId,
        myDeviceId: other.deviceId,
        myNames: {?other.author},
      ),
    );
    if (!isKnown) latest.add(record);
  }
  return latest;
}

/// Изричното решение при различни отговори или `null`. Важи само за
/// отговорите, които са се виждали при него; две противоположни не важат.
EpisodeDayStatus? decidedStatus(List<DayEntry> answers) {
  bool covers(DayEntry decision) =>
      decision.statusDecision != null &&
      answers.every(
        (other) =>
            other.episodeStatus == decision.episodeStatus ||
            decision.statusDecision![other.id] == other.episodeStatus,
      );
  final decided = {
    for (final answer in answers)
      if (covers(answer)) answer.episodeStatus!,
  };
  return decided.length == 1 ? decided.single : null;
}

EpisodeDayStatus? _mergedStatus(List<DayEntry> entries) {
  final answers = statusAnswers(entries);
  if (decidedStatus(answers) case final decided?) return decided;
  return answers.any((e) => e.episodeStatus == EpisodeDayStatus.mayHaveMissed)
      ? EpisodeDayStatus.mayHaveMissed
      : answers.firstOrNull?.episodeStatus;
}

DayCategory dayCategory(
  Day day, {
  required Iterable<Episode> episodes,
  required Iterable<DayEntry> entries,
  required RuleContext context,
}) {
  if (episodes.any((e) => !e.isDeleted && touchesDay(e, day, context))) {
    return DayCategory.withEpisode;
  }
  return switch (entryFor(entries, day)?.episodeStatus) {
    null => DayCategory.noData,
    EpisodeDayStatus.none => DayCategory.withoutEpisode,
    EpisodeDayStatus.allRecorded ||
    EpisodeDayStatus.mayHaveMissed => DayCategory.unclear,
  };
}

DayCounts countDays(
  Iterable<Day> days, {
  required Iterable<Episode> episodes,
  required Iterable<DayEntry> entries,
  required RuleContext context,
}) {
  var all = 0, withData = 0, withEpisode = 0, withoutEpisode = 0;
  for (final day in days) {
    all++;
    final category = dayCategory(
      day,
      episodes: episodes,
      entries: entries,
      context: context,
    );
    if (category.hasData) withData++;
    if (category == DayCategory.withEpisode) withEpisode++;
    if (category == DayCategory.withoutEpisode) withoutEpisode++;
  }
  return (
    days: all,
    withData: withData,
    withEpisode: withEpisode,
    withoutEpisode: withoutEpisode,
  );
}

/// Последният променен неизтрит запис или `null`. При еднакво време решава
/// идентификаторът, за да е изборът един и същ навсякъде.
T? latestRecord<T extends DiaryRecord>(Iterable<T> records) {
  T? latest;
  for (final record in records) {
    if (record.isDeleted) continue;
    if (latest == null) {
      latest = record;
      continue;
    }
    final byTime = record.updatedAt.compareTo(latest.updatedAt);
    if (byTime > 0 || (byTime == 0 && record.id.compareTo(latest.id) > 0)) {
      latest = record;
    }
  }
  return latest;
}

/// Отговор с имената на далите го; без име [who] е празно.
typedef NamedAnswer = ({String text, List<String> who});

/// Различните отговори на хората за едно и също, по последния на всеки.
/// Еднаквото е веднъж. Първи е [counted], отговорът, който влиза в броя, а без
/// него най-новият. Единственото място, по което екранът, отчетът и Excel
/// показват и втория отговор.
List<NamedAnswer> distinctAnswers<T extends DiaryRecord>(
  Iterable<T> records,
  String? Function(T record) read, {
  String? counted,
}) {
  final answers = _named([
    for (final record in latestOfEach(records, (r) => read(r) != null))
      (record.author, read(record)!),
  ]);
  return [
    ...answers.where((answer) => answer.text == counted),
    ...answers.where((answer) => answer.text != counted),
  ];
}

/// „Мама – 8 / Татко – 6,5“.
String joinAnswers(List<NamedAnswer> answers) => [
  for (final (:text, :who) in answers)
    who.isEmpty ? text : '${who.join(', ')} – $text',
].join(' / ');

/// Бележките за деня, най-старата първа. Когато за деня са писали повече от
/// един, пред всяка е името: „Татко: падна“.
String? dayNotes(Iterable<DayEntry> entries) {
  final live = entries.where((entry) => !entry.isDeleted).toList()
    ..sort((a, b) {
      final byTime = a.updatedAt.compareTo(b.updatedAt);
      return byTime != 0 ? byTime : a.id.compareTo(b.id);
    });
  final byMany = latestOfEach(live, (_) => true).length > 1;
  final notes = _named([
    for (final entry in live)
      if (entry.note?.trim() case final note? when note.isNotEmpty)
        (entry.author, note),
  ]);
  return notes.isEmpty
      ? null
      : [
          for (final (:text, :who) in notes)
            byMany && who.isNotEmpty ? '${who.join(', ')}: $text' : text,
        ].join('\n');
}

List<NamedAnswer> _named(Iterable<(String? who, String text)> answers) {
  final names = <String, Set<String>>{};
  for (final (who, text) in answers) {
    final name = who?.trim() ?? '';
    (names[text] ??= {}).addAll([if (name.isNotEmpty) name]);
  }
  return [
    for (final MapEntry(key: text, value: who) in names.entries)
      (text: text, who: who.toList()),
  ];
}
