// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show listEquals;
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
import '../details/emergency_care.dart';
import '../treatment/form_fields.dart';
import 'emergency_number.dart';

/// Данните за детето, които влизат в спешната карта. Всяко може да е празно.
class EmergencyEditPage extends StatelessWidget {
  const EmergencyEditPage({super.key, this.contactsOnly = false});

  final bool contactsOnly;

  @override
  Widget build(BuildContext context) => AppPage(
    // При едър текст „спешната“ не се събира до бутона за връщане.
    title: isLargeText(context)
        ? context.l10n.emergencyTitle
        : context.l10n.emergencyEditTitle,
    children: [
      ActiveChildContent(
        builder: (context, child) => _EmergencyForm(
          key: ValueKey(child.id),
          child: child,
          contactsOnly: contactsOnly,
        ),
      ),
    ],
  );
}

class _EmergencyForm extends ConsumerStatefulWidget {
  const _EmergencyForm({
    super.key,
    required this.child,
    required this.contactsOnly,
  });

  final Child child;
  final bool contactsOnly;

  @override
  ConsumerState<_EmergencyForm> createState() => _EmergencyFormState();
}

class _EmergencyFormState extends ConsumerState<_EmergencyForm> {
  late final Child _child = widget.child;
  late final _variant = TextEditingController(text: _child.variant);
  late final _qtc = TextEditingController(text: _child.qtcMs?.toString());
  late final _anaesthesia = TextEditingController(text: _child.anaesthesia);
  late final _allergies = TextEditingController(text: _child.allergies);
  late final _contacts = TextEditingController(text: _child.contacts);
  late final _plan = TextEditingController(text: _child.doctorPlan);
  late final _doNotGive = TextEditingController(text: _child.doNotGive);
  late final _oldNumber = ref.read(emergencyNumberProvider);
  late final _number = TextEditingController(text: _oldNumber);
  late final List<_ContactFields> _people = [
    for (final contact in _child.contactList) _ContactFields(contact),
    if (widget.contactsOnly && _child.contactList.isEmpty) _ContactFields(),
  ];

  /// Махнатите се освобождават накрая: полетата им може още да са на екрана.
  late final Set<_ContactFields> _allPeople = {..._people};
  late final _care = EmergencyCareDraft(_child);
  late Answer? _epilepsy = _child.epilepsy;
  late Answer? _apnea = _child.apnea;
  late Day? _qtcDate = _child.qtcDate;
  bool _checked = false;
  bool _saving = false;
  bool _saved = false;

  @override
  void dispose() {
    for (final field in [
      _variant,
      _qtc,
      _anaesthesia,
      _allergies,
      _contacts,
      _plan,
      _doNotGive,
      _number,
      for (final person in _allPeople) ...[person.name, person.phone],
    ]) {
      field.dispose();
    }
    _care.dispose();
    super.dispose();
  }

  bool get _changed =>
      !_saved &&
      (textOrNull(_variant) != _child.variant ||
          textOrNull(_qtc) != _child.qtcMs?.toString() ||
          _qtcDate != _child.qtcDate ||
          textOrNull(_anaesthesia) != _child.anaesthesia ||
          textOrNull(_allergies) != _child.allergies ||
          textOrNull(_contacts) != _child.contacts ||
          textOrNull(_plan) != _child.doctorPlan ||
          textOrNull(_doNotGive) != _child.doNotGive ||
          _number.text.trim() != _oldNumber ||
          !listEquals(_contactList, _child.contactList) ||
          _epilepsy != _child.epilepsy ||
          _apnea != _child.apnea ||
          _care.isChanged);

  /// Само формат: цяло число. Стойността не се оценява.
  bool get _qtcIsValid {
    final text = textOrNull(_qtc);
    return text == null || RegExp(r'^\d{1,4}$').hasMatch(text);
  }

  /// Без изцяло празните редове.
  List<EmergencyContact> get _contactList => [
    for (final person in _people)
      if (!person.isEmpty)
        EmergencyContact(
          name: person.name.text.trim(),
          phone: person.phone.text.trim(),
        ),
  ];

