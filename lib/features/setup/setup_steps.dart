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
import '../../data/device/app_lock.dart';
import '../../data/device/reminder_controller.dart';
import '../../data/device/reminder_settings.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../details/detail.dart';
import '../details/details_routes.dart';
import '../details/details_settings_page.dart';
import '../emergency/emergency_routes.dart';
import '../episode/save_queue.dart';
import '../treatment/plan_text.dart';
import '../treatment/treatment_routes.dart';
import 'setup_state.dart';

extension SetupLabels on AppLocalizations {
  String setupStepTitle(SetupStep step) => switch (step) {
    SetupStep.treatment => setupTreatment,
    SetupStep.reminders => setupReminders,
    SetupStep.episode => setupEpisode,
    SetupStep.details => setupDetails,
    SetupStep.daily => settingsDaily,
    SetupStep.quickRecord => setupQuick,
    SetupStep.data => setupData,
    SetupStep.done => setupDone,
  };
}

/// Какво вече е въведено. Чете се от самите записи и настройки, затова
/// пропуснатото никога не се записва.
class SetupFacts {
  const SetupFacts({
    required this.child,
    required this.items,
    required this.takesNothing,
    required this.reminders,
    required this.noAccess,
    required this.lockOn,
    required this.quickRecord,
    required this.episodeRunning,
  });

  factory SetupFacts.watch(WidgetRef ref, Child child, SetupProgress progress) {
    final today = ref.watch(todayProvider);
    final access = ref.watch(reminderStatusProvider.select((s) => s.access));
    return SetupFacts(
      child: child,
      items: [
        for (final item
            in ref.watch(planItemsProvider(child.id)).value ??
                const <PlanItem>[])
          if (item.endedOn == null || item.endedOn! > today) item,
      ],
      takesNothing: ref.watch(takesNothingProvider(child.id)).value ?? false,
      reminders: ref.watch(reminderSettingsProvider),
      noAccess: access.supported && !access.notifications,
      lockOn: ref.watch(lockSettingsProvider).value?.isOn ?? false,
      quickRecord: progress.quickRecord,
      episodeRunning:
          ref.watch(openEpisodesProvider(child.id)).value?.isNotEmpty ?? false,
    );
  }

  final Child child;

  /// Действащото лечение.
  final List<PlanItem> items;
  final bool takesNothing;
  final ReminderSettings reminders;

  /// Телефонът още не е разрешил известията.
  final bool noAccess;
  final bool lockOn;
  final bool quickRecord;
  final bool episodeRunning;

  List<PlanItem> get ongoing => [
    for (final item in items)
      if (item.role == PlanRole.ongoing) item,
  ];

  List<PlanItem> get during => [
    for (final item in items)
      if (item.role == PlanRole.duringEpisode) item,
  ];

  /// За кои има час и напомняне.
  List<PlanItem> get scheduled => [
    for (final item in ongoing)
      if (item.reminder && item.times.isNotEmpty) item,
  ];

  bool isSet(SetupStep step) => switch (step) {
    SetupStep.treatment => ongoing.isNotEmpty || takesNothing,
    SetupStep.reminders => reminders.doses && !noAccess,
    SetupStep.episode => during.isNotEmpty || child.contactList.isNotEmpty,
    SetupStep.details => child.enabledDetails.isNotEmpty,
    SetupStep.daily => reminders.daily && !noAccess,
    SetupStep.quickRecord => quickRecord,
    SetupStep.data => lockOn || reminders.backupWeeks > 0,
    SetupStep.done => true,
  };
}

typedef OpenLocation = Future<void> Function(String location);

class SetupTreatment extends StatelessWidget {
  const SetupTreatment({super.key, required this.facts, required this.onOpen});

  final SetupFacts facts;
  final OpenLocation onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = facts.ongoing;
    void add() => onOpen(TreatmentRoutes.addFor(PlanRole.ongoing));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (items.isNotEmpty) ...[
          AppCard(
            child: _Items(items: items, onOpen: onOpen),
          ),
          SecondaryButton(
            label: l10n.setupAddMore,
            icon: Icons.add,
            onPressed: add,
          ),
        ] else ...[
          if (facts.takesNothing) ...[
            Hint(l10n.setupTakesNothingMarked),
            const SizedBox(height: 10),
          ],
          PrimaryButton(label: l10n.setupAdd, icon: Icons.add, onPressed: add),
        ],
      ],
    );
  }
}

