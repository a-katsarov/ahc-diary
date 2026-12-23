// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide Tolerance;

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../details/oxygen_details.dart';
import '../treatment/form_fields.dart' show NumberQuestion;
import '../treatment/plan_text.dart';
import 'episode_actions.dart';
import 'episode_records.dart';
import 'episode_text.dart';
import 'episode_times.dart';
import 'inline_undo.dart';
import 'save_queue.dart';
import 'ticking.dart';

/// Едно дадено средство: час, реално количество, а за кислород и спирането.
class AidCard extends ConsumerStatefulWidget {
  const AidCard({
    super.key,
    required this.record,
    required this.given,
    required this.live,
    this.startEditing = false,
  });

  final EpisodeRecord record;
  final AidGiven given;
  final bool live;
  final bool startEditing;

  @override
  ConsumerState<AidCard> createState() => _AidCardState();
}

class _AidCardState extends ConsumerState<AidCard> with SaveQueue {
  late bool _editing = widget.startEditing;

  AidGiven get _given => widget.given;

  PlanItem? get _item => widget.record.planItemOf(_given);

  String? get _planAmount => context.l10n.aidPlanAmount(_given, _item);

  bool get _isOxygen =>
      _given.categoryOr(_item) == PlanCategory.oxygen || _given.endedAt != null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = _item;
    final amount = _planAmount;
    final confirms = _given.actualAmount == null && amount != null;
    final minutes = (_given.dose.minutes ?? item?.minutes)?.trim() ?? '';
    final repeat = item?.repeatRule?.trim() ?? '';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.aidText(_given, item),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (widget.live)
            Ticking(builder: (context, now) => Hint(_when(context, now)))
          else
            Hint(_when(context, null)),
          if (_isOxygen && minutes.isNotEmpty)
            Hint(
              l10n.episodeAidPlan(
                int.tryParse(minutes) == null
                    ? minutes
                    : l10n.formatMinutes(int.parse(minutes)),
              ),
            ),
          if (repeat.isNotEmpty) Hint(l10n.episodeAidPlan(repeat)),
          if (_editing)
            _AidEditor(
              given: _given,
              planAmount: amount,
              isOxygen: _isOxygen,
              onSaved: () => setState(() => _editing = false),
              onDelete: _delete,
            )
          else ...[
            if (confirms) ...[
              const SizedBox(height: 10),
              Text(l10n.episodeAidConfirm),
              const SizedBox(height: 8),
              PrimaryButton(
                label: l10n.episodeAidConfirmYes(l10n.amountText(amount)),
                onPressed: () =>
                    _patch(AidGivenTableCompanion(actualAmount: Value(amount))),
              ),
              SecondaryButton(
                label: l10n.episodeAidDifferent,
                onPressed: () => setState(() => _editing = true),
              ),
            ],
            // Грешно докосване: видимо, а не чак в „Промени“.
            if (_given.actualAmount == null && _given.endedAt == null)
              SecondaryButton(
                label: l10n.episodeAidNotGiven,
                danger: true,
                onPressed: _delete,
              ),
            if (_isOxygen && _given.endedAt == null && widget.live)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: SecondaryButton(
                  label: l10n.episodeAidStop,
                  icon: Icons.stop_circle_outlined,
                  onPressed: _stop,
                ),
              ),
            if (_isOxygen && _given.endedAt != null) ...[
              const SizedBox(height: 10),
              Text(l10n.episodeAidTolerated),
              const SizedBox(height: 6),
              SegmentedChoice<Tolerance>(
                label: l10n.episodeAidTolerated,
                values: Tolerance.values,
                labelOf: l10n.tolerance,
                selected: _given.tolerance,
                onChanged: (value) => _patch(
                  AidGivenTableCompanion(
                    tolerance: Value(toggled(_given.tolerance, value)),
                  ),
                ),
              ),
              for (final child
                  in ref.watch(childrenProvider).value ?? <Child>[])
                if (child.id == widget.record.episode.childId)
                  OxygenAfterFields(child: child, given: _given),
            ],
            if (!confirms)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => setState(() => _editing = true),
                  child: Text(l10n.episodeAidEdit),
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// [now] е само по време на пристъпа: тогава се брои от даването.
  String _when(BuildContext context, DateTime? now) {
    final l10n = context.l10n;
    final duration = context.formats.duration;
    final episode = widget.record.episode;
    final time = context.momentText(_given.start, episode.start.day);
    final unconfirmed = _given.actualAmount == null && _planAmount != null
        ? '\n${l10n.episodeAidUnconfirmed}'
        : '';
    final String text;
    if (_isOxygen) {
      final end = _given.endedAt;
      text = end != null
          ? l10n.episodeAidStopped(
              time,
              duration(end.difference(_given.givenAt)),
            )
          : now == null
          ? l10n.episodeAidNotStopped(time)
          : l10n.episodeAidRunning(
              time,
              duration(now.toUtc().difference(_given.givenAt)),
            );
    } else if (now != null) {
      text = l10n.episodeAidAgo(
        time,
        duration(now.toUtc().difference(_given.givenAt)),
      );
    } else {
      final after = _given.givenAt.difference(episode.startedAt);
      text = after.inMinutes < 1
          ? time
          : l10n.episodeAidAfterStart(time, duration(after));
    }
    return '$text$unconfirmed';
  }

