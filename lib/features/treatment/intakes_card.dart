// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../details/intake_details.dart';
import 'given_dose.dart';
import 'intake_actions.dart';
import 'intake_sheet.dart';
import 'intake_slots.dart';
import 'plan_actions.dart' show Undo;
import 'plan_text.dart';
import 'treatment_routes.dart';

/// Карта с приемите за [day]. Краткият вид е за „Днес“: „Дадено“ и „Пропуснато“,
/// а след отметката само тя. Пълният е за дневния запис: и „Друго“, и „Всичко е
/// дадено“.
///
/// „Пропуснато“ е само по един прием. За цял час наведнъж го няма: сбъркано до
/// „Всички дадени“, то би показало дадени дози като недадени и би подвело към
/// второ даване.
class IntakesCard extends ConsumerWidget {
  const IntakesCard({
    super.key,
    required this.childId,
    required this.day,
    this.time,
    this.hideWhenEmpty = false,
    bool? compact,
  }) : compact = compact ?? hideWhenEmpty;

  final String childId;
  final Day day;

  /// Само приемите в този час; `null` е целият ден.
  final ClockTime? time;

  /// За „Днес“: без план за деня картата изобщо не се показва.
  final bool hideWhenEmpty;

  /// Без изрична стойност кратък е този, който се крие, когато е празен.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(planItemsProvider(childId));
    final changes = ref.watch(planChangesProvider(childId));
    final intakes = ref.watch(intakesProvider(childId));
    for (final part in [items, changes, intakes]) {
      if (!part.hasValue) {
        return hideWhenEmpty && !part.hasError
            ? const SizedBox.shrink()
            : AsyncContent(value: part, builder: (_) => const SizedBox());
      }
    }
    final l10n = context.l10n;
    final slots = [
      for (final slot in intakeSlots(
        l10n,
        items: items.requireValue,
        changes: changes.requireValue,
        intakes: intakes.requireValue,
        day: day,
      ))
        if (this.time == null || slot.time == this.time) slot,
    ];
    final today = ref.watch(todayProvider);
    final now = ref.watch(ruleContextProvider);
    final time = now.zone.momentAt(now.now).time;
    final yesterday = today.addDays(-1);
    // След полунощ „Днес“ е нов ден, а вечерният прием може да чака отметка.
    final late = compact && day == today && time.compareTo(_lateUntil) < 0
        ? intakeSlots(
                l10n,
                items: items.requireValue,
                changes: changes.requireValue,
                intakes: intakes.requireValue,
                day: yesterday,
              )
              .where(
                (slot) =>
                    slot.intake == null &&
                    slot.time != null &&
                    slot.time!.compareTo(_lateFrom) >= 0,
              )
              .length
        : 0;
    if (slots.isEmpty && late == 0 && hideWhenEmpty) {
      return const SizedBox.shrink();
    }

    final due = [
      for (final slot in slots)
        if (slot.intake == null &&
            (day < today ||
                slot.time == null ||
                slot.time!.compareTo(time) <= 0))
          slot,
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            compact ? l10n.treatmentIntakesToday : l10n.treatmentIntakes,
            // При едър текст мястото е за думите.
            icon: isLargeText(context) ? null : Icons.medication_outlined,
            tone: BadgeTone.green,
          ),
          if (late > 0)
            SecondaryButton(
              label: l10n.treatmentLateDoses(late),
              icon: Icons.history,
              onPressed: () => context.push(TreatmentRoutes.intakes(yesterday)),
            ),
          if (slots.isEmpty) Hint(l10n.treatmentIntakesEmpty),
          for (final group in _byTime(slots)) ...[
            _HourHeader(group: group, day: day),
            for (final (index, slot) in group.indexed)
              _SlotRow(
                slot: slot,
                day: day,
                divider: index > 0,
                compact: compact,
              ),
          ],
          // За един час същото е вече до самия час.
          if (!compact && this.time == null && due.length > 1) ...[
            const SizedBox(height: 10),
            SecondaryButton(
              label: due.length < slots.where((s) => s.intake == null).length
                  ? l10n.treatmentAllGivenSoFar
                  : l10n.treatmentAllGiven,
              onPressed: () =>
                  _mark(context, ref, due, day, IntakeStatus.given),
            ),
          ],
        ],
      ),
    );
  }
}

