// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/device/quick_record_device.dart';
import '../../data/device/quick_record_queue.dart';
import '../../data/providers.dart';
import '../../domain/time.dart';
import 'quick_record_transfer.dart';

class QuickRecordStatus {
  const QuickRecordStatus({
    this.ready = false,
    this.available = false,
    this.support = (addWidget: false, addTile: false),
    this.showNames = false,
    this.waiting = const [],
    this.failed = const [],
    this.numbers = const {},
    this.buttonChild,
  });

  /// Телефонът вече е отговорил дали има бърз запис.
  final bool ready;
  final bool available;
  final QuickRecordSupport support;
  final bool showNames;

  /// Докосвания, за които решава родителят.
  final List<QuickQuestion> waiting;

  /// Още не са влезли в базата заради грешка.
  final List<QuickAction> failed;

  /// Номерът на всяко дете върху бутоните: „Дете 1“.
  final Map<String, int> numbers;

  /// `null`, ако трябва да се избере.
  final String? buttonChild;

  QuickRecordStatus _with({
    bool? showNames,
    List<QuickQuestion>? waiting,
    List<QuickAction>? failed,
    QuickLabels? labels,
  }) => QuickRecordStatus(
    ready: ready,
    available: available,
    support: support,
    showNames: showNames ?? this.showNames,
    waiting: waiting ?? this.waiting,
    failed: failed ?? this.failed,
    numbers: labels?.numbers ?? numbers,
    buttonChild: labels == null ? buttonChild : labels.buttonChild,
  );
}

final quickRecordProvider =
    NotifierProvider<QuickRecordController, QuickRecordStatus>(
      QuickRecordController.new,
    );

/// Чистенето на бързия запис за `childDeletedHooksProvider`.
final quickRecordCleanupProvider = Provider<Future<void> Function(String)>(
  (ref) =>
      (childId) => ref.read(quickRecordProvider.notifier).childDeleted(childId),
);

/// Всичко, което се вижда на widget-а. Промяна тук го обновява.
final _visibleProvider = Provider((ref) {
  final settings = ref.watch(settingsProvider);
  final children = ref.watch(childrenProvider).value ?? const [];
  return (
    settings.language,
    settings.languageChosen,
    settings.theme,
    [for (final c in children) '${c.id} ${c.name} ${c.avatarColor}'].join(),
    [
      for (final c in children)
        for (final e in ref.watch(openEpisodesProvider(c.id)).value ?? const [])
          '${e.id} ${e.startedAt} ${e.revision}',
    ].join(),
  );
});

class QuickRecordController extends Notifier<QuickRecordStatus> {
  QuickRecordTransfer? _transfer;
  Future<void> _pending = Future.value();
  Future<void>? _starting;

  QuickRecordDevice get _device => ref.read(quickRecordDeviceProvider);

  @override
  QuickRecordStatus build() => QuickRecordStatus(
    showNames:
        ref
            .read(settingsStoreProvider)
            .get<bool>(QuickRecordTransfer.showNamesKey) ??
        false,
  );

  /// Първото прехвърляне. Без код на телефона остава изключено.
  Future<void> start() => _starting = _start();

  Future<void> _start() async {
    final directory = await _device.directory();
    if (!ref.mounted) return;
    if (directory == null) {
      state = const QuickRecordStatus(ready: true);
      return;
    }
    final support = await _device.support();
    if (!ref.mounted) return;
    _transfer = QuickRecordTransfer(ref, QuickRecordQueue(directory));
    state = QuickRecordStatus(
      ready: true,
      available: true,
      support: support,
      showNames: state.showNames,
    );
    ref.listen(_visibleProvider, (_, _) => unawaited(sync()));
    await sync();
  }

  /// Прехвърля и обновява widget-а. Извикванията са едно след друго, за да
  /// не се обработи едно докосване два пъти.
  Future<void> sync() => _inOrder((transfer) async {});

