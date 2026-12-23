// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/device/notification_gateway.dart';
import 'package:ahc_diary/data/device/reminder_plan.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show AndroidFlutterLocalNotificationsPlugin;
import 'package:flutter_test/flutter_test.dart';

// Какво точно се подава на Android през пакета.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final texts = lookupAppLocalizations(const Locale('bg'));
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dexterous.com/flutter/local_notifications'),
          (call) async {
            calls.add(call);
            return null;
          },
        );
  });

  Future<Map<Object?, Object?>> schedule(
    ReminderKind kind, {
    List<String> items = const [],
    int children = 1,
  }) async {
    final slot = ReminderSlot(
      kind,
      Day(2026, 12, 22),
      const ClockTime(8, 0),
      items,
      children,
    );
    await LocalNotifications((_) {}).schedule(
      ReminderNotice(
        id: 1,
        title: 'title',
        body: 'body',
        payload: ReminderPayload(slot, DateTime.utc(2100)),
      ),
      texts,
    );
    final arguments = calls.single.arguments as Map<Object?, Object?>;
    return arguments['platformSpecifics']! as Map<Object?, Object?>;
  }

  test('предупреждението, че спират, е в канала за лекарства', () async {
    final warning = await schedule(ReminderKind.resume);
    calls.clear();
    final dose = await schedule(ReminderKind.doses, items: ['a']);
    calls.clear();
    final daily = await schedule(ReminderKind.daily);
    expect(warning['channelId'], dose['channelId']);
    expect(warning['channelId'], isNot(daily['channelId']));
    expect(warning['actions'], isEmpty);
  });

  test('бутоните не махат известието сами, освен „Попълни“', () async {
    final dose = await schedule(ReminderKind.doses, items: ['a', 'b']);
    final actions = (dose['actions']! as List).cast<Map<Object?, Object?>>();
    expect(
      [for (final a in actions) a['title']],
      ['Всички дадени', 'След 15 мин'],
    );
    expect([for (final a in actions) a['cancelNotification']], [false, false]);
    calls.clear();
    final family = await schedule(
      ReminderKind.doses,
      items: ['a', 'b'],
      children: 2,
    );
    final only = (family['actions']! as List).cast<Map<Object?, Object?>>();
    expect([for (final a in only) a['title']], ['След 15 мин']);
  });
}
