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
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'episode_actions.dart';
import 'episode_text.dart';
import 'episode_times.dart';
import 'inline_undo.dart';
import 'reopen_episode.dart';
import 'save_queue.dart';

/// Поправка на началото и края. Верният час се пази веднага, а грешният
/// остава на екрана с обяснение и не се записва.
class TimesEditor extends ConsumerStatefulWidget {
  const TimesEditor(this.episode, {super.key});

  final Episode episode;

  @override
  ConsumerState<TimesEditor> createState() => _TimesEditorState();
}

class _TimesEditorState extends ConsumerState<TimesEditor> with SaveQueue {
  late Day _startDay;
  late ClockTime _startTime;
  Day? _endDay;
  ClockTime? _endTime;
  TimeProblem? _problem;
  bool _endMissing = false;

  /// Датата на края е избрана ръчно. Дотогава се смята от началото; при
  /// записан пристъп над денонощие вече е била избрана.
  late bool _endDayPicked;

  Episode get _episode => widget.episode;
  Moment? get _knownEnd => _episode.isEndUnknown ? null : _episode.end;

  /// Краят се записва с бутон, докато го няма: затварянето е решение.
  bool get _needsEnd => _knownEnd == null;

  @override
  void initState() {
    super.initState();
    _takeStart();
    _takeEnd();
  }

  void _takeStart() {
    _startDay = _episode.start.day;
    _startTime = _episode.start.time;
  }

  void _takeEnd() {
    final end = _knownEnd;
    _endDay = end?.day;
    _endTime = end?.time;
    _endDayPicked = end != null && _isLong(_episode.start, end);
  }

