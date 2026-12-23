// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';

import '../../domain/models.dart';
import '../../domain/time.dart';
import '../db/database.dart';
import 'record_repository.dart';

class ObservationsRepository
    extends ChildRecordRepository<$ObservationsTable, Observation> {
  ObservationsRepository(super.db, super.stamp);

  @override
  TableInfo<$ObservationsTable, Observation> get table => db.observations;

  @override
  get order => [
    (t) => OrderingTerm(expression: t.day),
    (t) => OrderingTerm(expression: t.time),
    (t) => OrderingTerm(expression: t.id),
  ];

  /// Записаните на този ден; продължилите от по-рано са в `watchForChild`.
  Stream<List<Observation>> watchDay(String childId, Day day) => live(
    (t) => t.childId.equals(childId) & t.day.equalsValue(day),
    order: order,
  ).watch();

  Stream<List<Observation>> watchForEpisode(String episodeId) =>
      live((t) => t.episodeId.equals(episodeId), order: order).watch();
}

/// Описанията на видеа и снимки. Самите файлове ги пази етап H.
class AttachmentsRepository
    extends ChildRecordRepository<$AttachmentsTable, Attachment> {
  AttachmentsRepository(super.db, super.stamp);

  @override
  TableInfo<$AttachmentsTable, Attachment> get table => db.attachments;

  @override
  get order => [
    (t) => OrderingTerm(expression: t.takenAt),
    (t) => OrderingTerm(expression: t.id),
  ];

  Stream<List<Attachment>> watchForEpisode(String episodeId) =>
      live((t) => t.episodeId.equals(episodeId), order: order).watch();

  Stream<List<Attachment>> watchForPlanItem(String planItemId) =>
      live((t) => t.planItemId.equals(planItemId), order: order).watch();
}
