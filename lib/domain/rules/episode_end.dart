// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../enums.dart';
import '../models.dart';

/// Дали краят се знае. Единственото място с този признак: екраните и
/// справките питат тук.
extension EpisodeEnd on Episode {
  /// Свършил е, но родителят не знае кога. `endedAt` е последното известно за
  /// него: началото или последното събитие.
  bool get isEndUnknown =>
      endedAt != null && endPrecision == EndPrecision.unknown;

  /// Знае се само началото: показва се „с неизвестен край“, никога 0 минути,
  /// и пристъпът не влиза в медиана, най-дълъг и „свършили до N минути“.
  bool get isDurationUnknown =>
      isEndUnknown &&
      endedAt!.difference(startedAt) < const Duration(minutes: 1);
}
