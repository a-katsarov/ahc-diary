// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';

/// Записите на един екран, за да може „Готово“ да ги изчака.
class SaveLog {
  final _pending = <Future<bool>>{};

  /// Полетата с още незаписан текст: `settle` първо записва него.
  final fields = <void Function()>{};

  void add(Future<bool> saved) {
    _pending.add(saved);
    saved.whenComplete(() => _pending.remove(saved));
  }

  /// Изчаква незавършените. `false`, ако някой от тях не е станал; за
  /// по-ранните вече е казано.
  Future<bool> settle() async {
    for (final flush in [...fields]) {
      flush();
    }
    return (await Future.wait([..._pending])).every((ok) => ok);
  }
}

/// Дава [log] на полетата и картите под себе си.
class SaveScope extends InheritedWidget {
  const SaveScope({super.key, required this.log, required super.child});

  final SaveLog log;

  static SaveLog? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SaveScope>()?.log;

  @override
  bool updateShouldNotify(SaveScope old) => old.log != log;
}

/// Казва, че записът не е станал, и когато екранът му вече е затворен.
/// Взима се предварително, докато екранът още го има.
VoidCallback saveErrorNotice(BuildContext context) {
  final messenger = ScaffoldMessenger.of(context);
  final text = context.l10n.commonSaveError;
  return () {
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 6)),
      );
  };
}

/// Записва едно след друго, за да не се губи второ бързо докосване, и казва,
/// когато записът не е станал.
mixin SaveQueue<T extends StatefulWidget> on State<T> {
  Future<void> _last = Future.value();

  /// Където се отбелязват записите; екранът със „Готово“ дава своя.
  SaveLog? get saveLog => SaveScope.of(context);

  /// `true`, ако е записано. Нужното от `ref` се взима преди извикването.
  Future<bool> save(Future<void> Function() action) {
    final failed = saveErrorNotice(context);
    final result = _last.then((_) async {
      try {
        await action();
        return true;
      } on Object {
        failed();
        return false;
      }
    });
    _last = result;
    saveLog?.add(result);
    return result;
  }
}

/// Повторно докосване на избрания отговор го изчиства.
T? toggled<T>(T? current, T value) => current == value ? null : value;

/// Пренася промяната от екрана върху последното записано: две бързи
/// докосвания не се изтриват взаимно.
Set<T> withChange<T>(Set<T> saved, Set<T> shown, Set<T> next) =>
    saved.union(next.difference(shown)).difference(shown.difference(next));
