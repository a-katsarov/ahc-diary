// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../data/providers.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import 'calendar_tab.dart';
import 'data/diary_index.dart';
import 'factors_tab.dart';
import 'reports_routes.dart';
import 'timeline_tab.dart';
import 'widgets/report_widgets.dart';

/// Разделът „Справки“: календар, времева линия и фактори.
class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key, this.childId});

  /// Внесен пациент, само за четене; `null` е избраното дете.
  final String? childId;

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 3, vsync: this)
    ..addListener(() => setState(() {}));

  /// `null` е текущият месец.
  Day? _month;
  FactorOutcome _outcome = FactorOutcome.episode;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final patientId = widget.childId;
    final child = patientId == null
        ? ref.watch(activeChildProvider).value
        : ref.watch(reportChildProvider(patientId)).value;
    // Седем клетки по 48 dp са 336: на тесен екран решетката на календара
    // взима от страничния отстъп, а всичко друго си остава на 16.
    final side = _tabs.index == 0
        ? ((MediaQuery.sizeOf(context).width - 7 * 48) / 2).clamp(0.0, 16.0)
        : 16.0;
    final inset = EdgeInsets.symmetric(horizontal: 16 - side);
    return AppPage(
      sidePadding: side,
      title: child == null ? l10n.navReports : l10n.reportsTitle(child.name),
      actions: [if (patientId == null) const EmergencyButton()],
      header: child == null ? null : _TabHeader(_tabs),
      children: [
        ReportChildContent(
          childId: patientId,
          builder: (context, child) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Справките за пациент свършват в деня на архива, не днес.
              if (child.archiveDate case final date?
                  when patientId != null) ...[
                Padding(
                  padding: inset,
                  child: Hint(
                    l10n.doctorArchiveFrom(context.formats.fullDate(date)),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              AsyncContent(
                value: ref.watch(reportSourcesProvider(child.id)),
                builder: (sources) => KeyedSubtree(
                  // Изборите на едно дете не важат за другото.
                  key: ValueKey((child.id, _tabs.index)),
                  child: _tab(sources, inset),
                ),
              ),
              Padding(
                padding: inset,
                child: SecondaryButton(
                  label: l10n.reportsDoctorReport,
                  icon: Icons.assignment_outlined,
                  onPressed: () => context.push(
                    patientId == null
                        ? ReportsRoutes.doctorReport
                        : ReportsRoutes.doctorReportFor(patientId),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tab(ReportSources sources, EdgeInsets inset) {
    final index = sources.index;
    void choose(FactorOutcome value) => setState(() => _outcome = value);
    var month = _month ?? index.today;
    if (month < index.firstVisibleDay) month = index.firstVisibleDay;
    return switch (_tabs.index) {
      0 => CalendarTab(
        inset: inset,
        index: index,
        month: month,
        onMonth: (value) => setState(() => _month = value),
        outcome: _outcome,
        onOutcome: choose,
        childId: widget.childId,
      ),
      1 => TimelineTab(sources: sources, childId: widget.childId),
      _ => FactorsTab(index: index, outcome: _outcome, onOutcome: choose),
    };
  }
}

class _TabHeader extends StatelessWidget {
  const _TabHeader(this.controller);

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // При едър текст и на най-тесните телефони трите надписа не се събират и
    // редът се плъзга.
    final scrolls =
        isLargeText(context) || MediaQuery.sizeOf(context).width < 350;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        type: MaterialType.transparency,
        child: TabBar(
          controller: controller,
          isScrollable: scrolls,
          tabAlignment: scrolls ? TabAlignment.start : TabAlignment.fill,
          labelPadding: EdgeInsets.symmetric(horizontal: scrolls ? 16 : 4),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white,
          labelStyle: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w700),
          unselectedLabelStyle: Theme.of(context).textTheme.bodyMedium,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          dividerColor: Colors.transparent,
          tabs: [
            for (final label in [
              l10n.reportsTabCalendar,
              l10n.reportsTabTimeline,
              l10n.reportsTabFactors,
            ])
              Tab(height: 48, text: label),
          ],
        ),
      ),
    );
  }
}