class _Items extends StatelessWidget {
  const _Items({required this.items, required this.onOpen});

  final List<PlanItem> items;
  final OpenLocation onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.indexed)
          AppListRow(
            divider: index > 0,
            leading: IconBadge(
              item.category.symbolFor(item.role).icon,
              item.category.symbolFor(item.role).tone,
            ),
            title: l10n.planName(item),
            subtitle: [
              ?l10n.planDose(item),
              if (item.role == PlanRole.ongoing)
                l10n.planTimes(item)
              else
                ?item.whenToGive,
            ].join('\n'),
            onTap: () => onOpen(TreatmentRoutes.edit(item.id)),
          ),
      ],
    );
  }
}

class SetupEpisodePlan extends StatelessWidget {
  const SetupEpisodePlan({
    super.key,
    required this.facts,
    required this.onOpen,
  });

  final SetupFacts facts;
  final OpenLocation onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final contacts = facts.child.contactList;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.setupEpisodePlan),
              facts.during.isEmpty
                  ? Hint(l10n.treatmentDuringEmpty)
                  : _Items(items: facts.during, onOpen: onOpen),
              const SizedBox(height: 12),
              SecondaryButton(
                label: l10n.setupAdd,
                icon: Icons.add,
                onPressed: () =>
                    onOpen(TreatmentRoutes.addFor(PlanRole.duringEpisode)),
              ),
            ],
          ),
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.setupPhones),
              if (contacts.isEmpty) Hint(l10n.setupPhonesNone),
              for (final (index, contact) in contacts.indexed)
                AppListRow(
                  divider: index > 0,
                  title: contact.name,
                  subtitle: contact.phone,
                ),
              const SizedBox(height: 12),
              SecondaryButton(
                label: l10n.setupPhonesEdit,
                onPressed: () => onOpen(EmergencyRoutes.contacts),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Подробностите на групи: 30 отделни превключвателя тук са твърде много.
/// Тези към лечението са само в „Подробности“.
enum SetupDetailGroup {
  effects([Detail.symptom, Detail.skill]),
  wellbeing([Detail.fatigue, Detail.pain, Detail.falls]),
  eating([Detail.choking, Detail.bowelMovement, Detail.vomiting]),
  measurements([
    Detail.temperature,
    Detail.oxygenSaturation,
    Detail.pulse,
    Detail.weight,
  ]),
  visits([Detail.visit, Detail.test, Detail.procedure]),
  episodes([
    Detail.responds,
    Detail.colourChange,
    Detail.breathingPause,
    Detail.stridor,
    Detail.swallowing,
    Detail.ownType,
    Detail.series,
    Detail.continuation,
    Detail.place,
    Detail.doctorConfirmed,
    Detail.backToUsual,
  ]);

  const SetupDetailGroup(this.details);

  final List<Detail> details;

  (String, String) label(AppLocalizations l10n) => switch (this) {
    effects => (l10n.setupGroupEffects, l10n.setupGroupEffectsHint),
    wellbeing => (l10n.setupGroupWellbeing, l10n.setupGroupWellbeingHint),
    eating => (l10n.setupGroupEating, l10n.setupGroupEatingHint),
    measurements => (
      l10n.setupGroupMeasurements,
      l10n.setupGroupMeasurementsHint,
    ),
    visits => (l10n.setupGroupVisits, l10n.setupGroupVisitsHint),
    episodes => (l10n.setupGroupEpisodes, l10n.setupGroupEpisodesHint),
  };
}

class SetupDetails extends ConsumerStatefulWidget {
  const SetupDetails({super.key, required this.child});

  final Child child;

  @override
  ConsumerState<SetupDetails> createState() => _SetupDetailsState();
}

class _SetupDetailsState extends ConsumerState<SetupDetails> with SaveQueue {
  void _set(SetupDetailGroup group, bool on) {
    final repository = ref.read(childrenRepositoryProvider);
    save(() => setDetails(repository, widget.child.id, group.details, on: on));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void choose() => context.push(DetailsRoutes.settings(widget.child.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final group in SetupDetailGroup.values)
                _group(l10n, group, choose),
            ],
          ),
        ),
        SecondaryButton(
          label: l10n.setupDetailsChoose,
          icon: Icons.tune,
          onPressed: choose,
        ),
        Hint(l10n.setupDetailsTreatment),
      ],
    );
  }

  Widget _group(
    AppLocalizations l10n,
    SetupDetailGroup group,
    VoidCallback choose,
  ) {
    final (title, hint) = group.label(l10n);
    final total = group.details.length;
    final count = group.details.where(widget.child.shows).length;
    // Изборът поотделно не се губи с едно докосване: отваря се списъкът.
    if (count > 0 && count < total) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: AppListRow(
          divider: false,
          title: title,
          subtitle: hint,
          trailing: PillLabel(l10n.setupDetailsCount(count, total)),
          onTap: choose,
        ),
      );
    }
    return DetailSwitchRow(
      title: title,
      hint: hint,
      value: count == total,
      onChanged: (on) => _set(group, on),
    );
  }
}

