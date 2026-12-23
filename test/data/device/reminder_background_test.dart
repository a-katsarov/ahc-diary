// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/device/notification_gateway.dart';
import 'package:ahc_diary/data/device/reminder_background.dart';
import 'package:ahc_diary/data/device/reminder_plan.dart';
import 'package:ahc_diary/data/device/reminder_settings.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/plan_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/data/settings.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show NotificationResponse, NotificationResponseType;
import 'package:flutter_test/flutter_test.dart';

import '../../support/records.dart';
import 'device_fakes.dart';

/// Ключ, който може да не е достъпен, както при заключено хранилище.
class _Keys implements DatabaseKeyStore {
  String? key;
  bool locked = false;

  @override
  Future<String?> read() async => locked ? throw StateError('Locked') : key;

  @override
  Future<void> write(String key) async => this.key = key;
}

// Истинските функции, които телефонът вика без отворено приложение, с
// истинска шифрована база. Подменен е само телефонът.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;
  late _Keys keys;
  late FakeNotifications phone;
  late DateTime now;
  late String itemId;
  final done = <String>[];

  RecordStamp stamp() => RecordStamp(deviceId: 'device', clock: () => now);

  Future<T> inDiary<T>(Future<T> Function(AppDatabase) work) async {
    final database = await openAppDatabase(directory: folder, keyStore: keys);
    try {
      return await work(database);
    } finally {
      await database.close();
    }
  }

  Future<List<Intake>> intakes() =>
      inDiary((db) => IntakesRepository(db, stamp()).allWithDeleted());

  setUp(() async {
    now = at('2026-12-22', '08:05').utc;
    folder = await Directory.systemTemp.createTemp('diary');
    keys = _Keys();
    phone = FakeNotifications();
    final store = await SettingsStore.load(folder);
    await store.set('app.deviceId', 'device');
    await store.set('app.language', 'bg');
    await store.set(ReminderSettings.dailyKey, false);
    itemId = await inDiary((db) async {
      final child = await ChildrenRepository(db, stamp()).add(
        ChildrenCompanion(
          name: const Value('Измислено'),
          birthDate: Value(Day(2020, 1, 1)),
          avatarColor: const Value(0),
        ),
      );
      return PlanItemsRepository(db, stamp()).add(
        PlanItemsCompanion(
          childId: Value(child),
          role: const Value(PlanRole.ongoing),
          category: const Value(PlanCategory.medicine),
          name: const Value('Примерен продукт'),
          times: const Value([ClockTime(8, 0), ClockTime(20, 0)]),
          reminder: const Value(true),
        ),
      );
    });
    reminderSurroundings = () => ReminderSurroundings(
      prepare: () {},
      directory: () async => folder,
      keys: keys,
      gateway: phone,
      clock: () => now,
      zone: zone,
    );
    done.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('org.ahcbg.diary/reminders'),
          (call) async {
            done.add(call.method);
            return null;
          },
        );
  });

  tearDown(() async {
    reminderSurroundings = ReminderSurroundings.phone;
    await folder.delete(recursive: true);
  });

  NotificationResponse tap(String action, {String? payload}) =>
      NotificationResponse(
        notificationResponseType:
            NotificationResponseType.selectedNotificationAction,
        actionId: action,
        payload:
            payload ??
            ReminderPayload(
              ReminderSlot(
                ReminderKind.doses,
                Day(2026, 12, 22),
                const ClockTime(8, 0),
                [itemId],
              ),
              now,
            ).encode(),
      );

  test('„Дадено“ записва в шифрованата база и нарежда следващите', () async {
    await Future.wait([
      onReminderButton(tap(ReminderButtons.given)),
      onReminderButton(tap(ReminderButtons.given)),
    ]);
    final saved = (await intakes()).single;
    expect(saved.planItemId, itemId);
    expect(saved.plannedTime, const ClockTime(8, 0));
    expect(saved.status, IntakeStatus.given);
    final next = phone.of(ReminderKind.doses).first;
    expect(next.payload.slot.time, const ClockTime(20, 0));
    expect(next.title, '20:00: време е за прием');
  });

  test('„Дадено“ на вчерашното не отива за вчера', () async {
    now = at('2026-12-23', '08:05').utc;
    await onReminderButton(tap(ReminderButtons.given));
    expect(await intakes(), isEmpty);
    expect(phone.onScreen.values.single.title, 'Не е записано: вторник, 08:00');
  });

  test('заключен ключ: нищо не се губи, записва се по-късно', () async {
    keys.locked = true;
    await expectLater(
      onReminderButton(tap(ReminderButtons.given)),
      throwsA(isA<DatabaseOpenException>()),
    );
    keys.locked = false;
    expect(await intakes(), isEmpty);
    await replanReminders();
    expect(await intakes(), hasLength(1));
  });

  test('„След 15 мин“ идва и при заключен ключ', () async {
    keys.locked = true;
    await expectLater(
      onReminderButton(tap(ReminderButtons.snooze)),
      throwsA(isA<DatabaseOpenException>()),
    );
    final notice = phone.waiting.values.single;
    expect(notice.payload.at, at('2026-12-22', '08:20').utc);
  });

  test('чужд бутон и развалено съдържание не правят нищо', () async {
    await onReminderButton(tap('друго'));
    await onReminderButton(tap(ReminderButtons.given, payload: 'x'));
    expect(phone.scheduled, 0);
    expect(await intakes(), isEmpty);
  });

  test('рестарт: нарежда всичко, казва за пропуснатото и приключва', () async {
    now = at('2026-12-22', '09:00').utc;
    await replanReminders(['catchUp']);
    expect(done, ['done']);
    final titles = [for (final n in phone.of(ReminderKind.doses)) n.title];
    expect(titles.first, 'Не е отбелязан приемът в 08:00');
    expect(titles[1], '20:00: време е за прием');
  });

  test('обновяване и смяна на езика: не се казва за пропуснатото', () async {
    now = at('2026-12-22', '09:00').utc;
    await replanReminders();
    expect(
      phone.waiting.values.where(
        (n) => n.payload.stage == ReminderStage.missed,
      ),
      isEmpty,
    );
    expect(phone.of(ReminderKind.doses), isNotEmpty);
  });

  test('и при грешка телефонът научава, че работата е свършила', () async {
    keys.locked = true;
    await expectLater(replanReminders(), throwsA(isA<DatabaseOpenException>()));
    expect(done, ['done']);
  });

  test('празен дневник: не се създава база', () async {
    final empty = await Directory.systemTemp.createTemp('empty');
    addTearDown(() => empty.delete(recursive: true));
    reminderSurroundings = () => ReminderSurroundings(
      prepare: () {},
      directory: () async => empty,
      keys: keys,
      gateway: phone,
      clock: () => now,
      zone: zone,
    );
    await replanReminders();
    expect(File('${empty.path}/$databaseFileName').existsSync(), isFalse);
    expect(phone.scheduled, 0);
  });

  test('празен файл на базата: фонът не прави нов дневник', () async {
    for (final suffix in ['-wal', '-shm']) {
      final extra = File('${folder.path}/$databaseFileName$suffix');
      if (extra.existsSync()) extra.deleteSync();
    }
    final file = File('${folder.path}/$databaseFileName')
      ..writeAsBytesSync(const []);
    await expectLater(replanReminders(), throwsA(isA<DatabaseOpenException>()));
    expect(file.lengthSync(), 0);
    expect(phone.scheduled, 0);
    expect(done, ['done']);
  });

  test('отвореното приложение поема работата, фонът не пише', () async {
    final requests = <ReminderHandover>[];
    final port = ReminderPort((request) {
      requests.add(request);
      request.done();
    });
    addTearDown(port.close);
    await onReminderButton(tap(ReminderButtons.given));
    final locales = phoneLocales;
    addTearDown(() => phoneLocales = locales);
    phoneLocales = () => const [Locale('bg')];
    await replanReminders(['catchUp']);
    expect([for (final r in requests) r.catchUp], [false, true]);
    // Екран, който не се вижда, научава езика от фона.
    expect(requests.last.phoneLanguage, AppLanguage.bulgarian);
    expect(await intakes(), isEmpty);
    // Докосването чака в опашката за приложението.
    expect(
      Directory('${folder.path}/$reminderFolder').listSync(),
      hasLength(1),
    );
  });

  test('приложение, което не отговаря, не спира записа', () async {
    final port = ReminderPort((_) {});
    addTearDown(port.close);
    await onReminderButton(tap(ReminderButtons.given));
    expect(await intakes(), hasLength(1));
  });

  test('Android: работата не се прекъсва и алармите се сверяват', () {
    String kotlin(String name) =>
        File('android/app/src/main/kotlin/org/ahcbg/diary/$name.kt')
            .readAsStringSync();
    final receiver = kotlin('ReminderReceiver');
    final work = kotlin('ReminderWork');
    // Двигателят се затваря само щом работата свърши или задачата е спряна.
    expect(receiver, isNot(contains('destroy')));
    expect(receiver, contains('ReminderJob.schedule(app, catchUp)'));
    expect(work, contains('plugins.add(ReminderAlarmsPlugin())'));
    expect(work, contains('"replanReminders"'));
    expect(work, contains('listOf("catchUp")'));
    expect(
      kotlin('MainActivity'),
      contains('plugins.add(ReminderAlarmsPlugin())'),
    );
    expect(kotlin('ReminderAlarmsPlugin'), contains('org.ahcbg.diary/alarms'));
    // От Android 15 краен срок нула хвърля грешка при създаването.
    expect(work, isNot(contains('setOverrideDeadline')));

    // Убит процес: алармата пробва веднъж и отпада само щом работата свърши.
    expect(receiver, contains('if (!retry) retryLater(app, catchUp, limit + RETRY_MS)'));
    expect(
      work,
      matches(RegExp(r'cancelRetry\(this\)\s+jobFinished\(params, false\)')),
    );
    expect(
      RegExp(r'fun stop\(\) \{.*?\n    \}', dotAll: true).firstMatch(work)![0],
      isNot(contains('onDone')),
    );

    // За пропуснатите се казва само след рестарт и при друг час.
    final catchUp = {
      for (final m in RegExp(r'(\w+)"? to (true|false)').allMatches(receiver))
        m[1]!: m[2] == 'true',
    };
    expect(catchUp, {
      'ACTION_BOOT_COMPLETED': true,
      'ACTION_TIMEZONE_CHANGED': true,
      'ACTION_TIME_CHANGED': true,
      'ACTION_MY_PACKAGE_REPLACED': false,
      'ACTION_LOCALE_CHANGED': false,
      'SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED': false,
    });
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(
      manifest,
      matches(
        RegExp(
          r'android:name="\.ReminderJob"\s+android:exported="false"\s+'
          r'android:permission="android\.permission\.BIND_JOB_SERVICE"',
        ),
      ),
    );
  });
}
