// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../l10n/app_localizations.dart';
import '../providers.dart';
import '../settings_store.dart';
import '../../features/backup/backup_providers.dart' show lastBackupProvider;
import 'app_lock.dart';
import 'notification_gateway.dart';
import 'reminder_background.dart';
import 'reminder_plan.dart';
import 'reminder_queue.dart';
import 'reminder_service.dart';
import 'reminder_settings.dart';

final notificationGatewayProvider = Provider<NotificationGateway>(
  (ref) => NoNotifications.orDevice(onReminderButton),
);

/// Езикът на телефона, научен от фона, докато екранът не се вижда.
class PhoneLanguage {
  AppLanguage? now;
}

final phoneLanguageProvider = Provider((ref) => PhoneLanguage());

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => ReminderService(
    database: ref.watch(databaseProvider),
    stamp: ref.watch(recordStampProvider),
    zone: ref.watch(dayZoneProvider),
    // Направо от файла: датата на архива я пише друг екран.
    settings: () => ReminderSettings.read(ref.read(settingsStoreProvider)),
    texts: () {
      final settings = ref.read(settingsProvider);
      final phone = settings.languageChosen
          ? null
          : ref.read(phoneLanguageProvider).now;
      return lookupAppLocalizations(Locale((phone ?? settings.language).code));
    },
    gateway: ref.watch(notificationGatewayProvider),
    queue: ReminderQueue(
      Directory(p.join(ref.watch(dataDirectoryProvider).path, reminderFolder)),
    ),
  ),
);

/// Чистенето на напомнянията за `childDeletedHooksProvider`.
final reminderCleanupProvider = Provider(
  (ref) =>
      () => ref.read(reminderStatusProvider.notifier).childDeleted(),
);

class ReminderStatus {
  const ReminderStatus({
    required this.access,
    this.failed = false,
    this.unsaved = false,
    this.unclear,
    this.asked = false,
  });

  final ReminderAccess access;

  /// Телефонът вече няма да пита сам за известията.
  final bool asked;

  /// Телефонът е отказал да приеме известията.
  final bool failed;

  /// Прием, отбелязан от известие, още не е влязъл в базата.
  final bool unsaved;

  /// „Дадено“ не е записано, защото не е ясно за кой ден е.
  final ReminderSlot? unclear;
}

final reminderStatusProvider =
    NotifierProvider<ReminderController, ReminderStatus>(
      ReminderController.new,
    );

/// Докато екран обяснява сам защо са нужни известията, телефонът не пита.
class PermissionPause {
  int _screens = 0;

  bool get active => _screens > 0;

  /// Новият екран може да се отвори, преди старият да се е затворил: всеки
  /// освобождава само своето.
  void hold() => _screens++;

  void release() => _screens--;
}

final permissionPauseProvider = Provider((ref) => PermissionPause());

/// Пренарежда известията при всяка промяна, докато приложението е отворено.
class ReminderController extends Notifier<ReminderStatus> {
  /// Промените идват на групи; пренарежда се веднъж след последната.
  static const _pause = Duration(milliseconds: 400);

  /// Алармите за близкото време се подават наново при всяко отваряне.
  static const _renewOnOpen = Duration(hours: 36);

  Timer? _timer;
  bool _started = false;
  void Function(ReminderSlot slot)? _onOpen;
  ReminderSlot? _opened;

  NotificationGateway get _gateway => ref.read(notificationGatewayProvider);

