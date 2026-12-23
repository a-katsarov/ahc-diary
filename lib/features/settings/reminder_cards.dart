// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/notification_gateway.dart';
import '../../data/device/reminder_controller.dart';
import '../../data/device/reminder_plan.dart';
import '../../data/device/reminder_service.dart';
import '../../data/device/reminder_settings.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../backup/last_backup.dart';
import '../treatment/treatment_routes.dart';
import 'settings_page.dart';
import 'settings_routes.dart';

/// Защо напомнянията няма да дойдат или ще закъснеят, и къде се оправя.
class ReminderProblems extends ConsumerWidget {
  const ReminderProblems({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(reminderSettingsProvider);
    final status = ref.watch(reminderStatusProvider);
    final access = status.access;
    final controller = ref.read(reminderStatusProvider.notifier);
    final backups = settings.backupWeeks > 0;
    if (!access.supported || !settings.daily && !settings.doses && !backups) {
      return const SizedBox.shrink();
    }
    final wanted = [
      if (settings.daily) ReminderKind.daily,
      if (settings.doses) ReminderKind.doses,
      if (backups) ReminderKind.backup,
    ];
    return Column(
      children: [
        if (!access.notifications)
          _Problem(
            title: l10n.settingsAccessOff,
            body: l10n.settingsAccessOffBody,
            action: l10n.settingsAccessAllow,
            onPressed: () => controller.request(orOpenSettings: true),
          )
        else if (wanted.any((kind) => !access.allows(kind)))
          _Problem(
            title: l10n.settingsAccessPartly,
            body: l10n.settingsAccessPartlyBody,
            action: l10n.settingsAccessOpen,
            onPressed: controller.openSettings,
          ),
        if (access.notifications && settings.doses && !access.exactAlarms)
          _Problem(
            title: l10n.settingsAlarmsOff,
            body: l10n.settingsAlarmsOffBody,
            warning: l10n.settingsAlarmsWarning,
            action: l10n.settingsAlarmsAllow,
            onPressed: controller.requestExactAlarms,
          ),
        if (status.unsaved) NoticeBox(title: l10n.settingsDoseUnsaved),
        if (status.failed)
          NoticeBox(
            title: l10n.settingsRemindersFailed,
            body: l10n.settingsRemindersFailedBody,
          ),
        // Пакетът за известията на iOS не позволява час без зона.
        if (defaultTargetPlatform == TargetPlatform.iOS)
          AppCard(child: Hint(l10n.settingsZoneApple)),
      ],
    );
  }
}

/// На „Днес“: когато телефонът е отказал известие, прием от известие не е
/// записан или напомнянията са включени, но известията не са разрешени. Подробностите са в настройките.
class ReminderAlert extends ConsumerWidget {
  const ReminderAlert({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(reminderStatusProvider);
    final unclear = status.unclear;
    final settings = ref.watch(reminderSettingsProvider);
    // Преди въпроса на телефона още няма какво да се оправя.
    final blocked =
        status.asked &&
        status.access.supported &&
        !status.access.notifications &&
        (settings.daily || settings.doses || settings.backupWeeks > 0);
    if (!status.failed && !status.unsaved && unclear == null && !blocked) {
      return const SizedBox.shrink();
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (unclear != null)
            NoticeBox(
              title: noticeText(l10n, unclear, stage: ReminderStage.unclear).$1,
              body: l10n.settingsNoticeUnclearBody,
            )
          else if (status.unsaved)
            NoticeBox(title: l10n.settingsDoseUnsaved)
          else if (blocked)
            NoticeBox(
              title: l10n.settingsAccessOff,
              body: l10n.settingsAccessOffBody,
            )
          else
            NoticeBox(
              title: l10n.settingsRemindersFailed,
              body: l10n.settingsRemindersFailedToday,
            ),
          SecondaryButton(
            label: l10n.settingsAccessOpen,
            onPressed: () {
              context.push(
                unclear != null
                    ? TreatmentRoutes.intakes(unclear.day)
                    : status.unsaved
                    ? TreatmentRoutes.intakes()
                    : SettingsRoutes.settings,
              );
              if (unclear != null) {
                ref.read(reminderStatusProvider.notifier).dismissUnclear();
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({
    required this.title,
    required this.body,
    required this.action,
    required this.onPressed,
    this.warning,
  });

  final String title;
  final String body;

  /// Какво става, ако изборът после се смени.
  final String? warning;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NoticeBox(title: title, body: body),
        if (warning case final warning?) ...[
          Hint(warning),
          const SizedBox(height: 10),
        ],
        SecondaryButton(label: action, onPressed: onPressed),
      ],
    ),
  );
}

class DailyReminderCard extends ConsumerWidget {
  const DailyReminderCard({super.key, this.brief = false});

  /// Само изборът, без прегледа и допълнителните въпроси: в началната
  /// настройка.
  final bool brief;

  static const _quickTimes = [
    ClockTime(19, 0),
    ClockTime(20, 30),
    ClockTime(22, 0),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(reminderSettingsProvider);
    final notifier = ref.read(reminderSettingsProvider.notifier);
    final (title, body) = noticeText(
      l10n,
      ReminderSlot(
        ReminderKind.daily,
        ref.watch(todayProvider),
        settings.dailyTime,
      ),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Заглавието вече е името на стъпката.
          if (!brief)
            CardTitle(
              l10n.settingsDaily,
              icon: Icons.notifications_outlined,
              tone: BadgeTone.slate,
            ),
          OnOffChoice(
            label: l10n.settingsDaily,
            value: settings.daily,
            onChanged: (on) => notifier.set(ReminderSettings.dailyKey, on),
          ),
          if (settings.daily) ...[
            const SizedBox(height: 22),
            // Дългият надпис не се събира в рамката на полето при едър текст.
            Text(l10n.settingsDailyTime),
            const SizedBox(height: 8),
            TimeField(
              label: l10n.commonTime,
              value: settings.dailyTime,
              onChanged: notifier.setDailyTime,
            ),
            ChipWrap(
              children: [
                for (final time in _quickTimes)
                  ChoicePill(
                    label: context.formats.time(time),
                    selected: settings.dailyTime == time,
                    onTap: () => notifier.setDailyTime(time),
                  ),
              ],
            ),
          ],
          if (settings.daily && !brief) ...[
            const SizedBox(height: 16),
            Text(l10n.settingsDailyRepeat),
            const SizedBox(height: 6),
            _YesNo(
              label: l10n.settingsDailyRepeat,
              value: settings.dailyRepeat,
              onChanged: (on) =>
                  notifier.set(ReminderSettings.dailyRepeatKey, on),
            ),
            NoticePreview(
              icon: Icons.edit_note,
              tone: BadgeTone.slate,
              title: title,
              body: body,
              time: settings.dailyTime,
              buttons: [l10n.settingsNoticeFill, l10n.settingsNoticeInHour],
            ),
            const SizedBox(height: 12),
            Hint(l10n.settingsDailyHint),
          ],
        ],
      ),
    );
  }
}

class DoseReminderCard extends ConsumerWidget {
  const DoseReminderCard({super.key, this.brief = false});

