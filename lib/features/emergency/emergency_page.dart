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
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../details/emergency_care.dart';
import '../episode/episode_text.dart';
import '../treatment/given_dose.dart';
import '../treatment/intake_slots.dart';
import '../treatment/plan_labels.dart';
import '../treatment/plan_text.dart';
import '../treatment/treatment_routes.dart';
import 'dialer.dart';
import 'emergency_number.dart';
import 'emergency_routes.dart';

/// Спешната карта: за екипа на 112 и анестезиолога, без интернет.
class EmergencyPage extends StatefulWidget {
  const EmergencyPage({super.key, this.readOnly = false});

  /// Отворена върху заключения дневник: без преходи към другите екрани.
  final bool readOnly;

  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage> {
  /// Езикът на картата; `null` е езикът на приложението.
  String? _language;

  /// Друго дете, без да се сменя изборът в приложението.
  String? _childId;

  @override
  Widget build(BuildContext context) {
    final language = _language ?? context.l10n.localeName;
    // Лекарят може да чете на друг език, без родителят да сменя приложението.
    return Localizations.override(
      context: context,
      locale: Locale(language),
      child: Builder(
        builder: (context) {
          final l10n = context.l10n;
          return AppPage(
            title: l10n.emergencyTitle,
            children: [
              const _EmergencyNumber(),
              SegmentedChoice(
                label: l10n.emergencyLanguage,
                values: const ['en', 'bg'],
                labelOf: (code) => code == 'en'
                    ? l10n.settingsLanguageEnglish
                    : l10n.settingsLanguageBulgarian,
                selected: language,
                onChanged: (code) => setState(() => _language = code),
              ),
              const SizedBox(height: 12),
              ActiveChildContent(
                builder: (context, active) => _Cards(
                  selected: _childId ?? active.id,
                  active: active,
                  readOnly: widget.readOnly,
                  onSelected: (id) => setState(() => _childId = id),
                ),
              ),
              Hint(l10n.emergencyLanguageHint),
            ],
          );
        },
      ),
    );
  }
}

/// Отваря набирането с готов номер; обаждането потвърждава човекът.
Future<void> _dial(BuildContext context, String number) async {
  if (await openDialer(number) || !context.mounted) return;
  showMessage(context, context.l10n.emergencyCallFailed(number));
}

class _EmergencyNumber extends ConsumerWidget {
  const _EmergencyNumber();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final number = ref.watch(emergencyNumberProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          backgroundColor: AppColors.of(context).strongBadge(BadgeTone.crimson),
          foregroundColor: Colors.white,
          textStyle: Theme.of(context).textTheme.titleLarge,
        ),
        icon: const Icon(Icons.call, size: 26),
        label: Text(
          context.l10n.emergencyCall(number),
          textAlign: TextAlign.center,
        ),
        onPressed: () => _dial(context, number),
      ),
    );
  }
}

/// Картата на избраното дете; при повече от едно и изборът.
class _Cards extends ConsumerWidget {
  const _Cards({
    required this.selected,
    required this.active,
    required this.readOnly,
    required this.onSelected,
  });

