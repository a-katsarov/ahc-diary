// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/device/reminder_controller.dart';
import '../../data/providers.dart';
import '../../data/repositories/children_repository.dart';
import '../backup/backup_providers.dart';
import '../quick_record/quick_record_controller.dart';
import '../reports/report/report_output.dart';
import '../setup/setup_state.dart';
import '../video/video_cleanup.dart';

/// Какво е останало за чистене извън базата след изтриване на дете.
typedef DeletedChildTraces = ({
  String childId,

  /// `attachments.fileName` на всичките му видеа и снимки, и на изтритите.
  List<String> attachmentFiles,
});

/// Чисти следите извън базата: файлове, напомняния, данни за бързия бутон.
/// Може да се извика повторно и не бива да пада, ако няма какво да чисти.
typedef ChildDeletedHook = Future<void> Function(DeletedChildTraces traces);

/// Тук всеки етап добавя своето чистене, по един ред. Provider-ите се четат
/// чак вътре във функцията: грешка в един не бива да спре другите. Името се
/// помни в базата, докато чистенето не стане, затова не се сменя.
final childDeletedHooksProvider = Provider<Map<String, ChildDeletedHook>>(
  (ref) => {
    'videos': (traces) => ref.read(videoCleanupProvider)(traces),
    'lastBackup': (traces) =>
        ref.read(lastBackupProvider.notifier).forget(traces.childId),
    'reminders': (_) => ref.read(reminderCleanupProvider)(),
    'quickRecord': (traces) =>
        ref.read(quickRecordCleanupProvider)(traces.childId),
    'setup': (traces) =>
        ref.read(setupProvider.notifier).finish(traces.childId),
    // Копието за отмяна на последното внасяне също пази записи на детето.
    _importUndo: (_) => ref.read(undoStoreProvider).clear(),
    // Споделени архиви и таблици, останали като временни файлове.
    'exchange': (_) => ref.read(fileExchangeProvider).clean(),
    // Споделен отчет с името му.
    'reports': (_) => ref.read(reportOutputProvider).cleanUp(),
  },
);

const _importUndo = 'importUndo';

/// Чистене, което не отговаря, не задържа екрана; то пак може да завърши.
const cleanupLimit = Duration(seconds: 5);

final childDeletionProvider = Provider(ChildDeletion.new);

/// Единственият път за окончателно изтриване на дете или пациент.
class ChildDeletion {
  const ChildDeletion(this._ref);

  final Ref _ref;

  /// Грешка значи, че детето не е изтрито. Веднъж изтрито от базата, то не се
  /// връща и оттам нататък нищо не хвърля: всяко чистене е отделно и не спира
  /// другите.
  ///
  /// [unlinked] са избраните за изтриване файлове без запис: не се знае чии са.
  Future<void> delete(
    String childId, {
    Iterable<String> unlinked = const [],
  }) async {
    final files = [
      for (final file
          in await _ref.read(attachmentsRepositoryProvider).allWithDeleted())
        if (file.childId == childId) file.fileName,
      ...unlinked,
    ];
    final traces = (childId: childId, attachmentFiles: files);
    final left = {..._ref.read(childDeletedHooksProvider).keys};
    final at = _ref.read(clockProvider)().toUtc();
    await _ref
        .read(childrenRepositoryProvider)
        .deleteForever(childId, cleanup: _mark(traces, left, at));

    await _quietly(() => _chooseAnother(childId));
    await _clean(traces, left, at);
  }

  /// Довършва чистенето, прекъснато при изтриването. Вика се при старт.
  Future<void> finishPending() async {
    final pending = await _ref
        .read(localValuesProvider)
        .startingWith(ChildrenRepository.cleanupPrefix);
    for (final MapEntry(key: childId, value: mark) in pending.entries) {
      if (mark case {
        'files': final List<Object?> files,
        'left': final List<Object?> left,
        'at': final int at,
      }) {
        await _clean(
          (childId: childId, attachmentFiles: files.cast<String>()),
          left.cast<String>().toSet(),
          DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
          again: true,
        );
      }
    }
  }

  static Map<String, Object?> _mark(
    DeletedChildTraces traces,
    Set<String> left,
    DateTime at,
  ) => {
    'files': traces.attachmentFiles,
    'left': [...left],
    'at': at.millisecondsSinceEpoch,
  };

  /// Помни се само кое чистене още не е станало; останалите не се повтарят.
  Future<void> _clean(
    DeletedChildTraces traces,
    Set<String> left,
    DateTime at, {
    bool again = false,
  }) => _quietly(() async {
    final hooks = _ref.read(childDeletedHooksProvider);
    final done = await Future.wait([
      for (final MapEntry(key: name, value: hook) in hooks.entries)
        if (left.contains(name))
          _quietly(() async {
            if (again && name == _importUndo && await _isUndoAfter(at)) return;
            await hook(traces).timeout(cleanupLimit);
          }).then((isDone) => isDone ? null : name),
    ]);
    final failed = done.nonNulls.toSet();
    await _ref
        .read(localValuesProvider)
        .set(
          '${ChildrenRepository.cleanupPrefix}${traces.childId}',
          failed.isEmpty ? null : _mark(traces, failed, at),
        );
  });

  /// Копие от внасяне след изтриването не пази нищо от детето и отмяната му
  /// още е нужна.
  Future<bool> _isUndoAfter(DateTime at) async =>
      (await _ref.read(undoStoreProvider).read())?.importedAt.isAfter(at) ??
      false;

  /// „Отмени“ след добавяне. `false`, ако детето вече има записи: те не се
  /// трият с едно докосване.
  Future<bool> discardNew(String childId, {String? previous}) async {
    final removed = await _ref
        .read(childrenRepositoryProvider)
        .discardNew(childId);
    if (removed) {
      await _quietly(() => _chooseAnother(childId, previous));
      await _quietly(() => _ref.read(setupProvider.notifier).finish(childId));
    }
    return removed;
  }

  /// Избраното междувременно друго дете остава избрано.
  Future<void> _chooseAnother(String childId, [String? preferred]) async {
    if (_ref.read(settingsProvider).activeChildId != childId) return;
    final rest = await _ref.read(childrenRepositoryProvider).own();
    await _ref
        .read(settingsProvider.notifier)
        .setActiveChild(
          rest.any((child) => child.id == preferred)
              ? preferred
              : rest.firstOrNull?.id,
        );
  }

  Future<bool> _quietly(Future<void> Function() work) async {
    try {
      await work();
      return true;
    } on Object {
      // Детето вече е изтрито; останалите чистения трябва да минат.
      return false;
    }
  }
}

/// Стои над екраните, след отворената база.
class ChildCleanupScope extends ConsumerStatefulWidget {
  const ChildCleanupScope({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ChildCleanupScope> createState() => _ChildCleanupScopeState();
}

class _ChildCleanupScopeState extends ConsumerState<ChildCleanupScope> {
  @override
  void initState() {
    super.initState();
    unawaited(_finish());
  }

  Future<void> _finish() async {
    try {
      await ref.read(childDeletionProvider).finishPending();
    } on Object {
      // Белегът остава за следващото отваряне.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
