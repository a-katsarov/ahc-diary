// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../today/today_routes.dart';
import 'episode_actions.dart';
import 'episode_fields.dart';
import 'episode_routes.dart';
import 'episode_text.dart';
import 'episode_times.dart';
import 'inline_undo.dart';
import 'reopen_episode.dart';
import 'save_queue.dart';

/// Добавяне на пристъп по спомен.
class EpisodePastPage extends StatelessWidget {
  const EpisodePastPage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.l10n.episodePastTitle,
    children: [
      ActiveChildContent(
        builder: (context, child) =>
            _PastForm(key: ValueKey(child.id), child: child),
      ),
    ],
  );
}

enum _Quick { hour, morning, night, yesterday }

/// Интервалите са клинично приетите. Записва се средна стойност:
/// точните минути рядко се помнят.
enum _Length {
  under5(0, 3),
  from5(5, 15),
  from30(30, 45),
  from60(60, 180),
  from360(360, 540),
  from720(720, 1080),
  ongoing(0, 0),
  unknown(0, 0),
  exact(0, 0);

  const _Length(this.least, this.typical);

  final int least;
  final int typical;
}

class _PastForm extends ConsumerStatefulWidget {
  const _PastForm({super.key, required this.child});

  final Child child;

  @override
  ConsumerState<_PastForm> createState() => _PastFormState();
}

class _PastFormState extends ConsumerState<_PastForm> with SaveQueue {
  _Quick? _quick;
  late Day _day = ref.read(todayProvider);
  ClockTime? _time;
  StartPrecision _precision = StartPrecision.approximate;
  _Length? _length;
  Day? _endDay;
  ClockTime? _endTime;

  /// Докато датата на края не е избрана ръчно, се смята от началото.
  bool _endDayPicked = false;
  EpisodeType? _type;
  Set<BodyPart> _parts = {};
  Severity? _severity;
  bool _touched = false;
  bool _checked = false;
  bool _done = false;
  bool _saving = false;

  DayZone get _zone => ref.read(dayZoneProvider);

  Moment? get _start =>
      _time == null ? null : pickedMoment(_zone, _day, _time!);

