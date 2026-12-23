// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/device/reminder_controller.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';
import '../children/children_routes.dart';
import '../episode/start_episode.dart';
import '../episode/tap_guard.dart';
import '../settings/lock_card.dart';
import '../quick_record/quick_record_page.dart';
import '../settings/reminder_cards.dart';
import '../today/today_routes.dart';
import 'setup_routes.dart';
import 'setup_state.dart';
import 'setup_steps.dart';

/// Началната настройка: по една тема на екран, със същите форми като в
/// останалото приложение. Всяка промяна се записва веднага; „Напред“ сменя
/// само мястото.
class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> {
  late final PermissionPause _pause;

  @override
  void initState() {
    super.initState();
    // Тук има обяснение и бутон: телефонът да не пита преди него.
    _pause = ref.read(permissionPauseProvider)..hold();
    unawaited(Future.microtask(_choose));
  }

  @override
  void dispose() {
    _pause.release();
    super.dispose();
  }

  /// Формите за лечението и спешната карта са за избрания профил.
  Future<void> _choose() async {
    if (!mounted ||
        ref.read(settingsProvider).activeChildId == widget.childId) {
      return;
    }
    try {
      await ref.read(settingsProvider.notifier).setActiveChild(widget.childId);
    } on Object {
      // Изборът важи и без да е на диска.
    }
  }

  Future<void> _open(String location) async {
    await _choose();
    if (mounted) unawaited(context.push(location));
  }

  void _leave() => context.go(TodayRoutes.today);

