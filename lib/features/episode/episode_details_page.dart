// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../app/theme/app_colors.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/episode_end.dart';
import '../../widgets/widgets.dart';
import '../daily/factor_picker.dart';
import '../details/detail.dart';
import '../details/history_link.dart';
import '../today/today_routes.dart';
import 'aid_card.dart';
import 'aid_panel.dart';
import 'autosave_field.dart';
import 'course_card.dart';
import 'episode_actions.dart';
import 'episode_extras.dart';
import 'episode_fields.dart';
import 'episode_records.dart';
import 'episode_routes.dart';
import 'episode_text.dart';
import 'episode_video.dart';
import 'inline_undo.dart';
import 'move_button.dart';
import 'reopen_episode.dart';
import 'save_queue.dart';
import 'save_severity.dart';
import 'tap_guard.dart';
import 'times_editor.dart';

/// Въпросите след пристъпа и поправката на вече записан. Всеки отговор се
/// пази веднага и може да се изчисти.
class EpisodeDetailsPage extends ConsumerStatefulWidget {
  const EpisodeDetailsPage({
    super.key,
    required this.episodeId,
    this.isNew = false,
  });

  final String episodeId;

  /// Току-що записан: първо само въпросите, които още нямат отговор.
  final bool isNew;

  @override
  ConsumerState<EpisodeDetailsPage> createState() => _EpisodeDetailsPageState();
}

