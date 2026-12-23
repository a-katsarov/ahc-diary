// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../page_transitions.dart';
import 'app_colors.dart';

const bodyFont = 'SourceSans';
const headingFont = 'Raleway';

/// Цифрите на Raleway по подразбиране са „стари“ и скачат по височина.
const _headingFigures = [FontFeature.liningFigures()];

ThemeData buildAppTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final colors = light ? AppColors.light : AppColors.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFF1B84B3),
        brightness: brightness,
      ).copyWith(
        primary: colors.primaryText,
        onPrimary: light ? Colors.white : const Color(0xFF06212D),
        secondaryContainer: colors.selected,
        onSecondaryContainer: colors.onSelected,
        error: colors.danger,
        onError: light ? Colors.white : const Color(0xFF43202A),
        errorContainer: colors.dangerSoft,
        surface: colors.background,
        onSurface: colors.ink,
        onSurfaceVariant: colors.muted,
        surfaceContainerLowest: colors.card,
        surfaceContainerLow: colors.card,
        surfaceContainer: colors.card,
        surfaceContainerHigh: colors.card,
        surfaceContainerHighest: colors.soft,
        outline: colors.outline,
        outlineVariant: colors.line,
        inverseSurface: light
            ? const Color(0xFF263238)
            : const Color(0xFFDFE8ED),
        onInverseSurface: light
            ? const Color(0xFFEEF4F7)
            : const Color(0xFF1B2A32),
        inversePrimary: light
            ? const Color(0xFF8FD0EE)
            : const Color(0xFF17709A),
      );
  final text = _textTheme(colors.ink);
  return ThemeData(
    colorScheme: scheme,
    fontFamily: bodyFont,
    textTheme: text,
    scaffoldBackgroundColor: colors.background,
    extensions: [colors],
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        ...const PageTransitionsTheme().builders,
        TargetPlatform.android: const CalmPageTransitions(),
      },
    ),
    dividerTheme: DividerThemeData(color: colors.line, space: 1, thickness: 1),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        backgroundColor: colors.card,
        foregroundColor: colors.primaryText,
        side: BorderSide(color: colors.outline),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: text.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: colors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: colors.outline),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: text.bodyLarge?.copyWith(color: colors.muted),
      errorMaxLines: 3,
      helperMaxLines: 5,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      backgroundColor: colors.card,
      indicatorColor: colors.selected,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.onSelected
              : colors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? text.labelMedium?.copyWith(fontWeight: FontWeight.w700)
            : text.labelMedium?.copyWith(color: colors.muted),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      // Съобщението закрива долния край на екрана: да може да се махне веднага.
      showCloseIcon: true,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.card,
      // При 40 dp отстрани, колкото е по подразбиране, на тесен телефон с едър
      // текст дългите думи се чупят.
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 500),
    ),
  );
}

/// Иконите в лентата на телефона са бели, защото заглавната част е тъмна.
const headerOverlayStyle = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

TextTheme _textTheme(Color ink) {
  TextStyle heading(double size, FontWeight weight, [double height = 1.25]) =>
      TextStyle(
        fontFamily: headingFont,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: ink,
        fontFeatures: _headingFigures,
      );
  TextStyle body(double size, FontWeight weight, [double height = 1.35]) =>
      TextStyle(
        fontFamily: bodyFont,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: 0,
        color: ink,
      );
  return TextTheme(
    // Таймерът на пристъпа.
    displayLarge: heading(64, FontWeight.w700, 1),
    displayMedium: heading(45, FontWeight.w700),
    displaySmall: heading(36, FontWeight.w700),
    headlineLarge: heading(30, FontWeight.w700),
    // Големият бутон.
    headlineMedium: heading(25, FontWeight.w700),
    // Заглавие на екран.
    headlineSmall: heading(24, FontWeight.w700, 1.2),
    titleLarge: heading(20, FontWeight.w700),
    // Заглавие на карта и раздел.
    titleMedium: heading(17, FontWeight.w700, 1.3),
    titleSmall: body(16, FontWeight.w600, 1.3),
    bodyLarge: body(16, FontWeight.w400, 1.5),
    bodyMedium: body(15, FontWeight.w400),
    bodySmall: body(14, FontWeight.w400, 1.4),
    labelLarge: body(16, FontWeight.w600, 1.25),
    labelMedium: body(13, FontWeight.w400, 1.25),
    labelSmall: body(13, FontWeight.w400, 1.25),
  );
}
