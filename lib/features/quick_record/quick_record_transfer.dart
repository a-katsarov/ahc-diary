// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../data/device/quick_record_queue.dart';
import '../../data/providers.dart';
import '../../data/repositories/episodes_repository.dart';
import '../../data/repositories/local_values.dart';
import '../../data/repositories/record_repository.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../episode/episode_actions.dart';

/// Докога „Отмени“ стои на widget-а. Същото е и в кода на телефона.
const quickUndoWindow = Duration(minutes: 5);

/// Докога ново докосване показва текущия пристъп, вместо да се пази като
/// може би нов. Същото е и в кода на телефона.
const quickSameEpisode = Duration(hours: 1);

/// Докосване толкова преди пристъп, започнат в приложението, е същият пристъп.
const _sameStart = Duration(minutes: 5);

/// Разлика в часовника, която не е повод за въпрос.
const _clockDrift = Duration(minutes: 1);

/// Същото спрямо времето от включването: двата часовника се разминават по
/// малко и сами, а мрежата сверява часа с няколко секунди.
const _clockChanged = Duration(minutes: 2);

/// Какво не може да се реши без родителя.
enum QuickQuestionKind {
  /// Детето вече не е в дневника.
  unknownChild,

  /// Докоснато е, преди да е избрано дете за бутона.
  unassigned,

  /// Файлът е развален: знае се часът, но не и детето.
  damaged,

  /// Не се знае и часът.
  unreadable,

  /// Часовникът е бил сменян: часът е в бъдещето или не излиза с времето
  /// от включването на телефона.
  wrongTime,

  /// Отменен бърз запис: дали да се върне.
  cancelled,

  /// Стар пристъп още е отворен: нов ли е този.
  stillRunning,

  /// Близо до друг пристъп: същият ли е.
  sameEpisode,
}

class QuickQuestion {
  const QuickQuestion(
    this.kind,
    this.action, {
    this.childId,
    this.episode,
    this.corrected,
  });

  final QuickQuestionKind kind;
  final QuickAction action;
  final String? childId;

  /// Пристъпът, с който се сравнява.
  final Episode? episode;

  /// Верният час на докосване със сгрешен часовник, ако се знае.
  final Moment? corrected;
}

/// Какво е станало с опашката при едно прехвърляне. `failed` не са влезли в
/// базата заради грешка и чакат следващия опит.
typedef QuickTransferResult = ({
  List<QuickQuestion> questions,
  List<QuickAction> failed,
});

/// Кой бутон на кое дете е.
typedef QuickLabels = ({Map<String, int> numbers, String? buttonChild});

/// Прехвърля опашката в базата и описва състоянието за widget-а.
class QuickRecordTransfer {
  const QuickRecordTransfer(this.ref, this.queue);

  final Ref ref;
  final QuickRecordQueue queue;

  // В базата са, защото номерата издават кога е бил пристъпът.
  static const _recent = 'quickRecord.recent';
  static const _cancelled = 'quickRecord.cancelled';
  static const _future = 'quickRecord.future';
  static const _accepted = 'quickRecord.accepted';
  static const _restoring = 'quickRecord.restoring';
  static const _nextNumber = 'quickRecord.nextNumber';

  /// Завършва с `id` на детето, за да изчезне с него.
  static String _number(String childId) => 'quickRecord.number.$childId';

  static const showNamesKey = 'quickRecord.showNames';

  /// Празно значи, че избраното дете е изтрито и трябва нов избор.
  static const buttonChildKey = 'quickRecord.buttonChild';

  EpisodesRepository get _episodes => ref.read(episodesRepositoryProvider);
  EpisodeActions get _actions => ref.read(episodeActionsProvider);
  LocalValuesStore get _local => ref.read(localValuesProvider);
  DateTime get _now => ref.read(clockProvider)().toUtc();

  /// Редът пази от загуба при спиране: базата, после състоянието, накрая
  /// файлът. Повторението е безопасно, защото номерът вече е в базата.
  /// [uptime] е часовникът от включването на телефона в този момент.
  Future<QuickTransferResult> run([QuickUptime? uptime]) async {
    queue.removeOldTemporary(_now);
    final questions = <QuickQuestion>[];
    final failed = <QuickAction>[];
    final done = <QuickAction>[];
    for (final action in queue.read(ref.read(dayZoneProvider).offsetAt)) {
      try {
        final question = await ref
            .read(databaseProvider)
            .transaction(
              () => action.cancelled ? _undo(action) : _save(action, uptime),
            );
        question == null ? done.add(action) : questions.add(question);
      } on Object {
        // Остава в опашката за следващия път; другите продължават.
        failed.add(action);
      }
    }
    queue.writeState(await state());
    done.forEach(queue.remove);
    await _keepWaiting();
    return (questions: questions, failed: failed);
  }

