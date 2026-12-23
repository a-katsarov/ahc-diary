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
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../details/daily_details_card.dart';
import '../details/history_link.dart';
import '../episode/autosave_field.dart';
import '../episode/episode_line.dart';
import '../episode/save_queue.dart';
import '../today/today_routes.dart';
import '../treatment/intakes_card.dart';
import 'day_state_card.dart';
import 'factor_picker.dart';
import 'other_parent.dart';

/// Дневният запис. Без [day] е за днес.
class DailyPage extends ConsumerStatefulWidget {
  const DailyPage({super.key, this.day});

  final Day? day;

  @override
  ConsumerState<DailyPage> createState() => _DailyPageState();
}

class _DailyPageState extends ConsumerState<DailyPage> {
  // Денят се взима при отваряне: в полунощ отговорите не бива да минат в
  // новия ден.
  late Day _day = _opened();

  Day _opened() {
    final today = ref.read(todayProvider);
    final day = widget.day ?? today;
    return day > today ? today : day;
  }

  @override
  void didUpdateWidget(DailyPage old) {
    super.didUpdateWidget(old);
    if (old.day != widget.day) _day = _opened();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final child = ref.watch(activeChildProvider).value;
    final today = ref.watch(todayProvider);
    final isToday = _day == today;
    return AppPage(
      title: child == null ? l10n.todayDailyTitle : l10n.dailyTitle(child.name),
      header: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Row(
          children: [
            IconButton(
              tooltip: l10n.dailyPreviousDay,
              color: Colors.white,
              icon: const Icon(Icons.chevron_left),
              onPressed: () => setState(() => _day = _day.addDays(-1)),
            ),
            Expanded(
              child: Text(
                isToday
                    ? l10n.dailyToday(context.formats.dayMonth(_day))
                    : context.formats.weekdayDate(_day),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: Colors.white),
              ),
            ),
            IconButton(
              tooltip: l10n.dailyNextDay,
              color: Colors.white,
              disabledColor: Colors.white38,
              icon: const Icon(Icons.chevron_right),
              onPressed: _day < today
                  ? () => setState(() => _day = _day.addDays(1))
                  : null,
            ),
          ],
        ),
      ),
      children: [
        ActiveChildContent(
          builder: (context, child) => AsyncContent(
            value: ref.watch(dayEntriesProvider(child.id)),
            builder: (entries) => _DailyForm(
              // Друг ден или дете е друг формуляр, с друга бележка.
              key: ValueKey((child.id, _day)),
              child: child,
              day: _day,
              isToday: isToday,
              entry: entryFor(entries, _day),
              parents: splitByParent(
                entries.where((e) => e.day == _day),
                ref.watch(recordStampProvider),
                context.l10n,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DailyForm extends ConsumerStatefulWidget {
  const _DailyForm({
    super.key,
    required this.child,
    required this.day,
    required this.isToday,
    required this.entry,
    required this.parents,
  });

  final Child child;
  final Day day;
  final bool isToday;

  /// Общият запис, ако и двамата родители имат свой. `null`, докато няма
  /// нито един отговор.
  final DayEntry? entry;

  /// Тук се променя само своят запис; общият не се записва обратно.
  final ({List<DayEntry> own, List<DayEntry> other, String who}) parents;

  @override
  ConsumerState<_DailyForm> createState() => _DailyFormState();
}

class _DailyFormState extends ConsumerState<_DailyForm> with SaveQueue {
  @override
  final SaveLog saveLog = SaveLog();
  final _noteKey = GlobalKey<AutosaveFieldState>();

  DayEntry? get _entry => widget.entry;
  DayEntry? get _own => latestRecord(widget.parents.own);
  late DayEntry? _other = mergedEntry(widget.parents.other);

  @override
  void didUpdateWidget(_DailyForm old) {
    super.didUpdateWidget(old);
    _other = mergedEntry(widget.parents.other);
  }

  /// Отговорът на другия родител, когато своят липсва или е различен.
  Widget _otherAnswer<T>(
    T? Function(DayEntry) read,
    String Function(T) labelOf,
  ) {
    final other = _other == null ? null : read(_other!);
    final own = _own == null ? null : read(_own!);
    return other == null || other == own
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Hint(
              context.l10n.dayStatusWho(widget.parents.who, labelOf(other)),
            ),
          );
  }

  @override
  Widget build(BuildContext context) =>
      SaveScope(log: saveLog, child: _form(context));

  Widget _form(BuildContext context) {
    final l10n = context.l10n;
    final childId = widget.child.id;
    final day = widget.day;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Hint(l10n.dailySavedHint),
        const SizedBox(height: 16),
        ..._episodes(),
        SectionTitle(l10n.dailyOverall),
        AdaptiveGrid(
          children: [
            for (final value in OverallState.values)
              ChoiceTile(
                label: l10n.overall(value),
                icon: value.symbol.icon,
                tone: value.symbol.tone,
                selected: _own?.overall == value,
                exclusive: true,
                onTap: () => _answer(
                  value,
                  (entry) => entry.overall,
                  (value) => DayEntriesCompanion(overall: Value(value)),
                ),
              ),
          ],
        ),
        _otherAnswer((entry) => entry.overall, l10n.overall),
        SectionTitle(l10n.dailyStates, hint: l10n.dailyStatesHint),
        for (final kind in StateKind.values)
          DayStateCard(childId: childId, day: day, kind: kind),
        SectionTitle(l10n.dailyManaged),
        _level(
          l10n.dailyWalking,
          (entry) => entry.walking,
          (value) => DayEntriesCompanion(walking: Value(value)),
        ),
        _level(
          l10n.dailySpeech,
          (entry) => entry.speech,
          (value) => DayEntriesCompanion(speech: Value(value)),
        ),
        _level(
          l10n.dailyEating,
          (entry) => entry.eating,
          (value) => DayEntriesCompanion(eating: Value(value)),
        ),
        _level(
          l10n.dailyMood,
          (entry) => entry.mood,
          (value) => DayEntriesCompanion(mood: Value(value)),
        ),
        SectionTitle(l10n.dailySleep),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _number(
                l10n.dailySleepHours,
                // „0,0“ прилича на липсващ отговор, а нощ без сън е отговор.
                textOf: (value) => value == 0
                    ? l10n.formatHours(0)
                    : context.formats.decimalHours(
                        Duration(minutes: (value * 60).round()),
                      ),
                first: 9,
                step: 0.5,
                max: 24,
                read: (entry) => entry.sleepHours,
                change: (value) =>
                    DayEntriesCompanion(sleepHours: Value(value?.toDouble())),
              ),
              const SizedBox(height: 8),
              _number(
                l10n.dailyAwakenings,
                textOf: (value) => '$value',
                first: 0,
                step: 1,
                max: 99,
                read: (entry) => entry.awakenings,
                change: (value) =>
                    DayEntriesCompanion(awakenings: Value(value?.toInt())),
              ),
            ],
          ),
        ),
        DailyDetailsCard(child: widget.child, day: day),
        SectionTitle(
          widget.isToday ? l10n.dailyFactorsToday : l10n.dailyFactorsDay,
          hint: l10n.dailyFactorsHint,
        ),
        FactorPicker(childId: childId, day: day),
        const SizedBox(height: 20),
        IntakesCard(childId: childId, day: day),
        SectionTitle(l10n.dailyNote),
        _otherAnswer((entry) => entry.note, (note) => note),
        _note(),
        PrimaryButton(label: l10n.commonDone, onPressed: _done),
        HistoryLink.day(childId: childId, day: day),
      ],
    );
  }