  /// Само изборът, без прегледа и допълнителните въпроси: в началната
  /// настройка.
  final bool brief;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(reminderSettingsProvider);
    final notifier = ref.read(reminderSettingsProvider.notifier);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Заглавието вече е името на стъпката.
          if (!brief)
            CardTitle(
              l10n.settingsDoses,
              icon: Icons.medication_outlined,
              tone: BadgeTone.plum,
            ),
          OnOffChoice(
            label: l10n.settingsDoses,
            value: settings.doses,
            onChanged: (on) => notifier.set(ReminderSettings.dosesKey, on),
          ),
          if (settings.doses) ..._details(context, ref, settings, notifier),
        ],
      ),
    );
  }

  List<Widget> _details(
    BuildContext context,
    WidgetRef ref,
    ReminderSettings settings,
    ReminderSettingsNotifier notifier,
  ) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final children = ref.watch(childrenProvider).value ?? const <Child>[];
    // Цялата седмица, за да се виждат и приемите в избрани дни, и вече
    // отбелязаното.
    final week = daysBetween(today, today.addDays(6));
    final schedule = [
      for (final child in children)
        for (final MapEntry(key: time, value: items) in _weekOf(
          ReminderData(
            children: [child],
            items: ref.watch(planItemsProvider(child.id)).value ?? const [],
            changes: ref.watch(planChangesProvider(child.id)).value ?? const [],
            intakes: const [],
            entries: const [],
          ),
          week,
        ).entries)
          (child: child, time: time, items: items),
    ];
    final first = schedule.isEmpty
        ? null
        : schedule.reduce((a, b) => b.time.compareTo(a.time) < 0 ? b : a);
    return [
      const SizedBox(height: 14),
      Hint(l10n.settingsDosesFrom),
      const SizedBox(height: 4),
      if (schedule.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(l10n.settingsDosesEmpty),
        ),
      for (final (index, row) in schedule.indexed)
        AppListRow(
          divider: index > 0,
          leading: Text(
            context.formats.time(row.time),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          title: [for (final item in row.items) _withDays(context, item)]
              .join(', '),
          subtitle: row.child.name,
        ),
      if (brief)
        Hint(l10n.setupNamesHidden)
      else ...[
        SecondaryButton(
          label: l10n.settingsDosesChange,
          onPressed: () => context.go(TreatmentRoutes.treatment),
        ),
        const SizedBox(height: 6),
        Text(l10n.settingsDosesRepeat),
        const SizedBox(height: 6),
        _YesNo(
          label: l10n.settingsDosesRepeat,
          value: settings.dosesRepeat,
          onChanged: (on) => notifier.set(ReminderSettings.dosesRepeatKey, on),
        ),
        const SizedBox(height: 16),
        Text(l10n.settingsDoseNames),
        const SizedBox(height: 6),
        SegmentedChoice<bool>(
          label: l10n.settingsDoseNames,
          values: const [false, true],
          labelOf: (shown) => shown
              ? l10n.settingsDoseNamesShown
              : l10n.settingsDoseNamesHidden,
          selected: settings.doseNames,
          onChanged: (on) => notifier.set(ReminderSettings.doseNamesKey, on),
        ),
        if (settings.doseNames) ...[
          const SizedBox(height: 10),
          Hint(l10n.settingsDoseNamesHint),
        ],
        if (first != null)
          _preview(context, settings, today, first.time, [
            for (final row in schedule)
              if (row.time == first.time) ...row.items,
          ]),
        const SizedBox(height: 12),
        Hint(l10n.settingsDosesHint),
      ],
    ];
  }

  /// „Продукт (пн, чт)“, когато не е за всеки ден.
  static String _withDays(BuildContext context, PlanItem item) {
    final days = (item.weekdays ?? const <int>{}).toList()..sort();
    if (days.isEmpty || days.length == 7) return item.name;
    // 5 януари 2026 е понеделник; нужно е само името на деня.
    final monday = Day(2026, 1, 5);
    final names = [
      for (final day in days)
        context.formats.weekdayShort(monday.addDays(day - 1)),
    ];
    return '${item.name} (${names.join(', ')})';
  }

  static Map<ClockTime, List<PlanItem>> _weekOf(
    ReminderData data,
    List<Day> week,
  ) {
    final byTime = <ClockTime, List<PlanItem>>{};
    for (final day in week) {
      data.dosesOn(day, marked: true).forEach((time, items) {
        final known = byTime.putIfAbsent(time, () => []);
        known.addAll(items.where((item) => !known.contains(item)));
      });
    }
    return {
      for (final time in byTime.keys.toList()..sort()) time: byTime[time]!,
    };
  }

  Widget _preview(
    BuildContext context,
    ReminderSettings settings,
    Day today,
    ClockTime time,
    List<PlanItem> items,
  ) {
    final l10n = context.l10n;
    final slot = ReminderSlot(ReminderKind.doses, today, time, [
      for (final item in items) item.id,
    ], {for (final item in items) item.childId}.length);
    final (title, body) = noticeText(
      l10n,
      slot,
      names: settings.doseNames
          ? [for (final item in items) item.name]
          : const [],
    );
    // Същите бутони, които ще има и в известието.
    final set = ReminderButtonSet.of(ReminderPayload(slot, today.asDateTime));
    return NoticePreview(
      icon: Icons.medication_outlined,
      tone: BadgeTone.plum,
      title: title,
      body: body,
      time: time,
      buttons: [for (final button in set.buttons) set.label(l10n, button)],
    );
  }
}

