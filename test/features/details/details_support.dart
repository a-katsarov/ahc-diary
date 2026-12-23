// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/router.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/photo_camera.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

final today = Day(2026, 12, 22);

extension DetailsDiary on TestDiary {
  AppLocalizations get l10n => lookupAppLocalizations(
    Locale(container.read(settingsProvider).language.code),
  );

  Future<List<Child>> get children => container.read(childrenProvider.future);

  Future<String> childId([int index = 0]) async => (await children)[index].id;

  Future<void> turnOn(Iterable<Detail> details, [int index = 0]) async {
    await container
        .read(childrenRepositoryProvider)
        .patch(
          await childId(index),
          ChildrenCompanion(
            enabledDetails: Value([for (final d in details) d.name]),
          ),
        );
    await tester.pumpAndSettle();
  }

  Future<List<Observation>> observations([int index = 0]) async => container
      .read(observationsRepositoryProvider)
      .forChild(await childId(index));

  Future<String> observe(
    ObservationKind kind, {
    int index = 0,
    Day? day,
    ClockTime? time,
    double? value,
    String? text,
    StateGrade? grade,
    Day? until,
    String? planItemId,
  }) async => container
      .read(observationsRepositoryProvider)
      .add(
        ObservationsCompanion(
          childId: Value(await childId(index)),
          kind: Value(kind),
          day: Value(day ?? today),
          time: Value(time),
          numericValue: Value(value),
          description: Value(text),
          grade: Value(grade),
          endedOn: Value(until),
          planItemId: Value(planItemId),
        ),
      );

  Future<String> product(String name, {int index = 0}) async => container
      .read(planItemsRepositoryProvider)
      .add(
        PlanItemsCompanion(
          childId: Value(await childId(index)),
          role: const Value(PlanRole.ongoing),
          category: const Value(PlanCategory.medicine),
          name: Value(name),
          times: const Value([]),
          reminder: const Value(false),
        ),
      );

  /// Пациент с един запис, както след внасяне.
  Future<({String child, String observation})> patient() async {
    const id = 'patient-1';
    final stamp = DateTime.utc(2026, 12, 20);
    await container
        .read(childrenRepositoryProvider)
        .writeAsIs(
          ChildrenCompanion.insert(
            id: id,
            createdAt: stamp,
            updatedAt: stamp,
            revision: 1,
            deviceId: 'other',
            name: 'Пациент',
            birthDate: Day(2020, 1, 1),
            avatarColor: 0,
            origin: const Value(ChildOrigin.patient),
            archiveDate: Value(Day(2026, 12, 20)),
            enabledDetails: Value([for (final d in Detail.values) d.name]),
          ),
        );
    await container
        .read(observationsRepositoryProvider)
        .writeAsIs(
          ObservationsCompanion.insert(
            id: 'patient-observation',
            childId: id,
            createdAt: stamp,
            updatedAt: stamp,
            revision: 1,
            deviceId: 'other',
            day: Day(2026, 12, 19),
            kind: ObservationKind.symptom,
            description: const Value('Обрив'),
          ),
        );
    await tester.pumpAndSettle();
    return (child: id, observation: 'patient-observation');
  }

  /// Показва компонент, който още не е вграден в екрана си.
  Future<void> show(
    Widget Function(Child child) builder, [
    int index = 0,
  ]) async {
    final id = await childId(index);
    unawaited(
      container
          .read(routerProvider)
          .routerDelegate
          .navigatorKey
          .currentState!
          .push(
            MaterialPageRoute<void>(
              builder: (_) => Consumer(
                builder: (_, ref, _) => AppPage(
                  title: l10n.detailsTitle,
                  children: [
                    builder(
                      ref
                          .watch(childrenProvider)
                          .requireValue
                          .firstWhere((child) => child.id == id),
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text).last);

  Future<void> enter(String label, String text) async {
    final inside = find.widgetWithText(TextField, label);
    // Дългият въпрос стои над полето.
    final field = inside.evaluate().isNotEmpty
        ? inside
        : find.descendant(
            of: find.widgetWithText(Column, label).last,
            matching: find.byType(TextField),
          );
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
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
}

class FakePhotoCamera implements PhotoCamera {
  final calls = <String>[];
  Object? problem;

  @override
  Future<void> open() async {
    calls.add('open');
    if (problem case final problem?) throw problem;
  }

  @override
  Widget preview() => const SizedBox(width: 90, height: 160);

  @override
  Future<File> take() async {
    calls.add('take');
    return File('/tmp/CAP-test.jpg');
  }

  @override
  Future<void> close() async => calls.add('close');
}