/// Приемите в един час, по ред на часовете.
List<List<IntakeSlot>> _byTime(List<IntakeSlot> slots) {
  final groups = <ClockTime?, List<IntakeSlot>>{};
  for (final slot in slots) {
    groups.putIfAbsent(slot.time, () => []).add(slot);
  }
  return groups.values.toList();
}

/// Часът и „Всички дадени“ за още неотбелязаните в него.
class _HourHeader extends ConsumerWidget {
  const _HourHeader({required this.group, required this.day});

  final List<IntakeSlot> group;
  final Day day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final time = group.first.time;
    final label = time == null
        ? l10n.treatmentAllDay
        : context.formats.time(time);
    final open = [
      for (final slot in group)
        if (slot.intake == null) slot,
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: AppColors.of(context).primaryText),
            ),
          ),
          if (group.length > 1 && open.isNotEmpty)
            Semantics(
              button: true,
              label: '$label: ${l10n.treatmentHourGiven}',
              excludeSemantics: true,
              onTap: () => _mark(context, ref, open, day, IntakeStatus.given),
              child: TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () =>
                    _mark(context, ref, open, day, IntakeStatus.given),
                child: Text(l10n.treatmentHourGiven),
              ),
            ),
        ],
      ),
    );
  }
}

class _SlotRow extends ConsumerWidget {
  const _SlotRow({
    required this.slot,
    required this.day,
    required this.divider,
    required this.compact,
  });

  final IntakeSlot slot;
  final Day day;
  final bool divider;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final intake = slot.intake;
    final time = slot.time == null
        ? l10n.treatmentAllDay
        : context.formats.time(slot.time!);
    void edit() => showIntakeSheet(context, slot: slot, day: day);
    final status = intake?.status;

    Widget pill(
      String label, {
      required bool selected,
      required VoidCallback onTap,
      IntakeStatus? shows,
    }) => Semantics(
      button: true,
      selected: selected,
      label: '${slot.item.name}, $time: $label',
      excludeSemantics: true,
      onTap: onTap,
      child: ChoicePill(
        label: label,
        selected: selected,
        selectedIcon: shows?.symbol.icon ?? Icons.check,
        onTap: onTap,
      ),
    );

    /// Едно докосване записва, но само при непопълнен прием. Отбелязаното не се
    /// сменя и не се маха с едно, може би случайно докосване: отваря се листът.
    Widget direct(IntakeStatus value) => pill(
      l10n.intakeStatus(value),
      selected: status == value,
      shows: value,
      onTap: status == null
          ? () => _mark(context, ref, [slot], day, value)
          : edit,
    );

