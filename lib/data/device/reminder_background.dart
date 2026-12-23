// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/time.dart';
import '../../l10n/app_localizations.dart';
import '../db/database_key.dart';
import '../db/open_database.dart';
import '../repositories/record_repository.dart';
import '../settings.dart';
import '../settings_store.dart';
import 'crash_log.dart';
import 'notification_gateway.dart';
import 'reminder_plan.dart';
import 'reminder_queue.dart';
import 'reminder_service.dart';
import 'reminder_settings.dart';

// Работата, която телефонът иска без отворено приложение: бутон в известие,
// рестарт, обновяване, смяна на часовата зона.

const reminderFolder = 'reminders';
const _portName = 'org.ahcbg.diary/reminders';

const _everything = Duration(days: 400);

/// Молба към отвореното приложение да свърши работата със своята база.
class ReminderHandover {
  const ReminderHandover(
    this.reply,
    this.renew,
    this.catchUp, [
    this.phoneLanguage,
  ]);

  final SendPort reply;
  final Duration renew;
  final bool catchUp;

  /// Езикът на телефона сега: екран, който не се вижда, може още да не е
  /// научил за смяната.
  final AppLanguage? phoneLanguage;

  void done() => reply.send(true);
}

/// Приема молбите, докато приложението е отворено.
class ReminderPort {
  ReminderPort(void Function(ReminderHandover) onRequest) {
    _port.listen((message) {
      if (message case [
        final SendPort reply,
        final int renew,
        final bool catchUp,
        final String? language,
      ]) {
        onRequest(
          ReminderHandover(
            reply,
            Duration(seconds: renew),
            catchUp,
            AppLanguage.ofCode(language),
          ),
        );
      }
    });
    // Може да е останало име от предишно отваряне.
    IsolateNameServer.removePortNameMapping(_portName);
    IsolateNameServer.registerPortWithName(_port.sendPort, _portName);
  }

  final _port = ReceivePort();

  void close() {
    if (IsolateNameServer.lookupPortByName(_portName) == _port.sendPort) {
      IsolateNameServer.removePortNameMapping(_portName);
    }
    _port.close();
  }
}

/// `true`, ако отвореното приложение е поело работата.
Future<bool> handOver({
  Duration renew = Duration.zero,
  bool catchUp = false,
  Duration patience = const Duration(seconds: 3),
}) async {
  final port = IsolateNameServer.lookupPortByName(_portName);
  if (port == null) return false;
  final reply = ReceivePort();
  port.send([
    reply.sendPort,
    renew.inSeconds,
    catchUp,
    // Без списък с езици телефонът не е казал нищо.
    phoneLocales().isEmpty ? null : AppLanguage.ofPhone().code,
  ]);
  try {
    await reply.first.timeout(patience);
    return true;
  } on TimeoutException {
    return false;
  } finally {
    reply.close();
  }
}

/// Какво ползва работата на заден план. В тестове се подменя.
class ReminderSurroundings {
  const ReminderSurroundings({
    required this.prepare,
    required this.directory,
    required this.keys,
    required this.gateway,
    required this.clock,
    this.zone = const DeviceZone(),
  });

  /// Подготвя отделния изолат.
  final void Function() prepare;
  final Future<Directory> Function() directory;
  final DatabaseKeyStore keys;
  final NotificationGateway gateway;
  final DateTime Function() clock;
  final DayZone zone;

  static ReminderSurroundings phone() => ReminderSurroundings(
    prepare: () {
      WidgetsFlutterBinding.ensureInitialized();
      silenceErrors();
      DartPluginRegistrant.ensureInitialized();
    },
    directory: () async => Directory(
      p.join((await getApplicationSupportDirectory()).path, 'diary'),
    ),
    keys: const SecureDatabaseKeyStore(),
    gateway: LocalNotifications(onReminderButton),
    clock: DateTime.now,
  );
}

@visibleForTesting
ReminderSurroundings Function() reminderSurroundings =
    ReminderSurroundings.phone;

/// Бутон в известие, без отворен екран.
@pragma('vm:entry-point')
Future<void> onReminderButton(NotificationResponse response) async {
  final slot = ReminderPayload.tryParse(response.payload)?.slot;
  final type = switch (response.actionId) {
    ReminderButtons.given => ReminderActionType.given,
    ReminderButtons.snooze => ReminderActionType.snooze,
    _ => null,
  };
  if (slot == null || type == null) return;
  final around = reminderSurroundings()..prepare();
  final directory = await around.directory();
  final settings = SettingsNotifier.readSaved(
    await SettingsStore.load(directory),
  );
  await ReminderService.enqueue(
    ReminderQueue(Directory(p.join(directory.path, reminderFolder))),
    around.gateway,
    ReminderAction(type, slot, around.clock().toUtc()),
    lookupAppLocalizations(
      Locale((settings?.language ?? AppLanguage.ofPhone()).code),
    ),
    around.zone,
  );
  if (await handOver()) return;
  await _withService(around, (service) => service.sync());
}

/// Вика се от ReminderReceiver.kt след рестарт, обновяване и смяна на часа
/// или зоната: алармите ги няма или вече не са в местния час. При смяна на
/// езика текстовете са на стария.
///
/// С „catchUp“ в [arguments] се казва и за пропуснатите: само когато телефонът
/// наистина не е могъл да напомни или часът е друг.
@pragma('vm:entry-point')
Future<void> replanReminders([List<String> arguments = const []]) async {
  final catchUp = arguments.contains('catchUp');
  final around = reminderSurroundings()..prepare();
  const channel = MethodChannel('org.ahcbg.diary/reminders');
  try {
    if (!await handOver(renew: _everything, catchUp: catchUp)) {
      await _withService(
        around,
        (service) => service.sync(renew: _everything, catchUp: catchUp),
      );
    }
  } finally {
    await channel.invokeMethod<void>('done');
  }
}

Future<void> _withService(
  ReminderSurroundings around,
  Future<void> Function(ReminderService) work,
) async {
  final directory = await around.directory();
  // Празен дневник: базата се създава само от приложението.
  if (!File(p.join(directory.path, databaseFileName)).existsSync()) return;
  final store = await SettingsStore.load(directory);
  final settings = SettingsNotifier.readSaved(store);
  if (settings == null) return;
  final database = await openAppDatabase(
    directory: directory,
    keyStore: around.keys,
    // Тук никога не се създава нов дневник, дори файлът да изчезне сега.
    expectExisting: true,
  );
  try {
    await work(
      ReminderService(
        database: database,
        stamp: RecordStamp(
          deviceId: settings.deviceId,
          author: settings.author,
          earlierAuthors: settings.earlierAuthors,
          clock: around.clock,
        ),
        zone: around.zone,
        settings: () => ReminderSettings.read(store),
        // Чете се наново: езикът на телефона може да дойде след началото.
        texts: () => lookupAppLocalizations(
          Locale((SettingsNotifier.readSaved(store) ?? settings).language.code),
        ),
        gateway: around.gateway,
        queue: ReminderQueue(Directory(p.join(directory.path, reminderFolder))),
      ),
    );
  } finally {
    await database.close();
  }
}
