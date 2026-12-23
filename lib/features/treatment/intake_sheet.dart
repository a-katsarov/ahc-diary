// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../details/intake_details.dart';
import 'form_fields.dart';
import 'given_dose.dart';
import 'intake_actions.dart';
import 'intake_slots.dart';
import 'plan_actions.dart' show Undo;
import 'plan_text.dart';

/// Какво стана с един прием: статус, реален час и количество.
Future<void> showIntakeSheet(
  BuildContext context, {
  required IntakeSlot slot,
  required Day day,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (sheet) => _IntakeSheet(slot: slot, day: day, page: context),
);

/// Пита преди отметка за час, който не е дошъл.
Future<bool> confirmAhead(BuildContext context, ClockTime time) => confirm(
  context,
  title: context.l10n.treatmentAheadTitle(context.formats.time(time)),
  body: context.l10n.treatmentAheadBody,
  confirmLabel: context.l10n.treatmentAheadConfirm,
);

/// „Записано: Име, 08:00, пропуснато“ или „Записано: 08:00, 3 приема, дадено“.
/// Отговорът е в текста, за да личи и докоснат по погрешка съседен бутон.
String savedDosesText(
  BuildContext context,
  List<IntakeSlot> slots,
  IntakeStatus status,
) {
  final l10n = context.l10n;
  final times = {for (final slot in slots) slot.time};
  final time = times.length > 1
      ? null
      : times.first == null
      ? l10n.treatmentAllDay
      : context.formats.time(times.first!);
  return l10n.treatmentSavedDose(
    [
      if (slots.length == 1) slots.first.item.name,
      ?time,
      if (slots.length > 1) l10n.treatmentDoseCount(slots.length),
      l10n.intakeStatus(status).toLowerCase(),
    ].join(', '),
  );
}

extension IntakeStatusSymbol on IntakeStatus {
  Symbol get symbol => switch (this) {
    IntakeStatus.given => (icon: Icons.check, tone: BadgeTone.green),
    IntakeStatus.partly => (icon: Icons.contrast, tone: BadgeTone.blue),
    IntakeStatus.missed => (icon: Icons.close, tone: BadgeTone.slate),
    IntakeStatus.vomited => (icon: Icons.undo, tone: BadgeTone.plum),
    IntakeStatus.later => (icon: Icons.schedule, tone: BadgeTone.navy),
    IntakeStatus.unknown => (icon: Icons.help_outline, tone: BadgeTone.slate),
  };

  /// Нещо е дадено, затова има реален час и количество.
  bool get hasActual =>
      this != IntakeStatus.missed && this != IntakeStatus.unknown;
}

class _IntakeSheet extends ConsumerStatefulWidget {
  const _IntakeSheet({
    required this.slot,
    required this.day,
    required this.page,
  });

  final IntakeSlot slot;
  final Day day;

  /// Екранът под листа: там се показва съобщението.
  final BuildContext page;

  @override
  ConsumerState<_IntakeSheet> createState() => _IntakeSheetState();
}

class _IntakeSheetState extends ConsumerState<_IntakeSheet> {
  late IntakeStatus? _status = widget.slot.intake?.status;
  late final _amount = TextEditingController(
    text: widget.slot.intake?.actualAmount,
  );
  late ClockTime? _time = switch (widget.slot.intake?.takenAt) {
    final at? => Moment(at, widget.slot.intake!.takenAtOffset ?? 0).time,
    null => null,
  };

  /// Даден е след полунощ: реалният час е на следващия ден.
  late bool _nextDay = switch (widget.slot.intake?.takenAt) {
    final at? =>
      Moment(at, widget.slot.intake!.takenAtOffset ?? 0).day > widget.day,
    null => false,
  };

  /// Само своята отметка: отговорът на другия родител не става свой.
  late final _details = IntakeDetailsDraft(
    latestRecord(widget.slot.marks.where(ref.read(recordStampProvider).signs)),
    lookupAppLocalizations(Locale(ref.read(settingsProvider).language.code)),
  );
  bool _checked = false;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _details.dispose();
    super.dispose();
  }

  Moment? get _takenAt => _time == null
      ? null
      : ref
            .read(dayZoneProvider)
            .momentOf(_nextDay ? widget.day.addDays(1) : widget.day, _time!);

  bool get _isAhead =>
      (_status?.hasActual ?? false) &&
      (_takenAt?.utc.isAfter(ref.read(clockProvider)().toUtc()) ?? false);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final slot = widget.slot;
    final stamp = ref.watch(recordStampProvider);
    // Само чужди отметки: оттук няма какво да се махне.
    final others = slot.marks.any((mark) => stamp.signs(mark))
        ? const <Intake>[]
        : slot.marks;
    final text = Theme.of(context).textTheme;
    final time = slot.time == null
        ? l10n.treatmentAllDay
        : context.formats.time(slot.time!);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(slot.item.name, style: text.titleLarge),
          ),
          const SizedBox(height: 4),
          Hint(context.formats.weekdayDate(widget.day)),
          Hint(l10n.treatmentPlanned([time, ?slot.planDose].join(', '))),
          const SizedBox(height: 16),
          AdaptiveGrid(
            minWidth: 148,
            children: [
              for (final status in IntakeStatus.values)
                ChoiceTile(
                  label: l10n.intakeStatus(status),
                  icon: status.symbol.icon,
                  tone: status.symbol.tone,
                  selected: _status == status,
                  exclusive: true,
                  onTap: () => setState(() => _status = status),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (_status?.hasActual ?? false) ...[
            PickerLabel(
              label: l10n.treatmentActualTime,
              builder: (label) => TimeField(
                label: label,
                value: _time,
                initial: slot.time ?? const ClockTime(12, 0),
                errorText: _checked && _isAhead
                    ? l10n.treatmentTimeAhead
                    : null,
                onChanged: (time) => setState(() => _time = time),
              ),
            ),
            if (_time != null) ...[
              SegmentedChoice(
                label: l10n.treatmentActualDay,
                values: const [false, true],
                labelOf: (next) => next
                    ? l10n.treatmentNextDayAt(
                        context.formats.shortDate(widget.day.addDays(1)),
                      )
                    : l10n.treatmentSameDayAt(
                        context.formats.shortDate(widget.day),
                      ),
                selected: _nextDay,
                onChanged: (next) => setState(() => _nextDay = next),
              ),
              const SizedBox(height: 16),
            ],
            FormTextField(
              label: l10n.treatmentActualAmount,
              suffix: _planUnit(l10n),
              hint: l10n.treatmentActualHint,
              controller: _amount,
              checkNumbers: true,
              maxLength: 60,
              onChanged: (_) => setState(() {}),
            ),
          ],
          if (ref
                  .watch(childrenProvider)
                  .value
                  ?.where((child) => child.id == slot.item.childId)
                  .firstOrNull
              case final child?)
            IntakeDetailsFields(
              child: child,
              draft: _details,
              status: _status,
              onChanged: () => setState(() {}),
              others: [
                for (final mark in slot.marks)
                  if (!stamp.signs(mark))
                    (who: markOwner(l10n, stamp, mark), intake: mark),
              ],
            ),
          PrimaryButton(
            label: l10n.commonSave,
            onPressed: _saving ? null : _save,
          ),
          if (others.isNotEmpty)
            Hint(
              l10n.treatmentMarkedByOther(
                others.first.author ?? l10n.treatmentOtherParent,
              ),
            )
          else if (slot.intake != null)
            SecondaryButton(
              label: l10n.treatmentClearMark,
              onPressed: _saving ? null : () => _write(null),
            ),
        ],
      ),
    );
  }

  /// Реалният час е много преди планирания, а на следващия ден вече е минал:
  /// 00:20 за прием в 23:30 почти сигурно е след полунощ.
  bool get _looksLikeNextDay {
    final planned = widget.slot.time, actual = _time;
    if (planned == null || actual == null || _nextDay) return false;
    if (!(_status?.hasActual ?? false)) return false;
    if (planned.minutesOfDay - actual.minutesOfDay < 6 * 60) return false;
    return !ref
        .read(dayZoneProvider)
        .momentOf(widget.day.addDays(1), actual)
        .utc
        .isAfter(ref.read(clockProvider)().toUtc());
  }

  Future<bool?> _askNextDay() {
    final l10n = context.l10n, formats = context.formats;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(
          l10n.treatmentWhichDay(formats.time(_time!)),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(l10n.treatmentPlanned(formats.time(widget.slot.time!))),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.treatmentNextDayAt(formats.shortDate(widget.day.addDays(1))),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.treatmentSameDayAt(formats.shortDate(widget.day))),
          ),
        ],
      ),
    );
  }

  /// Мярката от плана: стои до полето и се пише, ако е въведено само число.
  String? _planUnit(AppLocalizations l10n) {
    final item = widget.slot.item;
    final amount = item.amountAt(widget.slot.time);
    if (amount == null) return null;
    return item.unit == null
        ? splitAmount(amount).unit
        : l10n.doseUnit(item.unit!);
  }

  String? _actualAmount(AppLocalizations l10n) {
    final text = textOrNull(_amount);
    if (text == null) return null;
    final number = tidyNumber(text);
    return isNumber(number) ? [number, ?_planUnit(l10n)].join(' ') : text;
  }

  Future<void> _save() async {
    setState(() => _checked = true);
    if (_status == null) {
      // Съобщение долу би останало под листа.
      return _explain(context.l10n.treatmentStatusMissing);
    }
    if (_isAhead) return;
    // Въпросът за двусмисленото число стои под полето.
    if (_status!.hasActual && ambiguousNumber(_amount.text) != null) return;
    if (_looksLikeNextDay) {
      final next = await _askNextDay();
      if (next == null || !mounted) return;
      setState(() => _nextDay = next);
    }
    if (!mounted) return;
    if (isIntakeAhead(ref, widget.day, widget.slot.time) &&
        !await confirmAhead(context, widget.slot.time!)) {
      return;
    }
    if (!mounted) return;
    await _write(_status);
  }

  Future<void> _explain(String text) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.commonClose),
        ),
      ],
    ),
  );

  Future<void> _write(IntakeStatus? status) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final message = status == null
        ? l10n.treatmentCleared
        : savedDosesText(context, [widget.slot], status);
    final hasActual = status?.hasActual ?? false;
    setState(() => _saving = true);
    final Undo undo;
    try {
      undo = await ref
          .read(intakeActionsProvider)
          .mark(
            [widget.slot],
            widget.day,
            status,
            takenAt: hasActual ? _takenAt : null,
            actualAmount: hasActual ? _actualAmount(l10n) : null,
            missedReason: _details.missedReasonFor(status),
            givenBy: _details.givenByFor(status),
          );
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      return _explain(l10n.commonSaveError);
    }
    if (!mounted) return;
    navigator.pop();
    if (!widget.page.mounted) return;
    showMessage(widget.page, message, onUndo: undo);
  }
}
