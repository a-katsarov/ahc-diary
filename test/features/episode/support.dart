// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/episode/episode_actions.dart';
import 'package:ahc_diary/features/episode/tap_guard.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;

/// Часовник, който върви само когато тестът каже.
class TestClock {
  DateTime now = testNow;

  DateTime call() => now;

  void forward(Duration by) => now = now.add(by);
}

/// Кратък достъп до записаното, за сравнение с екрана.
extension Saved on TestDiary {
  String get childId => container.read(activeChildProvider).value!.id;

  EpisodeActions get actions => container.read(episodeActionsProvider);

  Future<List<Episode>> episodes() =>
      container.read(episodesRepositoryProvider).forChild(childId);

  Future<Episode> onlyEpisode() async => (await episodes()).single;

  Future<List<EpisodeEvent>> events() =>
      container.read(episodesRepositoryProvider).events.forChild(childId);

  Future<List<AidGiven>> aid() =>
      container.read(episodesRepositoryProvider).aid.forChild(childId);

  Future<Set<BodyPart>> parts() async => {
    for (final row
        in await container
            .read(episodesRepositoryProvider)
            .parts
            .forChild(childId))
      row.part,
  };

  // Не с `watch().first`: drift затваря потока с таймер, който в теста
  // не тръгва, и чакането не свършва.
  Future<DayEntry?> entry([String day = '2026-12-22']) async => entryFor(
    await container.read(dayEntriesRepositoryProvider).forChild(childId),
    Day.parse(day),
  );

  Future<DayState?> state(StateKind kind, [String day = '2026-12-22']) async =>
      stateFor(
        await container.read(dayStatesRepositoryProvider).forChild(childId),
        Day.parse(day),
        kind,
      );

  Future<String> addEpisode(
    (String, String) start,
    (String, String)? end, {
    EpisodeType type = EpisodeType.plegia,
    Set<BodyPart> parts = const {},
  }) => actions.start(
    childId,
    at(start.$1, start.$2),
    end: end == null ? null : at(end.$1, end.$2),
    type: type,
    parts: parts,
  );

  Future<String> addPlanItem({
    String name = 'Примерен продукт',
    PlanRole role = PlanRole.duringEpisode,
    PlanCategory category = PlanCategory.medicine,
    String? amount = '3',
    DoseUnit? unit = DoseUnit.ml,
    String? flow,
    String? minutes,
    List<ClockTime> times = const [],
  }) => container
      .read(planItemsRepositoryProvider)
      .add(
        PlanItemsCompanion(
          childId: Value(childId),
          role: Value(role),
          category: Value(category),
          name: Value(name),
          amount: Value(amount),
          unit: Value(unit),
          flow: Value(flow),
          minutes: Value(minutes),
          times: Value(times),
          reminder: const Value(false),
        ),
      );

  /// Докосва и чака записа. Показва и това, което е извън екрана.
  Future<void> tap(Finder finder) async {
    // Новопоявеното кратко не приема докосвания (`TapGuard`).
    await tester.pump(tapGuardTime);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Базата отказва записи в [table], както при пълна памет.
  Future<void> refuse(String table) async {
    for (final change in ['INSERT', 'UPDATE']) {
      await database.customStatement(
        'CREATE TRIGGER refuse_${table}_$change BEFORE $change ON $table '
        "BEGIN SELECT RAISE(ABORT, 'refused'); END",
      );
    }
  }

  Future<void> tapText(String text) => tap(find.text(text).first);
}
