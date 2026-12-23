// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/quick_record_device.dart';
import 'package:ahc_diary/data/device/quick_record_queue.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_actions.dart';
import 'package:ahc_diary/features/quick_record/quick_record_controller.dart';
import 'package:ahc_diary/features/quick_record/quick_record_transfer.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../support/pump_app.dart';
import '../../support/sofia_zone.dart';

/// Номер като от телефона: UUIDv7 с часа в началото.
String actionId(DateTime at, [int tail = 1]) {
  final time = at.millisecondsSinceEpoch.toRadixString(16).padLeft(12, '0');
  return '${time.substring(0, 8)}-${time.substring(8)}-7000-8000-'
      '${tail.toString().padLeft(12, '0')}';
}

/// Телефонът в тест: истинска папка, без код на платформата.
class FakeQuickRecordDevice implements QuickRecordDevice {
  FakeQuickRecordDevice(this.folder);

  final Directory folder;
  String? target;
  int refreshes = 0;

  /// Часовникът от включването в момента.
  QuickUptime? now;
  int widgets = 0;
  int tiles = 0;
  void Function()? listener;

  @override
  Future<Directory?> directory() async => folder;
  @override
  Future<QuickRecordSupport> support() async =>
      (addWidget: true, addTile: true);
  @override
  Future<void> refresh() async => refreshes++;
  @override
  Future<String?> takeTarget() async {
    final value = target;
    target = null;
    return value;
  }

  @override
  Future<QuickUptime?> uptime() async => now;

  @override
  Future<void> addWidget() async => widgets++;
  @override
  Future<void> addTile() async => tiles++;
  @override
  void onAction(void Function()? value) => listener = value;

  File file(String name) => File(p.join(folder.path, name));

  /// Докосване, както го записва кодът на телефона.
  String tap(
    String childId,
    DateTime at, {
    int offset = 120,
    int tail = 1,
    QuickUptime? uptime,
  }) {
    final id = actionId(at, tail);
    file('$id.start').writeAsStringSync(
      jsonEncode({
        'version': 1,
        'id': id,
        'child': childId,
        'at': at.millisecondsSinceEpoch,
        'offset': offset,
        if (uptime != null) ...{'up': uptime.up, 'boot': uptime.boot},
      }),
    );
    return id;
  }

  QuickRecordQueue get queue => QuickRecordQueue(folder);

  void cancel(String id) => file('$id.cancel').writeAsStringSync('{}');

  Set<String> get files =>
      {for (final file in folder.listSync()) p.basename(file.path)}
        ..remove(QuickRecordQueue.stateFile);

  Map<String, Object?> get state =>
      jsonDecode(file(QuickRecordQueue.stateFile).readAsStringSync())
          as Map<String, Object?>;
}

FakeQuickRecordDevice fakeDevice() {
  final folder = Directory.systemTemp.createTempSync('quick_record_');
  addTearDown(() => folder.deleteSync(recursive: true));
  return FakeQuickRecordDevice(folder);
}

/// Едно пускане на приложението. Базата, папката и настройките остават за
/// следващото, както при рестарт.
class QuickRun {
  QuickRun(this.device, this.database, this.settings, {DateTime? now}) {
    container = ProviderContainer(
      overrides: [
        settingsStoreProvider.overrideWithValue(settings),
        databaseOpeningProvider.overrideWith((ref) => database),
        databaseProvider.overrideWithValue(database),
        clockProvider.overrideWithValue(() => now ?? testNow),
        dayZoneProvider.overrideWithValue(const SofiaZone()),
        quickRecordDeviceProvider.overrideWithValue(device),
      ],
    );
    addTearDown(container.dispose);
  }

  final FakeQuickRecordDevice device;
  final AppDatabase database;
  final SettingsStore settings;
  late final ProviderContainer container;

  QuickRecordController get controller =>
      container.read(quickRecordProvider.notifier);
  QuickRecordStatus get status => container.read(quickRecordProvider);
  List<QuickQuestion> get waiting => status.waiting;
  Iterable<QuickQuestionKind> get kinds => waiting.map((q) => q.kind);

  Future<String> addChild(String name) => container
      .read(childrenRepositoryProvider)
      .add(
        ChildrenCompanion(
          name: Value(name),
          birthDate: Value(Day(2019, 5, 4)),
          avatarColor: const Value(1),
        ),
      );

  Future<List<Episode>> episodes(String childId) =>
      container.read(episodesRepositoryProvider).forChild(childId);
}

/// По един въпрос от всеки вид; пристъпите са на различни деца.
Future<void> askEverything(
  TestDiary diary,
  FakeQuickRecordDevice device,
) async {
  final tapped = testNow.subtract(const Duration(minutes: 2));
  final [first, second] = await diary.container.read(childrenProvider.future);
  final actions = diary.container.read(episodeActionsProvider);
  Moment before(int minutes) =>
      Moment(testNow.subtract(Duration(minutes: minutes)), 120);
  await actions.start(first.id, before(240));
  await actions.start(second.id, before(60), end: before(1));
  device
    ..tap('няма-такова-дете', tapped)
    ..tap(first.id, tapped, tail: 2)
    ..tap(second.id, tapped, tail: 3)
    ..tap(first.id, testNow.add(const Duration(days: 1)), tail: 4)
    ..cancel(device.tap(first.id, tapped, tail: 5))
    ..tap('', tapped, tail: 7)
    ..file('${actionId(tapped, 6)}.start').writeAsStringSync('{')
    ..file('x.start').writeAsStringSync('{');
  device.listener!();
  await diary.tester.pumpAndSettle();
}
