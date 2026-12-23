// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../details/detail.dart';
import '../emergency/dialer.dart';
import '../emergency/emergency_number.dart';
import '../today/today_routes.dart';
import 'aid_card.dart';
import 'aid_panel.dart';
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
import 'save_queue.dart';
import 'save_severity.dart';
import 'start_episode.dart';
import 'tap_guard.dart';
import 'ticking.dart';

/// Текущият пристъп. Без [episodeId] е последният отворен на избраното дете.
class EpisodeLivePage extends ConsumerStatefulWidget {
  const EpisodeLivePage({super.key, this.episodeId, this.justTapped = false});

  final String? episodeId;

  /// Отворен е с докосване от „Днес“: второто от две бързи се изчаква.
  final bool justTapped;

  @override
  ConsumerState<EpisodeLivePage> createState() => _EpisodeLivePageState();
}

class _EpisodeLivePageState extends ConsumerState<EpisodeLivePage>
    with SaveQueue {
  bool _givingAid = false;
  SideSwitch _side = SideSwitch.done;

  /// Точността отпреди „Заварих го така“, за да се върне при второ докосване.
  StartPrecision? _precisionBefore;
  String? _editingAid;

  /// Пази екрана цял, докато се затваря след край или изтриване.
  bool _leaving = false;
  EpisodeRecord? _shown;

  EpisodeActions get _actions => ref.read(episodeActionsProvider);

  @override
  Widget build(BuildContext context) =>
      TapGuard(enabled: widget.justTapped, child: _page(context));

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final active = ref.watch(activeChildProvider).value;
    final open = active == null
        ? const AsyncData(<Episode>[])
        : ref.watch(openEpisodesProvider(active.id));
    final id = widget.episodeId ?? open.value?.firstOrNull?.id;
    final value = id == null
        ? open.whenData<EpisodeRecord?>((_) => null)
        : ref.watch(episodeRecordProvider(id));
    final current = value.value;
    final record = _leaving
        ? _shown
        : current != null && current.episode.isOpen
        ? _shown = current
        : null;
    if (record == null) {
      _closeIfGone(value);
      return AppPage(
        title: l10n.episodeDetailsTitle,
        actions: const [EmergencyButton()],
        children: [
          ActiveChildContent(
            builder: (context, child) => AsyncContent(
              value: value,
              builder: (_) => current == null
                  ? EmptyState(
                      icon: Icons.timer_outlined,
                      tone: BadgeTone.crimson,
                      title: l10n.episodeNoneOpen,
                      actionLabel: l10n.todayEpisodeNow,
                      onAction: () => startEpisodeNow(context, ref, child.id),
                    )
                  : EmptyState(
                      icon: Icons.check,
                      tone: BadgeTone.green,
                      title: l10n.episodeEnded,
                      actionLabel: l10n.todayDailyView,
                      onAction: () => context.pushReplacement(
                        EpisodeRoutes.details(current.episode.id),
                      ),
                    ),
            ),
          ),
        ],
      );
    }
    final episode = record.episode;
    final child = ref
        .watch(childrenProvider)
        .value
        ?.where((c) => c.id == episode.childId)
        .firstOrNull;
    final large = isLargeText(context);
    final startLine = Text(
      _startLine(context, episode),
      textAlign: TextAlign.center,
    );
    final stillGoing = SecondaryButton(
      label: l10n.episodeStillGoing,
      onPressed: () => context.go(TodayRoutes.today),
    );
    return AppPage(
      title: child == null
          ? l10n.episodeDetailsTitle
          : l10n.episodeLiveTitle(child.name),
      actions: const [EmergencyButton()],
      header: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          children: [
            // Часовникът и без това е огромен: не расте с текста.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: ElapsedClock(
                since: episode.startedAt,
                style: Theme.of(context).textTheme.displayLarge,
              ),
            ),
            if (!large) ...[const SizedBox(height: 6), startLine],
          ],
        ),
      ),
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: l10n.episodeEnded,
            onPressed: _leaving ? null : () => _end(episode),
          ),
          // При едър текст вторият бутон е в съдържанието, за да остане място.
          if (!large) stillGoing,
        ],
      ),
      children: [
        if (large) ...[startLine, const SizedBox(height: 12), stillGoing],
        for (final other in open.value ?? const <Episode>[])
          if (other.id != episode.id && other.childId == episode.childId)
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              onTap: () =>
                  context.pushReplacement(EpisodeRoutes.liveOf(other.id)),
              child: AppListRow(
                divider: false,
                title: l10n.episodeOtherOpen,
                subtitle: context.startText(other, episode.start.day),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
        ChipWrap(
          centered: true,
          children: [
            for (final minutes in const [5, 15])
              ChoicePill(
                label: l10n.episodeEarlier(minutes),
                selected: false,
                onTap: () =>
                    save(() => _actions.startEarlier(episode.id, minutes)),
              ),
            ChoicePill(
              label: l10n.episodeOtherStart,
              selected: false,
              onTap: () => context.push(EpisodeRoutes.details(episode.id)),
            ),
            ChoicePill(
              label: l10n.episodeFound,
              selected: episode.startPrecision == StartPrecision.found,
              onTap: () => save(
                () => _actions.setPrecision(
                  episode.id,
                  _toggledPrecision(episode),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        InlineUndo(episode.id, UndoPlace.top),
        // Под часовете: горе „Отмени“ би застанало където е бил големият бутон.
        // Две „Отмени“ наведнъж са капан: това трие целия пристъп.
        if (record.hasOnlyStart &&
            ref.watch(episodeUndoProvider(episode.id)) == null)
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: AppListRow(
              divider: false,
              title: l10n.episodeStartSaved,
              subtitle: l10n.episodeStartSavedHint,
              trailing: TextButton(
                onPressed: () => _delete(episode),
                child: Text(l10n.commonUndo),
              ),
            ),
          ),
        if (episode.type == EpisodeType.seizure) ...[
          _SeizureNotice(plan: child?.doctorPlan?.trim() ?? ''),
        ],
        SectionTitle(
          l10n.episodeWhatSee,
          hint: l10n.episodeWhatSeeHint,
          first: true,
        ),
        EpisodeTypeTiles(
          selected: record.isTypeChosen ? episode.type : null,
          onSelected: (type) =>
              save(() => _actions.chooseType(episode.id, type)),
        ),
        if (episode.type == EpisodeType.other &&
            offersExtra(child, episode, Detail.ownType))
          OwnTypeField(episode: episode),
        if (offersSeverity(episode.type, episode.severity))
          SeverityNow(
            selected: record.severityNow,
            onSelected: (value) => saveSeverity(this, ref, episode.id, value),
          ),
        // И когато изборът се скрие с махането: иначе няма как да се върне.
        InlineUndo(episode.id, UndoPlace.severity),
        SectionTitle(l10n.episodeWhere),
        BodyPartsPicker(
          selected: record.parts,
          onChanged: (parts) {
            setState(() => _side = SideSwitch.done);
            save(
              () => _actions.changeParts(
                episode.id,
                record.parts,
                parts,
                log: true,
              ),
            );
          },
        ),
        SectionTitle(l10n.episodeWhatHappened),
        AdaptiveGrid(children: _happenings(record, child)),
        const SizedBox(height: 12),
        InlineUndo(episode.id, UndoPlace.happenings),
        if (_side == SideSwitch.noSide)
          NoticeBox(title: l10n.episodeSideMissing),
        if (_side == SideSwitch.bothSides)
          NoticeBox(title: l10n.episodeBothSides),
        if (const [
          EpisodeEventType.breathing,
          EpisodeEventType.breathingPause,
          EpisodeEventType.colourChange,
          EpisodeEventType.stridor,
        ].any(record.isOngoing))
          NoticeBox(title: l10n.episodeBreathingHint),
        if (offersExtra(child, episode, Detail.responds))
          RespondsChoice(episode: episode),
        if (offersExtra(child, episode, Detail.series))
          SeriesCount(episode: episode, titled: true),
        if (record.asksAfterSleep)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(l10n.episodeAfterSleep),
                SegmentedChoice<AfterSleep>(
                  label: l10n.episodeAfterSleep,
                  values: AfterSleep.values,
                  labelOf: l10n.afterSleep,
                  selected: null,
                  onChanged: (value) => save(
                    () => _actions.addEvent(
                      episode.id,
                      EpisodeEventType.afterSleep,
                      value.name,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (record.isGoneAfterSleep)
          AppCard(child: Text(l10n.episodeAfterSleepGoneHint)),
        if (_givingAid)
          TapGuard(
            child: AidPanel(
              record: record,
              live: true,
              onDone: (id) => setState(() {
                _givingAid = false;
                _editingAid = id;
              }),
            ),
          ),
        for (final given in record.aid)
          TapGuard(
            key: ValueKey(given.id),
            child: AidCard(
              record: record,
              given: given,
              live: true,
              startEditing: given.id == _editingAid,
            ),
          ),
        InlineUndo(episode.id, UndoPlace.aid),
        ?ref.watch(episodeVideoProvider)?.list(context, episode),
        SectionTitle(l10n.episodeCourse),
        CourseCard(record),
        SecondaryButton(
          label: l10n.episodeEndedEarlier,
          onPressed: () => context.push(EpisodeRoutes.details(episode.id)),
        ),
        MoveEpisodeButton(
          record,
          onLeaving: (leaving) {
            if (mounted) setState(() => _leaving = leaving);
          },
        ),
        SecondaryButton(
          label: l10n.episodeDelete,
          danger: true,
          onPressed: _leaving ? null : () => _delete(episode),
        ),
      ],
    );
  }

  /// „Назад“ до екрана на изтрит или преместен пристъп: няма какво да покаже,
  /// затова се затваря сам. Докато отгоре има друг екран, чака.
  void _closeIfGone(AsyncValue<EpisodeRecord?> value) {
    final gone =
        widget.episodeId != null && value.hasValue && value.value == null;
    if (!gone || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.canPop() ? context.pop() : context.go(TodayRoutes.today);
    });
  }

  List<Widget> _happenings(EpisodeRecord record, Child? child) {
    final l10n = context.l10n;
    final id = record.episode.id;
    final asleep = record.isAsleep;
    final breathing = record.isOngoing(EpisodeEventType.breathing);
    final pain = record.isOngoing(EpisodeEventType.pain);
    // Гълтането има своя плочка. В хода и отговорите остава общият надпис:
    // записаното преди това може да е било за гълтане.
    final breathingLabel = offersExtra(child, record.episode, Detail.swallowing)
        ? l10n.episodeBreathingOnly
        : l10n.episodeBreathing;
    ChoiceTile tile(
      String label,
      IconData icon,
      BadgeTone tone,
      VoidCallback onTap, {
      bool selected = false,
    }) => ChoiceTile(
      label: label,
      icon: icon,
      tone: tone,
      selected: selected,
      onTap: onTap,
    );
    return [
      tile(l10n.episodeSwitchSides, Icons.swap_horiz, BadgeTone.blue, () async {
        var side = SideSwitch.done;
        await save(() async => side = await _actions.switchSides(id));
        if (mounted) setState(() => _side = side);
      }),
      tile(
        asleep ? l10n.episodeWokeUp : l10n.episodeFellAsleep,
        Icons.bedtime_outlined,
        BadgeTone.navy,
        () => save(
          () => _actions.addEvent(
            id,
            asleep ? EpisodeEventType.wokeUp : EpisodeEventType.fellAsleep,
          ),
        ),
        selected: asleep,
      ),
      tile(
        l10n.episodeGave,
        Icons.medication_outlined,
        BadgeTone.green,
        () => setState(() => _givingAid = !_givingAid),
        selected: _givingAid,
      ),
      _videoTile(record.episode),
      tile(
        breathingLabel,
        Icons.air,
        BadgeTone.red,
        () => _sign(record, EpisodeEventType.breathing, breathingLabel),
        selected: breathing,
      ),
      tile(
        l10n.episodePain,
        Icons.sentiment_dissatisfied,
        BadgeTone.crimson,
        () => _sign(record, EpisodeEventType.pain, l10n.episodePain),
        selected: pain,
      ),
      // Само включените за детето: мрежата не расте за останалите.
      for (final MapEntry(key: detail, value: sign)
          in episodeSignDetails.entries)
        if (offersExtra(child, record.episode, detail))
          tile(
            l10n.detail(detail),
            _signIcon(sign),
            BadgeTone.red,
            () => _sign(record, sign, l10n.detail(detail)),
            selected: record.isOngoing(sign),
          ),
    ];
  }

  IconData _signIcon(EpisodeEventType sign) => switch (sign) {
    EpisodeEventType.colourChange => Icons.palette_outlined,
    EpisodeEventType.breathingPause => Icons.pause_circle_outline,
    EpisodeEventType.stridor => Icons.graphic_eq,
    _ => Icons.local_drink_outlined,
  };

  /// Първото докосване го започва. Второто пита: „мина“ остава в хода с часа
  /// си, а само „грешка беше“ маха записаното.
  Future<void> _sign(
    EpisodeRecord record,
    EpisodeEventType sign,
    String label,
  ) async {
    final id = record.episode.id;
    if (!record.isOngoing(sign)) {
      await save(() => _actions.startSign(id, sign));
      return;
    }
    final l10n = context.l10n;
    final actions = _actions;
    final undo = ref.read(episodeUndoProvider(id).notifier);
    final passed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(label, style: Theme.of(context).textTheme.titleLarge),
        content: Text(l10n.episodeSignQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.episodeSignMistake),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.episodeSignPassed),
          ),
        ],
      ),
    );
    if (passed == null || !mounted) return;
    if (passed) {
      await save(() => actions.passSign(id, sign));
      return;
    }
    EpisodeEvent? removed;
    if (await save(() async => removed = await actions.mistakeSign(id, sign))) {
      if (removed case final event?) {
        undo.offer(
          UndoPlace.happenings,
          l10n.episodeLogRemoved(label),
          () => actions.restoreEvent(event),
        );
      }
    }
  }

  StartPrecision _toggledPrecision(Episode episode) {
    if (episode.startPrecision != StartPrecision.found) {
      _precisionBefore = episode.startPrecision;
      return StartPrecision.found;
    }
    // След рестарт: начало, което не е часът на записа, е било поправяно.
    final moved =
        episode.createdAt.difference(episode.startedAt).abs() >
        const Duration(minutes: 1);
    return _precisionBefore ??
        (moved ? StartPrecision.approximate : StartPrecision.seen);
  }

  Widget _videoTile(Episode episode) {
    final video = ref.watch(episodeVideoProvider);
    return Opacity(
      opacity: video == null ? 0.55 : 1,
      child: ChoiceTile(
        label: context.l10n.episodeVideo,
        hint: video == null ? context.l10n.commonComingSoon : null,
        icon: Icons.videocam_outlined,
        tone: BadgeTone.blue,
        onTap: video == null ? null : () => video.record(context, ref, episode),
      ),
    );
  }

  String _startLine(BuildContext context, Episode episode) {
    final Day today = ref.watch(todayProvider);
    final time = context.momentText(episode.start, today);
    return switch (episode.startPrecision) {
      StartPrecision.seen => context.l10n.episodeStartedAt(time),
      StartPrecision.approximate => context.l10n.episodeStartedAbout(time),
      StartPrecision.found => context.l10n.episodeFoundAt(time),
    };
  }

  Future<void> _end(Episode episode) async {
    // Часът е от докосването, не от края на записа.
    final end = _actions.now();
    final router = GoRouter.of(context);
    final undo = ref.read(episodeUndoProvider(episode.id).notifier);
    setState(() => _leaving = true);
    if (await save(() => _actions.setEnd(episode.id, end)) && mounted) {
      undo.clear();
      router.pushReplacement(EpisodeRoutes.questions(episode.id));
    } else if (mounted) {
      setState(() => _leaving = false);
    }
  }

  Future<void> _delete(Episode episode) async {
    final episodes = ref.read(episodesRepositoryProvider);
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    setState(() => _leaving = true);
    if (await save(() => episodes.remove(episode.id)) && mounted) {
      showMessage(
        context,
        l10n.episodeDeleted,
        onUndo: () => episodes.restore(episode.id),
      );
      router.go(TodayRoutes.today);
    } else if (mounted) {
      setState(() => _leaving = false);
    }
  }
}

/// При гърч: планът на лекаря, ако е въведен, иначе общ текст без свои
/// прагове: те са от лекаря. Номерът се набира направо.
class _SeizureNotice extends ConsumerWidget {
  const _SeizureNotice({required this.plan});

  final String plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final number = ref.watch(emergencyNumberProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        plan.isEmpty
            ? NoticeBox(
                title: l10n.episodeSeizureTitle,
                body: l10n.episodeSeizureBody(number),
              )
            : NoticeBox(title: l10n.episodeDoctorPlan, body: plan),
        SecondaryButton(
          label: l10n.emergencyCall(number),
          icon: Icons.call,
          danger: true,
          onPressed: () async {
            if (await openDialer(number) || !context.mounted) return;
            showMessage(context, l10n.emergencyCallFailed(number));
          },
        ),
        if (plan.isEmpty) Hint(l10n.episodeSeizureAsk),
      ],
    );
  }
}
