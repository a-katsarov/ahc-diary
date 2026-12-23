// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import 'doctor_routes.dart';
import 'patient_data.dart';

/// Режим за лекар: пациентите, внесени от архиви.
class DoctorPage extends ConsumerWidget {
  const DoctorPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppPage(
      title: l10n.doctorTitle,
      children: [
        Hint(l10n.doctorIntro),
        const SizedBox(height: 16),
        AsyncContent(
          value: ref.watch(patientsProvider),
          builder: (patients) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (patients.isEmpty)
                EmptyState(
                  icon: Icons.medical_information_outlined,
                  tone: BadgeTone.navy,
                  title: l10n.doctorNone,
                  body: l10n.doctorNoneBody,
                )
              else ...[
                for (final patient in patients) _PatientCard(patient),
                Hint(l10n.doctorFilledHint),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
        PrimaryButton(
          label: l10n.doctorImport,
          icon: Icons.download_outlined,
          onPressed: () => context.push(DoctorRoutes.import),
        ),
        Hint(l10n.doctorResponsible),
      ],
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard(this.patient);

  final Child patient;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    onTap: () => context.push(DoctorRoutes.patient(patient.id)),
    child: Row(
      children: [
        Expanded(child: PatientFacts(patient, named: true)),
        const Icon(Icons.chevron_right),
      ],
    ),
  );
}

/// Кой е, от кога е архивът и колко е попълнено.
class PatientFacts extends ConsumerWidget {
  const PatientFacts(this.patient, {super.key, required this.named});

  final Child patient;

  /// С името; на страницата на пациента то е в заглавието.
  final bool named;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final formats = context.formats;
    final age = formats.age(patient.birthDate, ref.watch(todayProvider));
    final summary = ref.watch(patientSummaryProvider(patient.id)).value;
    final variant = patient.variant?.trim() ?? '';
    return AppListRow(
      divider: false,
      leading: ChildAvatar(patient),
      title: named ? '${patient.name}, $age' : age,
      subtitle: [
        if (variant.isNotEmpty) variant,
        if (patient.archiveDate case final date?)
          l10n.doctorArchiveFrom(formats.fullDate(date)),
        if (summary != null)
          l10n.doctorFilled(summary.filled, summary.days, summary.episodes),
      ].join('\n'),
    );
  }
}