  // ------------------------------------------------ отговори на родителя

  /// Избрано е дете за докосване, което не е намерило своето.
  void assign(QuickAction action, String childId) =>
      queue.rewrite(action.id, childId: childId, at: action.at!);

  void discard(QuickAction action) => queue.remove(action);

  /// Часът от бъдещето да остане.
  Future<void> acceptTime(QuickAction action) => _addTo(_accepted, action.id);

  /// Верният час на мястото на този от сгрешения часовник.
  Future<void> setTime(QuickAction action, Moment at) async {
    queue.rewrite(action.id, childId: action.childId!, at: at);
    await _addTo(_accepted, action.id);
  }

  /// Същият пристъп: ако докосването е по-рано, началото е неговото.
  Future<void> same(QuickQuestion question) async {
    final at = question.action.at!;
    final episode = question.episode!;
    if (at.utc.isBefore(episode.startedAt)) {
      await _actions.setStart(episode.id, at);
    }
    queue.remove(question.action);
    await _removeFrom(_restoring, question.action.id);
  }

  /// Отделен пристъп. Отвореният преди него е свършил, без да се знае кога;
  /// ако след докосването вече е имало друг, свършил е и този.
  Future<void> separate(QuickQuestion question) =>
      ref.read(databaseProvider).transaction(() async {
        final at = question.action.at!;
        final childId = question.childId!;
        final other = await _episodes.byId(question.episode!.id);
        if (other != null && other.isOpen && !other.startedAt.isAfter(at.utc)) {
          await _actions.endUnknown(other.id);
        }
        final later = (await _episodes.forChild(childId))
            .any((e) => e.startedAt.isAfter(at.utc));
        await _start(question.action.id, childId, at, ended: later);
      });

  /// Върнатото минава отново през въпросите: междувременно може да е започнат
  /// друг пристъп. Номерът излиза от отменените последен: без него останалата
  /// отмяна би значела, че пристъпът е изтрит нарочно.
  Future<void> restore(QuickQuestion question) async {
    final id = question.action.id;
    final row = await _row(id);
    await _addTo(_restoring, id);
    if (row != null) {
      // Часът вече е приет веднъж и може да е поправян в приложението.
      await _addTo(_accepted, id);
      queue.rewrite(id, childId: row.childId, at: row.start);
    }
    queue.uncancel(id);
    await _removeFrom(_cancelled, id);
  }

  // ------------------------------------------------------- прехвърляне

  /// `null`, ако е прехвърлено.
  Future<QuickQuestion?> _save(QuickAction action, QuickUptime? uptime) async {
    final restoring = (await _ids(_restoring)).contains(action.id);
    final row = await _row(action.id);
    // И изтритият по-късно пристъп вече е прехвърлен.
    if (row != null && !(restoring && row.deletedAt != null)) return null;
    final at = action.at;
    final childId = action.childId;
    if (at == null) return QuickQuestion(QuickQuestionKind.unreadable, action);
    if (childId == null) {
      return QuickQuestion(
        action.unassigned
            ? QuickQuestionKind.unassigned
            : QuickQuestionKind.damaged,
        action,
      );
    }
    if (!(await _children()).any((c) => c.id == childId)) {
      return QuickQuestion(QuickQuestionKind.unknownChild, action);
    }
    QuickQuestion ask(QuickQuestionKind kind, [Episode? episode]) =>
        QuickQuestion(kind, action, childId: childId, episode: episode);
    final corrected = _corrected(action, uptime);
    if (await _isWrong(action.id, at, corrected)) {
      return QuickQuestion(
        QuickQuestionKind.wrongTime,
        action,
        childId: childId,
        corrected: corrected,
      );
    }

    final episodes = await _episodes.forChild(childId);
    final open = episodes.where((e) => e.isOpen).firstOrNull;
    if (open != null) {
      final since = at.utc.difference(open.startedAt);
      // Върнатото не се слива само с пристъп, започнат междувременно.
      if (restoring && since < quickSameEpisode) {
        return ask(QuickQuestionKind.sameEpisode, open);
      }
      if (!since.isNegative) {
        return since < quickSameEpisode
            ? null
            : ask(QuickQuestionKind.stillRunning, open);
      }
      if (-since > _sameStart) return ask(QuickQuestionKind.sameEpisode, open);
      await _actions.setStart(open.id, at);
      return null;
    }
    final near = episodes
        .where(
          (e) =>
              e.startedAt.isBefore(at.utc.add(quickSameEpisode)) &&
              e.endedAt!.isAfter(at.utc),
        )
        .firstOrNull;
    if (near != null) return ask(QuickQuestionKind.sameEpisode, near);
    await _start(action.id, childId, at);
    return null;
  }

