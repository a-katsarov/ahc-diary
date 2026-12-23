// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../app/theme/app_colors.dart';
import '../domain/enums.dart';

/// Иконата и цветът на всеки избор, еднакви на всички екрани.
typedef Symbol = ({IconData icon, BadgeTone tone});

extension EpisodeTypeSymbol on EpisodeType {
  Symbol get symbol => switch (this) {
    EpisodeType.plegia => (icon: Icons.accessibility_new, tone: BadgeTone.blue),
    EpisodeType.dystonia => (icon: Icons.bolt, tone: BadgeTone.crimson),
    EpisodeType.mixed => (icon: Icons.sync_alt, tone: BadgeTone.plum),
    EpisodeType.seizure => (
      icon: Icons.healing_outlined,
      tone: BadgeTone.green,
    ),
    EpisodeType.eyes => (icon: Icons.visibility_outlined, tone: BadgeTone.navy),
    EpisodeType.unknown => (icon: Icons.help_outline, tone: BadgeTone.slate),
    EpisodeType.other => (icon: Icons.more_horiz, tone: BadgeTone.slate),
  };
}

extension SeveritySymbol on Severity {
  Symbol get symbol => switch (this) {
    Severity.mild => (icon: Icons.sentiment_satisfied, tone: BadgeTone.leaf),
    Severity.moderate => (
      icon: Icons.sentiment_dissatisfied,
      tone: BadgeTone.red,
    ),
    Severity.severe => (
      icon: Icons.sentiment_very_dissatisfied,
      tone: BadgeTone.crimson,
    ),
    Severity.cannotTell => (icon: Icons.help_outline, tone: BadgeTone.slate),
  };
}

extension OverallStateSymbol on OverallState {
  Symbol get symbol => switch (this) {
    OverallState.muchWorse => (
      icon: Icons.sentiment_very_dissatisfied,
      tone: BadgeTone.crimson,
    ),
    OverallState.worse => (icon: Icons.mood_bad, tone: BadgeTone.red),
    OverallState.slightlyWorse => (
      icon: Icons.sentiment_dissatisfied,
      tone: BadgeTone.red,
    ),
    OverallState.usual => (icon: Icons.sentiment_neutral, tone: BadgeTone.blue),
    OverallState.slightlyBetter => (
      icon: Icons.sentiment_satisfied,
      tone: BadgeTone.leaf,
    ),
    OverallState.better => (
      icon: Icons.sentiment_very_satisfied,
      tone: BadgeTone.green,
    ),
    OverallState.muchBetter => (icon: Icons.star_border, tone: BadgeTone.green),
  };
}

extension StateGradeSymbol on StateGrade {
  Symbol get symbol => switch (this) {
    StateGrade.none => (
      icon: Icons.radio_button_unchecked,
      tone: BadgeTone.leaf,
    ),
    StateGrade.mild => (
      icon: Icons.signal_cellular_alt_1_bar,
      tone: BadgeTone.blue,
    ),
    StateGrade.moderate => (
      icon: Icons.signal_cellular_alt_2_bar,
      tone: BadgeTone.red,
    ),
    StateGrade.severe => (
      icon: Icons.signal_cellular_alt,
      tone: BadgeTone.crimson,
    ),
  };
}

extension DayPartSymbol on DayPart {
  Symbol get symbol => switch (this) {
    DayPart.morning => (icon: Icons.wb_twilight, tone: BadgeTone.red),
    DayPart.afternoon => (
      icon: Icons.light_mode_outlined,
      tone: BadgeTone.blue,
    ),
    DayPart.evening => (icon: Icons.dark_mode_outlined, tone: BadgeTone.navy),
  };
}

extension PlanCategorySymbol on PlanCategory {
  /// Средствата при пристъп са с други икони в мокъпа.
  Symbol symbolFor(PlanRole role) => switch (this) {
    PlanCategory.medicine =>
      role == PlanRole.duringEpisode
          ? (icon: Icons.vaccines_outlined, tone: BadgeTone.crimson)
          : (icon: Icons.medication_outlined, tone: BadgeTone.green),
    PlanCategory.supplement => (icon: Icons.spa_outlined, tone: BadgeTone.leaf),
    PlanCategory.cbd => (icon: Icons.water_drop_outlined, tone: BadgeTone.leaf),
    PlanCategory.diet => (icon: Icons.restaurant, tone: BadgeTone.green),
    PlanCategory.oxygen => (icon: Icons.air, tone: BadgeTone.blue),
    PlanCategory.measure => (icon: Icons.spa_outlined, tone: BadgeTone.navy),
    PlanCategory.other => (
      icon: Icons.medication_outlined,
      tone: BadgeTone.green,
    ),
  };
}

extension FactorIcon on Factor {
  IconData get icon => switch (this) {
    Factor.water => Icons.water_drop_outlined,
    Factor.emotion => Icons.mood,
    Factor.temperature => Icons.thermostat,
    Factor.exertion => Icons.fitness_center,
    Factor.tiredness => Icons.bedtime_outlined,
    Factor.light => Icons.light_mode_outlined,
    Factor.illness => Icons.sick_outlined,
    Factor.travel => Icons.flight,
    Factor.food => Icons.restaurant,
    Factor.noise => Icons.groups_outlined,
    Factor.medicineOrProcedure => Icons.vaccines_outlined,
    Factor.painOrConstipation => Icons.healing_outlined,
    Factor.routineChange => Icons.event_repeat,
    Factor.menstruation => Icons.calendar_month_outlined,
    Factor.alcohol => Icons.local_bar_outlined,
  };
}
