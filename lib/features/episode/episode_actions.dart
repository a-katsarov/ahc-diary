// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show BooleanExpressionOperators, Value;
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/episodes_repository.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import 'episode_times.dart';
import 'save_queue.dart';

final episodeActionsProvider = Provider((ref) {
  final zone = ref.watch(dayZoneProvider);
  final clock = ref.watch(clockProvider);
  return EpisodeActions(
    database: ref.watch(databaseProvider),
    episodes: ref.watch(episodesRepositoryProvider),
    now: () => zone.momentAt(clock()),
  );
});

/// Действията върху пристъп. Всяко чете последното записано и пише всичко
/// свързано в една транзакция.
class EpisodeActions {
  const EpisodeActions({
    required this.database,
    required this.episodes,
    required this.now,
  });

  final AppDatabase database;
  final EpisodesRepository episodes;
  final Moment Function() now;

  /// Записва пристъпа и връща `id`. Без [end] е още отворен, освен ако
  /// [endPrecision] казва, че е свършил, без да се знае кога.
  Future<String> start(
    String childId,
    Moment at, {
    StartPrecision precision = StartPrecision.seen,
    EpisodeType type = EpisodeType.unknown,
    Set<BodyPart> parts = const {},
    Severity? severity,
    Moment? end,
    EndPrecision endPrecision = EndPrecision.exact,
  }) => database.transaction(() async {
    final endUnknown = endPrecision == EndPrecision.unknown;
    final id = await episodes.add(
      EpisodesCompanion(
        childId: Value(childId),
        startedAt: Value(at.utc),
        startedAtOffset: Value(at.offsetMinutes),
        startPrecision: Value(precision),
        type: Value(type),
        severity: Value(severity),
        endedAt: Value(endUnknown ? at.utc : end?.utc),
        endedAtOffset: Value(
          endUnknown ? at.offsetMinutes : end?.offsetMinutes,
        ),
        endPrecision: Value(end == null && !endUnknown ? null : endPrecision),
        ending: Value(endUnknown ? EpisodeEnding.notSeen : null),
      ),
    );
    final episode = (await _episode(id))!;
    if (parts.isNotEmpty) {
      await episodes.parts.setForEpisode(episode, parts);
    }
    if (episode.isOpen) {
      // Ходът на текущ пристъп започва от въведеното: без тези редове
      // махането на по-късна промяна не знае към какво да се върне.
      if (type != EpisodeType.unknown) {
        await _addEvent(
          episode,
          EpisodeEventType.typeChanged,
          type.name,
          at: at,
        );
      }
      if (parts.isNotEmpty) {
        await _addEvent(
          episode,
          EpisodeEventType.partsChanged,
          encodeParts(parts),
          at: at,
        );
      }
      if (severity != null) {
        await _addEvent(
          episode,
          EpisodeEventType.severity,
          severity.name,
          at: at,
        );
      }
    }
    return id;
  });

  /// Последният отворен пристъп на детето: второ докосване не прави нов.
  Future<Episode?> openEpisode(String childId) async =>
      (await episodes
              .live(
                (t) => t.childId.equals(childId) & t.endedAt.isNull(),
                order: episodes.order,
              )
              .get())
          .firstOrNull;

  Future<void> startEarlier(String id, int minutes) => _edit(id, (episode) {
    final found = episode.startPrecision == StartPrecision.found;
    return EpisodesCompanion(
      startedAt: Value(episode.startedAt.subtract(Duration(minutes: minutes))),
      startPrecision: Value(
        found ? StartPrecision.found : StartPrecision.approximate,
      ),
    );
  });

  Future<void> setPrecision(String id, StartPrecision precision) =>
      episodes.patch(id, EpisodesCompanion(startPrecision: Value(precision)));

  Future<void> setStart(String id, Moment start) => _edit(
    id,
    (episode) => EpisodesCompanion(
      startedAt: Value(start.utc),
      startedAtOffset: Value(start.offsetMinutes),
      endedAt: _lastKnownAfter(episode, start.utc),
    ),
  );