  /// Веднъж разпознат като сгрешен, часът не става верен от само себе си,
  /// нито след рестарт, когато вече няма с какво да се сравни.
  Future<bool> _isWrong(String id, Moment at, Moment? corrected) async {
    if ((await _ids(_accepted)).contains(id)) return false;
    if ((await _ids(_future)).contains(id)) return true;
    final wrong =
        at.utc.isAfter(_now.add(_clockDrift)) ||
        (corrected != null &&
            at.utc.difference(corrected.utc).abs() > _clockChanged);
    if (!wrong) return false;
    await _addTo(_future, id);
    return true;
  }

  /// Допълнен в приложението пристъп вече не е случайно докосване, а
  /// премахнатият тук чака въпроса дали да се върне.
  Future<QuickQuestion?> _undo(QuickAction action) async {
    final id = action.id;
    final row = await _row(id);
    QuickQuestion ask(String? childId) =>
        QuickQuestion(QuickQuestionKind.cancelled, action, childId: childId);
    if (row == null) return action.started ? ask(action.childId) : null;
    if (row.deletedAt == null) {
      if (!await _untouched(row)) return null;
      await _episodes.remove(id);
      await _addTo(_cancelled, id);
    } else if (![
      ...await _ids(_cancelled),
      ...await _ids(_restoring),
    ].contains(id)) {
      // Изтрит или преместен в приложението.
      return null;
    }
    return ask(row.childId);
  }

