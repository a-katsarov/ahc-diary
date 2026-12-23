// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../l10n/app_localizations.dart';
import 'reminder_plan.dart';

/// Едно известие с готов текст.
class ReminderNotice {
  const ReminderNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final ReminderPayload payload;

  /// Същото известие, без да иска точна аларма.
  ReminderNotice inexact() => ReminderNotice(
    id: id,
    title: title,
    body: body,
    payload: ReminderPayload(
      payload.slot,
      payload.at,
      stage: payload.stage,
      showsName: payload.showsName,
      expiresAfter: payload.expiresAfter,
    ),
  );
}

/// Известие, което вече е в телефона: чака или е показано.
typedef DeviceNotice = ({int id, String? title, String? body, String? payload});

/// Какво е разрешил човекът в телефона.
class ReminderAccess {
  const ReminderAccess({
    this.supported = true,
    this.notifications = true,
    this.exactAlarms = true,
    this.blockedKinds = const {},
  });

  /// Устройството има известия.
  final bool supported;
  final bool notifications;

  /// Android: без това известието може да закъснее.
  final bool exactAlarms;

  /// Android: спрени поотделно в настройките на телефона.
  final Set<ReminderKind> blockedKinds;

  bool allows(ReminderKind kind) =>
      notifications && !blockedKinds.contains(kind);
}

/// Известията на телефона. Отделено е, за да се тества без телефон.
abstract interface class NotificationGateway {
  /// Колко известия може да чакат наведнъж.
  int get limit;

  /// Само Android маха известие в уречен час. На iPhone старото остава до
  /// следващото пренареждане, затова денят е в заглавието му.
  bool get removesExpired;

  /// [onTap] получава съдържанието на докоснатото известие и бутона.
  Future<void> start(
    AppLocalizations texts, {
    required void Function(String? payload, String? action) onTap,
  });

  Future<ReminderAccess> access();

  /// Показва въпроса на телефона.
  Future<void> request();
  Future<void> requestExactAlarms();
  Future<void> openSettings();

  Future<List<DeviceNotice>> pending();

  /// Кои от чакащите [ids] телефонът вече не помни: след принудително спиране
  /// или рестарт списъкът на пакета остава, а алармите ги няма.
  Future<Set<int>> lost(List<int> ids);
  Future<List<DeviceNotice>> shown();
  Future<void> schedule(ReminderNotice notice, AppLocalizations texts);

  /// Сменя вече показано известие, без звук.
  Future<void> replace(ReminderNotice notice, AppLocalizations texts);
  Future<void> cancel(int id);
}

/// Бутоните в известията.
abstract final class ReminderButtons {
  static const fill = 'fill';
  static const snooze = 'snooze';
  static const given = 'given';
}

/// Наборът бутони според това какво е в известието. Името му е и категорията
/// на iOS.
enum ReminderButtonSet {
  none([]),
  daily([ReminderButtons.fill, ReminderButtons.snooze]),
  dose([ReminderButtons.given, ReminderButtons.snooze]),

  /// Няколко продукта на едно дете.
  doses([ReminderButtons.given, ReminderButtons.snooze]),

  /// Приеми на повече от едно дете: с едно докосване не се отбелязват, а се
  /// отваря списъкът за часа.
  family([ReminderButtons.snooze]),
  missed([ReminderButtons.given]),
  missedDoses([ReminderButtons.given]);

  const ReminderButtonSet(this.buttons);

  final List<String> buttons;

  static ReminderButtonSet of(ReminderPayload payload) {
    final slot = payload.slot;
    final many = slot.itemIds.length > 1;
    final late = payload.stage == ReminderStage.missed;
    if (payload.stage == ReminderStage.unclear) return none;
    return switch (slot.kind) {
      ReminderKind.resume || ReminderKind.backup => none,
      ReminderKind.daily => daily,
      ReminderKind.doses when slot.children > 1 => late ? none : family,
      ReminderKind.doses when late => many ? missedDoses : missed,
      ReminderKind.doses => many ? doses : dose,
    };
  }

  String label(AppLocalizations texts, String button) => switch (button) {
    ReminderButtons.fill => texts.settingsNoticeFill,
    ReminderButtons.snooze when this == daily => texts.settingsNoticeInHour,
    ReminderButtons.snooze => texts.settingsNoticeInMinutes,
    _ when this == doses || this == missedDoses => texts.settingsNoticeAllGiven,
    _ => texts.settingsNoticeGiven,
  };
}