    final row = AppListRow(
      divider: divider,
      title: slot.item.name,
      subtitle: [
        [
          ?slot.dose,
          if (slot.total > 1) l10n.treatmentDoseOf(slot.number, slot.total),
        ].join(', '),
        if (intake != null) ?_actual(context, intake),
        // При двама причината е до името на всеки.
        if (intake != null && slot.marks.length < 2)
          ?l10n.intakeDetails(intake),
        if (slot.marks.length > 1) _marks(context, ref),
      ].where((line) => line.isNotEmpty).join('\n'),
      trailing: compact && status != null
          ? pill(
              l10n.intakeStatus(status),
              selected: true,
              shows: status,
              onTap: edit,
            )
          : null,
      onTap: edit,
    );
    if (compact && status != null) return row;
    final isOther =
        status != null &&
        status != IntakeStatus.given &&
        status != IntakeStatus.missed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        if (intake == null) const _NoRecord(),
        ChipWrap(
          children: [
            direct(IntakeStatus.given),
            direct(IntakeStatus.missed),
            if (!compact)
              pill(
                isOther ? l10n.intakeStatus(status) : l10n.treatmentOtherStatus,
                selected: isOther,
                shows: isOther ? status : null,
                onTap: edit,
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  /// „отбелязано от двама: Дадено 08:05; Пропуснато 08:20“. Без реален час
  /// стои кога е записано.
  String _marks(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final zone = ref.read(dayZoneProvider);
    final stamp = ref.watch(recordStampProvider);
    return l10n.treatmentMarkedByTwo(
      [
        for (final mark in slot.marks)
          [
            l10n.intakeStatus(mark.status),
            context.formats.time(
              mark.takenAt == null
                  ? zone.momentAt(mark.createdAt).time
                  : Moment(mark.takenAt!, mark.takenAtOffset ?? 0).time,
            ),
            if (mark.actualAmount case final amount?)
              l10n.amountText(amount)
            else if (slot.detailsDiffer)
              ?_doseOf(l10n, mark),
            ?l10n.intakeDetails(mark),
            '(${markOwner(l10n, stamp, mark)})',
          ].join(' '),
      ].join('; '),
    );
  }

  /// „5 ml (1 mg/ml)“ от самата отметка.
  String? _doseOf(AppLocalizations l10n, Intake mark) {
    final strength = mark.doseConcentration;
    return switch (l10n.doseText(mark.dose)) {
      final dose? => strength == null ? dose : '$dose ($strength)',
      null => slot.planDose,
    };
  }

  /// „в 20:15, 2 ml“: само ако е въведено нещо различно от плана.
  String? _actual(BuildContext context, Intake intake) {
    final l10n = context.l10n;
    final taken = switch (intake.takenAt) {
      final at? => Moment(at, intake.takenAtOffset ?? 0),
      null => null,
    };
    final parts = [
      if (taken != null)
        l10n.treatmentActualAt(
          [
            if (taken.day != day) context.formats.shortDate(taken.day),
            context.formats.time(taken.time),
          ].join(', '),
        ),
      if (intake.actualAmount case final amount?) l10n.amountText(amount),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }
}

/// „Няма запис“: приемът не е попълнен. Личи по знака и думите, не по цвета, и
/// никога не се чете като „пропуснато“.
class _NoRecord extends StatelessWidget {
  const _NoRecord();

  @override
  Widget build(BuildContext context) {
    final color = AppColors.of(context).ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.pending_outlined, size: 20, color: color),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              context.l10n.treatmentNoRecord,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: color, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}

/// Късен прием от вчера, който може да се отбелязва и след полунощ.
const _lateFrom = ClockTime(18, 0);
const _lateUntil = ClockTime(12, 0);

/// Отбелязва [slots] направо от картата: дадено по план или пропуснато.
/// Реалният час не се измисля: остава празен. За час, който не е дошъл, първо
/// пита.
Future<void> _mark(
  BuildContext context,
  WidgetRef ref,
  List<IntakeSlot> slots,
  Day day,
  IntakeStatus status,
) async {
  final l10n = context.l10n;
  final actions = ref.read(intakeActionsProvider);
  if (slots.any((slot) => isIntakeAhead(ref, day, slot.time)) &&
      !await confirmAhead(context, slots.first.time!)) {
    return;
  }
  final ({List<IntakeSlot> marked, List<Intake> found, Undo undo}) result;
  try {
    result = await actions.markEmpty(slots, day, status);
  } on Object {
    if (context.mounted) showMessage(context, l10n.commonSaveError);
    return;
  }
  if (!context.mounted) return;
  if (result.marked.isEmpty) {
    // Междувременно вече е отбелязан. За един прием се отваря листът с
    // отговора; при няколко те вече се виждат в картата.
    if (slots.length == 1) {
      await showIntakeSheet(
        context,
        slot: _found(ref, slots.single, day, result.found),
        day: day,
      );
    }
    return;
  }
  showMessage(
    context,
    savedDosesText(context, result.marked, status),
    onUndo: result.undo,
  );
}

/// [slot] с отметките от базата: екранът още не ги е показал.
IntakeSlot _found(
  WidgetRef ref,
  IntakeSlot slot,
  Day day,
  List<Intake> found,
) => intakeSlots(
  ref.context.l10n,
  items: [
    for (final item
        in ref.read(planItemsProvider(slot.item.childId)).value ??
            const <PlanItem>[])
      if (item.id == slot.item.id) item,
  ],
  changes: ref.read(planChangesProvider(slot.item.childId)).value ?? const [],
  intakes: found,
  day: day,
).firstWhere((other) => other.time == slot.time, orElse: () => slot);