  /// При неизвестен край `endedAt` е последното известно. Ако то е било само
  /// началото, се мести с него: иначе поправката измисля продължителност.
  Value<DateTime?> _lastKnownAfter(Episode episode, DateTime start) {
    if (!episode.isEndUnknown) return const Value.absent();
    final onlyStartKnown = episode.endedAt == episode.startedAt;
    return onlyStartKnown || episode.endedAt!.isBefore(start)
        ? Value(start)
        : const Value.absent();
  }

  Future<void> setEnd(String id, Moment end) => _edit(
    id,
    (episode) => EpisodesCompanion(
      // Часовник, върнат назад по време на пристъпа, не прави край преди него.
      endedAt: Value(
        end.utc.isBefore(episode.startedAt) ? episode.startedAt : end.utc,
      ),
      endedAtOffset: Value(end.offsetMinutes),
      // Поправка на приблизителен край не го прави точен.
      endPrecision: Value(
        episode.endPrecision == EndPrecision.approximate
            ? EndPrecision.approximate
            : EndPrecision.exact,
      ),
      // „Не видях“ е записано само заради неизвестния край.
      ending: episode.isEndUnknown ? const Value(null) : const Value.absent(),
    ),
  );

  /// Затваря забравен пристъп до последното, което се знае за него.
  Future<void> endUnknown(String id) => database.transaction(() async {
    final episode = await _episode(id);
    if (episode == null) return;
    final limit = now().utc;
    var last = episode.startedAt;
    for (final moment in [
      for (final event in await _events(id)) event.happenedAt,
      for (final given in await _aid(id)) ...[given.givenAt, ?given.endedAt],
    ]) {
      if (moment.isAfter(last) && !moment.isAfter(limit)) last = moment;
    }
    await episodes.patch(
      id,
      EpisodesCompanion(
        endedAt: Value(last),
        endedAtOffset: Value(episode.startedAtOffset),
        endPrecision: const Value(EndPrecision.unknown),
        ending: const Value(EpisodeEnding.notSeen),
      ),
    );
  });

  Future<void> reopen(String id) => episodes.patch(
    id,
    const EpisodesCompanion(
      endedAt: Value(null),
      endedAtOffset: Value(null),
      endPrecision: Value(null),
      ending: Value(null),
    ),
  );

  /// Връща края, какъвто е бил преди [reopen].
  Future<void> restoreEnd(Episode before) => episodes.patch(
    before.id,
    EpisodesCompanion(
      endedAt: Value(before.endedAt),
      endedAtOffset: Value(before.endedAtOffset),
      endPrecision: Value(before.endPrecision),
      ending: Value(before.ending),
    ),
  );

  /// По време на пристъпа: видът се сменя и смяната остава в хода.
  Future<void> chooseType(String id, EpisodeType type) =>
      database.transaction(() async {
        final episode = await _episode(id);
        if (episode == null) return;
        final chosen = (await _events(id)).where(_isTypeChange).lastOrNull;
        if (episode.type == type &&
            (type != EpisodeType.unknown || chosen != null)) {
          return;
        }
        await episodes.patch(id, EpisodesCompanion(type: Value(type)));
        await _addEvent(episode, EpisodeEventType.typeChanged, type.name);
      });

  /// Променя частите. С [log] новото състояние влиза и в хода; няколко
  /// докосвания подред са една промяна, а не ред за всяко.
  Future<void> changeParts(
    String id,
    Set<BodyPart> shown,
    Set<BodyPart> next, {
    required bool log,
  }) => database.transaction(() async {
    final episode = await _episode(id);
    if (episode == null) return;
    final parts = withChange(await _parts(id), shown, next);
    await episodes.parts.setForEpisode(episode, parts);
    if (!log) return;
    final last = (await _events(id)).lastOrNull;
    final sameChange =
        last != null &&
        last.type == EpisodeEventType.partsChanged &&
        now().utc.difference(last.happenedAt) < const Duration(minutes: 2);
    if (sameChange && parts.isEmpty) {
      await episodes.events.remove(last.id);
    } else if (sameChange) {
      await episodes.events.patch(
        last.id,
        EpisodeEventsCompanion(value: Value(encodeParts(parts))),
      );
    } else {
      await _addEvent(
        episode,
        EpisodeEventType.partsChanged,
        encodeParts(parts),
      );
    }
  });

