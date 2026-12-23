// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../domain/enums.dart';
import 'l10n.dart';

/// Надписите на общите избори. Екраните ги взимат оттук, за да казват едно и
/// също навсякъде.
extension EnumLabels on AppLocalizations {
  String episodeType(EpisodeType value) => switch (value) {
    EpisodeType.plegia => enumEpisodePlegia,
    EpisodeType.dystonia => enumEpisodeDystonia,
    EpisodeType.mixed => enumEpisodeMixed,
    EpisodeType.seizure => enumEpisodeSeizure,
    EpisodeType.eyes => enumEpisodeEyes,
    EpisodeType.unknown => enumEpisodeUnknown,
    EpisodeType.other => enumEpisodeOther,
  };

  String? episodeTypeHint(EpisodeType value) => switch (value) {
    EpisodeType.plegia => enumEpisodePlegiaHint,
    EpisodeType.dystonia => enumEpisodeDystoniaHint,
    EpisodeType.mixed => enumEpisodeMixedHint,
    EpisodeType.seizure => enumEpisodeSeizureHint,
    EpisodeType.eyes => enumEpisodeEyesHint,
    EpisodeType.unknown => enumEpisodeUnknownHint,
    EpisodeType.other => null,
  };

  String severity(Severity value) => switch (value) {
    Severity.mild => enumSeverityMild,
    Severity.moderate => enumSeverityModerate,
    Severity.severe => enumSeveritySevere,
    Severity.cannotTell => enumSeverityCannotTell,
  };

  String? severityHint(Severity value) => switch (value) {
    Severity.mild => enumSeverityMildHint,
    Severity.moderate => enumSeverityModerateHint,
    Severity.severe => enumSeveritySevereHint,
    Severity.cannotTell => null,
  };

  String answer(Answer value) => switch (value) {
    Answer.no => commonNo,
    Answer.yes => commonYes,
    Answer.unknown => commonNotSure,
  };

  String bodyPart(BodyPart value) => switch (value) {
    BodyPart.face => enumBodyFace,
    BodyPart.rightArm => enumBodyRightArm,
    BodyPart.leftArm => enumBodyLeftArm,
    BodyPart.trunk => enumBodyTrunk,
    BodyPart.rightLeg => enumBodyRightLeg,
    BodyPart.leftLeg => enumBodyLeftLeg,
  };

  /// „лява половина, лице“, „двете страни“ или изброените части.
  String bodyParts(Set<BodyPart> parts) {
    if (parts.isEmpty) return bodyNotRecorded;
    final side = BodySide.of(parts);
    return [
      if (side != null) bodySide(side).toLowerCase(),
      for (final part in BodyPart.values)
        if (parts.contains(part) && !(side?.limbs.contains(part) ?? false))
          bodyPart(part),
    ].join(', ');
  }

  String bodySide(BodySide value) => switch (value) {
    BodySide.left => bodyLeftSide,
    BodySide.right => bodyRightSide,
    BodySide.both => bodyBothSides,
  };

  String stateKind(StateKind value) => switch (value) {
    StateKind.weakness => enumStateWeakness,
    StateKind.stiffness => enumStateStiffness,
  };

  String stateGrade(StateGrade value) => switch (value) {
    StateGrade.none => enumGradeNone,
    StateGrade.mild => enumGradeMild,
    StateGrade.moderate => enumGradeModerate,
    StateGrade.severe => enumGradeSevere,
  };

  String? stateGradeHint(StateGrade value) => switch (value) {
    StateGrade.none => null,
    StateGrade.mild => enumGradeMildHint,
    StateGrade.moderate => enumGradeModerateHint,
    StateGrade.severe => enumGradeSevereHint,
  };

  String dayPart(DayPart value) => switch (value) {
    DayPart.morning => enumDayPartMorning,
    DayPart.afternoon => enumDayPartAfternoon,
    DayPart.evening => enumDayPartEvening,
  };

  String overall(OverallState value) => switch (value) {
    OverallState.muchWorse => enumOverallMuchWorse,
    OverallState.worse => enumOverallWorse,
    OverallState.slightlyWorse => enumOverallSlightlyWorse,
    OverallState.usual => enumOverallUsual,
    OverallState.slightlyBetter => enumOverallSlightlyBetter,
    OverallState.better => enumOverallBetter,
    OverallState.muchBetter => enumOverallMuchBetter,
  };

  String usualLevel(UsualLevel value) => switch (value) {
    UsualLevel.worse => enumLevelWorse,
    UsualLevel.usual => enumLevelUsual,
    UsualLevel.better => enumLevelBetter,
  };