bool get _isPhone => Platform.isAndroid || Platform.isIOS;

/// Устройство без известия: тестове и настолна машина.
class NoNotifications implements NotificationGateway {
  const NoNotifications();

  static NotificationGateway orDevice(
    void Function(NotificationResponse) onBackgroundAction,
  ) => _isPhone
      ? LocalNotifications(onBackgroundAction)
      : const NoNotifications();

  @override
  int get limit => 60;

  @override
  bool get removesExpired => true;

  @override
  Future<void> start(
    AppLocalizations texts, {
    required void Function(String? payload, String? action) onTap,
  }) async {}

  @override
  Future<ReminderAccess> access() async => const ReminderAccess(
    supported: false,
    notifications: false,
    exactAlarms: false,
  );

  @override
  Future<void> request() async {}

  @override
  Future<void> requestExactAlarms() async {}

  @override
  Future<void> openSettings() async {}

  @override
  Future<List<DeviceNotice>> pending() async => const [];

  @override
  Future<Set<int>> lost(List<int> ids) async => const {};

  @override
  Future<List<DeviceNotice>> shown() async => const [];

  @override
  Future<void> schedule(ReminderNotice notice, AppLocalizations texts) async {}

  @override
  Future<void> replace(ReminderNotice notice, AppLocalizations texts) async {}

  @override
  Future<void> cancel(int id) async {}
}

/// Android и iOS през flutter_local_notifications.
class LocalNotifications implements NotificationGateway {
  LocalNotifications(this._onBackgroundAction);

  /// Функция от най-горно ниво с `@pragma('vm:entry-point')`: бутон може да се
  /// докосне и когато приложението не работи.
  final void Function(NotificationResponse) _onBackgroundAction;
  final _plugin = FlutterLocalNotificationsPlugin();

  static const _dailyChannel = 'daily_reminder';
  static const _dosesChannel = 'dose_reminder';
  static const _backupChannel = 'backup_reminder';

  /// По един канал за всяко, което родителят може да спре поотделно.
  static const _channels = [
    ReminderKind.daily,
    ReminderKind.doses,
    ReminderKind.backup,
  ];

  /// И предупреждението, че напомнянията спират, е при лекарствата: там не
  /// бива да се пропусне.
  static String _channelOf(ReminderKind kind) => switch (kind) {
    ReminderKind.daily => _dailyChannel,
    ReminderKind.backup => _backupChannel,
    ReminderKind.doses || ReminderKind.resume => _dosesChannel,
  };

  static String _channelName(ReminderKind kind, AppLocalizations texts) =>
      switch (kind) {
        ReminderKind.daily => texts.settingsChannelDaily,
        ReminderKind.backup => texts.settingsChannelBackup,
        ReminderKind.doses || ReminderKind.resume => texts.settingsChannelDoses,
      };

  static Importance _importance(ReminderKind kind) => switch (kind) {
    ReminderKind.doses || ReminderKind.resume => Importance.high,
    ReminderKind.daily || ReminderKind.backup => Importance.defaultImportance,
  };

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation();

  // iOS пази най-много 64; останалите места са за другото в приложението.
  @override
  int get limit => Platform.isIOS ? 60 : 120;

  @override
  bool get removesExpired => Platform.isAndroid;

  @override
  Future<void> start(
    AppLocalizations texts, {
    required void Function(String? payload, String? action) onTap,
  }) async {
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(
          // Въпросът за разрешението идва по-късно, когато има защо.
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: [
            for (final set in ReminderButtonSet.values)
              if (set.buttons.isNotEmpty)
                DarwinNotificationCategory(
                  set.name,
                  actions: [
                    for (final button in set.buttons)
                      DarwinNotificationAction.plain(
                        button,
                        set.label(texts, button),
                        options: {
                          if (button == ReminderButtons.fill)
                            DarwinNotificationActionOption.foreground,
                        },
                      ),
                  ],
                ),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: (response) =>
          onTap(response.payload, response.actionId),
      onDidReceiveBackgroundNotificationResponse: _onBackgroundAction,
    );
    // Повторно създаване само сменя името на канала според езика.
    for (final kind in _channels) {
      await _android?.createNotificationChannel(
        AndroidNotificationChannel(
          _channelOf(kind),
          _channelName(kind, texts),
          importance: _importance(kind),
        ),
      );
    }
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch != null && launch.didNotificationLaunchApp && !_launchRead) {
      final response = launch.notificationResponse;
      onTap(response?.payload, response?.actionId);
    }
    // Смяна на езика вика start отново; отварянето се отчита само веднъж.
    _launchRead = true;
  }

