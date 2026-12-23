// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/episode/episode_actions.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/support/pump_app.dart';
import '../test/support/records.dart' show at;

// Снимките в README: на английски, само с измислени данни.
//   flutter test tool/snimki_readme_test.dart && tool/readme_images.sh

void main() {
  setUpAll(loadAppFonts);

  testWidgets('pictures for the README', (tester) async {
    // Без това сенките в тест се рисуват като черни рамки.
    debugDisableShadows = false;
    final diary = await pumpDiary(tester, children: ['Alex']);
    final read = diary.container.read;
    final child = (await read(childrenProvider.future)).single.id;
    final plan = read(planItemsRepositoryProvider);
    final actions = read(episodeActionsProvider);
    final entries = read(dayEntriesRepositoryProvider);
    final intakes = read(intakesRepositoryProvider);

    await read(childrenRepositoryProvider).patch(
      child,
      const ChildrenCompanion(
        variant: Value('example variant'),
        epilepsy: Value(Answer.no),
        allergies: Value('a made-up allergy'),
        doctorPlan: Value('A made-up plan from the doctor.'),
        contactList: Value([
          EmergencyContact(name: 'Contact person', phone: '0000 000 000'),
        ]),
      ),
    );

    Future<String> product(
      String name,
      PlanRole role,
      List<ClockTime> times, {
      PlanCategory category = PlanCategory.medicine,
    }) => plan.add(
      PlanItemsCompanion(
        childId: Value(child),
        role: Value(role),
        category: Value(category),
        name: Value(name),
        amount: const Value('2'),
        unit: const Value(DoseUnit.ml),
        route: const Value(GivingRoute.mouth),
        times: Value(times),
        startedOn: Value(Day(2026, 11, 1)),
        reminder: Value(times.isNotEmpty),
      ),
    );
    final first = await product('Medicine A', PlanRole.ongoing, const [
      ClockTime(8, 0),
      ClockTime(20, 0),
    ]);
    await product('Supplement B', PlanRole.ongoing, const [
      ClockTime(8, 0),
    ], category: PlanCategory.supplement);
    await product('Rescue medicine C', PlanRole.duringEpisode, const []);
    await intakes.add(
      IntakesCompanion(
        childId: Value(child),
        planItemId: Value(first),
        day: Value(Day(2026, 12, 22)),
        plannedTime: const Value(ClockTime(8, 0)),
        status: const Value(IntakeStatus.given),
      ),
    );

    String date(Day day) => '$day';
    const episodes = {
      2: (90, EpisodeType.plegia, BodyPart.leftArm),
      5: (35, EpisodeType.dystonia, BodyPart.rightLeg),
      11: (240, EpisodeType.plegia, BodyPart.rightArm),
      12: (50, EpisodeType.plegia, BodyPart.rightArm),
      19: (20, EpisodeType.dystonia, BodyPart.leftLeg),
      27: (130, EpisodeType.mixed, BodyPart.leftArm),
      33: (45, EpisodeType.plegia, BodyPart.rightLeg),
    };
    for (var back = 1; back <= 40; back++) {
      final day = Day(2026, 12, 22).addDays(-back);
      final episode = episodes[back];
      if (episode != null) {
        final (minutes, type, part) = episode;
        final start = at(date(day), '10:00');
        final end = at(
          date(day),
          '${10 + minutes ~/ 60}:${'${minutes % 60}'.padLeft(2, '0')}',
        );
        await actions.start(child, start, end: end, type: type, parts: {part});
      }
      // Няколко дни остават без запис.
      if (back % 9 != 7) {
        await entries.save(
          child,
          day,
          DayEntriesCompanion(
            episodeStatus: Value(
              episode == null
                  ? EpisodeDayStatus.none
                  : EpisodeDayStatus.allRecorded,
            ),
            sleepHours: const Value(9),
          ),
        );
      }
    }
    await tester.pumpAndSettle();

    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(780, 1688)
      ..padding = const FakeViewPadding(top: 68, bottom: 36)
      ..viewPadding = const FakeViewPadding(top: 68, bottom: 36);
    await tester.pumpAndSettle();

    Future<void> shoot(String name) async {
      final layer = tester.binding.renderViews.single.debugLayer!;
      await tester.runAsync(() async {
        final image = await (layer as OffsetLayer).toImage(
          Offset.zero & const Size(780, 1688),
        );
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final file = File('build/readme/$name.png');
        await file.create(recursive: true);
        await file.writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    await diary.go(TodayRoutes.today);
    await shoot('today');
    await diary.go(ReportsRoutes.reports);
    await shoot('calendar');
    await diary.go(TreatmentRoutes.treatment);
    await shoot('treatment');
    await diary.push(ReportsRoutes.doctorReport);
    await shoot('report');
    await diary.go(TodayRoutes.today);
    await diary.push(EmergencyRoutes.card);
    await shoot('emergency');

    final live = await actions.start(
      child,
      at('2026-12-22', '14:08'),
      type: EpisodeType.plegia,
      parts: {BodyPart.leftArm, BodyPart.leftLeg},
    );
    await diary.go(TodayRoutes.today);
    await diary.push(EpisodeRoutes.liveOf(live));
    await shoot('episode');
    debugDisableShadows = true;
  });
}
