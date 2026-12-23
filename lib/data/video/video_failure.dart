// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';

/// Защо видеото не стана или не се отваря. Всяка причина има текст на екрана.
enum VideoProblem {
  /// Файлът не е на този телефон.
  missing,

  /// Ключът липсва или защитеното хранилище не отговаря.
  noKey,

  /// Файлът е променен, отрязан или е от друго видео.
  damaged,

  /// Файлът или записът към него не може да се запише.
  cannotSave,

  /// Мястото на телефона е свършило.
  noSpace,

  /// Ключът го няма, а има видеа, заключени с него. Нов се прави само след
  /// като родителят е разбрал за това.
  keyLost,

  /// Камерата е спряла сама и заснетото не може да се прочете.
  cameraStopped,

  /// Пристъпът е изтрит. Видеото чака, докато изтриването може да се отмени.
  episodeDeleted,

  /// Файлът е и на друг запис и не бива да се пипа.
  inUse,
}

/// Кодовете на системата за пълен диск и за изчерпана квота.
VideoProblem saveProblem(FileSystemException error) =>
    const {28, 69, 122}.contains(error.osError?.errorCode)
    ? VideoProblem.noSpace
    : VideoProblem.cannotSave;

class VideoException implements Exception {
  const VideoException(this.problem, [this.cause]);

  final VideoProblem problem;
  final Object? cause;

  @override
  String toString() => 'VideoException(${problem.name}, $cause)';
}
