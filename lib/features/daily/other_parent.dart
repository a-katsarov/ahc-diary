// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../data/repositories/record_repository.dart';
import '../../domain/models.dart';

/// Записите за един ден, разделени на свои и на другия родител. Тук се
/// променят само своите, а чуждите се показват с името.
({List<R> own, List<R> other, String who}) splitByParent<R extends DiaryRecord>(
  Iterable<R> records,
  RecordStamp stamp,
  AppLocalizations l10n,
) {
  final own = <R>[], other = <R>[];
  for (final record in records) {
    (stamp.signs(record) ? own : other).add(record);
  }
  final names = {
    for (final record in other)
      if (record.author?.trim() case final name? when name.isNotEmpty) name,
  };
  return (
    own: own,
    other: other,
    who: names.isEmpty ? l10n.dayStatusOther : names.join(', '),
  );
}