  /// Мести крайниците на другата страна.
  Future<SideSwitch> switchSides(String id) => database.transaction(() async {
    final episode = await _episode(id);
    if (episode == null) return SideSwitch.noSide;
    final parts = await _parts(id);
    final other = {for (final part in parts) _mirrored(part)};
    if (parts.containsAll(other)) {
      return parts.intersection(BodySide.both.limbs).isEmpty
          ? SideSwitch.noSide
          : SideSwitch.bothSides;
    }
    await episodes.parts.setForEpisode(episode, other);
    await _addEvent(episode, EpisodeEventType.sideSwitched, encodeParts(other));
    return SideSwitch.done;
  });

  Future<void> addEvent(String id, EpisodeEventType type, [String? value]) =>
      database.transaction(() async {
        final episode = await _episode(id);
        if (episode != null) await _addEvent(episode, type, value);
      });

  /// Боли, трудно диша или друг признак: започва.
  Future<void> startSign(String id, EpisodeEventType sign) =>
      database.transaction(() async {
        final episode = await _episode(id);
        if (episode == null) return;
        await _addEvent(episode, sign, null);
        await _follow(episode, sign);
      });

  /// Реагира ли детето. Всяка промяна влиза в хода; същият отговор, не.
  Future<void> setResponds(String id, Answer value) =>
      database.transaction(() async {
        final episode = await _episode(id);
        if (episode == null || episode.responds == value) return;
        await _addEvent(episode, EpisodeEventType.responds, value.name);
        await _follow(episode, EpisodeEventType.responds);
      });

  /// Колко е тежък сега: влиза в хода с часа си, а за целия пристъп остава
  /// най-тежкото. След края се поправя направо пристъпът. Избраното пак маха
  /// последното отбелязване; тогава важи предишното, а върнатото е „Отмени“.
  Future<Future<void> Function()?> chooseSeverity(String id, Severity value) =>
      database.transaction(() async {
        final episode = await _episode(id);
        if (episode == null) return null;
        final all = (await _events(id)).where(_isSeverity).toList();
        final last = all.lastOrNull;
        if (!episode.isOpen || last == null && episode.severity == value) {
          final clears = episode.severity == value;
          await _setSeverity(id, clears ? null : value);
          return clears ? () => _unclearSeverity(id, value) : null;
        }
        if (last?.value == value.name) return removeEvent(last!);
        final course = await _severityCourse(episode);
        // Поправка веднага след докосването: грешно „Тежък“ не остава като
        // най-тежкото за пристъпа. Отбелязаното преди края не се пипа.
        final corrects =
            last != null &&
            now().utc.difference(last.happenedAt).abs() <
                const Duration(seconds: 30) &&
            !(course.reopened?.isAfter(last.createdAt) ?? false);
        if (corrects &&
            all.length > 1 &&
            all[all.length - 2].value == value.name) {
          await episodes.events.remove(last.id);
        } else if (corrects) {
          await episodes.events.patch(
            last.id,
            EpisodeEventsCompanion(value: Value(value.name)),
          );
        } else {
          await _addEvent(episode, EpisodeEventType.severity, value.name);
        }
        await _followSeverity(episode, course, added: value);
        return null;
      });

  Future<void> _setSeverity(String id, Severity? value) =>
      episodes.patch(id, EpisodesCompanion(severity: Value(value)));

  /// Връща изчистената степен. Отбелязаното междувременно не се губи.
  Future<void> _unclearSeverity(String id, Severity value) =>
      _edit(id, (episode) {
        final now = episode.severity;
        return EpisodesCompanion(
          severity: Value(
            episode.isOpen ? Severity.heavier(value, now) : now ?? value,
          ),
        );
      });

