// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/enums.dart';
import '../domain/models.dart';
import '../domain/rules/rules.dart';
import '../domain/time.dart';
import 'db/database.dart';
import 'db/database_key.dart';
import 'db/open_database.dart';
import 'device/crash_log.dart';
import 'repositories/children_repository.dart';
import 'repositories/days_repository.dart';
import 'repositories/episodes_repository.dart';
import 'repositories/local_values.dart';
import 'repositories/observations_repository.dart';
import 'repositories/plan_repository.dart';
import 'repositories/record_repository.dart';
import 'settings.dart';
import 'video/video_store.dart' show hasStoredVideos;

export 'settings.dart';

// ---------------------------------------------------------------- отваряне

/// Папката с базата и настройките. Задава се в `main`.
final dataDirectoryProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('dataDirectoryProvider is set in main()'),
);

final databaseKeyStoreProvider = Provider<DatabaseKeyStore>(
  (ref) => const SecureDatabaseKeyStore(),
);

/// Отваря базата. При грешка екранът показва причината; без повторни опити
/// на заден план, защото решава родителят.
final databaseOpeningProvider = FutureProvider<AppDatabase>((ref) async {
  final crashLog = ref.read(crashLogProvider);
  final AppDatabase database;
  try {
    database = await openAppDatabase(
      directory: ref.watch(dataDirectoryProvider),
      keyStore: ref.watch(databaseKeyStoreProvider),
      // Избрано дете е белег и от настройки, писани преди `hasDiary`. И видеата
      // са следа от дневник, освен ако родителят вече е избрал нов.
      expectExisting: switch (ref.read(settingsProvider)) {
        final settings =>
          settings.hasDiary ||
              settings.activeChildId != null ||
              !settings.keepsUnlinkedVideos &&
                  hasStoredVideos(ref.read(dataDirectoryProvider)),
      },
    );
  } on DatabaseOpenException catch (error) {
    crashLog.recordDatabaseProblem(error.problem.name, error.cause);
    rethrow;
  }
  ref.onDispose(database.close);
  try {
    final child = await (database.select(database.children)..limit(1)).get();
    await ref.read(settingsProvider.notifier).setHasDiary(child.isNotEmpty);
  } on Object {
    // Белегът е предпазна мярка; дневникът се отваря и без него.
  }
  return database;
}, retry: (_, _) => null);

/// Отворената база. Чете се само след като [databaseOpeningProvider] е готов.
final databaseProvider = Provider<AppDatabase>(
  (ref) => ref.watch(databaseOpeningProvider).requireValue,
);

// ------------------------------------------------------------------- време

/// Часовникът. В тестове се подменя.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final dayZoneProvider = Provider<DayZone>((ref) => const DeviceZone());