  String? _contactError(AppLocalizations l10n, _ContactFields person) =>
      person.isEmpty || person.isComplete
      ? null
      : hasExtension(person.phone.text)
      ? l10n.emergencyContactExtension
      : l10n.emergencyContactMissing;

  String? _firstError(AppLocalizations l10n) => dialable(_number.text) == null
      ? l10n.emergencyNumberInvalid
      : !_qtcIsValid
      ? l10n.emergencyQtcInvalid
      : _people
            .map((person) => _contactError(l10n, person))
            .nonNulls
            .firstOrNull;

  void _touch(String _) => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    return UnsavedGuard(
      changed: _changed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.contactsOnly)
            ..._contactFields(l10n)
          else ...[
            Hint(l10n.emergencyEditHint),
            const SizedBox(height: 18),
            _text(
              l10n.emergencyDoNotGiveLabel,
              l10n.emergencyDoNotGiveHint,
              _doNotGive,
            ),
            FormTextField(
              label: l10n.emergencyVariant,
              controller: _variant,
              onChanged: _touch,
            ),
            _answer(
              l10n,
              l10n.emergencyEpilepsy,
              _epilepsy,
              (value) => _epilepsy = value,
            ),
            _answer(
              l10n,
              l10n.emergencyApnea,
              _apnea,
              (value) => _apnea = value,
            ),
            FormTextField(
              label: l10n.emergencyQtcMs,
              controller: _qtc,
              number: true,
              maxLength: 4,
              errorText: _checked && !_qtcIsValid
                  ? l10n.emergencyQtcInvalid
                  : null,
              onChanged: _touch,
            ),
            if (textOrNull(_qtc) != null)
              PickerLabel(
                label: l10n.emergencyQtcDate,
                builder: (label) => DateField(
                  label: label,
                  value: _qtcDate,
                  first: _child.birthDate,
                  last: today,
                  onChanged: (day) => setState(() => _qtcDate = day),
                ),
              ),
            _text(
              l10n.emergencyAnaesthesia,
              l10n.emergencyAnaesthesiaHint,
              _anaesthesia,
            ),
            _text(
              l10n.emergencyAllergies,
              l10n.emergencyAllergiesHint,
              _allergies,
            ),
            EmergencyCareFields(
              child: _child,
              draft: _care,
              onChanged: () => setState(() {}),
            ),
            ..._contactFields(l10n),
            _text(
              l10n.emergencyContactsNote,
              l10n.emergencyContactsHint,
              _contacts,
            ),
            _text(
              l10n.emergencyDoctorPlan,
              l10n.emergencyDoctorPlanHint,
              _plan,
              lines: 5,
            ),
            FormTextField(
              label: l10n.emergencyNumber,
              hint: l10n.emergencyNumberHint,
              controller: _number,
              phone: true,
              maxLength: 20,
              errorText: _checked && dialable(_number.text) == null
                  ? l10n.emergencyNumberInvalid
                  : null,
              onChanged: _touch,
            ),
          ],
          PrimaryButton(
            label: l10n.commonSave,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }

  List<Widget> _contactFields(AppLocalizations l10n) => [
    SectionTitle(l10n.emergencyContacts, first: true),
    for (final (index, person) in _people.indexed) ...[
      FieldPair(
        FormTextField(
          key: ObjectKey(person.name),
          label: l10n.emergencyContactName,
          controller: person.name,
          maxLength: 80,
          errorText: _checked ? _contactError(l10n, person) : null,
          onChanged: _touch,
        ),
        FormTextField(
          key: ObjectKey(person.phone),
          label: l10n.emergencyContactPhone,
          controller: person.phone,
          phone: true,
          maxLength: 40,
          onChanged: _touch,
        ),
      ),
      SecondaryButton(
        label: l10n.emergencyContactRemove(index + 1),
        icon: Icons.close,
        onPressed: () => setState(() => _people.remove(person)),
      ),
      const SizedBox(height: 6),
    ],
    SecondaryButton(
      label: l10n.emergencyContactAdd,
      icon: Icons.add,
      onPressed: () => setState(() {
        final person = _ContactFields();
        _people.add(person);
        _allPeople.add(person);
      }),
    ),
    const SizedBox(height: 10),
  ];