/// Какво е настроено, какво не и къде се намира после.
class SetupSummary extends StatelessWidget {
  const SetupSummary({super.key, required this.facts, required this.steps});

  final SetupFacts facts;
  final List<SetupStep> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(l10n.setupDone, first: true),
        Text(l10n.setupDoneBody),
        const SizedBox(height: 14),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              for (final (index, step) in steps.indexed)
                AppListRow(
                  divider: index > 0,
                  leading: facts.isSet(step)
                      ? const IconBadge(Icons.check, BadgeTone.green)
                      : const IconBadge(Icons.remove, BadgeTone.slate),
                  title: l10n.setupStepTitle(step),
                  subtitle: [
                    facts.isSet(step)
                        ? _value(context, step)
                        : _missing(l10n, step),
                    l10n.setupWhere(_place(l10n, step)),
                  ].join('\n'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Включено, но телефонът не е разрешил известията, е друго от изключено.
  String _missing(AppLocalizations l10n, SetupStep step) => switch (step) {
    SetupStep.reminders when facts.reminders.doses => l10n.setupNoAccess,
    SetupStep.daily when facts.reminders.daily => l10n.setupNoAccess,
    _ => l10n.setupNotSet,
  };

  String _value(BuildContext context, SetupStep step) {
    final l10n = context.l10n;
    return switch (step) {
      SetupStep.treatment =>
        facts.ongoing.isEmpty
            ? l10n.setupTakesNothingAnswer
            : l10n.setupEntered(facts.ongoing.length),
      SetupStep.reminders => l10n.setupOn,
      SetupStep.episode => [
        if (facts.during.isNotEmpty) l10n.setupEntered(facts.during.length),
        if (facts.child.contactList.isNotEmpty)
          l10n.setupPhonesCount(facts.child.contactList.length),
      ].join(', '),
      SetupStep.details => l10n.setupOnCount(facts.child.enabledDetails.length),
      SetupStep.daily => l10n.setupDailyAt(
        context.formats.time(facts.reminders.dailyTime),
      ),
      SetupStep.quickRecord => l10n.setupQuickCheck,
      SetupStep.data => [
        if (facts.lockOn) l10n.setupLockOn,
        if (facts.reminders.backupWeeks > 0) l10n.setupBackupOn,
      ].join(', '),
      SetupStep.done => '',
    };
  }

  String _place(AppLocalizations l10n, SetupStep step) => switch (step) {
    SetupStep.treatment => l10n.setupInTreatment,
    SetupStep.reminders || SetupStep.daily => l10n.setupInSettings,
    SetupStep.episode => l10n.setupInEpisode,
    SetupStep.details => l10n.setupInDetails,
    SetupStep.quickRecord => l10n.setupInQuick,
    SetupStep.data => l10n.setupInData,
    SetupStep.done => '',
  };
}
