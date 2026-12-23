// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

/// Цвят на кръглите икони и цветните плочки. Цветът винаги върви с надпис.
enum BadgeTone { blue, crimson, green, red, leaf, navy, plum, slate }

/// Цветовете от мокъпа, които ги няма в `ColorScheme`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.muted,
    required this.line,
    required this.outline,
    required this.background,
    required this.card,
    required this.cardShadow,
    required this.primaryText,
    required this.soft,
    required this.selected,
    required this.onSelected,
    required this.danger,
    required this.dangerSoft,
    required this.plegia,
    required this.dystonia,
    required this.seizure,
    required this.otherEpisode,
    required this.heat,
    required this.onHeat,
    required this.hatch,
    required this.headerTop,
    required this.headerBottom,
    required this.headerBandWide,
    required this.headerBandThin,
    required this.figure,
    required this.figureLine,
    required this.figureInk,
    required this.tileTint,
    required this.badges,
    required this.strongBadges,
  });

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  final Color ink;
  final Color muted;
  final Color line;
  final Color outline;
  final Color background;
  final Color card;
  final Color cardShadow;

  /// Синьо за текст и икони върху [card] и [background].
  final Color primaryText;
  final Color soft;

  /// Избран сегмент, чип или бутон.
  final Color selected;
  final Color onSelected;
  final Color danger;
  final Color dangerSoft;

  /// Плегия: синьо.
  final Color plegia;

  /// Дистония: червено.
  final Color dystonia;

  /// Гърч: зелено.
  final Color seizure;
  final Color otherEpisode;

  /// Четирите степени в календара, от най-слабата.
  final List<Color> heat;
  final List<Color> onHeat;

  /// Щрихът за „няма данни“.
  final Color hatch;
  final Color headerTop;
  final Color headerBottom;
  final Color headerBandWide;
  final Color headerBandThin;
  final Color figure;
  final Color figureLine;
  final Color figureInk;

  /// Колко от цвета влиза във фона на неизбрана плочка.
  final double tileTint;
  final Map<BadgeTone, Color> badges;

  /// По-тъмни цветове за фон под малък бял текст.
  final Map<BadgeTone, Color> strongBadges;

  Color badge(BadgeTone tone) => badges[tone]!;

  Color strongBadge(BadgeTone tone) => strongBadges[tone]!;

  Color tile(BadgeTone tone) =>
      Color.alphaBlend(badge(tone).withValues(alpha: tileTint), card);

  /// Неизбраното дете в заглавната част: тъмно, за да се чете бялото и върху
  /// светлата ивица. Избраното е бяло.
  static const childFill = Color(0x660B3447);
  static const childLine = Color(0x8CFFFFFF);

  static const light = AppColors(
    ink: Color(0xFF0B3447),
    muted: Color(0xFF4B6673),
    line: Color(0xFFD3E0E7),
    outline: Color(0xFF6D7F89),
    background: Color(0xFFEDF5F9),
    card: Color(0xFFFFFFFF),
    cardShadow: Color(0x1F0B3447),
    primaryText: Color(0xFF17709A),
    soft: Color(0xFFE1EFF6),
    selected: Color(0xFFCBE5F3),
    onSelected: Color(0xFF0B3447),
    danger: Color(0xFF9F222C),
    dangerSoft: Color(0xFFFAEAEC),
    plegia: Color(0xFF1B84B3),
    dystonia: Color(0xFF9F222C),
    seizure: Color(0xFF539143),
    otherEpisode: Color(0xFF4B6673),
    heat: [
      Color(0xFFD0E6F0),
      Color(0xFF8CC3DC),
      Color(0xFF17709A),
      Color(0xFF0B3447),
    ],
    onHeat: [
      Color(0xFF0B3447),
      Color(0xFF0B3447),
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
    ],
    hatch: Color(0xFFBCCDD6),
    headerTop: Color(0xFF125C7F),
    headerBottom: Color(0xFF17709A),
    headerBandWide: Color(0x660B3447),
    headerBandThin: Color(0x33B3D3E4),
    figure: Color(0xFFB5D9EA),
    figureLine: Color(0xFFFFFFFF),
    figureInk: Color(0xFF0B3447),
    tileTint: 0.11,
    badges: {
      BadgeTone.blue: Color(0xFF1B84B3),
      BadgeTone.crimson: Color(0xFF9F222C),
      BadgeTone.green: Color(0xFF3F7A31),
      BadgeTone.red: Color(0xFFCC3446),
      BadgeTone.leaf: Color(0xFF539143),
      BadgeTone.navy: Color(0xFF0B3447),
      BadgeTone.plum: Color(0xFF6B3F63),
      BadgeTone.slate: Color(0xFF5B7380),
    },
    strongBadges: {
      BadgeTone.blue: Color(0xFF17709A),
      BadgeTone.crimson: Color(0xFF9F222C),
      BadgeTone.green: Color(0xFF3F7A31),
      BadgeTone.red: Color(0xFFCC3446),
      BadgeTone.leaf: Color(0xFF3F7A31),
      BadgeTone.navy: Color(0xFF0B3447),
      BadgeTone.plum: Color(0xFF6B3F63),
      BadgeTone.slate: Color(0xFF5B7380),
    },
  );

  static const dark = AppColors(
    ink: Color(0xFFE4F0F5),
    muted: Color(0xFFA5BFCB),
    line: Color(0xFF2B4B5A),
    outline: Color(0xFF8597A1),
    background: Color(0xFF0C1A21),
    card: Color(0xFF162B35),
    cardShadow: Color(0x00000000),
    primaryText: Color(0xFF40B4DD),
    soft: Color(0xFF1C4456),
    selected: Color(0xFF1F5470),
    onSelected: Color(0xFFD5EEFB),
    danger: Color(0xFFF0909C),
    dangerSoft: Color(0xFF43202A),
    plegia: Color(0xFF2C9CC6),
    dystonia: Color(0xFFCC4A5C),
    seizure: Color(0xFF6FA55F),
    otherEpisode: Color(0xFFA5BFCB),
    heat: [
      Color(0xFF1D485B),
      Color(0xFF1F6787),
      Color(0xFF17709A),
      Color(0xFFA5DCF0),
    ],
    onHeat: [
      Color(0xFFE4F0F5),
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
      Color(0xFF07262C),
    ],
    hatch: Color(0xFF3A5866),
    headerTop: Color(0xFF0B3447),
    headerBottom: Color(0xFF0B3447),
    headerBandWide: Color(0x4D1B84B3),
    headerBandThin: Color(0x3340B4DD),
    figure: Color(0xFF2F5F76),
    figureLine: Color(0xFF162B35),
    figureInk: Color(0xFF071F2B),
    tileTint: 0.26,
    badges: {
      BadgeTone.blue: Color(0xFF2C9CC6),
      BadgeTone.crimson: Color(0xFFC2475A),
      BadgeTone.green: Color(0xFF5B9A4A),
      BadgeTone.red: Color(0xFFD95A6A),
      BadgeTone.leaf: Color(0xFF649C54),
      BadgeTone.navy: Color(0xFF4D86A3),
      BadgeTone.plum: Color(0xFFA06A96),
      BadgeTone.slate: Color(0xFF7C939F),
    },
    strongBadges: {
      BadgeTone.blue: Color(0xFF17709A),
      BadgeTone.crimson: Color(0xFF9F222C),
      BadgeTone.green: Color(0xFF3F7A31),
      BadgeTone.red: Color(0xFFCC3446),
      BadgeTone.leaf: Color(0xFF3F7A31),
      BadgeTone.navy: Color(0xFF3B7390),
      BadgeTone.plum: Color(0xFF854F7B),
      BadgeTone.slate: Color(0xFF5B7380),
    },
  );

  /// Червеният бутон „Пристъп сега“; еднакъв в двете теми.
  static const actionGradient = [Color(0xFFCC3446), Color(0xFF9F222C)];

  /// Главният син бутон; еднакъв в двете теми.
  static const primaryGradient = [Color(0xFF17709A), Color(0xFF14597B)];

  static const avatars = [
    Color(0xFF9F222C),
    Color(0xFF3F7A31),
    Color(0xFF17709A),
    Color(0xFF6B3F63),
    Color(0xFF5B7380),
  ];

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