  Future<void> _save(Future<void> Function(SetupNotifier) action) async {
    try {
      await action(ref.read(setupProvider.notifier));
    } on Object {
      // Въведеното е в базата; губи се най-много мястото.
      if (mounted) showMessage(context, context.l10n.commonSaveError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final childId = widget.childId;
    final children = ref.watch(childrenProvider);
    final child = children.value?.where((c) => c.id == childId).firstOrNull;
    final progress = ref.watch(setupProvider.select((all) => all[childId]));
    if (progress == null || child == null) {
      // Довършена е или профилът вече го няма.
      if (progress == null || children.hasValue) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) _leave();
        });
      }
      return AppPage(title: context.l10n.setupTitle, children: const []);
    }
    final items = ref.watch(planItemsProvider(childId));
    if (items.hasValue) return _page(context, child, progress);
    return AppPage(
      title: context.l10n.setupTitle,
      children: [
        AsyncContent(value: items, builder: (_) => const SizedBox.shrink()),
      ],
    );
  }

  Widget _page(BuildContext context, Child child, SetupProgress progress) {
    final l10n = context.l10n;
    final facts = SetupFacts.watch(ref, child, progress);
    final steps = setupSteps(
      whole: progress.whole,
      reminders: facts.scheduled.isNotEmpty,
    );
    final step = currentSetupStep(progress.step, steps);
    final index = step == SetupStep.done ? steps.length : steps.indexOf(step);

    Future<void> go(int to, {bool? quickRecord}) => _save(
      (setup) => setup.save(
        progress.copyWith(
          step: to < steps.length ? steps[to] : SetupStep.done,
          quickRecord: quickRecord,
        ),
      ),
    );
    void next() =>
        go(index + 1, quickRecord: step == SetupStep.quickRecord ? true : null);
    void skip() => go(
      index + 1,
      quickRecord: step == SetupStep.quickRecord ? false : null,
    );

    /// Отговорът за лечението; грешката се казва и стъпката остава.
    Future<void> answer({required bool nothing}) async {
      try {
        await ref
            .read(localValuesProvider)
            .setTakesNothing(child.id, value: nothing);
      } on Object {
        if (context.mounted) showMessage(context, l10n.commonSaveError);
        return;
      }
      if (context.mounted) next();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        index > 0
            ? go(index - 1)
            : unawaited(context.push(ChildrenRoutes.edit(child.id)));
      },
      child: step == SetupStep.done
          ? AppPage(
              key: const ValueKey(SetupStep.done),
              title: l10n.setupTitle,
              actions: const [EmergencyButton()],
              children: [
                SetupSummary(facts: facts, steps: steps),
                TapGuard(
                  child: PrimaryButton(
                    label: l10n.setupToToday,
                    onPressed: () async {
                      await _save((setup) => setup.finish(child.id));
                      if (context.mounted) _leave();
                    },
                  ),
                ),
              ],
            )
          : AppPage(
              // Нова стъпка започва отгоре.
              key: ValueKey(step),
              title: l10n.setupTitle,
              actions: const [EmergencyButton()],
              children: [
                SetupProgressLine(step: index + 2, total: steps.length + 1),
                SecondaryButton(
                  label: facts.episodeRunning
                      ? l10n.todayEpisodeRunning
                      : l10n.todayEpisodeNow,
                  icon: Icons.timer_outlined,
                  danger: true,
                  onPressed: () => startEpisodeNow(context, ref, child.id),
                ),
                const SizedBox(height: 10),
                SectionTitle(l10n.setupStepTitle(step), first: true),
                ..._body(context, step, facts),
                const SizedBox(height: 8),
                // Следващата стъпка застава под пръста: второто от две бързи
                // докосвания не бива да прескочи и нея.
                TapGuard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (facts.isSet(step) || step == SetupStep.quickRecord)
                        PrimaryButton(label: l10n.setupNext, onPressed: next),
                      if (step == SetupStep.treatment) ...[
                        if (!facts.isSet(step))
                          SecondaryButton(
                            label: l10n.setupTakesNothing,
                            onPressed: () => answer(nothing: true),
                          ),
                        if (facts.ongoing.isEmpty)
                          SecondaryButton(
                            label: l10n.setupAnswerLater,
                            onPressed: () => answer(nothing: false),
                          ),
                      ] else if (!facts.isSet(step) ||
                          step == SetupStep.quickRecord)
                        SecondaryButton(label: l10n.setupSkip, onPressed: skip),
                    ],
                  ),
                ),
                SecondaryButton(label: l10n.setupLater, onPressed: _leave),
              ],
            ),
    );
  }

  List<Widget> _body(BuildContext context, SetupStep step, SetupFacts facts) {
    final l10n = context.l10n;
    return switch (step) {
      SetupStep.treatment => [
        Text(l10n.setupTreatmentBody),
        const SizedBox(height: 14),
        SetupTreatment(facts: facts, onOpen: _open),
      ],
      SetupStep.reminders => [
        Text(l10n.setupRemindersBody),
        const SizedBox(height: 14),
        const _Permission(),
        const DoseReminderCard(brief: true),
      ],
      SetupStep.episode => [
        Text(l10n.setupEpisodeBody),
        const SizedBox(height: 14),
        SetupEpisodePlan(facts: facts, onOpen: _open),
      ],
      SetupStep.details => [
        Text(l10n.setupDetailsBody),
        const SizedBox(height: 14),
        SetupDetails(child: facts.child),
      ],
      SetupStep.daily => [
        Text(l10n.setupDailyBody),
        const SizedBox(height: 14),
        const _Permission(),
        const DailyReminderCard(brief: true),
      ],
      SetupStep.quickRecord => [
        Text(l10n.setupQuickBody),
        const SizedBox(height: 14),
        const QuickRecordHowTo(),
      ],
      SetupStep.data => [
        Text(l10n.setupDataBody),
        const SizedBox(height: 14),
        const LockCard(brief: true),
        const BackupReminderCard(brief: true),
      ],
      SetupStep.done => const [],
    };
  }
}

/// Защо е нужно разрешението, преди телефонът да попита.
class _Permission extends ConsumerStatefulWidget {
  const _Permission();

  @override
  ConsumerState<_Permission> createState() => _PermissionState();
}

class _PermissionState extends ConsumerState<_Permission> {
  bool _told = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final access = ref.watch(reminderStatusProvider.select((s) => s.access));
    if (!access.supported || access.notifications) {
      return const SizedBox.shrink();
    }
    // Обяснено е: оттук нататък телефонът пита само след бутон.
    if (!_told) {
      _told = true;
      final controller = ref.read(reminderStatusProvider.notifier);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => controller.explained().ignore(),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.setupAccessWhy),
          const SizedBox(height: 8),
          Hint(l10n.setupAccessHow),
          const SizedBox(height: 12),
          SecondaryButton(
            label: l10n.settingsAccessAllow,
            onPressed: () => ref
                .read(reminderStatusProvider.notifier)
                .request(orOpenSettings: true),
          ),
        ],
      ),
    );
  }
}