  /// Тежестта следва хода, докато е равна на изведеното от него ([course] е
  /// преди промяната). Иначе е поправена на ръка: вдига я само по-тежко ново
  /// отбелязване ([added]).
  Future<void> _followSeverity(
    Episode episode,
    _SeverityCourse course, {
    Severity? added,
  }) async {
    final after = (await _events(episode.id))
        .where((e) => _isSeverity(e) && course.counts(e));
    await _setSeverity(
      episode.id,
      episode.severity == Severity.heavier(course.floor, course.heaviest)
          ? Severity.heavier(course.floor, _heaviest(after))
          : Severity.heavier(episode.severity, added),
    );
  }

  /// Какво казва ходът за тежестта. Ръчната поправка преди „Още продължава“ е
  /// долна граница: взима се от историята на пристъпа, а отбелязаното преди
  /// нея вече не се брои.
  Future<_SeverityCourse> _severityCourse(Episode episode) async {
    final id = episode.id;
    final table = episodes.events.table;
    final all =
        await (database.select(table)..where(
              (t) =>
                  t.episodeId.equals(id) &
                  t.type.equalsValue(EpisodeEventType.severity),
            ))
            .get();
    final changes = [
      for (final change in (await episodes.history(id)).reversed)
        if (!change.fromImport) change,
    ];

    /// Стойността на колоната точно преди [at].
    Object? valueAt(String column, DateTime at, Object? current) {
      for (final change in changes) {
        if (!change.changedAt.isBefore(at) &&
            change.before.containsKey(column)) {
          return change.before[column];
        }
      }
      return current;
    }

    Severity? severityAt(DateTime at) => Severity.values
        .asNameMap()[valueAt('severity', at, episode.severity?.name)];
    DateTime? reopened;
    for (final (index, change) in changes.indexed) {
      if (change.before['ended_at'] == null) continue;
      final next = changes
          .skip(index + 1)
          .where((later) => later.before.containsKey('ended_at'))
          .firstOrNull;
      final ended = next == null
          ? !episode.isOpen
          : next.before['ended_at'] != null;
      if (!ended) reopened = change.changedAt;
    }
    DateTime? since;
    if (reopened case final at?) {
      final alive = all.where(
        (e) =>
            e.createdAt.isBefore(at) && !(e.deletedAt?.isBefore(at) ?? false),
      );
      if (severityAt(at) != _heaviest(alive)) since = at;
    }
    bool counts(EpisodeEvent event) =>
        since == null || !event.createdAt.isBefore(since);
    final live = all.where((e) => !e.isDeleted && counts(e)).toList();
    Severity? floor;
    if (live.isEmpty) {
      floor = episode.severity;
    } else {
      // Откога без прекъсване има отбелязано: преди това е било само ръчното.
      var from = live
          .map((e) => e.createdAt)
          .reduce((a, b) => b.isBefore(a) ? b : a);
      for (final event
          in all.where((e) => e.isDeleted && counts(e)).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt))) {
        if (event.createdAt.isBefore(from) &&
            !event.deletedAt!.isBefore(from)) {
          from = event.createdAt;
        }
      }
      // Записаното заедно с началото на пристъпа не е ръчна поправка.
      final withStart =
          from.difference(episode.createdAt) < const Duration(seconds: 1);
      floor = withStart ? null : severityAt(from);
    }
    return _SeverityCourse(
      floor: floor,
      heaviest: _heaviest(live),
      counts: counts,
      reopened: reopened,
    );
  }

  /// Мина: остава в хода с часа си. За пристъпа пак е имало болка.
  Future<void> passSign(String id, EpisodeEventType sign) =>
      addEvent(id, sign, passedSign);

  /// Грешка беше: маха последното отбелязване и го връща за „Отмени“.
  Future<EpisodeEvent?> mistakeSign(String id, EpisodeEventType sign) =>
      database.transaction(() async {
        final episode = await _episode(id);
        if (episode == null) return null;
        final last = (await _events(id))
            .where((e) => e.type == sign && e.value != passedSign)
            .lastOrNull;
        if (last != null) await episodes.events.remove(last.id);
        await _follow(episode, sign);
        return last;
      });

  /// Маха ред от хода и връща това, което е било преди него. Върнатото е
  /// „Отмени“: с него и тежестта става, каквато е била, ако междувременно не е
  /// променяна.
  Future<Future<void> Function()> removeEvent(EpisodeEvent event) =>
      database.transaction(() async {
        final id = event.episodeId;
        final before = (await _episode(id))?.severity;
        await _changeCourse(event, () => episodes.events.remove(event.id));
        final after = (await _episode(id))?.severity;
        return () => database.transaction(() async {
          final unchanged = (await _episode(id))?.severity == after;
          await restoreEvent(event);
          if (_isSeverity(event) && unchanged) await _setSeverity(id, before);
        });
      });

  /// За тежест „Отмени“ е върнатото от [removeEvent].
  Future<void> restoreEvent(EpisodeEvent event) =>
      _changeCourse(event, () => episodes.events.restore(event.id));

  Future<void> _changeCourse(
    EpisodeEvent event,
    Future<void> Function() change,
  ) => database.transaction(() async {
    final before = await _lastParts(event.episodeId);
    final episode = await _episode(event.episodeId);
    final course = episode != null && _isSeverity(event)
        ? await _severityCourse(episode)
        : null;
    await change();
    if (episode == null) return;
    if (course != null) return _followSeverity(episode, course);
    await _follow(episode, event.type);
    if (!_isPartsChange(event)) return;
    // След края частите може да са поправени отделно: тогава не се пипат.
    final now = await _parts(event.episodeId);
    final follows = before != null && setEquals(now, before);
    if (!episode.isOpen && !follows) return;
    await episodes.parts.setForEpisode(
      episode,
      await _lastParts(event.episodeId) ?? const {},
    );
  });

  /// Частите според последния ред за тях в хода; `null`, ако няма такъв.
  Future<Set<BodyPart>?> _lastParts(String id) async {
    final last = (await _events(id)).where(_isPartsChange).lastOrNull;
    return last == null ? null : decodeParts(last.value);
  }

  /// Видът, болката и дишането следват хода, докато пристъпът тече. След
  /// края родителят може да ги е поправил отделно и не се пипат.
  Future<void> _follow(Episode episode, EpisodeEventType type) async {
    if (!episode.isOpen) return;
    final id = episode.id;
    final same = (await _events(id)).where((e) => e.type == type);
    final present = Value(same.any((e) => e.value != passedSign) ? true : null);
    final answer = Value(present.value ?? false ? Answer.yes : null);
    switch (type) {
      case EpisodeEventType.typeChanged:
        final value = EpisodeType.values.asNameMap()[same.lastOrNull?.value];
        await episodes.patch(
          id,
          EpisodesCompanion(type: Value(value ?? EpisodeType.unknown)),
        );
      case EpisodeEventType.pain:
        await episodes.patch(id, EpisodesCompanion(pain: present));
      case EpisodeEventType.breathing:
        await episodes.patch(id, EpisodesCompanion(breathing: present));
      case EpisodeEventType.colourChange:
        await episodes.patch(id, EpisodesCompanion(colourChange: answer));
      case EpisodeEventType.breathingPause:
        await episodes.patch(id, EpisodesCompanion(breathingPause: answer));
      case EpisodeEventType.stridor:
        await episodes.patch(id, EpisodesCompanion(stridor: answer));
      case EpisodeEventType.swallowing:
        await episodes.patch(id, EpisodesCompanion(swallowing: answer));
      case EpisodeEventType.responds:
        final value = Answer.values.asNameMap()[same.lastOrNull?.value];
        await episodes.patch(id, EpisodesCompanion(responds: Value(value)));
      default:
        break;
    }
  }

  /// Дадена помощ. Количеството остава празно, докато родителят не го
  /// потвърди: планът не е доказателство какво е дадено. [item] е продуктът,
  /// какъвто е в деня на даването; името, видът и дозата му се пазят в самия
  /// запис, за да не ги промени по-късна промяна в плана.
  Future<String> give(Episode episode, Moment at, {PlanItem? item}) {
    final dose = item == null ? null : GivenDose.of(item);
    return episodes.aid.add(
      AidGivenTableCompanion(
        childId: Value(episode.childId),
        episodeId: Value(episode.id),
        planItemId: Value(item?.id),
        productName: Value(item?.name),
        productCategory: Value(item?.category),
        doseAmount: Value(dose?.amount),
        doseUnit: Value(dose?.unit),
        doseConcentration: Value(dose?.concentration),
        doseFlow: Value(dose?.flow),
        doseMinutes: Value(dose?.minutes),
        doseDropsPerMl: Value(dose?.dropsPerMl),
        givenAt: Value(at.utc),
        givenAtOffset: Value(at.offsetMinutes),
      ),
    );
  }

  Future<void> _addEvent(
    Episode episode,
    EpisodeEventType type,
    String? value, {
    Moment? at,
  }) {
    at ??= now();
    return episodes.events.add(
      EpisodeEventsCompanion(
        childId: Value(episode.childId),
        episodeId: Value(episode.id),
        happenedAt: Value(at.utc),
        happenedAtOffset: Value(at.offsetMinutes),
        type: Value(type),
        value: Value(value),
      ),
    );
  }

  Future<void> _edit(
    String id,
    EpisodesCompanion Function(Episode episode) change,
  ) => database.transaction(() async {
    final episode = await _episode(id);
    if (episode != null) await episodes.patch(id, change(episode));
  });

  Future<Episode?> _episode(String id) => episodes.byId(id);

  Future<List<EpisodeEvent>> _events(String id) => episodes.events
      .live((t) => t.episodeId.equals(id), order: episodes.events.order)
      .get();

  Future<List<AidGiven>> _aid(String id) =>
      episodes.aid.live((t) => t.episodeId.equals(id)).get();

  Future<Set<BodyPart>> _parts(String id) async => {
    for (final row
        in await episodes.parts.live((t) => t.episodeId.equals(id)).get())
      row.part,
  };
}