/// Напомнянето за архив; изключено, докато родителят не го избере.
class BackupReminderCard extends ConsumerWidget {
  const BackupReminderCard({super.key, this.brief = false});

  /// Само изборът, без прегледа и допълнителните въпроси: в началната
  /// настройка.
  final bool brief;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final weeks = ref.watch(
      reminderSettingsProvider.select((s) => s.backupWeeks),
    );
    final notifier = ref.read(reminderSettingsProvider.notifier);
    final (title, body) = noticeText(
      l10n,
      ReminderSlot(ReminderKind.backup, ref.watch(todayProvider), backupTime),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardTitle(
            l10n.settingsBackup,
            icon: isLargeText(context) ? null : Icons.backup_outlined,
            tone: BadgeTone.green,
          ),
          OnOffChoice(
            label: l10n.settingsBackup,
            value: weeks > 0,
            onChanged: (on) => notifier.setBackupWeeks(on ? 4 : 0),
          ),
          const SizedBox(height: 12),
          if (!brief) const LastBackupHint(),
          if (weeks > 0) ...[
            Text(l10n.settingsBackupEvery),
            const SizedBox(height: 8),
            ChipWrap(
              children: [
                for (final choice in ReminderSettings.backupChoices)
                  ChoicePill(
                    label: l10n.settingsBackupWeeks(choice),
                    selected: weeks == choice,
                    onTap: () => notifier.setBackupWeeks(choice),
                  ),
              ],
            ),
            if (!brief)
              NoticePreview(
                icon: Icons.backup_outlined,
                tone: BadgeTone.green,
                title: title,
                body: body,
                time: backupTime,
                buttons: const [],
              ),
            const SizedBox(height: 12),
          ],
          Hint(l10n.settingsBackupHint),
        ],
      ),
    );
  }
}

class _YesNo extends StatelessWidget {
  const _YesNo({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SegmentedChoice<bool>(
    label: label,
    values: const [true, false],
    labelOf: (yes) => yes ? context.l10n.commonYes : context.l10n.commonNo,
    selected: value,
    onChanged: onChanged,
  );
}

/// „Така ще изглежда“: рисунка на известието. Бутоните в нея не се натискат,
/// за да не се запише прием от настройките.
class NoticePreview extends StatelessWidget {
  const NoticePreview({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
    required this.time,
    required this.buttons,
  });

  final IconData icon;
  final BadgeTone tone;
  final String title;
  final String body;
  final ClockTime time;
  final List<String> buttons;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Hint(context.l10n.settingsPreview),
        const SizedBox(height: 6),
        MergeSemantics(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.soft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isLargeText(context)) ...[
                  IconBadge(icon, tone),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hint(context.formats.time(time)),
                      Text(title, style: text.titleSmall),
                      Hint(body),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 16,
                        runSpacing: 4,
                        children: [
                          for (final button in buttons)
                            Text(
                              button,
                              style: text.labelLarge?.copyWith(
                                color: colors.primaryText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
