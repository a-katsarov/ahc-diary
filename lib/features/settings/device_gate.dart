// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/page_transitions.dart';
import '../../app/theme/app_colors.dart';
import '../../data/device/app_lock.dart';
import '../../data/device/opened_archive.dart';
import '../../data/device/reminder_controller.dart';
import '../../data/device/reminder_plan.dart';
import '../../data/device/screen_guard.dart';
import '../../data/providers.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../backup/backup_labels.dart';
import '../backup/backup_routes.dart';
import '../daily/daily_routes.dart';
import '../doctor/doctor_routes.dart';
import '../emergency/emergency_page.dart';
import '../today/today_routes.dart';
import '../treatment/treatment_routes.dart';
import 'lock_page.dart';
import 'opened_archive.dart';
import 'settings_routes.dart';

/// Между базата и екраните: заключва, пази напомнянията в ред и отваря
/// екрана, за който е докоснато известие.
///
/// Екраните остават построени под заключването, затова отворен формуляр и
/// текущ пристъп не се губят.
class DeviceGate extends ConsumerStatefulWidget {
  const DeviceGate({super.key, required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<DeviceGate> createState() => _DeviceGateState();
}

class _DeviceGateState extends ConsumerState<DeviceGate>
    with WidgetsBindingObserver {
  late final AppLifecycleListener _lifecycle;

  AppLock get _lock => ref.read(appLockProvider.notifier);
  ReminderController get _reminders =>
      ref.read(reminderStatusProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycle = AppLifecycleListener(
      onHide: () => _lock.hidden(),
      onResume: () {
        _lock.resumed();
        // Заключването на телефона може да е сменено междувременно.
        ref.invalidate(lockSettingsProvider);
        unawaited(ref.read(screenshotsProvider.notifier).apply());
        unawaited(_reminders.resumed());
      },
    );
    _reminders.onOpen = _open;
  }

  @override
  void dispose() {
    _copying?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _lifecycle.dispose();
    super.dispose();
  }

  /// „Назад“ върху заключения дневник не бива да мести екрана отдолу.
  @override
  Future<bool> didPopRoute() async {
    if (ref.read(appLockProvider).isOpen) return false;
    _backWhileLocked();
    return true;
  }

  void _backWhileLocked() {
    if (ref.read(appLockProvider).emergency) {
      _lock.showEmergency(false);
    } else {
      unawaited(SystemNavigator.pop());
    }
  }

  // Жестът „назад“ на Android 14 идва по отделен път.
  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) =>
      !ref.read(appLockProvider).isOpen;

  @override
  void handleCommitBackGesture() {
    if (!ref.read(appLockProvider).isOpen) _backWhileLocked();
  }

  Future<void> _open(ReminderSlot slot) async {
    var exists = true;
    switch (slot.kind) {
      case ReminderKind.daily:
        exists = (await ref.read(childrenProvider.future)).isNotEmpty;
        if (exists) await _chooseUnfilled(slot.day);
      case ReminderKind.doses:
        exists = await _chooseChildOf(slot);
      case ReminderKind.resume || ReminderKind.backup:
        break;
    }
    if (!mounted) return;
    widget.router.go(TodayRoutes.today);
    // Детето или продуктът е изтрит: няма какво да се покаже.
    if (!exists) return;
    // Денят е този от известието: след полунощ „Днес“ вече е друг.
    final day = slot.day == ref.read(todayProvider) ? null : slot.day;
    final location = switch (slot.kind) {
      ReminderKind.daily => DailyRoutes.entry(day),
      // При повече от едно дете се отварят само приемите за часа, по деца.
      ReminderKind.doses when slot.children > 1 => SettingsRoutes.doseHour(
        slot.day,
        slot.time,
      ),
      ReminderKind.doses => TreatmentRoutes.intakes(day),
      ReminderKind.backup => BackupRoutes.backup,
      ReminderKind.resume => null,
    };
    if (location != null) unawaited(widget.router.push(location));
  }

  /// Избраното дете остава, ако и на него му се дължи прием. `false`, ако
  /// нито един от продуктите вече не е на собствено дете.
  Future<bool> _chooseChildOf(ReminderSlot slot) async {
    final items = ref.read(planItemsRepositoryProvider);
    final active = ref.read(activeChildProvider).value?.id;
    final own = {
      for (final child in await ref.read(childrenProvider.future)) child.id,
    };
    final due = <String>[];
    for (final id in slot.itemIds) {
      final child = (await items.byId(id))?.childId;
      if (child != null && own.contains(child)) due.add(child);
    }
    if (due.isEmpty) return false;
    if (slot.children == 1 && !due.contains(active)) {
      await ref.read(settingsProvider.notifier).setActiveChild(due.first);
    }
    return true;
  }

  /// При няколко деца се отваря това, за което денят още не е попълнен.
  Future<void> _chooseUnfilled(Day day) async {
    final children = await ref.read(childrenProvider.future);
    final active = ref.read(activeChildProvider).value;
    final repository = ref.read(dayEntriesRepositoryProvider);
    for (final child in [?active, ...children]) {
      final entries = await repository.forChild(child.id);
      if (entryFor(entries, day)?.episodeStatus != null) continue;
      if (child.id != active?.id) {
        await ref.read(settingsProvider.notifier).setActiveChild(child.id);
      }
      return;
    }
  }

  /// „Дадено“ за неясен ден: казва се и се отварят приемите. По време на
  /// пристъп екранът не се сменя, а остава картата на „Днес“.
  Future<void> _unclear() async {
    final slot = ref.read(reminderStatusProvider).unclear;
    if (slot == null || !ref.read(appLockProvider).isOpen) return;
    if (await isEpisodeRunning(ref) || !mounted) return;
    showMessage(context, context.l10n.settingsNoticeUnclearBody);
    await _open(slot);
    if (mounted) await _reminders.dismissUnclear();
  }

  /// Архив от поща или чат. Чака отключването; по време на пристъп и върху
  /// друго отворено внасяне екранът не се сменя, а архивът стои на „Днес“.
  Future<void> _offerArchive() async {
    final archive = ref.read(openedArchiveProvider);
    if (archive == null ||
        // Предлага се веднъж; после архивът чака на „Днес“.
        identical(archive, _offered) ||
        !ref.read(appLockProvider).isOpen) {
      return;
    }
    _offered = archive;
    final here = {
      for (final match
          in widget.router.routerDelegate.currentConfiguration.matches)
        match.matchedLocation,
    };
    final importing = here.any(
      const {
        BackupRoutes.import,
        DoctorRoutes.import,
        SettingsRoutes.openedArchive,
      }.contains,
    );
    if (importing || await isEpisodeRunning(ref)) {
      if (mounted) await _tellWaiting();
      return;
    }
    if (mounted) {
      unawaited(widget.router.push(SettingsRoutes.openedArchive));
    }
  }

  /// На „Днес“ самата карта е съобщението: друго отдолу би закрило бутоните ѝ.
  Future<void> _tellWaiting() async {
    // Картата се строи в следващия кадър.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final router = widget.router;
    final card = OpenedArchiveCard.onToday;
    // Прозорец върху „Днес“ също я закрива.
    if (card == null ||
        !card.mounted ||
        router.canPop() ||
        router.routerDelegate.currentConfiguration.last.matchedLocation !=
            TodayRoutes.today) {
      showMessage(context, context.l10n.settingsArchiveLater);
      return;
    }
    // „Файлът се отваря“ може още да стои.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    card.findRenderObject()?.showOnScreen();
  }

  /// Вече предложеният архив.
  ArrivedArchive? _offered;
  Timer? _copying;

  /// Бързото копиране минава без съобщение.
  void _tellCopying(bool copying) {
    _copying?.cancel();
    if (!copying) return;
    _copying = Timer(const Duration(milliseconds: 800), () {
      if (mounted && ref.read(appLockProvider).isOpen) {
        showMessage(context, context.l10n.settingsArchiveCopying);
      }
    });
  }

  void _tellRefused(ArrivalProblem? problem) {
    if (problem == null || !ref.read(appLockProvider).isOpen) return;
    showMessage(context, context.l10n.backupProblem(backupProblemOf(problem)));
  }

  void _unsaved(bool show) {
    if (show) showMessage(context, context.l10n.settingsDoseUnsaved);
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockProvider);
    ref
      // Неуспялото отбелязване от известие се казва, щом се отключи.
      ..listen(
        reminderStatusProvider.select((s) => s.unsaved),
        (_, unsaved) => _unsaved(unsaved && lock.isOpen),
      )
      ..listen(appLockProvider.select((s) => s.isOpen), (_, open) {
        _unsaved(open && ref.read(reminderStatusProvider).unsaved);
        if (open) {
          unawaited(_unclear());
          unawaited(_offerArchive());
        }
      })
      ..listen(
        reminderStatusProvider.select((s) => s.unclear?.key),
        (_, _) => unawaited(_unclear()),
      )
      ..listen(openedArchiveProvider, (_, _) => unawaited(_offerArchive()))
      ..listen(archiveCopyingProvider, (_, copying) => _tellCopying(copying))
      ..listen(archiveRefusalProvider, (_, problem) => _tellRefused(problem))
      ..watch(screenshotsProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: !lock.isOpen,
          child: ExcludeFocus(
            excluding: !lock.isOpen,
            child: BackBlocker(blocked: !lock.isOpen, child: widget.child),
          ),
        ),
        if (!lock.isOpen) _Cover(lock),
      ],
    );
  }
}