  Moment? _end(Moment start, DateTime now) {
    final length = _length;
    if (length == null) return null;
    if (length == _Length.exact) {
      if (_endDay == null || _endTime == null) return null;
      return pickedMoment(_zone, _endDay!, _endTime!, notBefore: start.utc);
    }
    if (length.typical == 0) return null;
    final end = start.utc.add(Duration(minutes: length.typical));
    return _zone.momentAt(end.isAfter(now) ? now : end);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final now = ref.watch(clockProvider)().toUtc();
    final errors = _checked ? _errors(now) : const <_Field, String>{};
    void change(VoidCallback set) => setState(() {
      set();
      if (_endTime case final end? when !_endDayPicked) {
        // По-ранен час от началния е вече на следващия ден.
        final next = _time != null && end.compareTo(_time!) < 0;
        _endDay = next ? _day.addDays(1) : _day;
      }
      _touched = true;
    });
    return PopScope(
      canPop: !_touched || _done,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final leave = await confirm(
          context,
          title: l10n.childDiscardTitle,
          body: l10n.childDiscardBody,
          confirmLabel: l10n.childDiscardLeave,
          cancelLabel: l10n.childDiscardStay,
        );
        if (leave) navigator.pop();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(l10n.episodeWhenStarted, first: true),
          ChipWrap(
            children: [
              for (final quick in _Quick.values)
                // „Днес сутринта“ в шест сутринта още не е било.
                if (!_momentOf(quick, today, now).utc.isAfter(now))
                  ChoicePill(
                    label: switch (quick) {
                      _Quick.hour => l10n.episodePastHour,
                      _Quick.morning => l10n.episodePastMorning,
                      _Quick.night => l10n.episodePastNight,
                      _Quick.yesterday => l10n.episodePastYesterday,
                    },
                    selected: _quick == quick,
                    onTap: () => change(() {
                      final moment = _momentOf(quick, today, now);
                      _quick = quick;
                      _day = moment.day;
                      _time = moment.time;
                      _precision = StartPrecision.approximate;
                    }),
                  ),
            ],
          ),
          const SizedBox(height: 18),
          DateField(
            label: l10n.commonDate,
            value: _day,
            first: widget.child.birthDate <= today
                ? widget.child.birthDate
                : today,
            last: today,
            onChanged: (day) => change(() {
              _day = day;
              _quick = null;
            }),
          ),
          TimeField(
            label: l10n.commonTime,
            value: _time,
            errorText: errors[_Field.start],
            onChanged: (time) => change(() {
              _time = time;
              _quick = null;
            }),
          ),
          SegmentedChoice<StartPrecision>(
            label: l10n.episodeWhenStarted,
            values: StartPrecision.values,
            labelOf: l10n.startPrecision,
            selected: _precision,
            onChanged: (value) => change(() => _precision = value),
          ),
          SectionTitle(l10n.episodeHowLong),
          ChipWrap(
            children: [
              for (final length in _Length.values)
                ChoicePill(
                  label: _lengthLabel(length),
                  selected: _length == length,
                  onTap: () => change(() => _length = length),
                ),
            ],
          ),
          if (errors[_Field.length] case final error?) ...[
            const SizedBox(height: 12),
            NoticeBox(title: error),
          ],
          if (_length == _Length.exact) ...[
            const SizedBox(height: 18),
            DateField(
              label: l10n.episodeEndDate,
              value: _endDay,
              initial: _day,
              first: _day,
              last: today,
              onChanged: (day) => change(() {
                _endDay = day;
                _endDayPicked = true;
              }),
            ),
            TimeField(
              label: l10n.episodeEndTime,
              value: _endTime,
              initial: _time ?? const ClockTime(12, 0),
              errorText: errors[_Field.end],
              onChanged: (time) => change(() => _endTime = time),
            ),
          ],
          SectionTitle(l10n.episodeWhatSaw),
          EpisodeTypeTiles(
            selected: _type,
            onSelected: (type) => change(() => _type = toggled(_type, type)),
          ),
          if (offersSeverity(_type, _severity)) ...[
            SectionTitle(
              _length == _Length.ongoing
                  ? l10n.episodeSeverityNow
                  : l10n.episodeSeverity,
            ),
            SeverityTiles(
              selected: _severity,
              onSelected: (value) =>
                  change(() => _severity = toggled(_severity, value)),
            ),
          ],
          SectionTitle(l10n.episodeWhere),
          BodyPartsPicker(
            selected: _parts,
            onChanged: (parts) => change(() => _parts = parts),
          ),
          const SizedBox(height: 20),
          if (errors.isNotEmpty) NoticeBox(title: errors.values.first),
          PrimaryButton(
            label: l10n.commonSave,
            onPressed: _saving ? null : _save,
          ),
          Hint(l10n.episodePastKept),
        ],
      ),
    );
  }

  String _lengthLabel(_Length length) {
    final l10n = context.l10n;
    return switch (length) {
      _Length.under5 => l10n.episodeBandUnder5,
      _Length.from5 => l10n.episodeBand5,
      _Length.from30 => l10n.episodeBand30,
      _Length.from60 => l10n.episodeBand60,
      _Length.from360 => l10n.episodeBand360,
      _Length.from720 => l10n.episodeBand720,
      _Length.ongoing => l10n.episodeBandOngoing,
      _Length.unknown => l10n.commonNotSure,
      _Length.exact => l10n.episodeBandExact,
    };
  }

  Moment _momentOf(_Quick quick, Day today, DateTime now) => switch (quick) {
    _Quick.hour => _zone.momentAt(now.subtract(const Duration(hours: 1))),
    _Quick.morning => _zone.momentOf(today, const ClockTime(8, 0)),
    _Quick.night => _zone.momentOf(today, const ClockTime(2, 30)),
    _Quick.yesterday => _zone.momentOf(
      today.addDays(-1),
      const ClockTime(15, 0),
    ),
  };

  Map<_Field, String> _errors(DateTime now) {
    final l10n = context.l10n;
    final start = _start;
    if (start == null) return {_Field.start: l10n.episodeErrorTimeMissing};
    final length = _length;
    final end = _end(start, now);
    switch (checkTimes(start: start.utc, end: end?.utc, now: now)) {
      case TimeProblem.startInFuture:
        return {_Field.start: l10n.episodeErrorStartFuture};
      case TimeProblem.endInFuture:
        return {_Field.end: l10n.episodeErrorEndFuture};
      case TimeProblem.endBeforeStart:
        return {_Field.end: l10n.episodeErrorEndBefore};
      case null:
        break;
    }
    if (length == null) return {_Field.length: l10n.episodeLengthMissing};
    if (length == _Length.exact && end == null) {
      return {_Field.end: l10n.episodeErrorTimeMissing};
    }
    if (now.difference(start.utc) < Duration(minutes: length.least)) {
      return {_Field.length: l10n.episodeLengthTooLong};
    }
    return const {};
  }

  /// Пита при пристъп над денонощие и при втори, който тече едновременно.
  Future<bool> _confirmed(Moment start, Moment? end) async {
    final today = ref.read(todayProvider);
    if (end != null &&
        end.utc.difference(start.utc) > const Duration(hours: 24)) {
      return await confirmLongEpisode(
            context,
            start: context.momentText(start, today),
            end: context.momentText(end, today),
          ) &&
          mounted;
    }
    if (_length != _Length.ongoing) return true;
    final open = await ref
        .read(episodeActionsProvider)
        .openEpisode(widget.child.id);
    if (!mounted) return false;
    if (open == null) return true;
    final l10n = context.l10n;
    return await confirm(
          context,
          title: l10n.episodeSecondTitle,
          body: l10n.episodeSecondBody(context.momentText(open.start, today)),
          confirmLabel: l10n.episodeSecondSave,
        ) &&
        mounted;
  }

  Future<void> _save() async {
    final now = ref.read(clockProvider)().toUtc();
    setState(() => _checked = true);
    if (_errors(now).isNotEmpty) return;
    final start = _start!;
    final end = _end(start, now);
    final actions = ref.read(episodeActionsProvider);
    final router = GoRouter.of(context);
    setState(() => _saving = true);
    if (!await _confirmed(start, end)) {
      if (mounted) setState(() => _saving = false);
      return;
    }
    String? id;
    final saved = await save(
      () async => id = await actions.start(
        widget.child.id,
        start,
        precision: _precision,
        type: _type ?? EpisodeType.unknown,
        parts: _parts,
        severity: _severity,
        end: end,
        endPrecision: switch (_length!) {
          _Length.unknown => EndPrecision.unknown,
          _Length.exact => EndPrecision.exact,
          _ => EndPrecision.approximate,
        },
      ),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _done = saved;
    });
    if (!saved) return;
    _offerUndo(id!, router);
    router.pushReplacement(
      _length == _Length.ongoing
          ? EpisodeRoutes.liveOf(id!)
          : EpisodeRoutes.questions(id!),
    );
  }

  /// „Отмени“ е на следващия екран. Дотогава към пристъпа може да е записано
  /// и друго, затова изтритото може да се върне.
  void _offerUndo(String id, GoRouter router) {
    final episodes = ref.read(episodesRepositoryProvider);
    final l10n = context.l10n;
    // Формата вече е затворена: съобщението излиза през навигатора.
    final navigator = router.routerDelegate.navigatorKey;
    ref.read(episodeUndoProvider(id).notifier).offer(
      UndoPlace.top,
      l10n.episodePastSaved,
      () async {
        await episodes.remove(id);
        router.go(TodayRoutes.today);
        final context = navigator.currentContext;
        if (context == null || !context.mounted) return;
        showMessage(
          context,
          l10n.episodeDeleted,
          onUndo: () => episodes.restore(id),
        );
      },
    );
  }
}

enum _Field { start, length, end }