  @override
  void didUpdateWidget(TimesEditor old) {
    super.didUpdateWidget(old);
    if (old.episode.startedAt != _episode.startedAt) _takeStart();
    if (old.episode.endedAt != _episode.endedAt ||
        old.episode.endPrecision != _episode.endPrecision) {
      _takeEnd();
      _endMissing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final earliest = today.addDays(-366 * 60);
    final startError = _problem == TimeProblem.startInFuture
        ? l10n.episodeErrorStartFuture
        : null;
    final endError = switch (_problem) {
      TimeProblem.endInFuture => l10n.episodeErrorEndFuture,
      TimeProblem.endBeforeStart => l10n.episodeErrorEndBefore,
      _ => _endMissing ? l10n.episodeErrorTimeMissing : null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.episodeWhenStarted),
        const SizedBox(height: 6),
        DateField(
          label: l10n.commonDate,
          value: _startDay,
          first: earliest,
          last: today,
          onChanged: (day) => _changeStart(day, _startTime),
        ),
        TimeField(
          label: l10n.commonTime,
          value: _startTime,
          errorText: startError,
          onChanged: (time) => _changeStart(_startDay, time),
        ),
        SegmentedChoice<StartPrecision>(
          label: l10n.episodeWhenStarted,
          values: StartPrecision.values,
          labelOf: l10n.startPrecision,
          selected: _episode.startPrecision,
          onChanged: (precision) {
            final actions = ref.read(episodeActionsProvider);
            save(() => actions.setPrecision(_episode.id, precision));
          },
        ),
        SectionTitle(l10n.episodeWhenEnded),
        const SizedBox(height: 6),
        DateField(
          label: l10n.episodeEndDate,
          value: _endDay,
          initial: _startDay,
          first: _startDay,
          last: today,
          onChanged: (day) {
            _endDayPicked = true;
            _changeEnd(day, _endTime);
          },
        ),
        TimeField(
          label: l10n.episodeEndTime,
          value: _endTime,
          initial: _startTime,
          errorText: endError,
          onChanged: (time) => _changeEnd(_dayFor(time), time),
        ),
        if (!_needsEnd)
          SegmentedChoice<EndPrecision>(
            label: l10n.episodeWhenEnded,
            values: const [EndPrecision.exact, EndPrecision.approximate],
            labelOf: l10n.endPrecision,
            selected: _episode.endPrecision,
            onChanged: (precision) {
              final episodes = ref.read(episodesRepositoryProvider);
              final id = _episode.id;
              save(
                () => episodes.patch(
                  id,
                  EpisodesCompanion(endPrecision: Value(precision)),
                ),
              );
            },
          ),
        if (!_needsEnd) const SizedBox(height: 12),
        if (_problem != null && !_needsEnd)
          NoticeBox(title: l10n.episodeNotSavedYet),
        if (_needsEnd)
          PrimaryButton(label: l10n.episodeSaveEnd, onPressed: _saveEnd),
        if (_episode.isOpen) ...[
          SecondaryButton(
            label: l10n.episodeEndNotKnown,
            onPressed: () {
              final actions = ref.read(episodeActionsProvider);
              ref.read(episodeUndoProvider(_episode.id).notifier).clear();
              save(() => actions.endUnknown(_episode.id));
            },
          ),
          Hint(l10n.episodeEndNotKnownHint),
        ] else
          SecondaryButton(
            label: l10n.episodeReopen,
            onPressed: () => reopenEpisode(context, ref, _episode, save),
          ),
      ],
    );
  }

  /// Час преди началния значи, че пристъпът е минал през полунощ.
  Day _dayFor(ClockTime time) => _endDayPicked
      ? _endDay!
      : time.compareTo(_startTime) < 0
      ? _startDay.addDays(1)
      : _startDay;

  static bool _isLong(Moment start, Moment end) =>
      end.utc.difference(start.utc) > const Duration(hours: 24);

  /// Пристъп, който става по-дълъг от денонощие, се пита. При отказ на
  /// екрана се връща записаното.
  Future<bool> _confirmLength(Moment start, Moment? end) async {
    final known = _knownEnd;
    if (end == null || !_isLong(start, end)) return true;
    if (known != null && _isLong(_episode.start, known)) return true;
    final today = ref.read(todayProvider);
    final sure = await confirmLongEpisode(
      context,
      start: context.momentText(start, today),
      end: context.momentText(end, today),
    );
    if (!sure && mounted) {
      setState(() {
        _takeStart();
        _takeEnd();
        _problem = null;
      });
    }
    return sure && mounted;
  }

  Moment get _start =>
      _startDay == _episode.start.day && _startTime == _episode.start.time
      ? _episode.start
      : pickedMoment(
          ref.read(dayZoneProvider),
          _startDay,
          _startTime,
          recorded: _episode.start,
        );

  Moment? _endAfter(Moment start) {
    final (day, time) = (_endDay, _endTime);
    if (day == null || time == null) return null;
    final known = _knownEnd;
    if (known != null && day == known.day && time == known.time) return known;
    return pickedMoment(
      ref.read(dayZoneProvider),
      day,
      time,
      recorded: _episode.start,
      notBefore: start.utc,
    );
  }

  TimeProblem? _check() {
    final start = _start;
    return checkTimes(
      start: start.utc,
      end: _endAfter(start)?.utc,
      now: ref.read(clockProvider)(),
    );
  }

  void _changeStart(Day day, ClockTime time) {
    setState(() {
      _startDay = day;
      _startTime = time;
      if (_endTime case final end? when !_endDayPicked) _endDay = _dayFor(end);
      _problem = _check();
    });
    if (_problem == TimeProblem.startInFuture ||
        (_problem != null && !_needsEnd)) {
      return;
    }
    _write();
  }

  void _changeEnd(Day day, ClockTime? time) {
    setState(() {
      _endDay = day;
      _endTime = time;
      _endMissing = false;
      _problem = _check();
    });
    if (_problem == null && !_needsEnd) _write();
  }

  /// Записва промененото от двата часа заедно.
  Future<void> _write() async {
    final actions = ref.read(episodeActionsProvider);
    final start = _start;
    final end = _needsEnd ? null : _endAfter(start);
    if (!await _confirmLength(start, end)) return;
    final id = _episode.id;
    final knownEnd = _knownEnd;
    final startChanged = start != _episode.start;
    await save(() async {
      if (startChanged) await actions.setStart(id, start);
      if (end != null && end != knownEnd) await actions.setEnd(id, end);
    });
  }

  Future<void> _saveEnd() async {
    final end = _endAfter(_start);
    setState(() {
      _endMissing = end == null;
      _problem = _check();
    });
    if (end == null || _problem != null) return;
    final actions = ref.read(episodeActionsProvider);
    final undo = ref.read(episodeUndoProvider(_episode.id).notifier);
    if (!await _confirmLength(_start, end)) return;
    undo.clear();
    await save(() => actions.setEnd(_episode.id, end));
  }
}
