// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/device/device_auth.dart';
import 'package:ahc_diary/data/device/notification_gateway.dart';
import 'package:ahc_diary/data/device/opened_archive.dart';
import 'package:ahc_diary/data/device/pin_store.dart';
import 'package:ahc_diary/data/device/reminder_plan.dart';
import 'package:ahc_diary/data/device/screen_guard.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';

/// Телефон с известия, който помни какво му е подадено.
class FakeNotifications implements NotificationGateway {
  FakeNotifications({this.deviceAccess = const ReminderAccess()});

  ReminderAccess deviceAccess;

  /// Какво става, когато човекът отговори на въпроса.
  ReminderAccess? afterRequest;
  final waiting = <int, ReminderNotice>{};
  final onScreen = <int, ReminderNotice>{};
  int scheduled = 0;

  /// Подаденото, по реда си.
  final order = <ReminderNotice>[];
  Future<void> Function()? beforeSchedule;
  int replaced = 0;
  int requests = 0;
  int exactRequests = 0;
  int settingsOpened = 0;
  bool broken = false;

  /// Пакетът още се подготвя.
  Future<void>? preparing;

  /// Кои известия телефонът отказва.
  bool Function(ReminderNotice notice)? refuses;
  AppLocalizations? texts;
  void Function(String? payload, String? action)? tap;

  /// Показва чакащото, чийто час е дошъл.
  void showDue(DateTime now) {
    for (final notice in [...waiting.values]) {
      if (notice.payload.at.isAfter(now)) continue;
      waiting.remove(notice.id);
      onScreen[notice.id] = notice;
    }
  }

  List<ReminderNotice> of(ReminderKind kind) => [
    for (final notice in waiting.values)
      if (notice.payload.slot.kind == kind) notice,
  ]..sort((a, b) => a.payload.at.compareTo(b.payload.at));

  @override
  int limit = 60;

  /// `false` е като iPhone: старото известие остава на екрана.
  @override
  bool removesExpired = true;

  @override
  Future<void> start(
    AppLocalizations texts, {
    required void Function(String? payload, String? action) onTap,
  }) async {
    await preparing;
    this.texts = texts;
    tap = onTap;
  }

  @override
  Future<ReminderAccess> access() async => deviceAccess;

  @override
  Future<void> request() async {
    requests++;
    deviceAccess = afterRequest ?? deviceAccess;
  }

  @override
  Future<void> requestExactAlarms() async => exactRequests++;

  @override
  Future<void> openSettings() async => settingsOpened++;

  static DeviceNotice _seen(ReminderNotice n) =>
      (id: n.id, title: n.title, body: n.body, payload: n.payload.encode());

  @override
  Future<List<DeviceNotice>> pending() async => [
    for (final notice in waiting.values) _seen(notice),
    (id: 7, title: 'other', body: null, payload: null),
  ];

  /// Принудително спиране: списъкът остава, алармите ги няма.
  void forceStop() => _lost.addAll(waiting.keys);
  final _lost = <int>{};

  /// Наистина насрочените.
  Iterable<ReminderNotice> get armed =>
      waiting.values.where((n) => !_lost.contains(n.id));

  @override
  Future<Set<int>> lost(List<int> ids) async => _lost.intersection({...ids});

  @override
  Future<List<DeviceNotice>> shown() async => [
    for (final notice in onScreen.values) _seen(notice),
  ];

  @override
  Future<void> schedule(ReminderNotice notice, AppLocalizations texts) async {
    if (broken || (refuses?.call(notice) ?? false)) {
      throw StateError('Phone refused');
    }
    await beforeSchedule?.call();
    scheduled++;
    order.add(notice);
    waiting[notice.id] = notice;
    _lost.remove(notice.id);
  }

  @override
  Future<void> replace(ReminderNotice notice, AppLocalizations texts) async {
    replaced++;
    onScreen[notice.id] = notice;
  }

  @override
  Future<void> cancel(int id) async {
    if (id == 7) throw StateError('Not ours');
    waiting.remove(id);
    onScreen.remove(id);
  }
}

class FakeDeviceAuth implements DeviceAuth {
  FakeDeviceAuth({this.available = true, List<DeviceAuthResult>? answers})
    : answers = answers ?? [];

  bool available;

  /// Отговорите подред; после е „отказано“.
  final List<DeviceAuthResult> answers;
  int asked = 0;

  /// Вика се, докато въпросът е на екрана.
  Future<void> Function()? during;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<DeviceAuthResult> authenticate(AppLocalizations texts) async {
    asked++;
    await during?.call();
    return answers.isEmpty ? DeviceAuthResult.cancelled : answers.removeAt(0);
  }
}

class MemorySecret implements SecretField {
  String? value;
  bool broken = false;

  @override
  Future<String?> read() async => broken ? throw StateError('Locked') : value;

  @override
  Future<void> write(String value) async => this.value = value;

  @override
  Future<void> delete() async => value = null;
}

/// Бърз заместник: истинският хеш е проверен отделно.
class QuickHasher implements PinHasher {
  const QuickHasher();

  @override
  Future<String> hash(String pin) async => 'hash:${pin.hashCode}';

  @override
  Future<bool> matches(String hash, String pin) async =>
      hash == 'hash:${pin.hashCode}';
}

class FakeScreenGuard implements ScreenGuard {
  final calls = <bool>[];
  bool accepts = true;

  @override
  Future<bool> allowScreenshots(bool allowed) async {
    calls.add(allowed);
    return accepts;
  }
}

/// Телефонът, който подава отворени файлове.
class FakeArrivals implements ArchiveArrivals {
  final waiting = <ArrivedArchive>[];

  /// Телефонът още копира.
  bool copying = false;
  void Function()? _listener;
  int cleaned = 0;

  void startCopying() {
    copying = true;
    _listener?.call();
  }

  void arrive(ArrivedArchive archive) {
    copying = false;
    waiting.add(archive);
    _listener?.call();
  }

  @override
  Future<Arrival> take() async =>
      (archive: waiting.isEmpty ? null : waiting.removeAt(0), copying: copying);

  @override
  void onArrival(void Function()? listener) => _listener = listener;

  int cancelled = 0;

  @override
  Future<void> cancel() async {
    cancelled++;
    copying = false;
  }

  @override
  Future<void> clean({File? keep}) async {
    if (keep == null) cleaned++;
  }
}