/// Как е завършило „Смени страната“.
enum SideSwitch { done, noSide, bothSides }

/// Стойността на събитие за болка или дишане, когато е минало.
const passedSign = 'passed';

/// `sideSwitched` без стойност не казва кои части са.
bool _isPartsChange(EpisodeEvent event) =>
    event.type == EpisodeEventType.partsChanged ||
    (event.type == EpisodeEventType.sideSwitched && event.value != null);

/// Тежестта според хода: [floor] е ръчната стойност под него, а [heaviest] е
/// най-тежкото от редовете, които се броят.
class _SeverityCourse {
  const _SeverityCourse({
    required this.floor,
    required this.heaviest,
    required this.counts,
    required this.reopened,
  });

  final Severity? floor;
  final Severity? heaviest;
  final bool Function(EpisodeEvent) counts;

  /// Последното „Още продължава“.
  final DateTime? reopened;
}

bool _isSeverity(EpisodeEvent event) => event.type == EpisodeEventType.severity;

Severity? _heaviest(Iterable<EpisodeEvent> events) => events
    .map((event) => Severity.values.asNameMap()[event.value])
    .fold(null, Severity.heavier);

bool _isTypeChange(EpisodeEvent event) =>
    event.type == EpisodeEventType.typeChanged;

BodyPart _mirrored(BodyPart part) => switch (part) {
  BodyPart.leftArm => BodyPart.rightArm,
  BodyPart.rightArm => BodyPart.leftArm,
  BodyPart.leftLeg => BodyPart.rightLeg,
  BodyPart.rightLeg => BodyPart.leftLeg,
  BodyPart.face || BodyPart.trunk => part,
};

/// Стойността на `partsChanged` и `sideSwitched` в базата.
String encodeParts(Set<BodyPart> parts) => [
  for (final part in BodyPart.values)
    if (parts.contains(part)) part.name,
].join(',');

Set<BodyPart> decodeParts(String? value) => {
  for (final name in (value ?? '').split(','))
    ?BodyPart.values.asNameMap()[name],
};
