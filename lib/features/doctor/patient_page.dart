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
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../children/child_deletion.dart';
import '../details/details_routes.dart';
import '../reports/reports_routes.dart';
import '../video/video_list.dart';
import '../video/video_providers.dart';
import 'doctor_page.dart';
import 'doctor_routes.dart';
import 'patient_data.dart';
import 'patient_emergency.dart';

/// Един пациент. Оттук се гледа; нищо в записите му не се променя.
class PatientPage extends ConsumerStatefulWidget {
  const PatientPage({super.key, required this.patientId});

  final String patientId;

  @override
  ConsumerState<PatientPage> createState() => _PatientPageState();
}

class _PatientPageState extends ConsumerState<PatientPage> {
  bool _deleting = false;

  @override
  Widget build(BuildContext context) {
    ref.watch(unlinkedVideosProvider);
    final l10n = context.l10n;
    final value = ref.watch(patientProvider(widget.patientId));
    final name = value.value?.name;
    return AppPage(
      title: name == null ? l10n.doctorTitle : l10n.doctorPatient(name),
      children: [
        AsyncContent(
          value: value,
          builder: (patient) => patient == null
              ? NoticeBox(title: l10n.doctorGone)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _content(patient),
                ),
        ),
      ],
    );
  }

  List<Widget> _content(Child patient) {
    final l10n = context.l10n;
    final consent = patient.consentConfirmedAt;
    final rows = [
      (
        Icons.assignment_outlined,
        BadgeTone.blue,
        l10n.reportsDoctorReport,
        l10n.doctorReportHint,
        ReportsRoutes.doctorReportFor(patient.id),
      ),
      (
        Icons.calendar_month_outlined,
        BadgeTone.navy,
        l10n.doctorCalendar,
        l10n.doctorCalendarHint,
        ReportsRoutes.reportsFor(patient.id),
      ),
      (
        Icons.tune,
        BadgeTone.plum,
        l10n.detailsTitle,
        l10n.detailsMoreHint,
        DetailsRoutes.detailsFor(patient.id),
      ),
      (
        Icons.download_outlined,
        BadgeTone.leaf,
        l10n.doctorUpdate,
        l10n.doctorUpdateHint,
        DoctorRoutes.import,
      ),
    ];
    return [
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PatientFacts(patient, named: false),
            Hint(
              [
                l10n.doctorReadOnly,
                if (consent != null)
                  l10n.doctorConsentOn(
                    context.formats.fullDate(
                      ref.watch(dayZoneProvider).dayOf(consent),
                    ),
                  ),
              ].join('. '),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      if (ref.watch(patientDoubtsProvider(patient.id)).value case final doubts?
          when doubts.episodes + doubts.answers > 0) ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.people_outline,
              size: 20,
              color: AppColors.of(context).muted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Hint(
                l10n.doctorDoubts(doubts.episodes, doubts.answers).trim(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
      if (ref.watch(isAlsoOwnProvider(patient.id))) ...[
        Hint(l10n.doctorAlsoOwn),
        const SizedBox(height: 12),
      ],
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          children: [
            for (final (index, (icon, tone, title, hint, location))
                in rows.indexed)
              AppListRow(
                divider: index > 0,
                leading: isLargeText(context) ? null : IconBadge(icon, tone),
                title: title,
                subtitle: hint,
                onTap: () => context.push(location),
              ),
          ],
        ),
      ),
      PatientEmergencyCard(patient),
      VideoListCard(
        ref.watch(attachmentsProvider(patient.id)).value ?? const [],
      ),
      const SizedBox(height: 12),
      SecondaryButton(
        label: l10n.doctorDelete,
        danger: true,
        onPressed: _deleting ? null : () => _delete(patient),
      ),
      Hint(l10n.doctorResponsible),
    ];
  }

  Future<void> _delete(Child patient) async {
    final l10n = context.l10n;
    final agreed = await confirm(
      context,
      title: l10n.doctorDeleteTitle,
      body: l10n.doctorDeleteBody,
      confirmLabel: l10n.doctorDelete,
    );
    if (!agreed || !mounted) return;
    final names = ref.read(unlinkedVideosProvider).value ?? const <String>[];
    final withUnlinked =
        names.isNotEmpty &&
        await confirm(
          context,
          title: l10n.videoUnlinkedDeleteTitle(names.length),
          body: l10n.videoUnlinkedWhose(names.length),
          confirmLabel: l10n.videoUnlinkedToo,
          cancelLabel: l10n.videoUnlinkedLater,
        );
    if (!mounted) return;
    setState(() => _deleting = true);
    final navigator = Navigator.of(context);
    final deletion = ref.read(childDeletionProvider);
    try {
      await deletion.delete(
        patient.id,
        unlinked: withUnlinked ? names : const [],
      );
    } on Object {
      if (!mounted) return;
      setState(() => _deleting = false);
      showMessage(context, l10n.doctorDeleteError);
      return;
    }
    if (!mounted) return;
    showMessage(context, l10n.doctorDeleted);
    navigator.pop();
  }
}
