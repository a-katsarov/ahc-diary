// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/device/app_lock.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../backup/backup_routes.dart';
import 'chart/chart_view.dart';
import 'data/diary_index.dart';
import 'data/report_labels.dart';
import 'report/report_content.dart';
import 'report/report_output.dart';
import 'report/report_pdf.dart';
import 'report_period.dart';
import 'widgets/report_widgets.dart';

/// Отчет за лекаря: период, преглед и после печат или PDF.
class DoctorReportPage extends ConsumerStatefulWidget {
  const DoctorReportPage({super.key, this.childId});

  /// `null` е избраното дете; иначе отчетът е само за четене.
  final String? childId;

  @override
  ConsumerState<DoctorReportPage> createState() => _DoctorReportPageState();
}

class _DoctorReportPageState extends ConsumerState<DoctorReportPage> {
  ReportPeriod? _period = ReportPeriod.weeks12;

  /// Избраните ръка дати, когато [_period] е `null`.
  List<Day> _custom = const [];
  bool _busy = false;
  ReportContent? _content;

  @override
  void initState() {
    super.initState();
    // Останал файл от предишно споделяне, ако приложението е било спряно.
    ref.read(reportOutputProvider).cleanUp().ignore();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: context.l10n.reportsDoctorReport,
    children: [
      ReportChildContent(
        childId: widget.childId,
        builder: (context, child) => AsyncContent(
          value: ref.watch(reportSourcesProvider(child.id)),
          builder: (sources) => sources.index.isEmpty
              ? const NoRecordsYet()
              : _report(context, child, sources),
        ),
      ),
    ],
  );

  /// Смята се наново само при промяна на записите, периода или езика.
  ReportContent _contentFor(
    BuildContext context,
    Child child,
    ReportSources sources,
  ) {
    final today = ref.watch(todayProvider);
    // Избраните дни може вече да ги няма, ако дневникът е намалял.
    final custom = [
      for (final day in _custom)
        if (day >= sources.index.firstVisibleDay) day,
    ];
    final days = _period == null && custom.isNotEmpty
        ? custom
        : (_period ?? ReportPeriod.weeks12).days(sources.index);
    final current = _content;
    if (current != null &&
        current.child == child &&
        current.sources == sources &&
        current.l10n == context.l10n &&
        current.printedOn == today &&
        current.days.first == days.first &&
        current.days.last == days.last) {
      return current;
    }
    return _content = ReportContent(
      child: child,
      sources: sources,
      days: days,
      formats: context.formats,
      printedOn: today,
    );
  }