  String factor(Factor value) => switch (value) {
    Factor.water => enumFactorWater,
    Factor.emotion => enumFactorEmotion,
    Factor.temperature => enumFactorTemperature,
    Factor.exertion => enumFactorExertion,
    Factor.tiredness => enumFactorTiredness,
    Factor.light => enumFactorLight,
    Factor.illness => enumFactorIllness,
    Factor.travel => enumFactorTravel,
    Factor.food => enumFactorFood,
    Factor.noise => enumFactorNoise,
    Factor.medicineOrProcedure => enumFactorMedicineOrProcedure,
    Factor.painOrConstipation => enumFactorPainOrConstipation,
    Factor.routineChange => enumFactorRoutineChange,
    Factor.menstruation => enumFactorMenstruation,
    Factor.alcohol => enumFactorAlcohol,
  };

  /// Надпис за стойност от `exposures.factor`; собственият е както е въведен.
  String factorCode(String code) {
    final known = Factor.values.asNameMap()[code];
    if (known != null) return factor(known);
    return code.startsWith(customFactorPrefix)
        ? code.substring(customFactorPrefix.length)
        : code;
  }

  String intakeStatus(IntakeStatus value) => switch (value) {
    IntakeStatus.given => enumIntakeGiven,
    IntakeStatus.partly => enumIntakePartly,
    IntakeStatus.missed => enumIntakeMissed,
    IntakeStatus.vomited => enumIntakeVomited,
    IntakeStatus.later => enumIntakeLater,
    IntakeStatus.unknown => enumIntakeUnknown,
  };

  String planCategory(PlanCategory value) => switch (value) {
    PlanCategory.medicine => enumCategoryMedicine,
    PlanCategory.supplement => enumCategorySupplement,
    PlanCategory.cbd => enumCategoryCbd,
    PlanCategory.diet => enumCategoryDiet,
    PlanCategory.oxygen => enumCategoryOxygen,
    PlanCategory.measure => enumCategoryMeasure,
    PlanCategory.other => enumCategoryOther,
  };

  String doseUnit(DoseUnit value) => switch (value) {
    DoseUnit.mg => enumUnitMg,
    DoseUnit.ml => enumUnitMl,
    DoseUnit.mcg => enumUnitMcg,
    DoseUnit.g => enumUnitG,
    DoseUnit.iu => enumUnitIu,
    DoseUnit.drops => enumUnitDrops,
    DoseUnit.tablets => enumUnitTablets,
    DoseUnit.capsules => enumUnitCapsules,
  };

  String givingRoute(GivingRoute value) => switch (value) {
    GivingRoute.mouth => enumRouteMouth,
    GivingRoute.cheek => enumRouteCheek,
    GivingRoute.nose => enumRouteNose,
    GivingRoute.rectal => enumRouteRectal,
    GivingRoute.tube => enumRouteTube,
    GivingRoute.inhaled => enumRouteInhaled,
    GivingRoute.other => enumRouteOther,
  };

  String planChange(PlanChangeType value) => switch (value) {
    PlanChangeType.started => enumChangeStarted,
    PlanChangeType.stopped => enumChangeStopped,
    PlanChangeType.doseChanged => enumChangeDose,
    PlanChangeType.timeChanged => enumChangeTime,
    PlanChangeType.other => enumChangeOther,
    PlanChangeType.daysChanged => enumChangeDays,
  };

  String beforeAnswer(BeforeAnswer value) => switch (value) {
    BeforeAnswer.nothing => enumBeforeNothing,
    BeforeAnswer.unknown => enumBeforeUnknown,
  };

  String endPrecision(EndPrecision value) => switch (value) {
    EndPrecision.exact => enumEndExact,
    EndPrecision.approximate => enumEndApproximate,
    EndPrecision.unknown => enumEndUnknown,
  };

  String place(Place value) => switch (value) {
    Place.home => enumPlaceHome,
    Place.away => enumPlaceAway,
  };

  String childOrigin(ChildOrigin value) => switch (value) {
    ChildOrigin.own => enumOriginOwn,
    ChildOrigin.patient => enumOriginPatient,
  };

  String observationKind(ObservationKind value) => switch (value) {
    ObservationKind.temperature => enumObservationTemperature,
    ObservationKind.oxygenSaturation => enumObservationOxygenSaturation,
    ObservationKind.pulse => enumObservationPulse,
    ObservationKind.weight => enumObservationWeight,
    ObservationKind.symptom => enumObservationSymptom,
    ObservationKind.skillLost => enumObservationSkillLost,
    ObservationKind.skillGained => enumObservationSkillGained,
    ObservationKind.procedure => enumObservationProcedure,
    ObservationKind.ecg => enumObservationEcg,
    ObservationKind.eeg => enumObservationEeg,
    ObservationKind.visit => enumObservationVisit,
    ObservationKind.other => enumObservationOther,
  };

  String attachmentKind(AttachmentKind value) => switch (value) {
    AttachmentKind.video => enumAttachmentVideo,
    AttachmentKind.photo => enumAttachmentPhoto,
  };

  /// Какво казва родителят за пристъпите през деня.
  String episodeDayStatus(EpisodeDayStatus value) => switch (value) {
    EpisodeDayStatus.none => dailyStatusNone,
    EpisodeDayStatus.allRecorded => dailyStatusAll,
    EpisodeDayStatus.mayHaveMissed => dailyStatusMissed,
  };
}