/// Днешният ден. Сменя се сам в полунощ.
final todayProvider = Provider.autoDispose<Day>((ref) {
  final zone = ref.watch(dayZoneProvider);
  final now = ref.watch(clockProvider)();
  final today = zone.dayOf(now);
  final untilMidnight = zone.startOf(today.addDays(1)).difference(now.toUtc());
  final timer = Timer(
    untilMidnight + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  ref.onDispose(timer.cancel);
  return today;
});

/// За правилата в `domain/rules`. Взима се наново при всяко смятане.
RuleContext ruleContextNow(Ref ref) => RuleContext(
  zone: ref.read(dayZoneProvider),
  now: ref.read(clockProvider)(),
);

/// Контекстът към последната минута; за отворен пристъп числата растат.
final ruleContextProvider = Provider.autoDispose<RuleContext>((ref) {
  ref.watch(clockProvider);
  ref.watch(dayZoneProvider);
  final timer = Timer(const Duration(minutes: 1), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ruleContextNow(ref);
});

// -------------------------------------------------------------- хранилища

final recordStampProvider = Provider<RecordStamp>((ref) {
  final (deviceId, author) = ref.watch(
    settingsProvider.select((s) => (s.deviceId, s.author)),
  );
  // Сменят се само заедно с името.
  final earlier = ref.read(settingsProvider).earlierAuthors;
  return RecordStamp(
    deviceId: deviceId,
    author: author,
    earlierAuthors: earlier,
    clock: ref.watch(clockProvider),
  );
});

/// Сменя името на този, който въвежда. Старото се помни само ако с него вече е
/// подписвано: поправена веднага грешка иначе би присвоила чужди записи.
final changeAuthorProvider = Provider(
  (ref) => (String? name) async {
    final old = ref.read(settingsProvider).author;
    final signed =
        old != null &&
        await ref.read(childrenRepositoryProvider).hasSignedAs(old);
    await ref
        .read(settingsProvider.notifier)
        .setAuthor(name, rememberOld: signed);
  },
);

T _repository<T>(Ref ref, T Function(AppDatabase, RecordStamp) create) =>
    create(ref.watch(databaseProvider), ref.watch(recordStampProvider));

final childrenRepositoryProvider = Provider(
  (ref) => _repository(ref, ChildrenRepository.new),
);

/// Съдържа и `events`, `parts` и `aid`.
final episodesRepositoryProvider = Provider(
  (ref) => _repository(ref, EpisodesRepository.new),
);
final dayEntriesRepositoryProvider = Provider(
  (ref) => _repository(ref, DayEntriesRepository.new),
);
final dayStatesRepositoryProvider = Provider(
  (ref) => _repository(ref, DayStatesRepository.new),
);
final exposuresRepositoryProvider = Provider(
  (ref) => _repository(ref, ExposuresRepository.new),
);
final planItemsRepositoryProvider = Provider(
  (ref) => _repository(ref, PlanItemsRepository.new),
);
final planChangesRepositoryProvider = Provider(
  (ref) => _repository(ref, PlanChangesRepository.new),
);
final intakesRepositoryProvider = Provider(
  (ref) => _repository(ref, IntakesRepository.new),
);

/// Дребни стойности само за този телефон, които не са за файла с настройките.
final localValuesProvider = Provider(
  (ref) => LocalValuesStore(ref.watch(databaseProvider)),
);
final observationsRepositoryProvider = Provider(
  (ref) => _repository(ref, ObservationsRepository.new),
);
final attachmentsRepositoryProvider = Provider(
  (ref) => _repository(ref, AttachmentsRepository.new),
);

// ------------------------------------------------------------------- деца

/// Само собствените деца.
final childrenProvider = StreamProvider<List<Child>>(
  (ref) => ref.watch(childrenRepositoryProvider).watchOwn(),
);

/// Пациентите от внесени архиви, само за четене. Не влизат в избора на дете.
final patientsProvider = StreamProvider<List<Child>>(
  (ref) => ref.watch(childrenRepositoryProvider).watchPatients(),
);

/// Избраното дете; ако изборът вече го няма, първото. `null` без деца.
final activeChildProvider = Provider<AsyncValue<Child?>>((ref) {
  final selected = ref.watch(settingsProvider.select((s) => s.activeChildId));
  return ref
      .watch(childrenProvider)
      .whenData(
        (children) =>
            children.where((child) => child.id == selected).firstOrNull ??
            children.firstOrNull,
      );
});

// ------------------------------------------- записи на едно дете (childId)

final episodesProvider = StreamProvider.autoDispose
    .family<List<Episode>, String>(
      (ref, childId) =>
          ref.watch(episodesRepositoryProvider).watchForChild(childId),
    );
final openEpisodesProvider = StreamProvider.autoDispose
    .family<List<Episode>, String>(
      (ref, childId) =>
          ref.watch(episodesRepositoryProvider).watchOpen(childId),
    );
final episodePartsProvider = StreamProvider.autoDispose
    .family<Map<String, Set<BodyPart>>, String>(
      (ref, childId) => ref
          .watch(episodesRepositoryProvider)
          .parts
          .watchForChild(childId)
          .map((rows) {
            final parts = <String, Set<BodyPart>>{};
            for (final row in rows) {
              parts.putIfAbsent(row.episodeId, () => {}).add(row.part);
            }
            return parts;
          }),
    );
final episodeEventsProvider = StreamProvider.autoDispose
    .family<List<EpisodeEvent>, String>(
      (ref, childId) =>
          ref.watch(episodesRepositoryProvider).events.watchForChild(childId),
    );
final aidGivenProvider = StreamProvider.autoDispose
    .family<List<AidGiven>, String>(
      (ref, childId) =>
          ref.watch(episodesRepositoryProvider).aid.watchForChild(childId),
    );
final dayEntriesProvider = StreamProvider.autoDispose
    .family<List<DayEntry>, String>(
      (ref, childId) =>
          ref.watch(dayEntriesRepositoryProvider).watchForChild(childId),
    );
final dayStatesProvider = StreamProvider.autoDispose
    .family<List<DayState>, String>(
      (ref, childId) =>
          ref.watch(dayStatesRepositoryProvider).watchForChild(childId),
    );
final exposuresProvider = StreamProvider.autoDispose
    .family<List<Exposure>, String>(
      (ref, childId) =>
          ref.watch(exposuresRepositoryProvider).watchForChild(childId),
    );
final planItemsProvider = StreamProvider.autoDispose
    .family<List<PlanItem>, String>(
      (ref, childId) =>
          ref.watch(planItemsRepositoryProvider).watchForChild(childId),
    );
final planChangesProvider = StreamProvider.autoDispose
    .family<List<PlanChange>, String>(
      (ref, childId) =>
          ref.watch(planChangesRepositoryProvider).watchForChild(childId),
    );
final intakesProvider = StreamProvider.autoDispose.family<List<Intake>, String>(
  (ref, childId) => ref.watch(intakesRepositoryProvider).watchForChild(childId),
);

final observationsProvider = StreamProvider.autoDispose
    .family<List<Observation>, String>(
      (ref, childId) =>
          ref.watch(observationsRepositoryProvider).watchForChild(childId),
    );
final attachmentsProvider = StreamProvider.autoDispose
    .family<List<Attachment>, String>(
      (ref, childId) =>
          ref.watch(attachmentsRepositoryProvider).watchForChild(childId),
    );

/// Всичко, което влиза в правилата, наведнъж.
final diaryRecordsProvider = Provider.autoDispose
    .family<AsyncValue<DiaryRecords>, String>((ref, childId) {
      final episodes = ref.watch(episodesProvider(childId));
      final aid = ref.watch(aidGivenProvider(childId));
      final entries = ref.watch(dayEntriesProvider(childId));
      final states = ref.watch(dayStatesProvider(childId));
      final exposures = ref.watch(exposuresProvider(childId));
      final intakes = ref.watch(intakesProvider(childId));
      for (final part in [episodes, aid, entries, states, exposures, intakes]) {
        if (part.hasError && !part.hasValue) {
          return AsyncError(part.error!, part.stackTrace!);
        }
        if (!part.hasValue) return const AsyncLoading();
      }
      return AsyncData((
        episodes: episodes.requireValue,
        aid: aid.requireValue,
        entries: entries.requireValue,
        states: states.requireValue,
        exposures: exposures.requireValue,
        intakes: intakes.requireValue,
      ));
    });