  @override
  ReminderStatus build() {
    final gateway = ref.watch(notificationGatewayProvider);
    _started = false;
    if (gateway is NoNotifications) {
      return const ReminderStatus(
        access: ReminderAccess(
          supported: false,
          notifications: false,
          exactAlarms: false,
        ),
      );
    }
    ref.watch(reminderServiceProvider);
    final database = ref.watch(databaseProvider);
    final changes = database
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            database.children,
            database.planItems,
            database.planChanges,
            database.intakes,
            database.dayEntries,
          ]),
        )
        .listen((_) => _later());
    final port = ReminderPort((request) async {
      if (request.phoneLanguage case final language?) {
        ref.read(phoneLanguageProvider).now = language;
      }
      // Без отговор фонът върши работата сам.
      if (await _run(renew: request.renew, catchUp: request.catchUp)) {
        request.done();
      }
    });
    ref
      ..onDispose(() {
        _timer?.cancel();
        unawaited(changes.cancel());
        port.close();
      })
      ..listen(settingsProvider.select((s) => s.language), (_, _) {
        // Екранът вече знае езика сам.
        ref.read(phoneLanguageProvider).now = null;
        _start();
      })
      ..listen(reminderSettingsProvider, (_, _) => _later())
      ..listen(todayProvider, (_, _) => _later())
      ..listen(lastBackupProvider, (_, _) => _later())
      ..listen(appLockProvider.select((s) => s.isOpen), (_, open) {
        if (open) _later();
      });
    unawaited(Future.microtask(_start));
    // Докато телефонът не отговори, не се показва предупреждение.
    return const ReminderStatus(access: ReminderAccess());
  }

  /// Кой екран се отваря при докосване на известие.
  set onOpen(void Function(ReminderSlot slot)? listener) {
    _onOpen = listener;
    final waiting = _opened;
    if (listener != null && waiting != null) {
      _opened = null;
      listener(waiting);
    }
  }

  Future<void> _start() async {
    try {
      await _gateway.start(_texts, onTap: _tapped);
      if (!ref.mounted) return;
      _started = true;
    } on Object {
      if (ref.mounted) {
        state = ReminderStatus(access: state.access, failed: true);
      }
      return;
    }
    await _run(renew: _renewOnOpen);
  }

  AppLocalizations get _texts =>
      lookupAppLocalizations(Locale(ref.read(settingsProvider).language.code));

  void _tapped(String? payload, String? action) {
    final slot = ReminderPayload.tryParse(payload)?.slot;
    if (slot == null) return;
    if (_onOpen case final open?) {
      open(slot);
    } else {
      _opened = slot;
    }
  }

  void _later() {
    _timer?.cancel();
    _timer = Timer(_pause, _run);
  }

  /// След окончателно изтриване на дете: и чакащите, и показаните му известия
  /// отпадат веднага. Може да се повтори.
  Future<void> childDeleted() => _run();

  /// При връщане в приложението: часовата зона, разрешенията и записите може
  /// да са сменени междувременно.
  Future<void> resumed() async {
    if (_gateway is NoNotifications || !_started) return;
    final database = ref.read(databaseProvider);
    // Записаното от известие на заден план да се види на екрана.
    database.notifyUpdates({TableUpdate.onTable(database.intakes)});
    await _run();
  }

  /// `true`, ако известията наистина са пренаредени.
  Future<bool> _run({
    Duration renew = Duration.zero,
    bool catchUp = false,
  }) async {
    if (!ref.mounted || !_started) return false;
    final service = ref.read(reminderServiceProvider);
    var failed = false;
    var broken = false;
    try {
      await service.sync(renew: renew, catchUp: catchUp);
      failed = service.refused > 0;
    } on Object {
      failed = broken = true;
    }
    await _refresh(failed: failed);
    if (!broken) await _askOnce(service);
    return !broken;
  }

  Future<void> _refresh({required bool failed}) async {
    ReminderAccess access;
    try {
      access = await _gateway.access();
    } on Object {
      access = state.access;
      failed = true;
    }
    if (ref.mounted) {
      state = ReminderStatus(
        access: access,
        failed: failed,
        unsaved: ref.read(reminderServiceProvider).unsaved > 0,
        unclear: ref.read(reminderServiceProvider).unclear,
        asked: _asked(ref.read(settingsStoreProvider)),
      );
    }
  }

  /// Въпросът на телефона идва веднъж и чак когато има защо: има лекарство с
  /// час или първи дневен запис. После се иска само от настройките.
  Future<void> _askOnce(ReminderService service) async {
    if (!ref.mounted ||
        state.access.notifications ||
        ref.read(permissionPauseProvider).active ||
        !ref.read(appLockProvider).isOpen) {
      return;
    }
    final store = ref.read(settingsStoreProvider);
    if (_asked(store)) return;
    final settings = ref.read(reminderSettingsProvider);
    final data = await service.load();
    if (!ref.mounted || ref.read(permissionPauseProvider).active) return;
    final today = ref.read(todayProvider);
    final needed =
        settings.backupWeeks > 0 ||
        (settings.doses && data.dosesOn(today, marked: true).isNotEmpty) ||
        (settings.daily && data.entries.isNotEmpty);
    if (needed) await request();
  }

  static bool _asked(SettingsStore store) =>
      (store.get<bool>(ReminderSettings.askedKey) ?? false) ||
      (store.get<bool>(ReminderSettings.explainedKey) ?? false);

  /// Показано е защо са нужни известията, с бутон за [request].
  Future<void> explained() async {
    await ref
        .read(settingsStoreProvider)
        .set(ReminderSettings.explainedKey, true);
    if (ref.mounted && _started) await _refresh(failed: state.failed);
  }

  /// Иска разрешение. Ако телефонът вече не пита, се отварят настройките му.
  Future<void> request({bool orOpenSettings = false}) async {
    final store = ref.read(settingsStoreProvider);
    final asked = store.get<bool>(ReminderSettings.askedKey) ?? false;
    await store.set(ReminderSettings.askedKey, true);
    await _quietly(_gateway.request);
    if (!ref.mounted) return;
    await _refresh(failed: false);
    if (!ref.mounted) return;
    if (state.access.notifications) {
      await _run();
    } else if (orOpenSettings && asked) {
      await openSettings();
    }
  }

  /// Приемите за неясното „Дадено“ са отворени.
  Future<void> dismissUnclear() async {
    await _quietly(ref.read(reminderServiceProvider).dismissUnclear);
    if (ref.mounted) await _refresh(failed: state.failed);
  }

  Future<void> requestExactAlarms() async {
    await _quietly(_gateway.requestExactAlarms);
    if (ref.mounted) await _run();
  }

  Future<void> openSettings() => _quietly(_gateway.openSettings);

  Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      if (ref.mounted) {
        state = ReminderStatus(access: state.access, failed: true);
      }
    }
  }
}
