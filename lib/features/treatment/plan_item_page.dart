// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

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
import '../details/history_link.dart';
import '../details/oxygen_details.dart';
import '../details/photo_card.dart';
import '../details/product_details.dart';
import 'form_fields.dart';
import 'given_dose.dart';
import 'plan_actions.dart';
import 'plan_labels.dart';
import 'plan_text.dart';
import 'treatment_routes.dart';

/// Добавяне и промяна на продукт от плана. Без [planItemId] е за ново.
class PlanItemPage extends ConsumerWidget {
  const PlanItemPage({super.key, this.planItemId, this.role});

  final String? planItemId;

  /// Избраното предварително при нов ред.
  final PlanRole? role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final child = ref.watch(activeChildProvider).value;
    final items = child == null
        ? null
        : ref.watch(planItemsProvider(child.id)).value;
    final item = items?.where((item) => item.id == planItemId).firstOrNull;
    return AppPage(
      title: planItemId == null
          ? l10n.treatmentAddTitle
          : item?.name ?? l10n.treatmentEditTitle,
      children: [
        ActiveChildContent(
          builder: (context, child) => planItemId == null
              ? _PlanItemForm(
                  child: child,
                  item: null,
                  role: role,
                  history: const [],
                )
              : AsyncContent(
                  value: ref.watch(planItemsProvider(child.id)),
                  builder: (_) => item == null
                      ? NoticeBox(title: l10n.commonLoadError)
                      : AsyncContent(
                          value: ref.watch(planChangesProvider(child.id)),
                          builder: (changes) => _PlanItemForm(
                            key: ValueKey(item.id),
                            child: child,
                            item: item,
                            successor: items
                                ?.where((i) => i.continuesId == item.id)
                                .firstOrNull,
                            predecessor: items
                                ?.where((i) => i.id == item.continuesId)
                                .firstOrNull,
                            history: [
                              for (final change in changes)
                                if (change.planItemId == item.id) change,
                            ],
                          ),
                        ),
                ),
        ),
      ],
    );
  }
}

/// Полетата, които имат смисъл за всяка категория.
extension _Fields on PlanCategory {
  bool get hasAmount =>
      this != PlanCategory.oxygen && this != PlanCategory.measure;

  bool get needsAmount =>
      this == PlanCategory.medicine ||
      this == PlanCategory.supplement ||
      this == PlanCategory.cbd;

  bool get hasStrength => hasAmount && this != PlanCategory.diet;

  /// Марката на лекарството е в името му.
  bool get hasBrand => hasAmount && this != PlanCategory.medicine;

  bool get isPrescribed =>
      this == PlanCategory.medicine || this == PlanCategory.oxygen;
}

const _ongoingCategories = [
  PlanCategory.medicine,
  PlanCategory.supplement,
  PlanCategory.cbd,
  PlanCategory.diet,
  PlanCategory.other,
];
const _episodeCategories = [
  PlanCategory.medicine,
  PlanCategory.oxygen,
  PlanCategory.measure,
];

/// Последната възможност в списъка с мерки: мярка с думите на родителя.
const _otherUnit = 'other';

class _PlanItemForm extends ConsumerStatefulWidget {
  const _PlanItemForm({
    super.key,
    required this.child,
    required this.item,
    required this.history,
    this.role,
    this.successor,
    this.predecessor,
  });

  final PlanRole? role;

  /// Редът, с който спреният е започнат отново.
  final PlanItem? successor;

  /// Спреният ред, който този продължава: не може да започне преди края му.
  final PlanItem? predecessor;
  final Child child;
  final PlanItem? item;
  final List<PlanChange> history;

  @override
  ConsumerState<_PlanItemForm> createState() => _PlanItemFormState();
}

class _PlanItemFormState extends ConsumerState<_PlanItemForm> {
  late final PlanItem? _item = widget.item;
  late final _split = splitAmount(
    _item?.amount ?? (_item == null ? '' : _amountsOf(_item).firstOrNull ?? ''),
  );

  late final _firstRole = _item?.role ?? widget.role;
  late PlanRole? _role = _firstRole;
  late PlanCategory? _category = _item?.category;
  late final _name = TextEditingController(text: _item?.name);
  late final _amount = TextEditingController(
    text: _item?.amount == null ? null : _split.number,
  );
  late final _unitText = TextEditingController(text: _split.unit);
  late final _strength = TextEditingController(text: _item?.concentration);
  late final _brand = TextEditingController(text: _item?.brandAndBatch);
  late final _flow = TextEditingController(text: _item?.flow);
  late final _minutes = TextEditingController(text: _item?.minutes);
  late final _whenToGive = TextEditingController(text: _item?.whenToGive);
  late final _repeat = TextEditingController(text: _item?.repeatRule);
  late final _prescribedBy = TextEditingController(text: _item?.prescribedBy);
  final _changeReason = TextEditingController();
  final _stopReason = TextEditingController();

  /// `DoseUnit`, [_otherUnit] или `null`.
  late Object? _unit = _item?.unit ?? (_split.unit == null ? null : _otherUnit);
  late GivingRoute? _route = _item?.route;
  late CbdType? _cbdType = _item?.cbdType;
  late FoodRule? _food = _item?.food;
  late OxygenDevice? _device = _item?.oxygenDevice;
  late OxygenSource? _source = _item?.oxygenSource;

  /// По един ред за всеки прием на ден; `null`, докато родителят не избере
  /// колко са, празно за „без час“.
  late List<_DoseRow>? _doses = _item == null
      ? null
      : [
          for (final (index, time) in _item.times.indexed)
            _DoseRow(time, _amountsOf(_item).elementAtOrNull(index)),
        ];
  late bool? _sameAmount = _item == null || _item.times.length < 2
      ? null
      : _amountsOf(_item).isEmpty;

  /// Всеки ден или избрани дни; `null`, докато родителят не избере.
  late bool? _everyDay = _item == null ? null : draftOf(_item).weekdays == '';
  late Set<int> _weekdays = parseWeekdays(
    _item == null ? '' : draftOf(_item).weekdays,
  );

  /// Без часове няма какво да напомня; с часове е включено, както в мокъпа.
  late bool _reminder = _item == null || _item.times.isEmpty || _item.reminder;
  late Day? _startedOn = _item?.startedOn;

  /// Истинска промяна или поправка; `null`, докато родителят не избере.
  bool? _isRealChange;
  Day? _changedOn;
  Day? _stoppedOn;
  Day? _resumedOn;

  late bool _keepsGoing = _item?.doNotStopAbruptly ?? false;

  bool _checked = false;
  bool _checkedStop = false;
  bool _checkedResume = false;
  bool _saving = false;
  bool _saved = false;

