// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../widgets/widgets.dart';
import '../details/detail.dart';
import 'autosave_field.dart';
import 'episode_actions.dart';
import 'episode_records.dart';
import 'episode_text.dart';
import 'save_queue.dart';

/// Признаците по желание, които в текущ пристъп започват и минават с час.
const episodeSignDetails = {
  Detail.colourChange: EpisodeEventType.colourChange,
  Detail.breathingPause: EpisodeEventType.breathingPause,
  Detail.stridor: EpisodeEventType.stridor,
  Detail.swallowing: EpisodeEventType.swallowing,
};

/// Записаният отговор за поле по желание; `null`, когато няма.
Object? extraValueOf(Episode episode, Detail detail) => switch (detail) {
  Detail.responds => episode.responds,
  Detail.colourChange => episode.colourChange,
  Detail.breathingPause => episode.breathingPause,
  Detail.stridor => episode.stridor,
  Detail.swallowing => episode.swallowing,
  Detail.ownType => episode.ownType,
  Detail.series => episode.approximateCount,
  Detail.continuation => episode.continuesEpisodeId,
  Detail.place => episode.place,
  Detail.doctorConfirmed => episode.doctorConfirmed,
  Detail.backToUsual => episode.backToUsual,
  _ => null,
};

/// Предлага се само включеното за детето, а записаното се вижда винаги.
bool offersExtra(Child? child, Episode episode, Detail detail) =>
    (child?.shows(detail) ?? false) || extraValueOf(episode, detail) != null;

/// Полетата по желание към пристъп. Без включени и без отговори не заема
/// място, за да не става екранът по-дълъг за останалите.
class EpisodeExtras extends ConsumerStatefulWidget {
  const EpisodeExtras({
    super.key,
    required this.record,
    required this.child,
    this.onlyUnanswered = false,
  });

  final EpisodeRecord record;
  final Child? child;

  /// В кратките въпроси: отговореното по време на пристъпа не се пита пак.
  final bool onlyUnanswered;

  @override
  ConsumerState<EpisodeExtras> createState() => _EpisodeExtrasState();
}

class _EpisodeExtrasState extends ConsumerState<EpisodeExtras> with SaveQueue {
  Episode get _episode => widget.record.episode;

  /// Отговореното тук остава на екрана: иначе изчезва под пръста.
  final _touched = <Detail>{};

  bool _shows(Detail detail) {
    final answered = extraValueOf(_episode, detail) != null;
    if (widget.onlyUnanswered && answered && !_touched.contains(detail)) {
      return false;
    }
    if (!offersExtra(widget.child, _episode, detail)) return false;
    return switch (detail) {
      // По време на пристъпа тези са на неговия екран, с часа си.
      Detail.responds ||
      Detail.colourChange ||
      Detail.breathingPause ||
      Detail.stridor ||
      Detail.swallowing => !_episode.isOpen,
      // Пита се след тежък пристъп, когато вече е свършил.
      Detail.backToUsual =>
        answered || (!_episode.isOpen && _episode.severity == Severity.severe),
      Detail.series ||
      Detail.continuation ||
      Detail.place ||
      Detail.doctorConfirmed => true,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // Мнението на лекаря е веднага след това на родителя.
      for (final detail in {Detail.doctorConfirmed, ...Detail.values})
        if (detail.group == DetailGroup.episode && _shows(detail))
          ..._field(detail),
    ],
  );

