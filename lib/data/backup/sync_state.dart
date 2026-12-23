// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../settings_store.dart';

/// Какво знае този телефон за другите: до кой час записите на всяко
/// устройство вече са внесени тук и под кои други `id` се среща детето.
///
/// Пази се в настройките, а не в базата: само случайни `id` и часове.
class SyncState {
  const SyncState({
    this.seen = const {},
    this.sameAs = const {},
    this.exportedAt = const {},
  });

  factory SyncState.fromJson(Object? json) {
    if (json is! Map) return const SyncState();
    final seen = json['seen'];
    final sameAs = json['sameAs'];
    final exportedAt = json['exportedAt'];
    return SyncState(
      seen: {
        if (seen is Map)
          for (final MapEntry(:key, :value) in seen.entries)
            if (value is Map)
              '$key': {
                for (final e in value.entries)
                  if (e.value is int) '${e.key}': e.value as int,
              },
      },
      sameAs: {
        if (sameAs is Map)
          for (final MapEntry(:key, :value) in sameAs.entries)
            if (value is List) '$key': {for (final id in value) '$id'},
      },
      exportedAt: {
        if (exportedAt is Map)
          for (final MapEntry(:key, :value) in exportedAt.entries)
            if (value is int) '$key': value,
      },
    );
  }

  static const _key = 'backup.sync';

  static SyncState read(SettingsStore store) =>
      SyncState.fromJson(store.get<Map<Object?, Object?>>(_key));

  /// За дете: устройство и до кой `updatedAt` записите му са внесени.
  final Map<String, Map<String, int>> seen;

  /// За дете тук: другите `id`, за които родителят е казал, че е същото.
  final Map<String, Set<String>> sameAs;

  /// За пациент: точният час, в който е направен най-новият му архив. Остава
  /// само на този телефон.
  final Map<String, int> exportedAt;

  Future<void> write(SettingsStore store) => store.set(_key, toJson());

  Map<String, Object?> toJson() => {
    'seen': seen,
    'sameAs': {
      for (final MapEntry(:key, :value) in sameAs.entries)
        key: value.toList()..sort(),
    },
    if (exportedAt.isNotEmpty) 'exportedAt': exportedAt,
  };

  /// Без [childId]: след окончателно изтриване.
  SyncState without(String childId) => SyncState(
    seen: {...seen}..remove(childId),
    sameAs: {...sameAs}..remove(childId),
    exportedAt: {...exportedAt}..remove(childId),
  );

  /// Запомня архива на пациента; по-старият не връща часа назад.
  SyncState archived(String childId, int at) => SyncState(
    seen: seen,
    sameAs: sameAs,
    exportedAt: {
      ...exportedAt,
      if ((exportedAt[childId] ?? -1) < at) childId: at,
    },
  );

  /// Добавя знанието за [childId]; по-късният час печели.
  SyncState plus(
    String childId, {
    Map<String, int> seen = const {},
    Set<String> sameAs = const {},
  }) {
    final times = {...?this.seen[childId]};
    for (final MapEntry(:key, :value) in seen.entries) {
      final known = times[key];
      if (known == null || known < value) times[key] = value;
    }
    final names = {...?this.sameAs[childId], ...sameAs}..remove(childId);
    return SyncState(
      seen: {...this.seen, if (times.isNotEmpty) childId: times},
      sameAs: {...this.sameAs, if (names.isNotEmpty) childId: names},
      exportedAt: exportedAt,
    );
  }
}