  Future<Episode?> _row(String id) {
    final database = ref.read(databaseProvider);
    return (database.select(
      database.episodes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Същото начало на пристъп, но с номера на докосването.
  Future<void> _start(
    String id,
    String childId,
    Moment at, {
    bool ended = false,
  }) async {
    if (await _row(id) != null) {
      // Върнат след отмяна: същият запис, а не нов.
      await _episodes.restore(id);
      if (ended) await _actions.endUnknown(id);
      return _removeFrom(_restoring, id);
    }
    final stamp = ref.read(recordStampProvider);
    final database = ref.read(databaseProvider);
    final actions = EpisodeActions(
      database: database,
      episodes: EpisodesRepository(
        database,
        RecordStamp(
          deviceId: stamp.deviceId,
          author: stamp.author,
          earlierAuthors: stamp.earlierAuthors,
          clock: stamp.clock,
          newId: () => id,
        ),
      ),
      now: _actions.now,
    );
    await actions.start(
      childId,
      at,
      endPrecision: ended ? EndPrecision.unknown : EndPrecision.exact,
    );
    await _addTo(_recent, id, limit: 20);
    await _removeFrom(_restoring, id);
  }

  Moment? _corrected(QuickAction action, QuickUptime? now) {
    final then = action.uptime;
    if (then == null || now == null || then.boot != now.boot) return null;
    final ago = Duration(milliseconds: now.up - then.up);
    if (ago.isNegative) return null;
    return ref.read(dayZoneProvider).momentAt(_now.subtract(ago));
  }

  Future<bool> _untouched(Episode episode) async {
    if (!episode.isOpen || episode.revision > 1) return false;
    final id = episode.id;
    final details = [
      ...await _episodes.events.live((t) => t.episodeId.equals(id)).get(),
      ...await _episodes.parts.live((t) => t.episodeId.equals(id)).get(),
      ...await _episodes.aid.live((t) => t.episodeId.equals(id)).get(),
    ];
    return details.isEmpty;
  }

  // ------------------------------------------------------------- списъци

  Future<List<String>> _ids(String key) async => [
    ...?(await _local.get<List<Object?>>(key))?.cast<String>(),
  ];

  /// Без [limit] нищо не отпада: иначе въпрос без отговор би се загубил.
  Future<void> _addTo(String key, String id, {int? limit}) async {
    final ids = await _ids(key);
    if (ids.contains(id)) return;
    await _local.set(key, [id, ...ids].take(limit ?? ids.length + 1).toList());
  }

  Future<void> _keep(String key, bool Function(String id) test) async {
    final ids = await _ids(key);
    final kept = ids.where(test).toList();
    if (kept.length == ids.length) return;
    await _local.set(key, kept.isEmpty ? null : kept);
  }

  /// Решените не остават: докосване без файл вече няма какво да чака.
  Future<void> _keepWaiting() async {
    final waiting = queue.ids();
    for (final key in const [_cancelled, _future, _accepted, _restoring]) {
      await _keep(key, waiting.contains);
    }
  }

  Future<void> _removeFrom(String key, String id) async {
    final ids = await _ids(key)
      ..remove(id);
    await _local.set(key, ids.isEmpty ? null : ids);
  }

  // --------------------------------------------------------------- деца

  /// Собствените деца, по реда на добавяне. Внесените пациенти са само за
  /// четене и нямат бърз запис.
  Future<List<Child>> _children() => ref
      .read(childrenRepositoryProvider)
      .live(
        (t) => t.origin.equalsValue(ChildOrigin.own),
        order: [
          (t) => OrderingTerm(expression: t.createdAt),
          (t) => OrderingTerm(expression: t.id),
        ],
      )
      .get();

  /// „Дете 2“ остава „Дете 2“ и след изтриване на първото: иначе бутонът,
  /// запомнен по номер, би сменил детето си.
  Future<Map<String, int>> _numbers(List<Child> children) async {
    final numbers = <String, int>{};
    for (final child in children) {
      var number = await _local.get<int>(_number(child.id));
      if (number == null) {
        number = await _local.get<int>(_nextNumber) ?? 1;
        await _local.set(_nextNumber, number + 1);
        await _local.set(_number(child.id), number);
      }
      numbers[child.id] = number;
    }
    return numbers;
  }

  /// За кое дете е бутонът. Избира се отделно от детето на екраните, защото
  /// него го сменят и напомнянията. `null`, ако родителят трябва да избере.
  Future<String?> _buttonChild(List<Child> children) async {
    final store = ref.read(settingsStoreProvider);
    final saved = store.get<String>(buttonChildKey);
    if (children.any((c) => c.id == saved)) return saved;
    if (children.isEmpty || (saved != null && children.length > 1)) return null;
    final active = ref.read(settingsProvider).activeChildId;
    final chosen =
        children.where((c) => c.id == active).firstOrNull ?? children.first;
    await store.set(buttonChildKey, chosen.id);
    return chosen.id;
  }

  Future<QuickLabels> labels() async {
    final children = await _children();
    return (
      numbers: await _numbers(children),
      buttonChild: await _buttonChild(children),
    );
  }

  /// Детето е изтрито завинаги: чакащите му докосвания си отиват с него.
  Future<void> forget(String childId) async {
    queue.forgetChild(childId);
    await _keepWaiting();
    // Отмяната е без името на детето: за нея се пита базата.
    for (final key in const [_recent, _cancelled]) {
      final known = {
        for (final id in await _ids(key))
          if (await _row(id) != null) id,
      };
      await _keep(key, known.contains);
    }
    final store = ref.read(settingsStoreProvider);
    if (store.get<String>(buttonChildKey) == childId) {
      await store.set(buttonChildKey, '');
    }
  }

  /// Без вид, брой записи и диагноза; името е само с разрешение и само когато
  /// има между кои деца да се избира.
  Future<Map<String, Object?>> state() async {
    final settings = ref.read(settingsProvider);
    final children = await _children();
    final showNames =
        children.length > 1 &&
        (ref.read(settingsStoreProvider).get<bool>(showNamesKey) ?? false);
    final numbers = await _numbers(children);
    final recent = await _ids(_recent);
    final open = <String, Object?>{};
    for (final child in children) {
      final episode = await _actions.openEpisode(child.id);
      if (episode == null) continue;
      final undo = recent.contains(episode.id) && await _untouched(episode);
      open[child.id] = {
        'id': episode.id,
        'at': episode.startedAt.millisecondsSinceEpoch,
        'offset': episode.startedAtOffset,
        if (undo)
          'undoUntil': episode.startedAt
              .add(quickUndoWindow)
              .millisecondsSinceEpoch,
      };
    }
    return {
      'version': 1,
      // Без избор widget-ът сам следва телефона.
      if (settings.languageChosen) 'language': settings.language.code,
      'theme': settings.theme.name,
      'buttonChild': ?await _buttonChild(children),
      'children': [
        for (final child in children)
          {
            'id': child.id,
            'number': numbers[child.id],
            'color': AppColors
                .avatars[child.avatarColor % AppColors.avatars.length]
                .toARGB32(),
            if (showNames) 'name': child.name,
          },
      ],
      'open': open,
    };
  }
}