  Future<void> assign(QuickQuestion question, String childId) =>
      _inOrder((transfer) async => transfer.assign(question.action, childId));

  Future<void> discard(QuickQuestion question) =>
      _inOrder((transfer) async => transfer.discard(question.action));

  Future<void> acceptTime(QuickQuestion question) =>
      _inOrder((transfer) => transfer.acceptTime(question.action));

  Future<void> setTime(QuickQuestion question, Moment at) =>
      _inOrder((transfer) => transfer.setTime(question.action, at));

  Future<void> same(QuickQuestion question) =>
      _inOrder((transfer) => transfer.same(question));

  Future<void> separate(QuickQuestion question) =>
      _inOrder((transfer) => transfer.separate(question));

  Future<void> restore(QuickQuestion question) =>
      _inOrder((transfer) => transfer.restore(question));

  Future<void> setButtonChild(String childId) async {
    await ref
        .read(settingsStoreProvider)
        .set(QuickRecordTransfer.buttonChildKey, childId);
    await sync();
  }

  /// Изтрито завинаги дете: маха чакащото му, а после пише състоянието без
  /// името и номера му. Докосване от стар widget след това чака родителя и
  /// не отива при друго дете.
  ///
  /// Чака първото прехвърляне и хвърля, ако не е станало: тогава изтриването
  /// го повтаря при следващото отваряне.
  Future<void> childDeleted(String childId) async {
    await (_starting ?? start());
    await _inOrder((transfer) => transfer.forget(childId), strict: true);
  }

  Future<void> setShowNames(bool value) async {
    state = state._with(showNames: value);
    await ref
        .read(settingsStoreProvider)
        .set(QuickRecordTransfer.showNamesKey, value);
    await sync();
  }

  Future<void> addWidget() => _device.addWidget();

  Future<void> addTile() => _device.addTile();

  /// Грешката остава за следващия път; със [strict] се и хвърля.
  Future<void> _inOrder(
    Future<void> Function(QuickRecordTransfer) before, {
    bool strict = false,
  }) async {
    final transfer = _transfer;
    if (transfer == null) return;
    Object? failure;
    await (_pending = _pending.then((_) async {
      if (!ref.mounted) {
        failure = StateError('disposed');
        return;
      }
      try {
        await before(transfer);
      } on Object catch (error) {
        // Отговорът не се е записал; въпросът остава.
        failure = error;
      }
      try {
        final result = await transfer.run(await _device.uptime());
        final labels = await transfer.labels();
        if (ref.mounted) {
          state = state._with(
            waiting: result.questions,
            failed: result.failed,
            labels: labels,
          );
        }
      } on Object catch (error) {
        failure ??= error;
        // Файловете са още в опашката: повтаря се при следващото връщане.
        if (ref.mounted) {
          state = state._with(failed: _unsaved(transfer.queue));
        }
      }
      if (ref.mounted) await _device.refresh();
    }));
    if (strict) {
      if (failure case final error?) throw error;
    }
  }

  List<QuickAction> _unsaved(QuickRecordQueue queue) {
    try {
      return unsavedIn(queue, ref.read(dayZoneProvider).offsetAt);
    } on Object {
      return const [];
    }
  }
}

/// Записаните докосвания, които още не са в базата.
List<QuickAction> unsavedIn(
  QuickRecordQueue queue,
  int Function(DateTime utc) offsetAt,
) => [
  for (final action in queue.read(offsetAt))
    if (!action.cancelled) action,
];

/// Чакащото, прочетено само от папката: и когато базата не се отваря.
final unsavedQuickRecordsProvider =
    FutureProvider.autoDispose<List<QuickAction>>((ref) async {
      final directory = await ref.watch(quickRecordDeviceProvider).directory();
      if (directory == null) return const [];
      return unsavedIn(
        QuickRecordQueue(directory),
        ref.watch(dayZoneProvider).offsetAt,
      );
    });
