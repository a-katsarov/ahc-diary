// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../data/settings_store.dart';

/// Стъпките след профила. Името се пази в настройките: не се преименува.
enum SetupStep {
  treatment,

  /// Само ако има въведен прием с час.
  reminders,
  episode,
  details,
  daily(forPhone: true),
  quickRecord(forPhone: true),
  data(forPhone: true),
  done;

  const SetupStep({this.forPhone = false});

  /// За самия телефон, а не за профила: при втори профил отпада.
  final bool forPhone;
}

/// Профилът и стъпките без напомнянията: още не се знае дали ще ги има.
final firstSetupLength = setupSteps(whole: true, reminders: false).length + 1;

/// Стъпките, които се броят.
List<SetupStep> setupSteps({required bool whole, required bool reminders}) => [
  for (final step in SetupStep.values)
    if (step != SetupStep.done &&
        (whole || !step.forPhone) &&
        (reminders || step != SetupStep.reminders))
      step,
];

/// Стъпката, която наистина се показва: запазената може вече да отпада, когато
/// лекарството с час е махнато.
SetupStep currentSetupStep(SetupStep saved, List<SetupStep> steps) =>
    saved == SetupStep.done || steps.contains(saved)
    ? saved
    : SetupStep.episode;

/// Докъде е настройката на един профил.
class SetupProgress {
  const SetupProgress({
    required this.childId,
    this.step = SetupStep.treatment,
    this.whole = true,
    this.hidden = false,
    this.quickRecord = false,
  });

  final String childId;
  final SetupStep step;
  final bool whole;

  /// Картата в „Днес“ е махната; редът в „Още“ остава.
  final bool hidden;

  /// Минато е с „Напред“ през бързия запис. Дали бутонът наистина е добавен,
  /// телефонът не казва.
  final bool quickRecord;

  SetupProgress copyWith({SetupStep? step, bool? hidden, bool? quickRecord}) =>
      SetupProgress(
        childId: childId,
        step: step ?? this.step,
        whole: whole,
        hidden: hidden ?? this.hidden,
        quickRecord: quickRecord ?? this.quickRecord,
      );

  static SetupProgress? _parse(String childId, Object? value) =>
      switch (value) {
        {'step': final String step} => SetupProgress(
          childId: childId,
          step: SetupStep.values.asNameMap()[step] ?? SetupStep.treatment,
          whole: value['whole'] == true,
          hidden: value['hidden'] == true,
          quickRecord: value['quick'] == true,
        ),
        _ => null,
      };

  Map<String, Object?> get _json => {
    'step': step.name,
    if (whole) 'whole': true,
    if (hidden) 'hidden': true,
    if (quickRecord) 'quick': true,
  };
}

/// Незавършените настройки по профил. Въведеното е в базата, тук е само
/// мястото: така след спиране се продължава от същата стъпка.
final setupProvider =
    NotifierProvider<SetupNotifier, Map<String, SetupProgress>>(
      SetupNotifier.new,
    );

class SetupNotifier extends Notifier<Map<String, SetupProgress>> {
  static const _key = 'setup.children';

  SettingsStore get _store => ref.read(settingsStoreProvider);

  @override
  Map<String, SetupProgress> build() {
    final saved = ref
        .watch(settingsStoreProvider)
        .get<Map<Object?, Object?>>(_key);
    return {
      for (final MapEntry(:key, :value) in (saved ?? const {}).entries)
        '$key': ?SetupProgress._parse('$key', value),
    };
  }

  Future<void> start(String childId, {required bool whole}) =>
      save(SetupProgress(childId: childId, whole: whole));

  Future<void> save(SetupProgress progress) =>
      _set({...state, progress.childId: progress});

  Future<void> finish(String childId) => _set({...state}..remove(childId));

  Future<void> _set(Map<String, SetupProgress> next) {
    state = next;
    return _store.set(
      _key,
      next.isEmpty
          ? null
          : {
              for (final progress in next.values)
                progress.childId: progress._json,
            },
    );
  }
}

/// Незавършената настройка на избрания профил.
final activeSetupProvider = Provider<SetupProgress?>((ref) {
  final child = ref.watch(activeChildProvider).value;
  return child == null
      ? null
      : ref.watch(setupProvider.select((all) => all[child.id]));
});

/// Отговорът „Не приема нищо“. Въведено редовно лечение го маха.
final takesNothingProvider = StreamProvider.family<bool, String>(
  (ref, childId) => ref.watch(localValuesProvider).watchTakesNothing(childId),
);