  final String selected;
  final Child active;
  final bool readOnly;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childrenProvider).value ?? [active];
    final child =
        children.where((child) => child.id == selected).firstOrNull ?? active;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (children.length > 1) ...[
          Text(context.l10n.emergencyChild),
          const SizedBox(height: 8),
          ChipWrap(
            children: [
              for (final other in children)
                ChoicePill(
                  label: other.name,
                  selected: other.id == child.id,
                  onTap: () => onSelected(other.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        _Card(child, readOnly: readOnly, isActive: child.id == active.id),
      ],
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card(this.child, {required this.readOnly, required this.isActive});

  final Child child;
  final bool readOnly;

  /// Данните се променят само за избраното в приложението дете.
  final bool isActive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(
                '${child.name}, ${context.formats.age(child.birthDate, today)}',
              ),
              // До възрастта: по него се смятат дозите в болницата.
              if (emergencyWeight(
                    l10n,
                    ref.watch(latestWeightProvider(child.id)),
                  )
                  case final weight?) ...[
                Text(
                  l10n.detailsLine(l10n.enumObservationWeight, weight),
                  style: text.titleSmall,
                ),
                const SizedBox(height: 8),
              ],
              Text(l10n.emergencyDiagnosis, style: text.titleSmall),
              const SizedBox(height: 4),
              Text(
                l10n.emergencyBorn(context.formats.fullDate(child.birthDate)),
              ),
              _Field(l10n.emergencyVariant, child.variant),
              const SizedBox(height: 8),
              Hint(l10n.emergencySummary),
              if (l10n.localeName != 'en')
                Localizations.override(
                  context: context,
                  locale: const Locale('en'),
                  child: Builder(
                    builder: (context) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Hint(context.l10n.emergencySummary),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (child.doNotGive case final text?)
          NoticeBox(title: l10n.emergencyDoNotGive, body: '\n$text')
        else
          _Section(l10n.emergencyDoNotGive, const [_FreeText(null)]),
        _Section(l10n.emergencyDoctorPlan, [
          _FreeText(child.doctorPlan),
          if (child.doctorPlanChangedOn case final day?
              when child.doctorPlan != null)
            Hint(l10n.emergencyPlanChanged(context.formats.fullDate(day))),
        ]),
        _Section(l10n.emergencyRisks, [
          _Field(l10n.emergencyAllergies, child.allergies),
          _Field(
            l10n.emergencyEpilepsy,
            child.epilepsy == null ? null : l10n.answer(child.epilepsy!),
          ),
          _Field(
            l10n.emergencyQtc,
            child.qtcMs == null
                ? null
                : l10n.emergencyQtcValue(
                    child.qtcMs!,
                    child.qtcDate == null
                        ? l10n.emergencyNoDate
                        : context.formats.fullDate(child.qtcDate!),
                  ),
            missing: l10n.emergencyNoResult,
          ),
          _Field(
            l10n.emergencyApnea,
            child.apnea == null ? null : l10n.answer(child.apnea!),
          ),
          _Field(l10n.emergencyAnaesthesia, child.anaesthesia),
        ]),
        // Не е за това дете, затова е отделно от въведеното.
        _Section(l10n.emergencyGeneral, [
          Text(
            '${l10n.emergencyAnaesthesia}: ${l10n.emergencyAnaesthesiaNote}',
          ),
        ]),
        _Section(l10n.emergencyContacts, [
          for (final contact in child.contactList) _ContactRow(contact),
          if (child.contacts != null || child.contactList.isEmpty)
            _FreeText(child.contacts),
        ]),
        AsyncContent(
          value: ref.watch(planItemsProvider(child.id)),
          builder: (items) => _PlanSections(child: child, items: items),
        ),
        if (emergencyCareLines(l10n, child) case final lines
            when lines.isNotEmpty)
          _Section(l10n.detailsCareSection, [
            for (final (:label, :value) in lines) _Field(label, value),
          ]),
        if (!readOnly && isActive) ...[
          SecondaryButton(
            label: l10n.emergencyEdit,
            icon: Icons.edit_outlined,
            onPressed: () => context.push(EmergencyRoutes.edit),
          ),
          SecondaryButton(
            label: l10n.emergencyChangePlan,
            icon: Icons.medication_outlined,
            onPressed: () => context.go(TreatmentRoutes.treatment),
          ),
        ],
      ],
    );
  }
}

class _PlanSections extends ConsumerWidget {
  const _PlanSections({required this.child, required this.items});

  final Child child;
  final List<PlanItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    return AsyncContent(
      value: ref.watch(planChangesProvider(child.id)),
      builder: (changes) {
        // Продуктът, какъвто е днес: доза, концентрация и начин са от един и
        // същи ден и при насрочена промяна.
        final active = [
          for (final item in items)
            if (item.isActiveOn(today)) planItemOn(item, changes, today),
        ];
        final continued = {for (final item in active) ?item.continuesId};
        final ongoing = [
          for (final item in active)
            if (item.role == PlanRole.ongoing) item,
        ];
        final during = [
          for (final item in active)
            if (item.role == PlanRole.duringEpisode) item,
        ];
        final keepGoing = [
          for (final item in active)
            if (item.doNotStopAbruptly) l10n.planName(item),
        ];
        final stopped = [
          for (final item in items)
            if (item.endedOn case final day?
                when day <= today &&
                    day > today.addDays(-30) &&
                    !continued.contains(item.id))
              item,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final twins in duplicateItems(items, today))
              NoticeBox(
                title: l10n.emergencyDuplicate(l10n.planName(twins.first)),
              ),
            _Section(l10n.emergencyDuring, [
              if (during.isEmpty) const _FreeText(null),
              for (final item in during)
                _PlanLine(
                  title: [
                    l10n.planName(item),
                    ?l10n.planDose(item),
                    if (item.oxygenDevice case final device?)
                      l10n.oxygenDevice(device),
                    if (item.route case final route?) l10n.givingRoute(route),
                  ].join(', '),
                  details: [
                    ?_strength(l10n, item, changes, today),
                    ?item.whenToGive,
                    ?item.repeatRule,
                    if (item.prescribedBy case final name?)
                      l10n.emergencyPrescribedBy(name),
                  ],
                ),
            ]),
            _Section(l10n.emergencyOngoing, [
              if (ongoing.isEmpty) const _FreeText(null),
              for (final item in ongoing)
                _PlanLine(
                  title: l10n.planName(item),
                  details: [
                    [
                      l10n.scheduleText(item),
                      if (item.times.isEmpty) l10n.treatmentAllDay,
                      if (item.route case final route?) l10n.givingRoute(route),
                    ].where((part) => part.isNotEmpty).join(', '),
                    ?_strength(l10n, item, changes, today),
                    if (item.brandAndBatch case final brand?)
                      '${l10n.treatmentBrand}: $brand',
                  ],
                ),
              if (keepGoing.isNotEmpty)
                NoticeBox(
                  title: '${l10n.emergencyKeepGoing}:',
                  body: keepGoing.join(', '),
                ),
            ]),
            if (stopped.isNotEmpty)
              _Section(l10n.emergencyStopped, [
                for (final item in stopped)
                  _PlanLine(
                    title: l10n.planName(item),
                    details: [
                      l10n.treatmentStoppedOn(
                        context.formats.fullDate(item.endedOn!),
                      ),
                    ],
                  ),
              ]),
            AsyncContent(
              value: ref.watch(aidGivenProvider(child.id)),
              builder: (aid) => _Section(l10n.emergencyLastGiven, [
                for (final line in _lastGiven(context, ref, changes, aid))
                  Text(line),
              ]),
            ),
            AsyncContent(
              value: ref.watch(intakesProvider(child.id)),
              builder: (intakes) => _Section(l10n.emergencyIntakes, [
                for (final line in _lastIntakes(context, ref, changes, intakes))
                  Text(line),
              ]),
            ),
          ],
        );
      },
    );
  }

  String? _strength(
    AppLocalizations l10n,
    PlanItem item,
    List<PlanChange> changes,
    Day today,
  ) {
    if (item.concentration case final strength?) {
      final label = item.category == PlanCategory.cbd
          ? l10n.treatmentCbdStrength
          : l10n.treatmentStrength;
      return '$label: $strength';
    }
    final now = items.firstWhere((other) => other.id == item.id);
    return isStrengthUnknownOn(now, changes, today)
        ? l10n.treatmentStrengthUnknown
        : null;
  }

  /// Всичко от последния пристъп с помощ и всичко дадено при пристъп през
  /// последните 24 часа. Едно и също не се повтаря: би изглеждало като две дози.
  List<String> _lastGiven(
    BuildContext context,
    WidgetRef ref,
    List<PlanChange> changes,
    List<AidGiven> aid,
  ) {
    final l10n = context.l10n;
    // Подредени са по час на даване.
    final last = aid.lastOrNull;
    if (last == null) return [l10n.emergencyNoRecords];
    final since = _dayAgo(ref);
    final byId = {for (final item in items) item.id: item};
    return [
      for (final given in aid)
        if (given.episodeId == last.episodeId || !given.givenAt.isBefore(since))
          [
            // Името и категорията са от самата помощ: преместената от друго
            // дете няма продукт в този план.
            l10n.aidName(given, byId[given.planItemId]),
            // Свободният текст е всичко, което е записано, а мярката няма
            // количество: при тях няма какво да се потвърждава.
            if (given.actualAmount case final amount?)
              '${l10n.amountText(amount)}${_aidStrength(given, byId, changes)}'
            else if ((given.planItemId != null || given.productName != null) &&
                given.categoryOr(byId[given.planItemId]) !=
                    PlanCategory.measure)
              '${l10n.emergencyAmountOpen}'
                  '${_aidStrength(given, byId, changes)}',
            _at(context, given.start),
          ].join(', '),
    ];
  }

  /// „ (1 mg/ml)“: милилитри без концентрация не казват колко е дадено.
  String _aidStrength(
    AidGiven given,
    Map<String, PlanItem> byId,
    List<PlanChange> changes,
  ) {
    final strength = aidDoseOn(
      given,
      byId[given.planItemId],
      changes,
    ).concentration;
    return strength == null ? '' : ' ($strength)';
  }

  /// Отбелязаните приеми през последните 24 часа: по реалния час, а без него по
  /// планирания. Даденото е от отметката. „Не знам“ и различните отметки на
  /// двамата родители също са тук: екипът трябва да знае, че не е сигурно.
  List<String> _lastIntakes(
    BuildContext context,
    WidgetRef ref,
    List<PlanChange> changes,
    List<Intake> intakes,
  ) {
    final l10n = context.l10n;
    final zone = ref.read(dayZoneProvider);
    final today = ref.read(todayProvider);
    final since = _dayAgo(ref);
    final now = since.add(const Duration(days: 1));
    final byId = {for (final item in items) item.id: item};
    final stamp = ref.read(recordStampProvider);
    final lines = <(DateTime, String)>[];
    // Прием от онзи ден може да е даден след полунощ.
    for (final day in [today.addDays(-2), today.addDays(-1), today]) {
      for (final slot in intakeSlots(
        l10n,
        items: items,
        changes: changes,
        intakes: intakes,
        day: day,
      )) {
        final both = slot.differs || slot.detailsDiffer;
        final marks = both ? slot.marks : [?slot.intake];
        if (marks.every((mark) => mark.status == IntakeStatus.missed)) continue;
        final planned = slot.time == null
            ? null
            : zone.momentOf(day, slot.time!);
        bool recent(Intake mark) {
          final at = mark.takenAt ?? planned?.utc;
          return at == null
              ? day == today
              : !at.isBefore(since) && !at.isAfter(now);
        }

        if (!marks.any(recent)) continue;
        final item = byId[slot.item.id]!;
        lines.add((
          marks.first.takenAt ?? planned?.utc ?? zone.startOf(day),
          [
            '${l10n.planName(slot.item)}: ',
            if (slot.differs) ...[
              l10n.emergencyDoseDiffers,
              ', ',
              l10n.emergencyDosePlanned(_plannedAt(context, day, planned)),
              ': ',
            ],
            if (both)
              (slot.differs
                  ? (String text) => text
                  : l10n.treatmentMarkedByTwo)(
                [
                  for (final mark in marks)
                    '${_markText(context, mark, intakeDoseOn(mark, item, changes), plannedAt: _plannedAt(context, day, planned), withPlan: !slot.differs, separator: ', ')} (${markOwner(l10n, stamp, mark)})',
                ].join('; '),
              )
            else
              _markText(
                context,
                marks.single,
                intakeDoseOn(marks.single, item, changes),
                plannedAt: _plannedAt(context, day, planned),
                withPlan: true,
              ),
          ].join(),
        ));
      }
    }
    lines.sort((a, b) => a.$1.compareTo(b.$1));
    return lines.isEmpty
        ? [l10n.emergencyNoRecords]
        : [for (final (_, line) in lines) line];
  }

  String _plannedAt(BuildContext context, Day day, Moment? planned) =>
      planned == null
      ? '${context.formats.fullDate(day)}, ${context.l10n.treatmentAllDay}'
      : _at(context, planned);

  /// „дадено 3 ml (1 mg/ml); час по план 20:00, реалният не е записан“.
  String _markText(
    BuildContext context,
    Intake mark,
    GivenDose dose, {
    required String plannedAt,
    required bool withPlan,
    String separator = '; ',
  }) {
    final l10n = context.l10n;
    final status = l10n.intakeStatus(mark.status).toLowerCase();
    if (mark.status == IntakeStatus.missed) return status;
    if (mark.status == IntakeStatus.unknown) {
      return [
        l10n.emergencyDoseUnsure,
        if (withPlan) l10n.emergencyDosePlanned(plannedAt),
      ].join(separator);
    }
    final full = countsAsTaken(mark.status);
    final amount = switch (mark.actualAmount) {
      final amount? => l10n.amountText(amount),
      null when full => l10n.doseText(dose),
      null => l10n.emergencyAmountOpen,
    };
    final strength = dose.concentration == null
        ? ''
        : ' (${dose.concentration})';
    final at = switch (mark.takenAt) {
      final at? => _at(context, Moment(at, mark.takenAtOffset ?? 0)),
      null => null,
    };
    final isLate = mark.status == IntakeStatus.later && at == null;
    return [
      if (isLate) ...[
        l10n.emergencyDoseLater,
        if (amount != null) '$amount$strength',
      ] else if (full)
        amount == null
            ? l10n.intakeStatus(IntakeStatus.given).toLowerCase()
            : '${l10n.emergencyDoseGiven(amount)}$strength'
      else
        '$status, $amount$strength',
      if (at != null)
        at
      else if (withPlan)
        isLate
            ? l10n.emergencyDosePlanned(plannedAt)
            : l10n.emergencyDosePlanTime(plannedAt),
    ].join(separator);
  }

  DateTime _dayAgo(WidgetRef ref) =>
      ref.read(clockProvider)().toUtc().subtract(const Duration(days: 1));

  String _at(BuildContext context, Moment moment) =>
      context.l10n.emergencyGivenAt(
        context.formats.fullDate(moment.day),
        context.formats.time(moment.time),
      );
}

