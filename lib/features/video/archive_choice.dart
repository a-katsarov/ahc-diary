// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../data/backup/archive_content.dart';
import '../../data/backup/archive_videos.dart';
import '../../data/backup/patient_archive.dart';
import '../../data/db/database_key.dart';
import '../../data/providers.dart';
import '../../data/video/video_store.dart';
import '../../domain/enums.dart';
import '../../widgets/widgets.dart';
import '../backup/backup_providers.dart';
import 'video_providers.dart';
import 'video_text.dart';

/// Видеата на тези деца, които са на телефона. За избора в архива.
final storedVideosProvider = FutureProvider.autoDispose
    .family<List<StoredVideo>, String>((ref, childId) async {
      final store = ref.watch(videoStoreProvider);
      final videos = await ref.watch(attachmentsProvider(childId).future);
      return [
        for (final video in videos)
          if (store.has(video.fileName))
            (
              fileName: video.fileName,
              byteSize: store.sizeOf(video.fileName) ?? video.byteSize,
            ),
      ];
    });

/// Описанието на видеата за нов архив, с нов случаен ключ.
ArchiveVideos videosForArchive(List<StoredVideo> files) =>
    ArchiveVideos(key: generateDatabaseKey(), files: files);

/// Кои видеа от архива липсват тук: името в него и името на този телефон.
/// Пита се след записа на редовете; за изтрито тук видео файл не се внася.
Future<Map<String, String>> missingVideos(
  WidgetRef ref,
  ArchiveContent content, {
  required bool asPatient,
}) async {
  final store = ref.read(videoStoreProvider);
  final db = ref.read(databaseProvider);
  final names = {
    for (final file in content.videos?.files ?? const <StoredVideo>[])
      file.fileName: asPatient ? patientFileName(file.fileName) : file.fileName,
  };
  // Видеото трябва да е на дете от същия дневник: собствен или на пациентите.
  final query =
      db.select(db.attachments).join([
        innerJoin(
          db.children,
          db.children.id.equalsExp(db.attachments.childId),
        ),
      ])..where(
        db.attachments.fileName.isIn(names.values) &
            db.attachments.deletedAt.isNull() &
            db.children.origin.equalsValue(
              asPatient ? ChildOrigin.patient : ChildOrigin.own,
            ),
      );
  final rows = [
    for (final row in await query.get()) row.readTable(db.attachments),
  ];
  final wanted = {
    for (final row in rows)
      if (!store.has(row.fileName)) row.fileName,
  };
  return {
    for (final MapEntry(:key, :value) in names.entries)
      if (wanted.contains(value)) key: value,
  };
}

/// Внася [names] от [source] и връща колко не са станали.
Future<int> importVideos(
  WidgetRef ref, {
  required File source,
  required ArchiveVideos videos,
  required Map<String, String> names,
}) => importArchiveVideos(
  source: source,
  videos: videos,
  names: names,
  store: ref.read(videoStoreProvider),
  run: ref.read(backgroundRunnerProvider),
  // Предупреждението за ключа е на картата с избора.
  replaceLostKey: true,
);

/// Има ли място за [videos]; неизвестното място не пречи.
bool hasSpaceForVideos(WidgetRef ref, List<StoredVideo> videos) {
  final free = ref.read(freeSpaceProvider)();
  final needed = videos.fold(0, (sum, video) => sum + video.byteSize);
  return free == null || free > needed + 100 * 1000 * 1000;
}

/// „Включи и видеата“, с броя и размера им. Не е избрано само.
class ArchiveVideosChoice extends ConsumerWidget {
  const ArchiveVideosChoice({
    super.key,
    required this.videos,
    required this.value,
    required this.onChanged,
    required this.importing,
  });

  final List<StoredVideo> videos;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool importing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (videos.isEmpty) return const SizedBox.shrink();
    final size = l10n.videoBytes(
      videos.fold(0, (sum, video) => sum + video.byteSize),
    );
    final change = onChanged;
    final keyLost = ref.watch(videoKeyLostProvider).value ?? false;
    final choice = AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(importing ? l10n.videoFromArchive : l10n.videoInArchive),
        subtitle: Text(
          importing
              ? l10n.videoFromArchiveHint(videos.length, size)
              : l10n.videoInArchiveHint(videos.length, size),
        ),
        value: value,
        onChanged: change == null ? null : (value) => change(value ?? false),
      ),
    );
    return keyLost && importing
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NoticeBox(title: l10n.videoKeyLost, body: l10n.videoKeyLostBody),
              choice,
            ],
          )
        : choice;
  }
}