  Future<void> _patch(AidGivenTableCompanion values) {
    final aid = ref.read(episodesRepositoryProvider).aid;
    return save(() => aid.patch(_given.id, values));
  }

  Future<void> _stop() {
    final now = ref.read(episodeActionsProvider).now();
    return _patch(
      AidGivenTableCompanion(
        endedAt: Value(now.utc),
        endedAtOffset: Value(now.offsetMinutes),
      ),
    );
  }

  Future<void> _delete() async {
    final aid = ref.read(episodesRepositoryProvider).aid;
    final undo = ref.read(episodeUndoProvider(_given.episodeId).notifier);
    final text = context.l10n.episodeLogRemoved(
      context.l10n.aidText(_given, _item),
    );
    final id = _given.id;
    if (await save(() => aid.remove(id))) {
      undo.offer(UndoPlace.aid, text, () => aid.restore(id));
    }
  }
}

class _AidEditor extends ConsumerStatefulWidget {
  const _AidEditor({
    required this.given,
    required this.planAmount,
    required this.isOxygen,
    required this.onSaved,
    required this.onDelete,
  });

  final AidGiven given;
  final String? planAmount;
  final bool isOxygen;
  final VoidCallback onSaved;
  final VoidCallback onDelete;

  @override
  ConsumerState<_AidEditor> createState() => _AidEditorState();
}

class _AidEditorState extends ConsumerState<_AidEditor> with SaveQueue {
  AidGiven get _given => widget.given;

  /// Само текст: какво и колко е едно поле.
  bool get _isFree => _given.planItemId == null && _given.productName == null;

  /// Преместено от план на друго дете: името вече се поправя тук.
  bool get _isMoved => _given.planItemId == null && _given.productName != null;

  /// Записаното на езика на екрана. Ако не е пипнато, в базата остава както
  /// е било въведено.
  late final String? _shownAmount = switch (_given.actualAmount) {
    final amount? => context.l10n.amountText(amount),
    null => null,
  };

  // Количеството от плана не се попълва само: иначе „Запази“ би го потвърдило.
  late final _text = TextEditingController(
    text: _isFree ? _given.freeText : _shownAmount,
  );
  late final _name = TextEditingController(text: _given.productName);
  late Day _day = _given.start.day;
  late ClockTime _time = _given.start.time;
  late Day? _endDay = _given.end?.day;
  late ClockTime? _endTime = _given.end?.time;
  bool _checked = false;
  String? _timeError;
  String? _endError;

