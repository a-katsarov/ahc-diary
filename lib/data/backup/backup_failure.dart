// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

/// Защо архивът не стана или не се отвори. Всяка причина има текст на екрана.
enum BackupProblem {
  /// Файлът не е архив от това приложение.
  notBackup,

  /// Създаден е с по-нова версия на приложението.
  newerVersion,

  /// Грешна парола или повреден файл: двете не се различават нарочно.
  cannotOpen,

  tooLarge,

  /// Приложението, от което е отворен файлът, не го е дало.
  unreadable,

  /// Видеата в архива не се събират на телефона.
  noSpace,

  /// Отключва се, но записите в него не са верни.
  invalidContent,

  /// Дневникът е променен след прегледа.
  changedMeanwhile,

  /// Копието за отмяна не можа да се запази.
  noUndo,

  /// Внасянето е отменено, но настройките не можаха да се върнат.
  undoneInPart,

  /// Новият архив не мина собствената си проверка.
  cannotCreate,
}

/// Запис, който не може да влезе в архива: стойността в [column] не е вярна.
typedef InvalidRecord = ({
  String table,
  String id,
  String column,
  Map<String, Object?> row,
});

/// Дневникът има записи, които не биха се внесли обратно.
class InvalidRecordsException implements Exception {
  const InvalidRecordsException(this.records, {required this.total});

  final List<InvalidRecord> records;

  /// Заедно с тези, които сочат към тях.
  final int total;

  @override
  String toString() => 'InvalidRecordsException($total)';
}

class BackupException implements Exception {
  const BackupException(this.problem, [this.detail]);

  final BackupProblem problem;

  /// Само за разработка: без стойности от записите.
  final String? detail;

  @override
  String toString() =>
      'BackupException(${problem.name}${detail == null ? '' : ', $detail'})';
}