  /// Форма, капки и срок. Езикът е от настройките: при създаването му екранът
  /// още няма достъп до преводите.
  late final _details = ProductDetailsDraft(
    _item,
    lookupAppLocalizations(Locale(ref.read(settingsProvider).language.code)),
  );

  late final PlanDraft _original = _draft;
  late final List<TextEditingController> _controllers = [
    _name,
    _amount,
    _unitText,
    _strength,
    _brand,
    _flow,
    _minutes,
    _whenToGive,
    _repeat,
    _prescribedBy,
    _changeReason,
    _stopReason,
  ];

  @override
  void initState() {
    super.initState();
    // Снимка на полетата преди първото докосване.
    _original;
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final row in _allRows) {
      row.amount.dispose();
    }
    _details.dispose();
    super.dispose();
  }

  /// Всички създадени редове: махнатите се освобождават чак накрая, защото
  /// полетата им може още да са на екрана.
  late final List<_DoseRow> _allRows = [...?_doses];

  /// Количествата на продукт от плана, без мярката от списъка.
  List<String> _amountsOf(PlanItem item) => draftAmounts(draftOf(item));

  bool get _isOngoing => _role == PlanRole.ongoing;

  /// Количеството е отделно за всеки час.
  bool get _differs =>
      _isOngoing &&
      (_category?.hasAmount ?? false) &&
      (_doses?.length ?? 0) > 1 &&
      _sameAmount == false;

  /// Приемите по ред на часовете; непопълнените часове са накрая.
  List<_DoseRow> get _sortedDoses => [...?_doses]
    ..sort(
      (a, b) => (a.time?.minutesOfDay ?? 9999).compareTo(
        b.time?.minutesOfDay ?? 9999,
      ),
    );

  /// Спрян е чак от датата си; насроченото спиране още не го променя.
  bool get _isStopped {
    final ended = _item?.endedOn;
    return ended != null && ended <= ref.read(todayProvider);
  }

  /// Насрочена промяна: формата показва режима след нея.
  Day? get _pendingFrom {
    final last = _lastChange;
    return !_isStopped && last != null && last > ref.read(todayProvider)
        ? last
        : null;
  }

  bool get _stopsLater => _item?.endedOn != null && !_isStopped;

  Set<ClockTime?> _slotsOf(List<ClockTime> times) =>
      times.isEmpty ? {null} : times.toSet();

  bool get _isMeasure => _category == PlanCategory.measure;

  PlanDraft get _draft {
    final category = _category;
    String? only(bool shown, TextEditingController field) =>
        shown ? textOrNull(field) : null;
    final hasAmount = category?.hasAmount ?? false;
    final oxygen = category == PlanCategory.oxygen;
    final during = _role == PlanRole.duringEpisode && !_isMeasure;
    String? tidy(String? text) => text == null ? null : tidyNumber(text);
    final number = tidy(only(hasAmount && !_differs, _amount));
    final ownUnit = _unit == _otherUnit ? textOrNull(_unitText) : null;
    final doses = _isOngoing ? _sortedDoses : const <_DoseRow>[];
    String withUnit(String? number) =>
        number == null || ownUnit == null ? number ?? '' : '$number $ownUnit';
    return (
      name: _name.text.trim(),
      amount: number == null || ownUnit == null ? number : '$number $ownUnit',
      unit: hasAmount && _unit is DoseUnit ? _unit! as DoseUnit : null,
      concentration: only(category?.hasStrength ?? false, _strength),
      route: hasAmount ? _route : null,
      times: joinTimes([for (final dose in doses) ?dose.time]),
      amounts: _differs
          ? [for (final dose in doses) withUnit(tidy(textOrNull(dose.amount)))]
                .join('\n')
          : '',
      weekdays: _isOngoing && _everyDay == false ? joinWeekdays(_weekdays) : '',
      whenToGive: only(during, _whenToGive),
      repeatRule: only(during, _repeat),
      prescribedBy: only(!_isMeasure, _prescribedBy),
      brandAndBatch: only(category?.hasBrand ?? false, _brand),
      cbdType: category == PlanCategory.cbd ? _cbdType : null,
      food: category == PlanCategory.cbd ? _food : null,
      flow: tidy(only(oxygen, _flow)),
      minutes: tidy(only(oxygen, _minutes)),
      device: oxygen ? _device : null,
      source: oxygen ? _source : null,
      form: _details.formFor(category),
      dropsPerMl: _details.dropsFor(category),
      expiresOn: _details.expiresFor(category),
      reminder: doses.isNotEmpty && _reminder,
    );
  }

  bool get _changed =>
      !_saved &&
      (_draft != _original ||
          _details.isChanged ||
          _startedOn != _item?.startedOn ||
          _role != _firstRole ||
          _category != _item?.category ||
          (_item == null && (_doses != null || _everyDay != null)) ||
          (_doses?.any((dose) => dose.time == null) ?? false) ||
          _stoppedOn != null ||
          _resumedOn != null ||
          _keepsGoing != (_item?.doNotStopAbruptly ?? false) ||
          _stopReason.text.trim().isNotEmpty);

  /// Променено е нещо, което влиза в историята. Напомнянето, предписалият и
  /// датата на започване не са промяна на лечението.
  bool _affectsHistory(AppLocalizations l10n) {
    if (_item == null || _isStopped) return false;
    final draft = _draft;
    return l10n.draftSchedule(_original) != l10n.draftSchedule(draft) ||
        l10n.changedDetails(_original, draft).isNotEmpty;
  }

  // ------------------------------------------------------------- проверки

  String? _nameError(AppLocalizations l10n) =>
      _category != PlanCategory.oxygen && textOrNull(_name) == null
      ? l10n.treatmentNameMissing
      : null;

  String? _amountError(AppLocalizations l10n) {
    if (!(_category?.hasAmount ?? false) || _differs) return null;
    final amount = textOrNull(_amount);
    if (amount == null) {
      return _category!.needsAmount || _unit != null
          ? l10n.treatmentAmountMissing
          : null;
    }
    return _numberError(l10n, amount);
  }

  String? _numberError(AppLocalizations l10n, String text) =>
      isNumber(tidyNumber(text))
      ? _ambiguousError(l10n, text)
      : l10n.treatmentNumberInvalid;

  /// Без отговор на въпроса под полето нищо не се записва.
  String? _ambiguousError(AppLocalizations l10n, String text) =>
      switch (ambiguousNumber(text)) {
        final number? => l10n.treatmentAmbiguous(number.found),
        null => null,
      };

  String? _unitError(AppLocalizations l10n) =>
      (_category?.hasAmount ?? false) &&
          _unit == null &&
          (_category!.needsAmount || _differs || textOrNull(_amount) != null)
      ? l10n.treatmentUnitMissing
      : null;

  String? _unitTextError(AppLocalizations l10n) =>
      (_category?.hasAmount ?? false) &&
          _unit == _otherUnit &&
          textOrNull(_unitText) == null
      ? l10n.treatmentUnitMissing
      : null;

  String? _oxygenError(TextEditingController field, String missing) {
    if (_category != PlanCategory.oxygen) return null;
    final text = textOrNull(field);
    if (text == null) return missing;
    return _numberError(context.l10n, text);
  }

  String? _doseTimeError(AppLocalizations l10n, _DoseRow dose) {
    if (dose.time == null) return l10n.treatmentTimeMissing;
    return _doses!.where((other) => other.time == dose.time).length > 1
        ? l10n.treatmentTimeRepeated
        : null;
  }

  String? _doseAmountError(AppLocalizations l10n, _DoseRow dose) {
    final amount = textOrNull(dose.amount);
    if (amount == null) return l10n.treatmentAmountEachMissing;
    return _numberError(l10n, amount);
  }

  String? _daysError(AppLocalizations l10n) {
    if (_everyDay == null) return l10n.treatmentDaysQuestion;
    return !_everyDay! && _weekdays.isEmpty ? l10n.treatmentDaysMissing : null;
  }

  bool get _asksSameAmount =>
      _isOngoing &&
      (_category?.hasAmount ?? false) &&
      (_doses?.length ?? 0) > 1;

  String? _scheduleError(AppLocalizations l10n) {
    if (!_isOngoing) return null;
    if (_doses == null) return l10n.treatmentTimesMissing;
    for (final dose in _doses!) {
      if (_doseTimeError(l10n, dose) case final error?) return error;
    }
    if (_asksSameAmount && _sameAmount == null) {
      return l10n.treatmentSameAmountMissing;
    }
    if (_differs) {
      for (final dose in _doses!) {
        if (_doseAmountError(l10n, dose) case final error?) return error;
      }
    }
    return _daysError(l10n);
  }

  String? _firstError(AppLocalizations l10n) {
    if (_role == null) return l10n.treatmentChooseWhen;
    if (_category == null) return l10n.treatmentChooseWhat;
    final field =
        _nameError(l10n) ??
        _oxygenError(_flow, l10n.treatmentFlowMissing) ??
        _oxygenError(_minutes, l10n.treatmentMinutesMissing) ??
        _amountError(l10n) ??
        _unitError(l10n) ??
        _unitTextError(l10n) ??
        (_category!.hasStrength
            ? _ambiguousError(l10n, _strength.text)
            : null) ??
        (_details.isDropsValid(widget.child, _category)
            ? null
            : _details.dropsError(l10n)) ??
        _scheduleError(l10n);
    if (field != null) return field;
    if (!_affectsHistory(l10n)) return null;
    if (_isRealChange == null) return l10n.treatmentChangeMissing;
    if (_isRealChange! && _changedOn == null) return l10n.treatmentDateMissing;
    return null;
  }

  // ---------------------------------------------------------------- дати

  /// Последната промяна: следващата не може да е преди нея.
  Day? get _lastChange {
    Day? last;
    for (final change in widget.history) {
      if (change.type == PlanChangeType.started ||
          change.type == PlanChangeType.stopped) {
        continue;
      }
      if (last == null || change.changedOn > last) last = change.changedOn;
    }
    return last;
  }

  Day? get _firstChange {
    Day? first;
    for (final change in widget.history) {
      if (change.type == PlanChangeType.started) continue;
      if (first == null || change.changedOn < first) first = change.changedOn;
    }
    return first;
  }

  Day _latest(Day a, Day? b) => b != null && b > a ? b : a;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = _role, category = _category;
    return UnsavedGuard(
      changed: _changed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_item == null) ..._kind(l10n),
          if (role != null && category != null) ...[
            if (_isStopped || _stopsLater) ...[
              NoticeBox(
                title:
                    (_isStopped
                    ? l10n.treatmentStoppedOn
                    : l10n.treatmentStopsOn)(
                      context.formats.fullDate(_item!.endedOn!),
                    ),
              ),
              if (widget.successor case final next?)
                Hint(
                  l10n.treatmentContinuesFrom(
                    context.formats.fullDate(next.startedOn!),
                  ),
                )
              else
                SecondaryButton(
                  label: l10n.treatmentStopMistake,
                  onPressed: _saving ? null : _cancelStop,
                ),
              const SizedBox(height: 6),
            ],
            if (_pendingFrom case final day?)
              NoticeBox(
                title: l10n.treatmentPendingForm(context.formats.fullDate(day)),
              ),
            if (_pendingFrom != null) ...[
              SecondaryButton(
                label: l10n.treatmentPendingDrop,
                onPressed: _saving ? null : _dropPending,
              ),
              const SizedBox(height: 6),
            ],
            if (!_isMeasure) ...[
              Hint(l10n.treatmentExact),
              const SizedBox(height: 18),
            ],
            ..._what(l10n, category),
            ..._when(l10n, role, category),
            if (!_isMeasure)
              FormTextField(
                label: category.isPrescribed
                    ? l10n.treatmentPrescribedBy
                    : l10n.treatmentDiscussed,
                controller: _prescribedBy,
                onChanged: _touch,
              ),
            if (role == PlanRole.ongoing &&
                category != PlanCategory.medicine) ...[
              Hint(l10n.treatmentTellDoctor),
              const SizedBox(height: 16),
            ],
            if (!_isMeasure) ...[
              ChipWrap(
                children: [
                  ChoicePill(
                    label: l10n.treatmentKeepGoing,
                    selected: _keepsGoing,
                    onTap: () => setState(() => _keepsGoing = !_keepsGoing),
                  ),
                ],
              ),
              const SizedBox(height: 18),
            ],
            _startField(l10n),
            if (_affectsHistory(l10n)) ..._changeQuestion(l10n),
            const SizedBox(height: 4),
            PrimaryButton(
              label: l10n.commonSave,
              onPressed: _saving ? null : _save,
            ),
            if (_item != null) ...[
              Hint(l10n.treatmentHistoryHint),
              if (_isStopped && widget.successor == null) ..._resume(l10n),
              if (_item.endedOn == null) ..._stop(l10n),
              const SizedBox(height: 20),
              PlanItemPhotosCard(child: widget.child, planItemId: _item.id),
              HistoryLink.record(
                childId: widget.child.id,
                table: 'plan_items',
                recordId: _item.id,
              ),
              SecondaryButton(
                label: l10n.treatmentDelete,
                danger: true,
                onPressed: _saving ? null : _delete,
              ),
            ],
          ],
        ],
      ),
    );
  }

  void _touch([Object? _]) => setState(() {});

  List<Widget> _kind(AppLocalizations l10n) {
    final role = _role;
    return [
      SectionTitle(l10n.treatmentWhen, first: true),
      SegmentedChoice(
        label: l10n.treatmentWhen,
        values: PlanRole.values,
        labelOf: (role) => switch (role) {
          PlanRole.ongoing => l10n.treatmentOngoing,
          PlanRole.duringEpisode => l10n.treatmentDuring,
        },
        selected: role,
        onChanged: (value) => setState(() {
          if (value == _role) return;
          _role = value;
          // Начинът на даване и категорията са различни за двете роли.
          _category = null;
          _route = null;
          _checked = false;
        }),
      ),
      if (role != null) ...[
        SectionTitle(l10n.treatmentWhat),
        AdaptiveGrid(
          minWidth: 148,
          children: [
            for (final category
                in role == PlanRole.ongoing
                    ? _ongoingCategories
                    : _episodeCategories)
              ChoiceTile(
                label: l10n.planCategory(category),
                icon: category.symbolFor(role).icon,
                tone: category.symbolFor(role).tone,
                selected: _category == category,
                exclusive: true,
                onTap: () => setState(() {
                  _category = category;
                  _checked = false;
                }),
              ),
          ],
        ),
      ],
      const SizedBox(height: 18),
    ];
  }

  List<Widget> _what(AppLocalizations l10n, PlanCategory category) {
    String? shown(String? error) => _checked ? error : null;
    return [
      FormTextField(
        label: switch (category) {
          PlanCategory.measure => l10n.treatmentMeasureName,
          PlanCategory.oxygen => l10n.treatmentOxygenName,
          _ => l10n.treatmentName,
        },
        controller: _name,
        maxLength: 100,
        errorText: shown(_nameError(l10n)),
        onChanged: _touch,
      ),
      if (category == PlanCategory.oxygen) ...[
        FieldPair(
          FormTextField(
            label: l10n.treatmentFlow,
            controller: _flow,
            number: true,
            errorText: shown(_oxygenError(_flow, l10n.treatmentFlowMissing)),
            onChanged: _touch,
          ),
          FormTextField(
            label: l10n.treatmentMinutes,
            controller: _minutes,
            number: true,
            errorText: shown(
              _oxygenError(_minutes, l10n.treatmentMinutesMissing),
            ),
            onChanged: _touch,
          ),
        ),
        FormOptionField(
          key: const ValueKey('device'),
          label: l10n.treatmentDevice,
          values: OxygenDevice.values,
          labelOf: l10n.oxygenDevice,
          value: _device,
          onChanged: (value) => setState(() => _device = value),
        ),
        FormOptionField(
          key: const ValueKey('source'),
          label: l10n.treatmentSource,
          values: OxygenSource.values,
          labelOf: l10n.oxygenSource,
          value: _source,
          onChanged: (value) => setState(() => _source = value),
        ),
        NoticeBox(title: l10n.treatmentOxygenNotice),
        const OxygenSafetyCard(),
        const SizedBox(height: 6),
      ],
      if (category.hasAmount) ...[
        // При различни количества полето е до всеки час.
        if (!_differs)
          FormTextField(
            label: category == PlanCategory.medicine
                ? l10n.treatmentDose
                : l10n.treatmentAmount,
            controller: _amount,
            number: true,
            errorText: shown(_amountError(l10n)),
            onChanged: _touch,
          ),
        FormOptionField<Object>(
          key: const ValueKey('unit'),
          label: l10n.treatmentUnit,
          values: const [...DoseUnit.values, _otherUnit],
          labelOf: (value) => value is DoseUnit
              ? l10n.doseUnit(value)
              : l10n.treatmentUnitOther,
          value: _unit,
          errorText: shown(_unitError(l10n)),
          onChanged: (value) => setState(() => _unit = value),
        ),
        if (_unit == _otherUnit)
          FormTextField(
            label: l10n.treatmentUnitText,
            controller: _unitText,
            maxLength: 40,
            errorText: shown(_unitTextError(l10n)),
            onChanged: _touch,
          ),
      ],
      if (category.hasStrength)
        FormTextField(
          label: category == PlanCategory.cbd
              ? l10n.treatmentCbdStrength
              : l10n.treatmentStrength,
          hint: category == PlanCategory.cbd
              ? l10n.treatmentCbdStrengthHint
              : l10n.treatmentStrengthHint,
          controller: _strength,
          checkNumbers: true,
          onChanged: _touch,
        ),
      if (category == PlanCategory.cbd) ...[
        FormOptionField(
          key: const ValueKey('cbd'),
          label: l10n.treatmentCbdType,
          values: CbdType.values,
          labelOf: l10n.cbdType,
          value: _cbdType,
          onChanged: (value) => setState(() => _cbdType = value),
        ),
        FormOptionField(
          key: const ValueKey('food'),
          label: l10n.treatmentFood,
          values: FoodRule.values,
          labelOf: l10n.foodRule,
          value: _food,
          onChanged: (value) => setState(() => _food = value),
        ),
      ],
      if (category.hasBrand)
        FormTextField(
          label: l10n.treatmentBrand,
          controller: _brand,
          onChanged: _touch,
        ),
      if (category.hasAmount)
        FormOptionField(
          key: const ValueKey('route'),
          label: l10n.treatmentRoute,
          values: GivingRoute.values,
          labelOf: l10n.givingRoute,
          value: _route,
          onChanged: (value) => setState(() => _route = value),
        ),
      ProductDetailsFields(
        child: widget.child,
        draft: _details,
        category: category,
        today: ref.watch(todayProvider),
        checked: _checked,
        onChanged: _touch,
      ),
    ];
  }

  List<Widget> _when(
    AppLocalizations l10n,
    PlanRole role,
    PlanCategory category,
  ) {
    if (role == PlanRole.duringEpisode) {
      return [
        if (!_isMeasure) ...[
          FormTextField(
            label: l10n.treatmentWhenToGive,
            hint: l10n.treatmentPerPlan,
            controller: _whenToGive,
            lines: 2,
            maxLength: 500,
            onChanged: _touch,
          ),
          FormTextField(
            label: l10n.treatmentRepeat,
            hint: l10n.treatmentPerPlan,
            controller: _repeat,
            lines: 2,
            maxLength: 500,
            onChanged: _touch,
          ),
        ],
      ];
    }
    final doses = _doses;
    final count = doses?.length;
    return [
      SectionTitle(l10n.treatmentTimesPerDay, first: true),
      ChipWrap(
        children: [
          for (var i = 1; i <= 4; i++)
            ChoicePill(
              label: '$i',
              selected: count == i,
              onTap: () => _setCount(i),
            ),
          ChoicePill(
            label: count != null && count > 4
                ? (count < _maxDoses
                      ? l10n.treatmentTimesOneMore(count)
                      : '$count')
                : l10n.treatmentTimesMore,
            selected: count != null && count > 4,
            onTap: () => _setCount(
              count != null && count > 4 ? math.min(count + 1, _maxDoses) : 5,
            ),
          ),
          ChoicePill(
            label: l10n.treatmentTimesNone,
            selected: count == 0,
            onTap: () => _setCount(0),
          ),
        ],
      ),
      _error(_checked && doses == null ? l10n.treatmentTimesMissing : null),
      if (count == 0) ...[
        Hint(l10n.treatmentTimesHint),
        const SizedBox(height: 14),
      ],
      if (_asksSameAmount) ...[
        Text(l10n.treatmentSameAmount),
        const SizedBox(height: 8),
        SegmentedChoice(
          label: l10n.treatmentSameAmount,
          values: const [true, false],
          labelOf: (value) =>
              value ? l10n.commonYes : l10n.treatmentDifferentAmount,
          selected: _sameAmount,
          onChanged: _setSameAmount,
        ),
        _error(
          _checked && _sameAmount == null
              ? l10n.treatmentSameAmountMissing
              : null,
        ),
      ],
      for (final (index, dose) in (doses ?? const <_DoseRow>[]).indexed)
        _doseRow(l10n, index, dose),
      Text(l10n.treatmentDays),
      const SizedBox(height: 8),
      SegmentedChoice(
        label: l10n.treatmentDays,
        values: const [true, false],
        labelOf: (value) =>
            value ? l10n.treatmentDaysEvery : l10n.treatmentDaysChosen,
        selected: _everyDay,
        onChanged: (value) => setState(() => _everyDay = value),
      ),
      if (_everyDay == false) ...[
        const SizedBox(height: 10),
        ChipWrap(
          children: [
            for (final (index, name)
                in l10n.treatmentWeekdays.split(' ').indexed)
              ChoicePill(
                label: name,
                selected: _weekdays.contains(index + 1),
                onTap: () => setState(
                  () => _weekdays = _weekdays.contains(index + 1)
                      ? _weekdays.difference({index + 1})
                      : {..._weekdays, index + 1},
                ),
              ),
          ],
        ),
      ],
      _error(_checked ? _daysError(l10n) : null),
      if (doses != null && doses.isNotEmpty) ...[
        Text(l10n.treatmentRemind),
        const SizedBox(height: 8),
        SegmentedChoice(
          label: l10n.treatmentRemind,
          values: const [true, false],
          labelOf: (value) => value ? l10n.commonYes : l10n.commonNo,
          selected: _reminder,
          onChanged: (value) => setState(() => _reminder = value),
        ),
        const SizedBox(height: 18),
      ],
    ];
  }

  /// Грешка под избор, който няма собствено място за нея.
  Widget _error(String? text) => Padding(
    padding: const EdgeInsets.only(top: 6, bottom: 12),
    child: text == null
        ? null
        : Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.error),
          ),
  );

  Widget _doseRow(AppLocalizations l10n, int index, _DoseRow dose) {
    final single = _doses!.length == 1;
    final time = PickerLabel(
      key: ObjectKey(dose),
      label: single ? l10n.treatmentTime : l10n.treatmentTimeOf(index + 1),
      builder: (label) => TimeField(
        label: label,
        value: dose.time,
        errorText: _checked ? _doseTimeError(l10n, dose) : null,
        onChanged: (time) => setState(() => dose.time = time),
      ),
    );
    return _differs
        ? FieldPair(
            time,
            FormTextField(
              label: l10n.treatmentAmountOf(index + 1),
              controller: dose.amount,
              number: true,
              errorText: _checked ? _doseAmountError(l10n, dose) : null,
              onChanged: _touch,
            ),
          )
        : time;
  }

  static const _maxDoses = 8;

  void _setCount(int count) => setState(() {
    final doses = [...?_doses?.take(count)];
    while (doses.length < count) {
      final row = _DoseRow(null, null);
      _allRows.add(row);
      doses.add(row);
    }
    _doses = doses;
    if (count < 2 && _sameAmount == false) {
      // Остава едно количество: това на първия прием.
      _amount.text = doses.firstOrNull?.amount.text ?? '';
    }
    if (count < 2) _sameAmount = null;
  });

  void _setSameAmount(bool same) => setState(() {
    if (same == _sameAmount) return;
    // Въведеното вече не се губи при смяна на отговора.
    if (same && _sameAmount == false) {
      _amount.text = _doses!.first.amount.text;
    } else if (!same) {
      for (final dose in _doses!) {
        if (dose.amount.text.isEmpty) dose.amount.text = _amount.text;
      }
    }
    _sameAmount = same;
  });

  Widget _startField(AppLocalizations l10n) {
    final today = ref.watch(todayProvider);
    final birth = widget.predecessor?.endedOn ?? widget.child.birthDate;
    // Не след първата промяна и преди спирането; напред само за ново начало.
    final before = _firstChange ?? _item?.endedOn?.addDays(-1);
    final last = before ?? today.addDays(366);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PickerLabel(
          label: l10n.treatmentStartedOn,
          builder: (label) => DateField(
            label: label,
            value: _startedOn,
            first: birth,
            last: last < birth ? birth : last,
            initial: today,
            onChanged: (day) => setState(() => _startedOn = day),
          ),
        ),
        if (_startedOn == null) ...[
          Hint(l10n.treatmentStartedHint),
          const SizedBox(height: 16),
        ],
      ],
    );
  }

  List<Widget> _changeQuestion(AppLocalizations l10n) {
    final today = ref.watch(todayProvider);
    final first = _latest(_startedOn ?? widget.child.birthDate, _lastChange);
    return [
      SectionTitle(l10n.treatmentChangeQuestion),
      AdaptiveGrid(
        minWidth: 148,
        children: [
          ChoiceTile(
            label: l10n.treatmentChangeReal,
            hint: l10n.treatmentChangeRealHint,
            icon: Icons.sync_alt,
            tone: BadgeTone.blue,
            selected: _isRealChange == true,
            exclusive: true,
            onTap: () => setState(() => _isRealChange = true),
          ),
          ChoiceTile(
            label: l10n.treatmentChangeFix,
            hint: l10n.treatmentChangeFixHint,
            icon: Icons.edit_outlined,
            tone: BadgeTone.slate,
            selected: _isRealChange == false,
            exclusive: true,
            onTap: () => setState(() => _isRealChange = false),
          ),
        ],
      ),
      if (_isRealChange == false) ...[
        const SizedBox(height: 10),
        Hint(switch (lastRegimeChange(_item!, widget.history)) {
          final change? => l10n.treatmentFixSince(
            context.formats.fullDate(change.changedOn),
          ),
          null => l10n.treatmentFixAll,
        }),
      ],
      const SizedBox(height: 18),
      if (_isRealChange ?? false) ...[
        PickerLabel(
          label: l10n.treatmentChangeFrom,
          builder: (label) => DateField(
            label: label,
            value: _changedOn,
            first: first,
            // Продукт, който още не е започнал, се променя от началото си.
            last: _latest(today.addDays(1), first),
            initial: today,
            errorText: _checked && _changedOn == null
                ? l10n.treatmentDateMissing
                : null,
            onChanged: (day) => setState(() => _changedOn = day),
          ),
        ),
        FormTextField(
          label: l10n.treatmentReason,
          controller: _changeReason,
          onChanged: _touch,
        ),
      ],
    ];
  }

  List<Widget> _resume(AppLocalizations l10n) {
    final today = ref.watch(todayProvider);
    return [
      SectionTitle(l10n.treatmentResumeTitle, hint: l10n.treatmentResumeHint),
      PickerLabel(
        label: l10n.treatmentResumeFrom,
        builder: (label) => DateField(
          label: label,
          value: _resumedOn,
          first: _item!.endedOn!,
          last: today.addDays(366),
          initial: today,
          errorText: _checkedResume && _resumedOn == null
              ? l10n.treatmentDateMissing
              : null,
          onChanged: (day) => setState(() => _resumedOn = day),
        ),
      ),
      SecondaryButton(
        label: l10n.treatmentResume,
        onPressed: _saving ? null : _saveResume,
      ),
    ];
  }

  List<Widget> _stop(AppLocalizations l10n) {
    final today = ref.watch(todayProvider);
    // И преди насрочена промяна: тя отпада със спирането.
    final past = _lastChange;
    final first = _latest(
      _item!.startedOn?.addDays(1) ?? widget.child.birthDate,
      past != null && past <= today ? past : null,
    );
    return [
      SectionTitle(l10n.treatmentStopTitle),
      NoticeBox(
        title: l10n.treatmentStopNotice,
        body: l10n.treatmentStopNoticeBody,
      ),
      const SizedBox(height: 6),
      PickerLabel(
        label: l10n.treatmentStopFrom,
        builder: (label) => DateField(
          label: label,
          value: _stoppedOn,
          first: first,
          last: _latest(today, first).addDays(366),
          initial: today,
          errorText: _checkedStop && _stoppedOn == null
              ? l10n.treatmentDateMissing
              : null,
          onChanged: (day) => setState(() => _stoppedOn = day),
        ),
      ),
      FormTextField(
        label: l10n.treatmentReason,
        controller: _stopReason,
        onChanged: _touch,
      ),
      SecondaryButton(
        label: l10n.treatmentStop,
        danger: true,
        onPressed: _saving ? null : _saveStop,
      ),
    ];
  }

  // -------------------------------------------------------------- запис

  Future<void> _save() async {
    final l10n = context.l10n;
    setState(() => _checked = true);
    if (_firstError(l10n) case final error?) {
      showMessage(context, error);
      return;
    }
    var draft = _draft;
    var changedOn = _changedOn;
    MovedTimes moved = const {};
    var fixMarks = false;
    var fixAid = const <String>{};
    Day? openIntakes;
    if (draft.name.isEmpty) {
      // Кислород без име: в плана стои името на категорията.
      draft = _withName(draft, l10n.planCategory(_category!));
    }
    final item = _item;
    if (item != null && _affectsHistory(l10n) && _isRealChange!) {
      final chosen = await _changeDay(item, draft, changedOn!);
      if (chosen == null || !mounted) return;
      changedOn = chosen;
      final answer = await _movesFrom(item, draft, chosen);
      if (answer == null || !mounted) return;
      moved = answer;
      if (chosen < ref.read(todayProvider)) {
        final given = await _askPast(item, draft, moved, chosen);
        if (given == null || !mounted) return;
        fixMarks = given == _PastDoses.allNew;
        if (given == _PastDoses.some) openIntakes = chosen;
      }
      final aid = await _askAid(item, draft, chosen);
      if (aid == null || !mounted) return;
      fixAid = aid;
    } else if (item != null) {
      // И при спрян продукт: сгрешената доза е в даденото преди спирането.
      final actions = ref.read(planActionsProvider);
      if (draft.times != _original.times) {
        final since = await actions.currentSince(item);
        final answer = await _movesFrom(item, draft, since);
        if (answer == null || !mounted) return;
        moved = answer;
      }
      final drops = _filledDrops(item, draft);
      final marks = await actions.marksWithOldDose(item, draft, moved);
      if (!mounted) return;
      if (marks.isNotEmpty) {
        final answer = await _askFixMarks(
          drops == null
              ? l10n.treatmentFixMarksTitle(marks.length)
              : l10n.detailsDropsMarks(marks.length),
          item,
          draft,
        );
        if (answer == null || !mounted) return;
        fixMarks = answer;
      }
      final aid = await actions.aidWithOldDose(item, draft);
      if (!mounted) return;
      if (aid.isNotEmpty) {
        final answer = await _askFixMarks(
          drops == null
              ? l10n.treatmentFixAidTitle(aid.length)
              : l10n.detailsDropsAid(aid.length),
          item,
          draft,
        );
        if (answer == null || !mounted) return;
        if (answer) fixAid = {for (final given in aid) given.id};
      }
    }
    await _run((actions) {
      if (item == null) {
        return actions.add(
          l10n,
          childId: widget.child.id,
          role: _role!,
          category: _category!,
          draft: draft,
          startedOn: _startedOn,
          doNotStopAbruptly: _keepsGoing,
        );
      }
      return _affectsHistory(l10n) && _isRealChange!
          ? actions.change(
              l10n,
              item,
              draft,
              changedOn: changedOn!,
              startedOn: _startedOn,
              doNotStopAbruptly: _keepsGoing,
              moved: moved,
              fixMarks: fixMarks,
              fixAid: fixAid,
              reason: textOrNull(_changeReason),
            )
          : actions.correct(
              item,
              draft,
              startedOn: _startedOn,
              doNotStopAbruptly: _keepsGoing,
              moved: moved,
              fixMarks: fixMarks,
              fixAid: fixAid,
              l10n: l10n,
              today: ref.read(todayProvider),
            );
    }, openIntakes: openIntakes);
  }

  /// От кой ден важи новият режим. Когато след избрания ден вече е отбелязан
  /// прием, предлага деня след него: един ден с две дози обърква кое е дадено, а
  /// нов час показва даденото като недадено. `null`, ако човекът се откаже.
  Future<Day?> _changeDay(PlanItem item, PlanDraft draft, Day day) async {
    final gone = _slotsOf(item.times)
        .difference(_slotsOf(parseTimes(draft.times)));
    final now = withDraft(item, draft);
    final sameDoses = _slotsOf(item.times)
        .difference(gone)
        .every(
          (time) =>
              isSameDose(GivenDose.of(item, time), GivenDose.of(now, time)),
        );
    if (gone.isEmpty && sameDoses) return day;
    // За минала дата „от утре“ би било невярно: за даденото оттогава се пита
    // отделно, с броя му, а отметките отиват в новия час.
    if (day < ref.read(todayProvider)) return day;
    final marked = await ref
        .read(planActionsProvider)
        .lastMarkedDay(item, sameDoses ? gone : null, from: day);
    if (marked == null || !mounted) return day;
    final next = marked.addDays(1);
    final l10n = context.l10n, formats = context.formats;
    return showDialog<Day>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(
          l10n.treatmentMarkedTitle(formats.fullDate(marked)),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(l10n.treatmentMarkedBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, next),
            child: Text(l10n.treatmentFromDay(formats.fullDate(next))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, day),
            child: Text(l10n.treatmentFromDay(formats.fullDate(day))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }

  /// С каква доза е даденото от [from] досега. `null` е отказ. Без такива приеми
  /// не се пита.
  Future<_PastDoses?> _askPast(
    PlanItem item,
    PlanDraft draft,
    MovedTimes moved,
    Day from,
  ) async {
    final marks = await ref
        .read(planActionsProvider)
        .marksWithOldDose(item, draft, moved, from: from);
    if (marks.isEmpty || !mounted) return _PastDoses.old;
    final l10n = context.l10n, formats = context.formats;
    return _askGiven(
      l10n.treatmentPastTitle(
        marks.length,
        formats.fullDate(from),
        formats.fullDate(ref.read(todayProvider)),
        l10n.doseWithStrength(item) ?? l10n.treatmentNothing,
      ),
      [
        l10n.treatmentPastBody(
          l10n.doseWithStrength(withDraft(item, draft)) ??
              l10n.treatmentNothing,
        ),
        if (marks.any((mark) => mark.actualAmount != null))
          l10n.treatmentPastAidKept,
      ],
    );
  }

  Future<_PastDoses?> _askGiven(String title, List<String> body) {
    final l10n = context.l10n;
    Widget answer(_PastDoses value, String label) => FilledButton.tonal(
      onPressed: () => Navigator.pop(context, value),
      child: Text(label),
    );
    return showDialog<_PastDoses>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final line in body) Text(line)],
        ),
        actions: [
          answer(_PastDoses.allNew, l10n.treatmentPastAll),
          answer(_PastDoses.old, l10n.treatmentPastNone),
          answer(_PastDoses.some, l10n.treatmentPastSome),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }

  /// Коя помощ при пристъп от [from] досега е дадена с новата доза; `null` е
  /// отказ. Важи и за днес: новата опаковка може вече да е ползвана.
  Future<Set<String>?> _askAid(PlanItem item, PlanDraft draft, Day from) async {
    final aid = await ref
        .read(planActionsProvider)
        .aidWithOldDose(item, draft, from: from);
    if (aid.isEmpty || !mounted) return const {};
    final l10n = context.l10n, formats = context.formats;
    final today = ref.read(todayProvider);
    final entered = aid.where((given) => given.actualAmount != null).length;
    // При въведено количество дозата по плана не е даденото: пита се само за
    // концентрацията и капките в 1 ml.
    String name(PlanItem item) =>
        (entered == aid.length
            ? l10n.contentOf(item)
            : l10n.doseWithStrength(item)) ??
        l10n.treatmentNothing;
    final now = name(withDraft(item, draft));
    final answer = await _askGiven(
      from < today
          ? l10n.treatmentPastAidTitle(
              aid.length,
              formats.fullDate(from),
              formats.fullDate(today),
            )
          : l10n.treatmentTodayAidTitle(aid.length),
      [
        l10n.treatmentPastAidRecorded(name(item)),
        l10n.treatmentPastBody(now),
        if (entered > 0) l10n.treatmentPastAidKept,
      ],
    );
    return switch (answer) {
      null => null,
      _PastDoses.old => const {},
      _PastDoses.allNew => {for (final given in aid) given.id},
      _PastDoses.some => mounted ? await _chooseAid(aid, now) : null,
    };
  }

  /// Избира кои от [aid] са дадени с [dose].
  Future<Set<String>?> _chooseAid(List<AidGiven> aid, String dose) {
    final l10n = context.l10n, formats = context.formats;
    final chosen = <String>{};
    return showDialog<Set<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          scrollable: true,
          title: Text(
            l10n.treatmentPastAidChoose(dose),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final given in aid)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    l10n.emergencyGivenAt(
                      formats.fullDate(given.start.day),
                      formats.time(given.start.time),
                    ),
                  ),
                  subtitle: switch (given.actualAmount) {
                    final amount? => Text(l10n.amountText(amount)),
                    null => null,
                  },
                  value: chosen.contains(given.id),
                  onChanged: (value) => setState(
                    () => value ?? false
                        ? chosen.add(given.id)
                        : chosen.remove(given.id),
                  ),
                ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context, chosen),
              child: Text(l10n.commonSave),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      ),
    );
  }

  /// „20 капки в 1 ml“, когато са попълнени за пръв път и друго не е сменено:
  /// старата доза тогава е същата, само не е описана.
  String? _filledDrops(PlanItem item, PlanDraft draft) {
    final now = withDraft(item, draft);
    return isDropsFilled(item, now)
        ? context.l10n.dropsText(now.dropsPerMl)
        : null;
  }

  /// Да се поправи ли и записаното в отметките; `null` е отказ.
  Future<bool?> _askFixMarks(String title, PlanItem item, PlanDraft draft) {
    final l10n = context.l10n;
    final now = withDraft(item, draft);
    final drops = _filledDrops(item, draft);
    final otherDrops =
        drops == null &&
        GivenDose.of(item).dropsPerMl != GivenDose.of(now).dropsPerMl;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title, style: Theme.of(context).textTheme.titleLarge),
        content: Text(
          drops != null
              ? l10n.detailsDropsQuestion(drops)
              : [
                  // Двете дози се различават по капките си.
                  if (otherDrops)
                    l10n.detailsWasNow(
                      l10n.doseWithStrength(item) ?? l10n.treatmentNothing,
                      l10n.doseWithStrength(now) ?? l10n.treatmentNothing,
                    ),
                  l10n.treatmentFixMarksBody,
                ].join('\n'),
        ),
        actions: [
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              drops == null ? l10n.treatmentFixMarksYes : l10n.commonYes,
            ),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.treatmentFixMarksNo),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }

  /// Кой стар час в кой нов отива. Час, който остава в режима, не се мести.
  /// Когато точно един час е сменен с точно един, е ясно; иначе се пита.
  /// `null`, ако човекът се откаже.
  Future<MovedTimes?> _movesFrom(
    PlanItem item,
    PlanDraft draft,
    Day? from,
  ) async {
    final was = _slotsOf(item.times), now = _slotsOf(parseTimes(draft.times));
    final gone = was.difference(now), added = now.difference(was);
    if (gone.isEmpty || added.isEmpty) return const {};
    if (gone.length == 1 && added.length == 1) {
      return {gone.single: added.single};
    }
    final marked = await ref
        .read(planActionsProvider)
        .markedTimes(item, gone, from: from);
    final moved = <ClockTime?, ClockTime?>{};
    for (final time in gone.where(marked.contains)) {
      final free = added.where((t) => !moved.containsValue(t)).toList();
      if (free.isEmpty) break;
      if (!mounted) return null;
      final answer = await _askTime(time, free);
      if (answer == null) return null;
      if (!answer.stays) moved[time] = answer.time;
    }
    return moved;
  }

  Future<({bool stays, ClockTime? time})?> _askTime(
    ClockTime? old,
    List<ClockTime?> options,
  ) {
    final l10n = context.l10n;
    String name(ClockTime? time) => time == null
        ? l10n.treatmentTimesNone.toLowerCase()
        : context.formats.time(time);
    return showDialog<({bool stays, ClockTime? time})>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(
          l10n.treatmentMoveTitle(name(old)),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(l10n.treatmentMoveBody),
        actions: [
          for (final option in options)
            FilledButton.tonal(
              onPressed: () =>
                  Navigator.pop(context, (stays: false, time: option)),
              child: Text(l10n.treatmentMoveTo(name(option))),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context, (stays: true, time: null)),
            child: Text(l10n.treatmentMoveStay(name(old))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
  }

  Future<void> _saveResume() async {
    final l10n = context.l10n;
    setState(() {
      _checkedResume = true;
      _checked = true;
    });
    if (_firstError(l10n) case final error?) {
      showMessage(context, error);
      return;
    }
    final day = _resumedOn;
    if (day == null) {
      showMessage(context, l10n.treatmentDateMissing);
      return;
    }
    // Сменената във формата доза отива в новия ред; спреният остава.
    final draft = _draft;
    await _run(
      (actions) => actions.resume(
        l10n,
        _item!,
        draft,
        day,
        doNotStopAbruptly: _keepsGoing,
      ),
    );
  }

  Future<void> _saveStop() async {
    final l10n = context.l10n;
    setState(() => _checkedStop = true);
    if (_stoppedOn == null) {
      showMessage(context, l10n.treatmentDateMissing);
      return;
    }
    // Непотвърдените промени горе не се записват мълчаливо със спирането.
    if (_draft != _original ||
        _keepsGoing != _item!.doNotStopAbruptly ||
        _startedOn != _item.startedOn) {
      final leave = await confirm(
        context,
        title: l10n.childDiscardTitle,
        body: l10n.childDiscardBody,
        confirmLabel: l10n.treatmentStop,
        cancelLabel: l10n.childDiscardStay,
      );
      if (!leave || !mounted) return;
    }
    await _run(
      (actions) => actions.stop(
        l10n,
        _item!,
        endedOn: _stoppedOn!,
        reason: textOrNull(_stopReason),
      ),
      message: l10n.treatmentStopSaved,
    );
  }

  Future<void> _dropPending() async {
    final l10n = context.l10n;
    final agreed = await confirm(
      context,
      title: '${l10n.treatmentPendingDrop}?',
      body: l10n.treatmentPendingDropBody,
      confirmLabel: l10n.treatmentPendingDrop,
    );
    if (!agreed || !mounted) return;
    final today = ref.read(todayProvider);
    await _run((actions) => actions.dropPending(l10n, _item!, today));
  }

  Future<void> _cancelStop() async {
    final l10n = context.l10n;
    // Попълненото във формата не се записва с това.
    if (_changed) {
      final leave = await confirm(
        context,
        title: l10n.childDiscardTitle,
        body: l10n.childDiscardBody,
        confirmLabel: l10n.treatmentStopMistake,
        cancelLabel: l10n.childDiscardStay,
      );
      if (!leave || !mounted) return;
    }
    await _run((actions) => actions.cancelStop(_item!));
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final agreed = await confirm(
      context,
      title: l10n.treatmentDeleteTitle(_item!.name),
      body: l10n.treatmentDeleteBody,
      confirmLabel: l10n.commonDelete,
    );
    if (!agreed || !mounted) return;
    await _run(
      (actions) => actions.delete(_item),
      message: l10n.treatmentDeleted,
      refused: l10n.treatmentDeleteUsed,
    );
  }

  /// Прави промяната, показва „Отмени“ и затваря екрана.
  Future<void> _run(
    Future<Undo?> Function(PlanActions actions) action, {
    String? message,
    String? refused,
    Day? openIntakes,
  }) async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final route = ModalRoute.of(context);
    final router = GoRouter.of(context);
    setState(() => _saving = true);
    final Undo? undo;
    try {
      undo = await action(ref.read(planActionsProvider));
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, l10n.commonSaveError);
      return;
    }
    if (undo == null) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, refused ?? l10n.commonSaveError);
      return;
    }
    if (!navigator.mounted) return;
    showMessage(
      navigator.context,
      message ?? l10n.treatmentSaved,
      onUndo: undo,
    );
    // След изтриване формата вече я няма, но екранът още е отворен.
    if (mounted) setState(() => _saved = true);
    // Първо се разрешава излизането, после се затваря.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route?.isCurrent ?? false) navigator.pop();
      if (openIntakes != null) {
        router.push(TreatmentRoutes.intakes(openIntakes));
      }
    });
  }
}

/// С каква доза е даденото между датата на промяната и днес.
enum _PastDoses { allNew, old, some }

/// Един прием на ден във формата.
class _DoseRow {
  _DoseRow(this.time, String? amount)
    : amount = TextEditingController(text: splitAmount(amount ?? '').number);

  ClockTime? time;
  final TextEditingController amount;
}

PlanDraft _withName(PlanDraft draft, String name) => (
  name: name,
  amount: draft.amount,
  unit: draft.unit,
  concentration: draft.concentration,
  route: draft.route,
  times: draft.times,
  amounts: draft.amounts,
  weekdays: draft.weekdays,
  whenToGive: draft.whenToGive,
  repeatRule: draft.repeatRule,
  prescribedBy: draft.prescribedBy,
  brandAndBatch: draft.brandAndBatch,
  cbdType: draft.cbdType,
  food: draft.food,
  flow: draft.flow,
  minutes: draft.minutes,
  device: draft.device,
  source: draft.source,
  form: draft.form,
  dropsPerMl: draft.dropsPerMl,
  expiresOn: draft.expiresOn,
  reminder: draft.reminder,
);
