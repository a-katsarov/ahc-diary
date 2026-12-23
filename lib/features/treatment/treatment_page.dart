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
import 'plan_actions.dart';
import 'plan_labels.dart';
import 'plan_periods.dart';
import 'plan_text.dart';
import 'treatment_routes.dart';

/// Планът: при пристъп, постоянно, спрени и история на промените.
class TreatmentPage extends ConsumerWidget {
  const TreatmentPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final child = ref.watch(activeChildProvider).value;
    final large = isLargeText(context);
    return AppPage(
      // При едър текст дългата дума не се събира до спешния бутон.
      title: child == null || large
          ? l10n.navTreatment
          : l10n.treatmentTitle(child.name),
      actions: const [EmergencyButton()],
      children: [
        if (child != null && large) SectionTitle(child.name, first: true),
        ActiveChildContent(
          builder: (context, child) => AsyncContent(
            value: ref.watch(planItemsProvider(child.id)),
            // Без историята би се видяла насрочената доза вместо днешната.
            builder: (items) => AsyncContent(
              value: ref.watch(planChangesProvider(child.id)),
              builder: (changes) =>
                  _Plan(child: child, items: items, changes: changes),
            ),
          ),
        ),
      ],
    );
  }
}

class _Plan extends ConsumerWidget {
  const _Plan({
    required this.child,
    required this.items,
    required this.changes,
  });

  final List<PlanChange> changes;

