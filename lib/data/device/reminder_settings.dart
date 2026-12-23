// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/time.dart';
import '../providers.dart';
import '../settings_store.dart';

/// Изборът за напомнянията на това устройство. По подразбиране е като в
/// мокъпа; името на лекарството е скрито.
class ReminderSettings {
  const ReminderSettings({
    this.daily = true,
    this.dailyTime = const ClockTime(20, 30),
    this.dailyRepeat = true,
    this.doses = true,
    this.dosesRepeat = true,
    this.doseNames = false,
    this.backupWeeks = 0,
    this.backupSince,
    this.lastBackups = const {},
  });

  factory ReminderSettings.read(SettingsStore store) {
    const standard = ReminderSettings();
    bool flag(String key, bool fallback) => store.get<bool>(key) ?? fallback;
    ClockTime? time;
    try {
      time = switch (store.get<String>(dailyTimeKey)) {
        final text? => ClockTime.parse(text),
        null => null,
      };
    } on FormatException {
      time = null;
    }
    return ReminderSettings(
      daily: flag(dailyKey, standard.daily),
      dailyTime: time ?? standard.dailyTime,
      dailyRepeat: flag(dailyRepeatKey, standard.dailyRepeat),
      doses: flag(dosesKey, standard.doses),
      dosesRepeat: flag(dosesRepeatKey, standard.dosesRepeat),
      doseNames: flag(doseNamesKey, standard.doseNames),
      backupWeeks: switch (store.get<int>(backupWeeksKey)) {
        final weeks? when backupChoices.contains(weeks) => weeks,
        _ => 0,
      },
      backupSince: switch (store.get<int>(backupSinceKey)) {
        final at? => DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
        null => null,
      },
      lastBackups: {
        for (final MapEntry(:key, :value)
            in (store.get<Map<Object?, Object?>>(lastBackupKey) ?? const {})
                .entries)
          if (value is int)
            '$key': DateTime.fromMillisecondsSinceEpoch(value, isUtc: true),
      },
    );
  }

  static const dailyKey = 'reminders.daily';
  static const dailyTimeKey = 'reminders.dailyTime';
  static const dailyRepeatKey = 'reminders.dailyRepeat';
  static const dosesKey = 'reminders.doses';
  static const dosesRepeatKey = 'reminders.dosesRepeat';
  static const doseNamesKey = 'reminders.doseNames';
  static const backupWeeksKey = 'reminders.backupWeeks';
  static const backupSinceKey = 'reminders.backupSince';

  /// Пише го екранът за архива (`LastBackup`); тук само се чете.
  static const lastBackupKey = 'backup.lastByChild';
  static const backupChoices = [1, 2, 4, 8];

  /// Въпросът за разрешението се задава сам само веднъж.
  static const askedKey = 'reminders.asked';

  /// Човекът е видял обяснението с бутона: телефонът вече не пита сам. Отделно
  /// е от [askedKey], за да може първият бутон да отвори въпроса, а не
  /// настройките на телефона.
  static const explainedKey = 'reminders.explained';

  final bool daily;
  final ClockTime dailyTime;
  final bool dailyRepeat;
  final bool doses;
  final bool dosesRepeat;
  final bool doseNames;

  /// На колко седмици да се напомня за архив; 0 е изключено.
  final int backupWeeks;

  /// Кога е включено напомнянето: оттук се брои за дете без архив.
  final DateTime? backupSince;

  /// За всяко дете: кога е последният му архив.
  final Map<String, DateTime> lastBackups;
}

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsNotifier, ReminderSettings>(
      ReminderSettingsNotifier.new,
    );

class ReminderSettingsNotifier extends Notifier<ReminderSettings> {
  @override
  ReminderSettings build() =>
      ReminderSettings.read(ref.watch(settingsStoreProvider));

  Future<void> setDailyTime(ClockTime time) =>
      set(ReminderSettings.dailyTimeKey, '$time');

  /// 0 изключва напомнянето за архив.
  Future<void> setBackupWeeks(int weeks) async {
    if (state.backupWeeks == 0 && weeks > 0) {
      await set(
        ReminderSettings.backupSinceKey,
        ref.read(clockProvider)().millisecondsSinceEpoch,
      );
    }
    await set(ReminderSettings.backupWeeksKey, weeks);
  }

  Future<void> set(String key, Object value) {
    final store = ref.read(settingsStoreProvider);
    final done = store.set(key, value);
    state = ReminderSettings.read(store);
    return done;
  }
}