class _EpisodeDetailsPageState extends ConsumerState<EpisodeDetailsPage>
    with SaveQueue {
  late bool _showAll = !widget.isNew;
  bool _givingAid = false;
  String? _editingAid;
  bool _leaving = false;
  EpisodeRecord? _shown;

  final _noteKey = GlobalKey<AutosaveFieldState>();

  @override
  final SaveLog saveLog = SaveLog();

  /// Отворен е от екрана на текущ пристъп: там вече няма за какво да се
  /// връщаме, ако пристъпът е затворен тук.
  bool? _wasOpen;

  @override
  Widget build(BuildContext context) =>
      SaveScope(log: saveLog, child: _page(context));

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(episodeRecordProvider(widget.episodeId));
    final record = _leaving ? _shown : value.value;
    if (record == null) {
      return AppPage(
        title: l10n.episodeDetailsTitle,
        children: [
          AsyncContent(
            value: value,
            builder: (_) => EpisodeGone(onLeave: _leave),
          ),
        ],
      );
    }
    _shown = record;
    final episode = record.episode;
    _wasOpen ??= episode.isOpen;
    final child = ref
        .watch(childrenProvider)
        .value
        ?.where((c) => c.id == episode.childId)
        .firstOrNull;
    return AppPage(
      title: _showAll
          ? '${l10n.episodeKind(episode)}, '
                '${context.formats.shortDate(episode.start.day)}'
          : l10n.episodeQuestionsTitle,
      actions: const [EmergencyButton()],
      children: [
        _Summary(record: record, isNew: !_showAll),
        InlineUndo(episode.id, UndoPlace.top),
        if (!_showAll) ...[
          SecondaryButton(
            label: l10n.episodeShowAll,
            onPressed: () => setState(() => _showAll = true),
          ),
          SecondaryButton(
            label: l10n.episodeReopen,
            onPressed: () => _reopen(episode),
          ),
        ],
        if (_showAll && episode.isOpen) TimesEditor(episode),
        // Два вида в хода: подсказката за „Смесен“ не чака разгънатия екран.
        if (_showAll || !record.isTypeChosen || _seenTypes(record).length > 1)
          ..._type(record),
        if (episode.type == EpisodeType.other &&
            offersExtra(child, episode, Detail.ownType))
          OwnTypeField(episode: episode),
        if (_showAll || record.parts.isEmpty) ...[
          SectionTitle(l10n.episodeWhere),
          BodyPartsPicker(
            selected: record.parts,
            onChanged: (parts) {
              final actions = ref.read(episodeActionsProvider);
              save(
                () => actions.changeParts(
                  episode.id,
                  record.parts,
                  parts,
                  // Докато тече, и промяната оттук е част от хода.
                  log: episode.isOpen,
                ),
              );
            },
          ),
        ],
        // При движение на очите: само в „Всичко за пристъпа“ или ако я има.
        if (_showAll || offersSeverity(episode.type, episode.severity)) ...[
          SectionTitle(
            episode.isOpen ? l10n.episodeSeverityNow : l10n.episodeSeverity,
          ),
          SeverityTiles(
            selected: episode.isOpen ? record.severityNow : episode.severity,
            // Докато тече, и изборът оттук е част от хода.
            onSelected: (value) => saveSeverity(this, ref, episode.id, value),
          ),
        ],
        InlineUndo(episode.id, UndoPlace.severity),
        SectionTitle(l10n.episodeBefore, hint: l10n.episodeBeforeHint),
        FactorPicker(
          childId: episode.childId,
          day: episode.start.day,
          extra: [
            for (final value in BeforeAnswer.values)
              ChoicePill(
                label: l10n.beforeAnswer(value),
                selected: episode.beforeAnswer == value,
                onTap: () => _patch(
                  EpisodesCompanion(
                    beforeAnswer: Value(toggled(episode.beforeAnswer, value)),
                  ),
                ),
              ),
          ],
        ),
        ?_beforeNote(episode),
        SectionTitle(l10n.episodeAidTitlePast),
        for (final given in record.aid)
          TapGuard(
            key: ValueKey(given.id),
            enabled: given.id == _editingAid,
            child: AidCard(
              record: record,
              given: given,
              live: false,
              startEditing: given.id == _editingAid,
            ),
          ),
        InlineUndo(episode.id, UndoPlace.aid),
        if (_givingAid)
          TapGuard(
            child: AidPanel(
              record: record,
              live: false,
              onDone: (id) => setState(() {
                _givingAid = false;
                _editingAid = id;
              }),
            ),
          )
        else
          SecondaryButton(
            label: l10n.episodeGave,
            icon: Icons.medication_outlined,
            onPressed: () => setState(() => _givingAid = true),
          ),
        if (record.aid.isNotEmpty)
          ..._choice(
            l10n.episodeAidEffect,
            AidEffect.values,
            l10n.aidEffect,
            episode.aidEffect,
            (value) => EpisodesCompanion(aidEffect: Value(value)),
          ),
        if (!episode.isOpen)
          ..._choice(
            l10n.episodeHowEnded,
            EpisodeEnding.values,
            l10n.episodeEnding,
            episode.ending,
            (value) => EpisodesCompanion(ending: Value(value)),
          ),
        ..._choice(
          l10n.episodeSeizureOpinion,
          Answer.values,
          l10n.answer,
          episode.seizureOpinion,
          (value) => EpisodesCompanion(seizureOpinion: Value(value)),
        ),
        EpisodeExtras(record: record, child: child, onlyUnanswered: !_showAll),
        if (_showAll) ...[
          // Докато тече, тези са в екрана на пристъпа, с часа си.
          if (!episode.isOpen) ...[
            ..._choice(
              l10n.episodePain,
              const [false, true],
              _yesNo,
              episode.pain,
              (value) => EpisodesCompanion(pain: Value(value)),
            ),
            ..._choice(
              l10n.episodeBreathing,
              const [false, true],
              _yesNo,
              episode.breathing,
              (value) => EpisodesCompanion(breathing: Value(value)),
            ),
          ],
          if (!episode.isOpen) TimesEditor(episode),
          ?_afterEnd(record),
          SectionTitle(l10n.episodeCourse),
          CourseCard(record),
        ],
        ?ref.watch(episodeVideoProvider)?.list(context, episode),
        SectionTitle(l10n.episodeNote),
        _note(episode),
        PrimaryButton(label: l10n.commonDone, onPressed: _finish),
        MoveEpisodeButton(
          record,
          // И недописаната бележка тръгва с пристъпа.
          beforeMove: () {
            _noteKey.currentState?.flush();
            return saveLog.settle();
          },
          onLeaving: _setLeaving,
        ),
        if (_showAll)
          HistoryLink.record(
            childId: episode.childId,
            table: 'episodes',
            recordId: episode.id,
          ),
        SecondaryButton(
          label: l10n.episodeDelete,
          danger: true,
          onPressed: _leaving ? null : _delete,
        ),
      ],
    );
  }

  Set<EpisodeType> _seenTypes(EpisodeRecord record) => {
    for (final event in record.events)
      if (event.type == EpisodeEventType.typeChanged)
        ?EpisodeType.values.asNameMap()[event.value],
  };

  List<Widget> _type(EpisodeRecord record) {
    final l10n = context.l10n;
    final episode = record.episode;
    final seen = _seenTypes(record);
    return [
      SectionTitle(
        l10n.episodeTypeTitle,
        // Видът е един за целия пристъп: при два вида решава родителят.
        hint: seen.length < 2
            ? null
            : l10n.episodeTypesSeen(
                seen.map((t) => l10n.episodeType(t).toLowerCase()).join(', '),
              ),
      ),
      EpisodeTypeTiles(
        selected: record.isTypeChosen || _showAll ? episode.type : null,
        onSelected: (type) {
          if (!episode.isOpen) {
            _patch(EpisodesCompanion(type: Value(type)));
            return;
          }
          final actions = ref.read(episodeActionsProvider);
          save(() => actions.chooseType(episode.id, type));
        },
      ),
    ];
  }

  List<Widget> _choice<T>(
    String title,
    List<T> values,
    String Function(T) labelOf,
    T? selected,
    EpisodesCompanion Function(T?) change,
  ) => [
    SectionTitle(title),
    if (values.length > 3)
      ChipWrap(
        children: [
          for (final value in values)
            ChoicePill(
              label: labelOf(value),
              selected: value == selected,
              onTap: () => _patch(change(toggled(selected, value))),
            ),
        ],
      )
    else
      SegmentedChoice<T>(
        label: title,
        values: values,
        labelOf: labelOf,
        selected: selected,
        onChanged: (value) => _patch(change(toggled(selected, value))),
      ),
  ];

  String _yesNo(bool value) =>
      value ? context.l10n.commonYes : context.l10n.commonNo;

  Widget _note(Episode episode) {
    final episodes = ref.read(episodesRepositoryProvider);
    return AutosaveField(
      key: _noteKey,
      label: context.l10n.episodeNote,
      hint: context.l10n.episodeNoteHint,
      initial: episode.note,
      onSave: (text) =>
          episodes.patch(episode.id, EpisodesCompanion(note: Value(text))),
    );
  }

  Future<void> _patch(EpisodesCompanion values) {
    final episodes = ref.read(episodesRepositoryProvider);
    return save(() => episodes.patch(widget.episodeId, values));
  }

  Future<void> _reopen(Episode episode) async {
    final router = GoRouter.of(context);
    if (await reopenEpisode(context, ref, episode, save) && mounted) {
      router.pushReplacement(EpisodeRoutes.liveOf(episode.id));
    }
  }

  /// Записано с час след края: краят или редът е сбъркан, решава родителят.
  Widget? _afterEnd(EpisodeRecord record) {
    final episode = record.episode;
    final end = episode.endedAt;
    if (end == null || episode.isEndUnknown) return null;
    final late = [
      for (final event in record.events)
        if (event.happenedAt.isAfter(end)) context.l10n.episodeEvent(event),
      for (final given in record.aid)
        if (given.givenAt.isAfter(end))
          context.l10n.aidText(given, record.planItemOf(given)),
    ];
    return late.isEmpty
        ? null
        : Hint(context.l10n.episodeAfterEnd(late.join('; ')));
  }

  /// Факторът е за целия ден, а отговорът е за времето преди пристъпа: двете
  /// може да са верни заедно. Казва се, вместо едното да трие другото.
  Widget? _beforeNote(Episode episode) {
    final answer = episode.beforeAnswer;
    if (answer == null) return null;
    final l10n = context.l10n;
    final factors = {
      for (final exposure
          in ref.watch(exposuresProvider(episode.childId)).value ??
              const <Exposure>[])
        if (exposure.day == episode.start.day) exposure.factor,
    };
    return factors.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Hint(
              l10n.episodeBeforeBoth(
                l10n.beforeAnswer(answer),
                factors.map(l10n.factorCode).join('; '),
              ),
            ),
          );
  }

  /// „Готово“ чака записите и бележката. Ако нещо не е записано, екранът
  /// остава.
  Future<void> _finish() async {
    _noteKey.currentState?.flush();
    if (await saveLog.settle()) {
      if (mounted) _leave();
    } else if (mounted) {
      showMessage(context, context.l10n.episodeNotSavedStay);
    }
  }

  void _setLeaving(bool leaving) {
    if (mounted) setState(() => _leaving = leaving);
  }

  void _leave() {
    final closedHere =
        (_wasOpen ?? false) && !(_shown?.episode.isOpen ?? false);
    !closedHere && context.canPop()
        ? context.pop()
        : context.go(TodayRoutes.today);
  }

  Future<void> _delete() async {
    final episodes = ref.read(episodesRepositoryProvider);
    final id = widget.episodeId;
    setState(() => _leaving = true);
    if (await save(() => episodes.remove(id)) && mounted) {
      showMessage(
        context,
        context.l10n.episodeDeleted,
        onUndo: () => episodes.restore(id),
      );
      (_wasOpen ?? false) || !context.canPop()
          ? context.go(TodayRoutes.today)
          : context.pop();
    } else if (mounted) {
      setState(() => _leaving = false);
    }
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.record, required this.isNew});

  final EpisodeRecord record;
  final bool isNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final episode = record.episode;
    final text = Theme.of(context).textTheme;
    final rules = ref.watch(ruleContextProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(episode.type.symbol.icon, episode.type.symbol.tone),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  [
                    l10n.episodeKind(episode),
                    ?l10n.seriesText(episode),
                    context.durationText(episode, rules),
                  ].join(', '),
                  style: text.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Hint(
            [
              context.rangeText(episode, ref.watch(todayProvider)),
              l10n.bodyParts(record.parts),
              for (final given in record.aid)
                l10n.aidText(given, record.planItemOf(given)),
            ].join('\n'),
          ),
          if (isNew) ...[
            const SizedBox(height: 8),
            Text(
              l10n.episodeQuestionsHint,
              style: text.bodyMedium?.copyWith(
                color: AppColors.of(context).ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
