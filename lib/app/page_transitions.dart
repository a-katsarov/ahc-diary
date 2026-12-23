// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

/// Спира връщането назад за всички страници отдолу. Жестът на Android 14 стига
/// до всяка страница, която го слуша, и под заключения екран.
class BackBlocker extends InheritedWidget {
  const BackBlocker({super.key, required this.blocked, required super.child});

  final bool blocked;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BackBlocker>()?.blocked ??
      false;

  @override
  bool updateShouldNotify(BackBlocker old) => old.blocked != blocked;
}

/// Преход между екрани без движение, когато е избрано намалено движение.
class CalmPageTransitions extends PageTransitionsBuilder {
  const CalmPageTransitions();

  static const _normal = PredictiveBackPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => PopScope(
    canPop: !BackBlocker.of(context),
    child: MediaQuery.disableAnimationsOf(context)
        ? child
        : _normal.buildTransitions(
            route,
            context,
            animation,
            secondaryAnimation,
            child,
          ),
  );
}