  @override
  void dispose() {
    _text.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final first = _given.start.day.addDays(-60);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        if (_isMoved) ...[
          TextField(
            controller: _name,
            maxLength: 120,
            enableIMEPersonalizedLearning: false,
            decoration: InputDecoration(
              labelText: l10n.episodeAidName,
              counterText: '',
              errorText: _checked && _name.text.trim().isEmpty
                  ? l10n.episodeAidMissing
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _text,
          maxLength: 120,
          enableIMEPersonalizedLearning: false,
          decoration: InputDecoration(
            labelText: _isMoved ? l10n.episodeAidAmount : l10n.episodeAidActual,
            helperText: widget.planAmount == null
                ? null
                : l10n.episodeAidPlan(l10n.amountText(widget.planAmount!)),
            counterText: '',
            errorText: _checked && _isFree && _text.text.trim().isEmpty
                ? l10n.episodeAidMissing
                : null,
          ),
          onChanged: (_) => setState(() {}),
        ),
        if (_asksNumber)
          NumberQuestion(controller: _text, onChanged: (_) => setState(() {})),
        const SizedBox(height: 16),
        DateField(
          label: l10n.episodeAidGivenOn,
          value: _day,
          first: first,
          last: today,
          onChanged: (day) => setState(() => _day = day),
        ),
        TimeField(
          label: l10n.episodeAidGivenAt,
          value: _time,
          errorText: _timeError,
          onChanged: (time) => setState(() => _time = time),
        ),
        if (widget.isOxygen) ...[
          DateField(
            label: l10n.episodeAidStoppedOn,
            value: _endDay,
            initial: _day,
            first: first,
            last: today,
            onChanged: (day) => setState(() => _endDay = day),
          ),
          TimeField(
            label: l10n.episodeAidStoppedAt,
            value: _endTime,
            initial: _time,
            errorText: _endError,
            onChanged: (time) => setState(() {
              _endTime = time;
              _endDay ??= _day;
            }),
          ),
        ],
        if (!_isFree) Hint(l10n.episodeAidKept),
        const SizedBox(height: 10),
        PrimaryButton(label: l10n.commonSave, onPressed: _save),
        SecondaryButton(
          label: l10n.episodeAidDelete,
          danger: true,
          onPressed: widget.onDelete,
        ),
      ],
    );
  }

  /// „1,000“ се пита с двата прочита. Непипнатото остава както е записано.
  bool get _asksNumber =>
      !_isFree &&
      _text.text.trim() != _shownAmount &&
      ambiguousNumber(_text.text) != null;

  Future<void> _save() async {
    if (_asksNumber) {
      showMessage(
        context,
        context.l10n.treatmentAmbiguous(ambiguousNumber(_text.text)!.found),
      );
      return;
    }
    final l10n = context.l10n;
    final text = _text.text.trim();
    final zone = ref.read(dayZoneProvider);
    final now = ref.read(clockProvider)();
    // Непроменен час пази и секундите си.
    final start = _day == _given.start.day && _time == _given.start.time
        ? _given.start
        : pickedMoment(zone, _day, _time, recorded: _given.start);
    final Moment? end = _endDay == null || _endTime == null
        ? null
        : _endDay == _given.end?.day && _endTime == _given.end?.time
        ? _given.end
        : pickedMoment(
            zone,
            _endDay!,
            _endTime!,
            recorded: _given.start,
            notBefore: start.utc,
          );
    final problem = checkTimes(start: start.utc, end: end?.utc, now: now);
    setState(() {
      _checked = true;
      _timeError = problem == TimeProblem.startInFuture
          ? l10n.episodeErrorFuture
          : null;
      _endError = switch (problem) {
        TimeProblem.endInFuture => l10n.episodeErrorFuture,
        TimeProblem.endBeforeStart => l10n.episodeErrorStopBefore,
        _ => null,
      };
    });
    final name = _name.text.trim();
    if (problem != null ||
        (_isFree && text.isEmpty) ||
        (_isMoved && name.isEmpty)) {
      return;
    }
    final value = Value(
      text.isEmpty
          ? null
          : !_isFree && text == _shownAmount
          ? _given.actualAmount
          : text,
    );
    final aid = ref.read(episodesRepositoryProvider).aid;
    final saved = await save(
      () => aid.patch(
        _given.id,
        AidGivenTableCompanion(
          productName: _isMoved ? Value(name) : const Value.absent(),
          freeText: _isFree ? value : const Value.absent(),
          actualAmount: _isFree ? const Value.absent() : value,
          givenAt: Value(start.utc),
          givenAtOffset: Value(start.offsetMinutes),
          endedAt: Value(end?.utc),
          endedAtOffset: Value(end?.offsetMinutes),
        ),
      ),
    );
    if (saved && mounted) widget.onSaved();
  }
}
