// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../app/theme/app_colors.dart';

/// Кръгла цветна икона. Украса: смисълът е в надписа до нея.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon,
    this.tone, {
    super.key,
    this.size = 40,
    this.inverted = false,
  });

  final IconData icon;
  final BadgeTone tone;
  final double size;

  /// Бял кръг с цветна икона, върху избрана плочка.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: inverted ? Colors.white : colors.badge(tone),
        ),
        child: Icon(
          icon,
          size: size * 0.55,
          color: inverted ? colors.strongBadge(tone) : Colors.white,
        ),
      ),
    );
  }
}
