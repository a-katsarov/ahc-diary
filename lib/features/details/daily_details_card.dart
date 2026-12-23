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
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../daily/other_parent.dart';
import '../episode/save_queue.dart';
import 'detail.dart';

/// Полетата по желание за деня: само включените за детето и тези, на които
/// вече е отговорено. Без нито едно не заема място.
///
/// В екрана на деня стои под `SaveScope`, за да го изчака „Готово“.
class DailyDetailsCard extends ConsumerStatefulWidget {
  const DailyDetailsCard({super.key, required this.child, required this.day});

  final Child child;
  final Day day;

  @override
  ConsumerState<DailyDetailsCard> createState() => _DailyDetailsCardState();
}

class _DailyDetailsCardState extends ConsumerState<DailyDetailsCard>
    with SaveQueue {
  /// Общият запис, своят и този на другия родител.
  DayEntry? _entry, _own, _other;
  String _who = '';

  @override
  Widget build(BuildContext context) => AsyncContent(
    value: ref.watch(dayEntriesProvider(widget.child.id)),
    builder: (entries) {
      final parents = splitByParent(
        entries.where((e) => e.day == widget.day),
        ref.watch(recordStampProvider),
        context.l10n,
      );
      _entry = entryFor(entries, widget.day);
      _own = latestRecord(parents.own);
      _other = mergedEntry(parents.other);
      _who = parents.who;
      return _fields();
    },
  );

  Widget _fields() {
    final l10n = context.l10n;
    final fields = [
      for (final detail in Detail.values)
        if (detail.group == DetailGroup.daily &&
            (widget.child.shows(detail) ||
                (_entry != null && _valueOf(_entry!, detail) != null)))
          detail,
    ];
    if (fields.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.detailsDailyTitle, hint: l10n.detailsDailyHint),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, detail) in fields.indexed) ...[
                if (index > 0) const Divider(height: 28),
                _field(l10n, detail),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static Object? _valueOf(DayEntry entry, Detail detail) => switch (detail) {
    Detail.fatigue => entry.fatigue,
    Detail.pain => entry.pain,
    Detail.falls => entry.falls,
    Detail.choking => entry.choking,
    Detail.bowelMovement => entry.bowelMovement,
    Detail.vomiting => entry.vomiting,
    _ => null,
  };

  Widget _field(AppLocalizations l10n, Detail detail) => switch (detail) {
    Detail.fatigue => _grade(
      detail,
      (entry) => entry.fatigue,
      (value) => DayEntriesCompanion(fatigue: Value(value)),
    ),
    Detail.pain => _grade(
      detail,
      (entry) => entry.pain,
      (value) => DayEntriesCompanion(pain: Value(value)),
    ),
    Detail.falls => _count(
      l10n.detailsFallsCount,
      (entry) => entry.falls,
      (value) => DayEntriesCompanion(falls: Value(value)),
    ),
    Detail.choking => _count(
      l10n.detailsChokingCount,
      (entry) => entry.choking,
      (value) => DayEntriesCompanion(choking: Value(value)),
    ),
    Detail.bowelMovement => _yesNo(
      detail,
      (entry) => entry.bowelMovement,
      (value) => DayEntriesCompanion(bowelMovement: Value(value)),
    ),
    Detail.vomiting => _yesNo(
      detail,
      (entry) => entry.vomiting,
      (value) => DayEntriesCompanion(vomiting: Value(value)),
    ),
    _ => const SizedBox.shrink(),
  };

  Widget _titled(Detail detail, Widget choice, Widget other) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(context.l10n.detail(detail)),
      const SizedBox(height: 6),
      choice,
      other,
    ],
  );

  Widget _grade(
    Detail detail,
    StateGrade? Function(DayEntry) read,
    DayEntriesCompanion Function(StateGrade?) change,
  ) => _titled(
    detail,
    Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.detail(detail),
      child: AdaptiveGrid(
        children: [
          for (final value in StateGrade.values)
            ChoiceTile(
              label: context.l10n.stateGrade(value),
              icon: value.symbol.icon,
              tone: value.symbol.tone,
              selected: _own != null && read(_own!) == value,
              exclusive: true,
              onTap: () => _answer(value, read, change),
            ),
        ],
      ),
    ),
    _otherAnswer(read, context.l10n.stateGrade),
  );

  Widget _yesNo(
    Detail detail,
    Answer? Function(DayEntry) read,
    DayEntriesCompanion Function(Answer?) change,
  ) => _titled(
    detail,
    SegmentedChoice<Answer>(
      label: context.l10n.detail(detail),
      values: const [Answer.yes, Answer.no, Answer.unknown],
      labelOf: context.l10n.answer,
      selected: _own == null ? null : read(_own!),
      onChanged: (value) => _answer(value, read, change),
    ),
    _otherAnswer(read, context.l10n.answer),
  );

  /// Първото „+“ е едно падане, а първото „−“ казва, че не е имало.
  Widget _count(
    String label,
    int? Function(DayEntry) read,
    DayEntriesCompanion Function(int?) change,
  ) {
    final value = _own == null ? null : read(_own!);
    void move(int by) {
      final repository = ref.read(dayEntriesRepositoryProvider);
      final stamp = ref.read(recordStampProvider);
      final (childId, day) = (widget.child.id, widget.day);
      save(() async {
        final entry = latestRecord(
          (await repository.forChild(childId))
              .where((e) => e.day == day && stamp.signs(e)),
        );
        final saved = entry == null ? null : read(entry);
        await repository.save(
          childId,
          day,
          change(((saved ?? 0) + by).clamp(0, 99)),
        );
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        NumberStepper(
          label: label,
          valueText: value?.toString(),
          onDecrease: value != null && value <= 0 ? null : () => move(-1),
          onIncrease: value != null && value >= 99 ? null : () => move(1),
        ),
        _otherAnswer(read, (value) => '$value'),
        if (_own != null && read(_own!) != null)
          TextButton(
            onPressed: () => _save(change(null)),
            child: Text(context.l10n.dailyClear(label)),
          ),
      ],
    );
  }

  /// Отговорът на другия родител, когато своят липсва или е различен.
  Widget _otherAnswer<T>(
    T? Function(DayEntry) read,
    String Function(T) labelOf,
  ) {
    final other = _other == null ? null : read(_other!);
    final own = _own == null ? null : read(_own!);
    if (other == null || other == own) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Hint(context.l10n.dayStatusWho(_who, labelOf(other))),
    );
  }

  Future<bool> _save(DayEntriesCompanion values) {
    final repository = ref.read(dayEntriesRepositoryProvider);
    final (childId, day) = (widget.child.id, widget.day);
    return save(() => repository.save(childId, day, values));
  }

  /// Избран е само своят отговор; второ докосване го изчиства. Отговорът на
  /// другия родител се чете отдолу и не се променя.
  void _answer<T>(
    T value,
    T? Function(DayEntry) read,
    DayEntriesCompanion Function(T?) change,
  ) {
    final own = _own == null ? null : read(_own!);
    _save(change(own == value ? null : value));
  }
}