  Widget _text(
    String label,
    String hint,
    TextEditingController controller, {
    int lines = 3,
  }) => FormTextField(
    label: label,
    hint: hint,
    controller: controller,
    lines: lines,
    maxLength: 4000,
    onChanged: _touch,
  );

  Widget _answer(
    AppLocalizations l10n,
    String label,
    Answer? value,
    ValueChanged<Answer?> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label),
        const SizedBox(height: 8),
        SegmentedChoice(
          label: label,
          values: Answer.values,
          labelOf: l10n.answer,
          selected: value,
          // Второ докосване изчиства: „не е въведено“ е отделно от „не“.
          onChanged: (answer) =>
              setState(() => onChanged(answer == value ? null : answer)),
        ),
      ],
    ),
  );

  Future<void> _save() async {
    final l10n = context.l10n;
    setState(() => _checked = true);
    if (_firstError(l10n) case final error?) {
      showMessage(context, error);
      return;
    }
    final navigator = Navigator.of(context);
    final qtc = textOrNull(_qtc);
    final plan = textOrNull(_plan);
    final number = ref.read(emergencyNumberProvider.notifier);
    final children = ref.read(childrenRepositoryProvider);
    setState(() => _saving = true);
    try {
      await children.patch(
        _child.id,
        _care.addTo(
          ChildrenCompanion(
            variant: Value(textOrNull(_variant)),
            epilepsy: Value(_epilepsy),
            apnea: Value(_apnea),
            qtcMs: Value(qtc == null ? null : int.parse(qtc)),
            qtcDate: Value(qtc == null ? null : _qtcDate),
            anaesthesia: Value(textOrNull(_anaesthesia)),
            allergies: Value(textOrNull(_allergies)),
            contacts: Value(textOrNull(_contacts)),
            doctorPlan: Value(plan),
            doctorPlanChangedOn: plan == _child.doctorPlan
                ? const Value.absent()
                : Value(ref.read(todayProvider)),
            doNotGive: Value(textOrNull(_doNotGive)),
            contactList: Value(_contactList),
          ),
        ),
      );
      await number.set(dialable(_number.text)!);
    } on Object {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, l10n.commonSaveError);
      return;
    }
    if (!mounted) return;
    final (was, oldNumber) = (_child, _oldNumber);
    showMessage(
      context,
      l10n.treatmentSaved,
      onUndo: () async {
        await children.patch(
          was.id,
          ChildrenCompanion(
            variant: Value(was.variant),
            epilepsy: Value(was.epilepsy),
            apnea: Value(was.apnea),
            qtcMs: Value(was.qtcMs),
            qtcDate: Value(was.qtcDate),
            anaesthesia: Value(was.anaesthesia),
            allergies: Value(was.allergies),
            contacts: Value(was.contacts),
            doctorPlan: Value(was.doctorPlan),
            doctorPlanChangedOn: Value(was.doctorPlanChangedOn),
            doNotGive: Value(was.doNotGive),
            contactList: Value(was.contactList),
            usualEpisode: Value(was.usualEpisode),
            calming: Value(was.calming),
            feeding: Value(was.feeding),
          ),
        );
        await number.set(oldNumber);
      },
    );
    // Първо се разрешава излизането, после се затваря.
    setState(() => _saved = true);
    WidgetsBinding.instance.addPostFrameCallback((_) => navigator.pop());
  }
}

/// Полетата за един контакт.
class _ContactFields {
  _ContactFields([EmergencyContact? contact])
    : name = TextEditingController(text: contact?.name),
      phone = TextEditingController(text: contact?.phone);

  final TextEditingController name;
  final TextEditingController phone;

  bool get isEmpty => textOrNull(name) == null && textOrNull(phone) == null;

  bool get isComplete =>
      textOrNull(name) != null && dialable(phone.text) != null;
}