/// Тече ли пристъп на някое от собствените деца.
Future<bool> isEpisodeRunning(WidgetRef ref) async {
  final episodes = ref.read(episodesRepositoryProvider);
  final own = {
    for (final child in await ref.read(childrenProvider.future)) child.id,
  };
  final open = await episodes.live((t) => t.endedAt.isNull()).get();
  return open.any((episode) => own.contains(episode.childId));
}

/// Заключеният дневник, със собствени съобщения и навигация: нищо от екраните
/// отдолу не се вижда тук.
class _Cover extends ConsumerWidget {
  const _Cover(this.lock);

  final AppLockState lock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (lock.phase == LockPhase.checking) {
      return ColoredBox(color: AppColors.of(context).headerBottom);
    }
    return ScaffoldMessenger(
      child: Navigator(
        pages: [
          const MaterialPage(key: ValueKey('lock'), child: LockPage()),
          if (lock.emergency)
            const MaterialPage(
              key: ValueKey('emergency'),
              child: EmergencyPage(readOnly: true),
            ),
        ],
        onDidRemovePage: (page) {
          if (page.key != const ValueKey('emergency')) return;
          // Промяната на състояние по време на строене не е позволена.
          Future.microtask(() {
            if (context.mounted) {
              ref.read(appLockProvider.notifier).showEmergency(false);
            }
          });
        },
      ),
    );
  }
}