  bool _launchRead = false;

  @override
  Future<ReminderAccess> access() async {
    if (_android case final android?) {
      final channels = await android.getNotificationChannels() ?? const [];
      return ReminderAccess(
        notifications: await android.areNotificationsEnabled() ?? false,
        exactAlarms: await android.canScheduleExactNotifications() ?? false,
        blockedKinds: {
          for (final kind in _channels)
            if (channels.any(
              (c) =>
                  c.id == _channelOf(kind) && c.importance == Importance.none,
            ))
              kind,
        },
      );
    }
    final options = await _ios?.checkPermissions();
    return ReminderAccess(notifications: options?.isEnabled ?? false);
  }

  @override
  Future<void> request() async {
    await _android?.requestNotificationsPermission();
    await _ios?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> requestExactAlarms() async {
    await _android?.requestExactAlarmsPermission();
  }

  @override
  Future<void> openSettings() async {
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<List<DeviceNotice>> pending() async => [
    for (final n in await _plugin.pendingNotificationRequests())
      (id: n.id, title: n.title, body: n.body, payload: n.payload),
  ];

  static const _alarms = MethodChannel('org.ahcbg.diary/alarms');

  @override
  Future<Set<int>> lost(List<int> ids) async {
    // На iOS чакащите ги пази самата система.
    if (!Platform.isAndroid || ids.isEmpty) return const {};
    try {
      return {...?await _alarms.invokeListMethod<int>('lost', ids)};
    } on MissingPluginException {
      // Изолатът на бутоните в известията го няма; следващото отваряне проверява.
      return const {};
    }
  }

  @override
  Future<List<DeviceNotice>> shown() async => [
    for (final n in await _plugin.getActiveNotifications())
      if (n.id case final id?)
        (id: id, title: n.title, body: n.body, payload: n.payload),
  ];

  @override
  Future<void> schedule(ReminderNotice notice, AppLocalizations texts) async {
    final payload = notice.payload;
    try {
      await _plugin.zonedSchedule(
        id: notice.id,
        title: notice.title,
        body: notice.body,
        // Моментът вече е сметнат от местния час, затова тук е в UTC. На iOS
        // пакетът винаги вписва зоната и часът не се мести сам със зоната.
        scheduledDate: tz.TZDateTime.from(payload.at, tz.UTC),
        payload: payload.encode(),
        androidScheduleMode: payload.exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: _details(payload, texts),
      );
    } on ArgumentError {
      // Часът е минал, докато се е планирало.
    }
  }

  @override
  Future<void> replace(ReminderNotice notice, AppLocalizations texts) =>
      _plugin.show(
        id: notice.id,
        title: notice.title,
        body: notice.body,
        payload: notice.payload.encode(),
        notificationDetails: _details(notice.payload, texts, quiet: true),
      );

  static NotificationDetails _details(
    ReminderPayload payload,
    AppLocalizations texts, {
    bool quiet = false,
  }) {
    final kind = payload.slot.kind;
    final set = ReminderButtonSet.of(payload);
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelOf(kind),
        _channelName(kind, texts),
        icon: 'ic_notification',
        color: const Color(0xFF1B84B3),
        importance: _importance(kind),
        priority: _importance(kind) == Importance.high
            ? Priority.high
            : Priority.defaultPriority,
        category: AndroidNotificationCategory.reminder,
        // С име в текста на заключен екран важи изборът в телефона.
        visibility: payload.showsName
            ? NotificationVisibility.private
            : NotificationVisibility.public,
        silent: quiet,
        timeoutAfter: payload.expiresAfter?.inMilliseconds,
        actions: [
          // Известието не се маха от самото докосване: маха го приложението,
          // след като е записало. Ако телефонът го спре по средата, бутонът
          // още е там.
          for (final button in set.buttons)
            AndroidNotificationAction(
              button,
              set.label(texts, button),
              showsUserInterface: button == ReminderButtons.fill,
              cancelNotification: button == ReminderButtons.fill,
            ),
        ],
      ),
      iOS: DarwinNotificationDetails(
        categoryIdentifier: set.buttons.isEmpty ? null : set.name,
        threadIdentifier: payload.slot.key,
        presentSound: !quiet,
      ),
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);
}