/// Име и телефон с бутон за набиране.
class _ContactRow extends StatelessWidget {
  const _ContactRow(this.contact);

  final EmergencyContact contact;

  @override
  Widget build(BuildContext context) {
    final number = dialable(contact.phone);
    return AppListRow(
      divider: false,
      title: contact.name,
      subtitle: contact.phone,
      trailing: number == null
          ? null
          : IconButton.filledTonal(
              tooltip: context.l10n.emergencyContactCall(contact.name),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(Icons.call),
              onPressed: () => _dial(context, number),
            ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [CardTitle(title), ...children],
    ),
  );
}

/// Надпис и стойност; без стойност пише, че не е въведено.
class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.missing});

  final String label;
  final String? value;
  final String? missing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = AppColors.of(context).muted;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hint(label),
            Text(
              value ?? missing ?? context.l10n.emergencyNoData,
              style: value == null
                  ? text.bodyLarge?.copyWith(
                      color: muted,
                      fontStyle: FontStyle.italic,
                    )
                  : text.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// Свободен текст от родителя или лекаря; може да се маркира и копира.
class _FreeText extends StatelessWidget {
  const _FreeText(this.text);

  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? Text(
          context.l10n.emergencyNoData,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.of(context).muted,
            fontStyle: FontStyle.italic,
          ),
        )
      : SelectableText(text!, style: Theme.of(context).textTheme.bodyLarge);
}

class _PlanLine extends StatelessWidget {
  const _PlanLine({required this.title, required this.details});

  final String title;
  final List<String> details;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        for (final line in details) Text(line),
      ],
    ),
  );
}