  final Child child;
  final List<PlanItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final intakes = ref.watch(intakesProvider(child.id)).value ?? const [];
    final continued = {for (final item in items) ?item.continuesId};
    // Всеки ред показва каквото важи днес.
    final shown = [for (final item in items) planItemOn(item, changes, today)];
    bool isEnded(PlanItem item) =>
        item.endedOn != null && item.endedOn! <= today;
    // Започнатият отново е на едно място: при действащите.
    final stopped = [
      for (final item in shown)
        if (isEnded(item) && !continued.contains(item.id)) item,
    ];
    final current = [
      for (final item in shown)
        if (!isEnded(item)) item,
    ];
    final during = [
      for (final item in current)
        if (item.role == PlanRole.duringEpisode) item,
    ];
    final ongoing = [
      for (final item in current)
        if (item.role == PlanRole.ongoing) item,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (items.isNotEmpty) ...[
          Hint(l10n.treatmentRowHint),
          const SizedBox(height: 12),
        ],
        for (final twins in duplicateItems(items, today))
          _DuplicateCard(
            items: [for (final item in twins) planItemOn(item, changes, today)],
            today: today,
          ),
        _ItemsCard(
          title: l10n.treatmentDuring,
          empty: l10n.treatmentDuringEmpty,
          items: during,
          detailsOf: (item) => [
            _howGiven(l10n, item),
            ?item.whenToGive,
            ?_pending(context, item, changes, today),
            ?_period(context, item, today),
          ],
        ),
        _ItemsCard(
          title: l10n.treatmentOngoing,
          empty: l10n.treatmentOngoingEmpty,
          items: ongoing,
          detailsOf: (item) => [
            [
              if (item.category != PlanCategory.medicine)
                l10n.planCategory(item.category),
              l10n.planTimes(item),
            ].join(', '),
            // Правило 9 чете миналите дни от самия ред и историята му.
            _records(
              l10n,
              items.firstWhere((other) => other.id == item.id),
              intakes,
              changes,
              today,
            ),
            ?_pending(context, item, changes, today),
            ?_period(context, item, today),
          ],
          footer: ongoing.isEmpty ? null : l10n.treatmentLastDays,
          actions: [
            if (items.any((item) => item.role == PlanRole.ongoing))
              SecondaryButton(
                label: l10n.treatmentIntakesOpen,
                icon: Icons.event_available_outlined,
                onPressed: () => context.push(TreatmentRoutes.intakes()),
              ),
          ],
        ),
        PrimaryButton(
          label: l10n.treatmentAdd,
          icon: Icons.add,
          onPressed: () => context.push(TreatmentRoutes.add),
        ),
        const SizedBox(height: 2),
        if (stopped.isNotEmpty)
          _ItemsCard(
            title: l10n.treatmentStoppedTitle,
            items: stopped,
            detailsOf: (item) => [
              l10n.treatmentStoppedOn(context.formats.fullDate(item.endedOn!)),
            ],
          ),
        AsyncContent(
          value: ref.watch(planChangesProvider(child.id)),
          builder: (changes) => _HistoryCard(
            changes: changes,
            names: {for (final item in items) item.id: l10n.planName(item)},
          ),
        ),
      ],
    );
  }

  String _howGiven(AppLocalizations l10n, PlanItem item) =>
      switch ((item.oxygenDevice, item.route)) {
        (final device?, _) => l10n.oxygenDevice(device),
        (_, final route?) => l10n.givingRoute(route),
        _ => l10n.planCategory(item.category).toLowerCase(),
      };

  String _records(
    AppLocalizations l10n,
    PlanItem item,
    List<Intake> intakes,
    List<PlanChange> changes,
    Day today,
  ) {
    // Както в мокъпа: 30 дни до вчера, защото днес още не е свършил. Броят се
    // приемите, които са се дължали по тогавашния план.
    final text = dosesText(
      l10n,
      planDoses(
        l10n,
        item,
        changes: changes,
        intakes: intakes,
        days: daysBetween(today.addDays(-30), today.addDays(-1)),
      ),
    );
    if (text == null) return l10n.treatmentNoRecords;
    // Без начална дата знаменателят е от първата отметка: казва се от кога.
    final from = item.startedOn == null ? countedFrom(item, intakes) : null;
    return [
      text,
      if (from != null)
        l10n.reportsTreatmentCountedFrom(Formats(l10n).fullDate(from)),
    ].join('\n');
  }

  /// Насрочената промяна; самият ред показва каквото важи днес.
  String? _pending(
    BuildContext context,
    PlanItem item,
    List<PlanChange> changes,
    Day today,
  ) {
    final l10n = context.l10n;
    final lines = [
      for (final change in changes)
        if (change.planItemId == item.id &&
            change.changedOn > today &&
            change.type != PlanChangeType.started &&
            change.type != PlanChangeType.stopped)
          l10n.treatmentPending(
            context.formats.fullDate(change.changedOn),
            l10n.historyText(change, change.after),
          ),
    ];
    return lines.isEmpty ? null : lines.join('\n');
  }

  String? _period(BuildContext context, PlanItem item, Day today) {
    final l10n = context.l10n;
    if (item.startedOn case final day? when day > today) {
      return l10n.treatmentStartsOn(context.formats.fullDate(day));
    }
    if (item.endedOn case final day?) {
      return l10n.treatmentStopsOn(context.formats.fullDate(day));
    }
    return null;
  }
}

/// Предлага да се спре един от двата действащи реда.
class _DuplicateCard extends ConsumerWidget {
  const _DuplicateCard({required this.items, required this.today});

