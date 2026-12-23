// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/backup/diary_rows.dart';
import '../../data/backup/patient_archive.dart';
import '../../data/backup/patient_doubts.dart';
import '../../data/backup/sync_state.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../reports/data/diary_index.dart';

/// Пациент по идентификатор; `null`, ако вече го няма.
final patientProvider = Provider.autoDispose.family<AsyncValue<Child?>, String>(
  (ref, id) => ref
      .watch(patientsProvider)
      .whenData((all) => all.where((child) => child.id == id).firstOrNull),
);

/// Дали същото дете е и сред собствените на този телефон.
final isAlsoOwnProvider = Provider.autoDispose.family<bool, String>(
  (ref, id) =>
      ref
          .watch(childrenProvider)
          .value
          ?.any((child) => patientRecordId(child.id) == id) ??
      false,
);

/// „Сега“ за пациент е когато е направен архивът, а не днес: иначе пристъп,
/// отворен тогава, би траял седмици, а дните след архива биха изглеждали
/// непопълнени. За собствено дете е `null`.
final patientContextProvider = Provider.autoDispose
    .family<RuleContext?, String>((ref, id) {
      final patient = ref.watch(patientProvider(id)).value;
      final day = patient?.archiveDate;
      if (day == null) return null;
      final zone = ref.watch(dayZoneProvider);
      final dayStart = zone.startOf(day);
      final dayEnd = zone
          .startOf(day.addDays(1))
          .subtract(const Duration(seconds: 1));
      // Точният час на архива; без него остава началото на деня му.
      final exportedAt = SyncState.read(ref.watch(settingsStoreProvider))
          .exportedAt[id];
      var now = exportedAt == null
          ? dayStart
          : DateTime.fromMillisecondsSinceEpoch(exportedAt, isUtc: true);
      // Часовата зона на телефона може да е сменена след внасянето.
      if (now.isBefore(dayStart)) now = dayStart;
      return RuleContext(zone: zone, now: now.isAfter(dayEnd) ? dayEnd : now);
    });

/// Какво двамата родители са въвели отделно; за знака на страницата.
final patientDoubtsProvider = FutureProvider.autoDispose
    .family<PatientDoubts, String>((ref, id) async {
      final now = ref.watch(patientContextProvider(id))?.now;
      if (now == null) return (episodes: 0, answers: 0);
      final rows = await readRows(ref.watch(databaseProvider), childIds: {id});
      return doubtsIn(rows, now);
    });

/// Последните 30 дни до архива.
typedef PatientSummary = ({int filled, int days, int episodes});

const summaryDays = 30;

final patientSummaryProvider = Provider.autoDispose
    .family<AsyncValue<PatientSummary>, String>(
      (ref, id) => ref.watch(diaryIndexProvider(id)).whenData((index) {
        final days = daysBetween(
          index.today.addDays(1 - summaryDays),
          index.today,
        );
        return (
          filled: index.counts(days).withData,
          days: summaryDays,
          episodes: index.startedIn(days).length,
        );
      }),
    );