  List<Widget> _field(Detail detail) {
    final l10n = context.l10n;
    return switch (detail) {
      Detail.responds => _answer(
        detail,
        _episode.responds,
        (value) => EpisodesCompanion(responds: Value(value)),
      ),
      Detail.colourChange => _answer(
        detail,
        _episode.colourChange,
        (value) => EpisodesCompanion(colourChange: Value(value)),
      ),
      Detail.breathingPause => _answer(
        detail,
        _episode.breathingPause,
        (value) => EpisodesCompanion(breathingPause: Value(value)),
      ),
      Detail.stridor => _answer(
        detail,
        _episode.stridor,
        (value) => EpisodesCompanion(stridor: Value(value)),
      ),
      Detail.swallowing => _answer(
        detail,
        _episode.swallowing,
        (value) => EpisodesCompanion(swallowing: Value(value)),
      ),
      Detail.doctorConfirmed => _answer(
        detail,
        _episode.doctorConfirmed,
        (value) => EpisodesCompanion(doctorConfirmed: Value(value)),
        hint: l10n.episodeDoctorConfirmedHint,
      ),
      Detail.backToUsual => _answer(
        detail,
        _episode.backToUsual,
        (value) => EpisodesCompanion(backToUsual: Value(value)),
      ),
      Detail.place => _segments(
        detail,
        Place.values,
        l10n.place,
        _episode.place,
        (value) => EpisodesCompanion(place: Value(value)),
      ),
      Detail.series => [
        SectionTitle(l10n.detail(detail), hint: l10n.episodeSeriesHint),
        SeriesCount(episode: _episode),
      ],
      Detail.continuation => [
        SectionTitle(l10n.detail(detail), hint: l10n.episodeContinuesHint),
        _Continuation(episode: _episode),
      ],
      _ => const [],
    };
  }

  List<Widget> _answer(
    Detail detail,
    Answer? selected,
    EpisodesCompanion Function(Answer?) change, {
    String? hint,
  }) => _segments(
    detail,
    Answer.values,
    context.l10n.answer,
    selected,
    change,
    hint: hint,
  );

  List<Widget> _segments<T extends Object>(
    Detail detail,
    List<T> values,
    String Function(T) labelOf,
    T? selected,
    EpisodesCompanion Function(T?) change, {
    String? hint,
  }) {
    final title = context.l10n.detail(detail);
    return [
      SectionTitle(title, hint: hint),
      SegmentedChoice<T>(
        label: title,
        values: values,
        labelOf: labelOf,
        selected: selected,
        onChanged: (value) {
          _touched.add(detail);
          final episodes = ref.read(episodesRepositoryProvider);
          final id = _episode.id;
          save(() => episodes.patch(id, change(toggled(selected, value))));
        },
      ),
    ];
  }
}

/// Приблизителен брой в серия. Записът е един; броят не се умножава.
class SeriesCount extends ConsumerStatefulWidget {
  const SeriesCount({super.key, required this.episode, this.titled = false});

  final Episode episode;

  /// Със заглавие в картата, когато няма такова над нея.
  final bool titled;

  @override
  ConsumerState<SeriesCount> createState() => _SeriesCountState();
}

class _SeriesCountState extends ConsumerState<SeriesCount> with SaveQueue {
  /// Един пристъп не е серия.
  static const _least = 2, _most = 999;