  final List<PlanItem> items;
  final Day today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoticeBox(title: l10n.treatmentDuplicate(l10n.planName(items.first))),
        for (final item in items)
          SecondaryButton(
            label: l10n.treatmentDuplicateStop(
              [
                l10n.scheduleText(item),
                if (item.startedOn case final day?)
                  l10n.treatmentSince(context.formats.fullDate(day)),
              ].where((part) => part.isNotEmpty).join(', '),
            ),
            onPressed: () => _stop(context, ref, item),
          ),
        const SizedBox(height: 6),
      ],
    );
  }

  Future<void> _stop(
    BuildContext context,
    WidgetRef ref,
    PlanItem shown,
  ) async {
    final l10n = context.l10n;
    try {
      // Сегашният ред, а не показаният за днес.
      final item = (await ref
          .read(planItemsRepositoryProvider)
          .byId(shown.id))!;
      final started = item.startedOn;
      final undo = await ref
          .read(planActionsProvider)
          .stop(
            l10n,
            item,
            endedOn: started != null && started > today ? started : today,
          );
      if (!context.mounted) return;
      showMessage(context, l10n.treatmentStopSaved, onUndo: undo);
    } on Object {
      if (context.mounted) showMessage(context, l10n.commonSaveError);
    }
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({
    required this.title,
    required this.items,
    required this.detailsOf,
    this.empty,
    this.footer,
    this.actions = const [],
  });

  final String title;
  final String? empty;
  final List<PlanItem> items;
  final List<String> Function(PlanItem) detailsOf;
  final String? footer;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardTitle(title),
        if (items.isEmpty) Hint(empty ?? ''),
        for (final (index, item) in items.indexed)
          AppListRow(
            divider: index > 0,
            leading: IconBadge(
              item.category.symbolFor(item.role).icon,
              item.category.symbolFor(item.role).tone,
            ),
            title: context.l10n.planName(item),
            subtitle: detailsOf(item).join('\n'),
            trailing: _trailing(context, item),
            onTap: () => context.push(TreatmentRoutes.edit(item.id)),
          ),
        if (footer case final footer?) ...[
          const SizedBox(height: 6),
          Hint(footer),
        ],
        if (actions.isNotEmpty) const SizedBox(height: 12),
        ...actions,
      ],
    ),
  );

  Widget? _trailing(BuildContext context, PlanItem item) {
    final dose = context.l10n.planDose(item);
    final large = isLargeText(context);
    if (dose == null && !item.reminder) return null;
    return ConstrainedBox(
      // Дълга мярка с думи не бива да изяжда името.
      constraints: BoxConstraints(maxWidth: large ? double.infinity : 110),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: large
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          if (dose != null)
            Text(
              dose,
              textAlign: large ? TextAlign.start : TextAlign.end,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          if (item.reminder)
            Icon(
              Icons.notifications_outlined,
              size: 18,
              color: AppColors.of(context).muted,
              semanticLabel: context.l10n.treatmentReminderOn,
            ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatefulWidget {
  const _HistoryCard({required this.changes, required this.names});

  /// От най-старата.
  final List<PlanChange> changes;
  final Map<String, String> names;

  @override
  State<_HistoryCard> createState() => _HistoryCardState();
}

class _HistoryCardState extends State<_HistoryCard> {
  static const _short = 8;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final changes = widget.changes.reversed.toList();
    final shown = _all ? changes : changes.take(_short).toList();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(l10n.treatmentHistory),
          if (changes.isEmpty) Hint(l10n.treatmentHistoryEmpty),
          for (final (index, change) in shown.indexed)
            AppListRow(
              divider: index > 0,
              title: [
                ?widget.names[change.planItemId],
                l10n.planChange(change.type),
              ].join(': '),
              subtitle: _details(context, change),
            ),
          if (shown.length < changes.length) ...[
            const SizedBox(height: 10),
            SecondaryButton(
              label: l10n.treatmentHistoryAll(changes.length),
              onPressed: () => setState(() => _all = true),
            ),
          ],
        ],
      ),
    );
  }

  String _details(BuildContext context, PlanChange change) {
    final l10n = context.l10n;
    final what = switch (change.type) {
      PlanChangeType.started =>
        change.after == null ? null : l10n.historyText(change, change.after),
      PlanChangeType.stopped =>
        change.before == null
            ? null
            : l10n.treatmentHistoryWas(l10n.historyText(change, change.before)),
      _ => l10n.treatmentHistoryChange(
        l10n.historyText(change, change.before),
        l10n.historyText(change, change.after),
      ),
    };
    return [
      [context.formats.fullDate(change.changedOn), ?what].join(', '),
      if (change.reason case final reason?) l10n.treatmentHistoryReason(reason),
    ].join('\n');
  }
}
