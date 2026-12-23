// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/theme/app_colors.dart';
import 'package:ahc_diary/app/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color text, Color background) {
  final shown = Color.alphaBlend(text, background).computeLuminance();
  final behind = background.computeLuminance();
  final (light, dark) = shown > behind ? (shown, behind) : (behind, shown);
  return (light + 0.05) / (dark + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    final theme = buildAppTheme(brightness);
    final colors = theme.extension<AppColors>()!;

    test('${brightness.name}: текстът е с контраст поне 4,5:1', () {
      const white = Colors.white;
      // И върху най-светлата ивица на заглавната част.
      Color child(Color header) =>
          Color.alphaBlend(AppColors.childFill, header);
      final band = Color.alphaBlend(colors.headerBandThin, colors.headerBottom);
      final pairs = <String, (Color, Color)>{
        'мастило върху фон': (colors.ink, colors.background),
        'мастило върху карта': (colors.ink, colors.card),
        'приглушено върху фон': (colors.muted, colors.background),
        'приглушено върху карта': (colors.muted, colors.card),
        'приглушено върху меко': (colors.muted, colors.soft),
        'синьо върху карта': (colors.primaryText, colors.card),
        'избрано': (colors.onSelected, colors.selected),
        'опасно върху карта': (colors.danger, colors.card),
        'опасно върху каре': (colors.danger, colors.dangerSoft),
        'мастило върху каре': (colors.ink, colors.dangerSoft),
        'бяло върху заглавна част': (white, colors.headerBottom),
        'неизбрано дете': (white, child(colors.headerBottom)),
        'неизбрано дете върху ивица': (white, child(band)),
        for (final color in AppColors.primaryGradient)
          'главен бутон $color': (white, color),
        for (final color in AppColors.actionGradient)
          'червен бутон $color': (white, color),
        for (final color in AppColors.avatars) 'аватар $color': (white, color),
        for (final tone in BadgeTone.values) ...{
          'избрана плочка ${tone.name}': (white, colors.strongBadge(tone)),
          'неизбрана плочка ${tone.name}': (colors.ink, colors.tile(tone)),
        },
        for (var i = 0; i < 4; i++)
          'календар ${i + 1}': (colors.onHeat[i], colors.heat[i]),
      };
      for (final MapEntry(key: name, value: (text, background))
          in pairs.entries) {
        expect(
          _contrast(text, background),
          greaterThanOrEqualTo(4.5),
          reason: name,
        );
      }
    });

    test('${brightness.name}: иконите и знаците са с контраст поне 3:1', () {
      for (final tone in BadgeTone.values) {
        expect(
          _contrast(Colors.white, colors.badge(tone)),
          greaterThanOrEqualTo(3),
          reason: tone.name,
        );
      }
      for (final color in [colors.plegia, colors.dystonia, colors.seizure]) {
        expect(_contrast(color, colors.card), greaterThanOrEqualTo(3));
      }
      expect(_contrast(colors.outline, colors.card), greaterThanOrEqualTo(3));
    });
  }
}
