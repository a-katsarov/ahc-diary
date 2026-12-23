// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../details/emergency_care.dart';
import '../treatment/plan_text.dart';

/// Попълненото от родителя в спешната карта, само за четене и към датата на
/// архива.
class PatientEmergencyCard extends ConsumerWidget {
  const PatientEmergencyCard(this.patient, {super.key});

  final Child patient;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.doctorEmergency),
          if (patient.archiveDate case final date?)
            Hint(l10n.doctorArchiveFrom(context.formats.fullDate(date))),
          const SizedBox(height: 8),
          AsyncContent(
            value: ref.watch(planItemsProvider(patient.id)),
            builder: (items) {
              final filled = _filled(context, ref, items);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: filled.isEmpty
                    ? [Text(l10n.emergencyNoData)]
                    : [...filled, Hint(l10n.doctorEmergencyFilled)],
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _filled(
    BuildContext context,
    WidgetRef ref,
    List<PlanItem> items,
  ) {
    final l10n = context.l10n;
    final formats = context.formats;
    // Планът е към архива: спряното след него тук още не е известно.
    final Day day = patient.archiveDate ?? ref.watch(todayProvider);
    final keepGoing = [
      for (final item in items)
        if (item.isActiveOn(day) && item.doNotStopAbruptly) l10n.planName(item),
    ];
    final fields = [
      (
        l10n.emergencyDoctorPlan,
        _lines([
          patient.doctorPlan,
          if (patient.doctorPlanChangedOn case final changed?
              when patient.doctorPlan != null)
            l10n.emergencyPlanChanged(formats.fullDate(changed)),
        ]),
      ),
      (l10n.emergencyAllergies, patient.allergies),
      (
        l10n.emergencyEpilepsy,
        patient.epilepsy == null ? null : l10n.answer(patient.epilepsy!),
      ),
      (
        l10n.emergencyQtc,
        patient.qtcMs == null
            ? null
            : l10n.emergencyQtcValue(
                patient.qtcMs!,
                patient.qtcDate == null
                    ? l10n.emergencyNoDate
                    : formats.fullDate(patient.qtcDate!),
              ),
      ),
      (
        l10n.emergencyApnea,
        patient.apnea == null ? null : l10n.answer(patient.apnea!),
      ),
      (l10n.emergencyAnaesthesia, patient.anaesthesia),
      (
        l10n.enumObservationWeight,
        emergencyWeight(l10n, ref.watch(latestWeightProvider(patient.id))),
      ),
      for (final (:label, :value) in emergencyCareLines(l10n, patient))
        (label, value),
      (
        l10n.emergencyContacts,
        _lines([
          for (final contact in patient.contactList)
            '${contact.name}, ${contact.phone}',
          patient.contacts,
        ]),
      ),
    ];
    return [
      if (patient.doNotGive case final text?)
        NoticeBox(title: l10n.emergencyDoNotGive, body: '\n$text'),
      if (keepGoing.isNotEmpty)
        NoticeBox(
          title: '${l10n.emergencyKeepGoing}:',
          body: keepGoing.join(', '),
        ),
      for (final (label, value) in fields)
        if (value != null) _Field(label, value),
    ];
  }

  String? _lines(List<String?> lines) {
    final filled = lines.nonNulls;
    return filled.isEmpty ? null : filled.join('\n');
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hint(label),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    ),
  );
}