  Widget _report(BuildContext context, Child child, ReportSources sources) {
    final l10n = context.l10n;
    final content = _contentFor(context, child, sources);
    final days = content.days;
    void choose(Day from, Day to) => setState(() {
      _period = null;
      _custom = daysBetween(from, to);
    });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.reportsPeriodLabel, first: true),
        ChipWrap(
          children: [
            for (final period in ReportPeriod.values)
              ChoicePill(
                label: period.label(l10n),
                selected: period == _period,
                onTap: () => setState(() => _period = period),
              ),
          ],
        ),
        const SizedBox(height: 20),
        DateField(
          label: l10n.reportsFrom,
          value: days.first,
          first: sources.index.firstVisibleDay,
          last: days.last,
          onChanged: (day) => choose(day, days.last),
        ),
        DateField(
          label: l10n.reportsTo,
          value: days.last,
          first: days.first,
          last: sources.index.today,
          onChanged: (day) => choose(days.first, day),
        ),
        if (content.isEmpty)
          const NoRecordsYet()
        else ...[
          if (child.origin == ChildOrigin.patient) ...[
            Hint(content.footer),
            const SizedBox(height: 12),
          ],
          ..._cards(context, content),
          PrimaryButton(
            label: l10n.reportsPrint,
            icon: Icons.print_outlined,
            onPressed: _busy ? null : () => _send(content),
          ),
          // На Android прегледът е отделен прозорец върху дневника.
          if (Theme.of(context).platform == TargetPlatform.android &&
              (ref.watch(lockSettingsProvider).value?.isOn ?? false))
            Hint(l10n.settingsPrintOpen),
          Builder(
            builder: (context) => SecondaryButton(
              label: l10n.reportsShare,
              icon: Icons.share_outlined,
              onPressed: _busy
                  ? null
                  : () => _send(content, shareFrom: _areaOf(context)),
            ),
          ),
          Hint(l10n.reportsPrintHint),
          const SizedBox(height: 6),
          Hint(l10n.reportsShareWarning),
          const SizedBox(height: 14),
        ],
        if (widget.childId == null)
          SecondaryButton(
            label: l10n.reportsOtherFormats,
            onPressed: () => context.push(BackupRoutes.backup),
          ),
      ],
    );
  }

  List<Widget> _cards(BuildContext context, ReportContent content) {
    final l10n = context.l10n;
    Widget card(String title, List<Widget> children) => AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [CardTitle(title), ...children],
      ),
    );
    return [
      card(content.heading, [
        for (final line in content.intro) Hint(line),
        const SizedBox(height: 12),
        FactGrid(content.facts),
        if (content.unclearNote case final note?) ...[
          const SizedBox(height: 10),
          Hint(note),
        ],
      ]),
      card(l10n.reportsTypesTitle, [
        if (content.typeRows.isEmpty)
          Text(content.noEpisodesText)
        else
          ReportTable(columns: content.typeColumns, rows: content.typeRows),
        for (final note in content.typeNotes)
          Padding(padding: const EdgeInsets.only(top: 6), child: Hint(note)),
      ]),
      card(l10n.reportsAidTitle, [
        if (content.aidRows.isEmpty)
          Text(l10n.reportsAidNone)
        else
          ReportTable(columns: content.aidColumns, rows: content.aidRows),
      ]),
      card(l10n.reportsTreatmentTitle, [
        if (content.treatmentRows.isEmpty) Text(l10n.reportsTreatmentNone),
        for (final row in content.treatmentRows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.name, style: Theme.of(context).textTheme.titleSmall),
                if (row.dose.isNotEmpty)
                  Text(row.dose, style: Theme.of(context).textTheme.bodySmall),
                Hint(row.record),
              ],
            ),
          ),
      ]),
      StatesCard(content.stateRows),
      for (final days in content.chartPeriods)
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.reportsChartTitle),
              if (content.chartPeriods.length > 1) ...[
                Hint(content.formats.period(days)),
                const SizedBox(height: 8),
              ],
              ChartView(
                sources: content.sources,
                childId: widget.childId,
                days: days,
                changes: content.changes,
                maxHours: content.chartMaxHours,
              ),
            ],
          ),
        ),
      card(l10n.reportsChangesTitle, [
        if (content.changeRows.isEmpty) Text(l10n.reportsChangesNone),
        for (final (index, row) in content.changeRows.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: LabelledText(
              label: '${index + 1}. ${row.date}, ${row.name}',
              value: row.text,
            ),
          ),
      ]),
      if (content.hasMore)
        card(l10n.reportsMoreTitle, [
          for (final note in content.recurrenceNotes)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(note, style: Theme.of(context).textTheme.bodySmall),
            ),
          if (content.summary.episodes.isNotEmpty) ...[
            const SizedBox(height: 8),
            _Subtitle(content.durationTitle),
            ReportTable(
              columns: content.durationColumns,
              rows: content.durationRows,
              firstFlex: 3,
            ),
          ],
          if (content.sideRows.isNotEmpty) ...[
            const SizedBox(height: 14),
            _Subtitle(l10n.reportsSidesTitle),
            ReportTable(columns: content.sideColumns, rows: content.sideRows),
            const SizedBox(height: 6),
            Hint(l10n.reportsSidesNote),
          ],
        ]),
      if (content.differingRows.isNotEmpty)
        card(l10n.reportsDifferingTitle, [
          for (final row in content.differingRows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.date, style: Theme.of(context).textTheme.titleSmall),
                  Hint(row.text),
                ],
              ),
            ),
          Hint(l10n.reportsDifferingNote),
        ]),
      if (content.hasDetails)
        card(l10n.detailsTitle, [
          for (final (title, rows) in content.answerTables)
            if (rows.isNotEmpty) ...[
              _Subtitle(title),
              for (final row in rows) ...[
                LabelledText(label: row.label, value: row.value),
                Hint(row.detail!),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 6),
            ],
          for (final row in content.detailRows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.what, style: Theme.of(context).textTheme.titleSmall),
                  Hint(row.date),
                  if (row.more.isNotEmpty) Hint(row.more),
                ],
              ),
            ),
          Hint(l10n.reportsDetailsNote),
        ]),
    ];
  }

  Rect _areaOf(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// Печат или, с [shareFrom], споделяне на същия файл.
  Future<void> _send(ReportContent content, {Rect? shareFrom}) async {
    final output = ref.read(reportOutputProvider);
    final l10n = content.l10n;
    setState(() => _busy = true);
    try {
      final fonts = await ReportFonts.load(rootBundle);
      final bytes = await buildReportPdf(content, fonts);
      final name = reportFileName(l10n, content.days);
      if (shareFrom == null) {
        await output.printPdf(bytes, name);
      } else {
        await output.sharePdf(bytes, name, shareFrom);
      }
    } on Object {
      if (mounted) showMessage(context, l10n.reportsOutputError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

/// Заглавие на таблица вътре в карта.
class _Subtitle extends StatelessWidget {
  const _Subtitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}