  void _set(int? Function(int? saved) next) {
    final episodes = ref.read(episodesRepositoryProvider);
    final id = widget.episode.id;
    save(() async {
      final saved = await episodes.byId(id);
      if (saved == null) return;
      await episodes.patch(
        id,
        EpisodesCompanion(
          approximateCount: Value(next(saved.approximateCount)),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = widget.episode.approximateCount;
    void move(int by) => _set(
      (saved) => saved == null ? _least : (saved + by).clamp(_least, _most),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (widget.titled)
            SizedBox(
              width: double.infinity,
              child: CardTitle(l10n.detail(Detail.series)),
            ),
          NumberStepper(
            label: l10n.episodeSeriesCount,
            valueText: count?.toString(),
            onDecrease: count != null && count <= _least
                ? null
                : () => move(-1),
            onIncrease: count != null && count >= _most ? null : () => move(1),
          ),
          if (count != null)
            TextButton(
              onPressed: () => _set((_) => null),
              child: Text(l10n.dailyClear(l10n.episodeSeriesCount)),
            ),
        ],
      ),
    );
  }
}

/// Един пристъп ли е с някой, свършил наскоро преди него. Решава родителят.
class _Continuation extends ConsumerStatefulWidget {
  const _Continuation({required this.episode});

  final Episode episode;

  @override
  ConsumerState<_Continuation> createState() => _ContinuationState();
}

class _ContinuationState extends ConsumerState<_Continuation> with SaveQueue {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final episode = widget.episode;
    final all =
        ref.watch(episodesProvider(episode.childId)).value ?? const <Episode>[];
    final linked = episode.continuesEpisodeId;
    final near = all.where((e) => mayContinue(episode, e, all)).toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    // Свързаният остава в списъка и след поправка на часовете.
    final options = [
      for (final (index, candidate) in near.indexed)
        if (index < 3 || candidate.id == linked) candidate,
      for (final other in all)
        if (other.id == linked && !near.contains(other)) other,
    ];
    if (options.isEmpty) return Hint(l10n.episodeContinuesNone);
    return ChipWrap(
      children: [
        for (final option in options)
          ChoicePill(
            label: l10n.episodeContinuesSame(
              l10n.episodeKind(option),
              context.rangeText(option, episode.start.day),
            ),
            selected: option.id == linked,
            onTap: () {
              final episodes = ref.read(episodesRepositoryProvider);
              save(
                () => episodes.patch(
                  episode.id,
                  EpisodesCompanion(
                    continuesEpisodeId: Value(toggled(linked, option.id)),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Как родителят нарича „Друго“. По-рано писаните имена са с едно докосване.
class OwnTypeField extends ConsumerStatefulWidget {
  const OwnTypeField({super.key, required this.episode});

  final Episode episode;

  @override
  ConsumerState<OwnTypeField> createState() => _OwnTypeFieldState();
}

class _OwnTypeFieldState extends ConsumerState<OwnTypeField> {
  final _field = GlobalKey<AutosaveFieldState>();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final episode = widget.episode;
    final episodes = ref.read(episodesRepositoryProvider);
    final used = {
      for (final other
          in ref.watch(episodesProvider(episode.childId)).value ??
              const <Episode>[])
        if (other.id != episode.id)
          if (other.ownType?.trim() case final name? when name.isNotEmpty) name,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        AutosaveField(
          key: _field,
          label: l10n.episodeOwnTypeLabel,
          hint: l10n.episodeOwnTypeHint,
          shortLength: 40,
          initial: episode.ownType,
          onSave: (name) => episodes.patch(
            episode.id,
            EpisodesCompanion(ownType: Value(name)),
          ),
        ),
        if (used.isNotEmpty)
          ChipWrap(
            children: [
              for (final name in used.take(6))
                ChoicePill(
                  label: name,
                  selected: name == episode.ownType,
                  // През полето: недописаното в него иначе би се записало
                  // върху избора.
                  onTap: () {
                    final field = _field.currentState;
                    field?.replace(toggled(field.text, name));
                  },
                ),
            ],
          ),
      ],
    );
  }
}

/// „Реагира ли детето“ по време на пристъпа: всяка промяна е с час в хода.
class RespondsChoice extends ConsumerStatefulWidget {
  const RespondsChoice({super.key, required this.episode});

  final Episode episode;

  @override
  ConsumerState<RespondsChoice> createState() => _RespondsChoiceState();
}

class _RespondsChoiceState extends ConsumerState<RespondsChoice>
    with SaveQueue {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = l10n.detail(Detail.responds);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(title),
          SegmentedChoice<Answer>(
            label: title,
            values: Answer.values,
            labelOf: l10n.answer,
            selected: widget.episode.responds,
            onChanged: (value) {
              final actions = ref.read(episodeActionsProvider);
              save(() => actions.setResponds(widget.episode.id, value));
            },
          ),
        ],
      ),
    );
  }
}
