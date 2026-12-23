// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/observations_repository.dart';
import '../../data/video/video_store.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../video/video_providers.dart';

/// Снимките на опаковки: същото шифровано хранилище и ключ като видеата.
class PhotoService {
  const PhotoService(this._attachments, this._store);

  final AttachmentsRepository _attachments;
  final VideoStore _store;

  /// Шифрова [raw], записва го и трие незащитения файл, и при неуспех.
  Future<String> add({
    required String childId,
    required String planItemId,
    required File raw,
    required Moment takenAt,
    bool replaceLostKey = false,
  }) async {
    try {
      final (:fileName, :byteSize) = await _store.save(
        raw,
        replaceLostKey: replaceLostKey,
      );
      try {
        return await _attachments.add(
          AttachmentsCompanion(
            childId: Value(childId),
            planItemId: Value(planItemId),
            kind: const Value(AttachmentKind.photo),
            fileName: Value(fileName),
            byteSize: Value(byteSize),
            takenAt: Value(takenAt.utc),
            takenAtOffset: Value(takenAt.offsetMinutes),
          ),
        );
      } on Object {
        await _store.delete(fileName);
        rethrow;
      } finally {
        _store.settle([fileName]);
      }
    } finally {
      await _store.discard(raw);
    }
  }

  /// Отворена само в паметта: незащитеното копие се трие веднага.
  Future<Uint8List> read(Attachment photo) async {
    final copy = await _store.openCopy(photo.fileName);
    try {
      return await copy.readAsBytes();
    } finally {
      await _store.closeCopy(copy);
    }
  }

  /// Само отметка: файлът остава до следващия старт заради „Отмени“ и после
  /// го трие почистването на видеата.
  Future<void> remove(String id) => _attachments.remove(id);

  Future<void> restore(String id) => _attachments.restore(id);
}

final photoServiceProvider = Provider<PhotoService>(
  (ref) => PhotoService(
    ref.watch(attachmentsRepositoryProvider),
    ref.watch(videoStoreProvider),
  ),
);

/// Снимката, докато някой я гледа.
final photoBytesProvider = FutureProvider.autoDispose.family<Uint8List, String>(
  (ref, attachmentId) async {
    final service = ref.watch(photoServiceProvider);
    final photo = await ref
        .watch(attachmentsRepositoryProvider)
        .byId(attachmentId);
    if (photo == null) throw StateError('photo is gone');
    return service.read(photo);
  },
  retry: (_, _) => null,
);