  List<Widget> _episodes() {
    final l10n = context.l10n;
    final day = widget.day;
    final status = _entry?.episodeStatus;
    final touching = episodesTouching(
      ref.watch(episodesProvider(widget.child.id)).value ?? const [],
      day,
      ref.watch(ruleContextProvider),
    );
    return [
      SectionTitle(
        widget.isToday ? l10n.dailyEpisodesToday : l10n.dailyEpisodesDay,
        hint: l10n.dailyRecorded(touching.length),
        first: true,
      ),
      if (status == EpisodeDayStatus.none && touching.isNotEmpty)
        NoticeBox(title: l10n.dailyConflict, body: l10n.dailyConflictBody),
      if (touching.isNotEmpty)
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              for (final (index, episode) in touching.indexed)
                EpisodeLine(episode, day: day, divider: index > 0),
            ],
          ),
        ),
      SegmentedChoice<EpisodeDayStatus>(
        label: l10n.dailyEpisodesToday,
        values: [
          for (final value in EpisodeDayStatus.values)
            // При записан пристъп „Нямаше“ не се предлага, но вече даден
            // такъв отговор се вижда, за да се поправи.
            if (value != EpisodeDayStatus.none ||
                touching.isEmpty ||
                status == EpisodeDayStatus.none)
              value,
        ],
        labelOf: (value) => switch (value) {
          EpisodeDayStatus.none => l10n.dailyStatusNone,
          EpisodeDayStatus.allRecorded => l10n.dailyStatusAll,
          EpisodeDayStatus.mayHaveMissed => l10n.dailyStatusMissed,
        },
        // Избрано е само своето; отговорът на другия родител е отдолу.
        selected: _own?.episodeStatus,
        onChanged: (value) => _answer(
          value,
          (entry) => entry.episodeStatus,
          (value) => DayEntriesCompanion(episodeStatus: Value(value)),
        ),
      ),
      if (_own?.episodeStatus == null)
        _otherAnswer((entry) => entry.episodeStatus, l10n.episodeDayStatus)
      else
        DayStatusConflict(childId: widget.child.id, day: day),
    ];
  }

  Widget _level(
    String title,
    UsualLevel? Function(DayEntry) read,
    DayEntriesCompanion Function(UsualLevel?) change,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title),
        const SizedBox(height: 5),
        SegmentedChoice<UsualLevel>(
          label: title,
          values: UsualLevel.values,
          labelOf: context.l10n.usualLevel,
          selected: _own == null ? null : read(_own!),
          onChanged: (value) => _answer(value, read, change),
        ),
        _otherAnswer(read, context.l10n.usualLevel),
      ],
    ),
  );

  /// Първото докосване дава [first], следващите го местят. [read] взима
  /// последното записано, за да се броят и бързите докосвания.
  Widget _number(
    String label, {
    required String Function(num) textOf,
    required num first,
    required num step,
    required num max,
    required num? Function(DayEntry) read,
    required DayEntriesCompanion Function(num?) change,
  }) {
    final repository = ref.read(dayEntriesRepositoryProvider);
    final (childId, day) = (widget.child.id, widget.day);
    final stamp = ref.read(recordStampProvider);
    void move(num by) => save(() async {
      final own = latestRecord(
        (await repository.forChild(childId))
            .where((e) => e.day == day && stamp.signs(e)),
      );
      final saved = own == null ? null : read(own);
      final next = saved == null ? first : (saved + by).clamp(0, max);
      await repository.save(childId, day, change(next));
    });
    final value = _own == null ? null : read(_own!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        NumberStepper(
          label: label,
          valueText: value == null ? null : textOf(value),
          onDecrease: value != null && value <= 0 ? null : () => move(-step),
          onIncrease: value != null && value >= max ? null : () => move(step),
        ),
        _otherAnswer(read, textOf),
        if (_own != null && read(_own!) != null)
          TextButton(
            onPressed: () => _save(change(null)),
            child: Text(context.l10n.dailyClear(label)),
          ),
      ],
    );
  }

  Widget _note() {
    final repository = ref.read(dayEntriesRepositoryProvider);
    final (childId, day) = (widget.child.id, widget.day);
    return AutosaveField(
      key: _noteKey,
      label: context.l10n.dailyNote,
      hint: context.l10n.dailyNoteHint,
      initial: _own?.note,
      onSave: (text) =>
          repository.save(childId, day, DayEntriesCompanion(note: Value(text))),
    );
  }

  Future<void> _save(DayEntriesCompanion values) {
    final repository = ref.read(dayEntriesRepositoryProvider);
    final (childId, day) = (widget.child.id, widget.day);
    return save(() => repository.save(childId, day, values));
  }

  /// Нов отговор или, при второ докосване на своя, изчистване.
  Future<void> _answer<T>(
    T value,
    T? Function(DayEntry) read,
    DayEntriesCompanion Function(T?) change,
  ) {
    final own = _own == null ? null : read(_own!);
    return _save(change(toggled(own, value)));
  }

  /// „Денят е записан“ се казва чак когато и бележката, и всички докосвания
  /// са в базата. Ако нещо не е, екранът остава.
  Future<void> _done() async {
    _noteKey.currentState?.flush();
    final saved = await saveLog.settle();
    if (!mounted) return;
    final l10n = context.l10n;
    if (!saved) {
      showMessage(context, l10n.episodeNotSavedStay);
      return;
    }
    showMessage(
      context,
      _entry?.episodeStatus == null
          ? l10n.dailySavedUnconfirmed
          : l10n.dailySaved,
    );
    context.canPop() ? context.pop() : context.go(TodayRoutes.today);
  }
}
