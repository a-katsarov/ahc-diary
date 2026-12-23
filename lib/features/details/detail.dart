// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart';

import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../widgets/widgets.dart';

enum DetailGroup { records, measurements, daily, treatment, episode }

/// Допълнителните полета, които се включват за всяко дете поотделно. Името се
/// пази в `children.enabled_details` и в архива: не се преименува.
enum Detail {
  symptom(DetailGroup.records, [ObservationKind.symptom]),
  skill(DetailGroup.records, [
    ObservationKind.skillLost,
    ObservationKind.skillGained,
  ]),
  procedure(DetailGroup.records, [ObservationKind.procedure]),
  test(DetailGroup.records, [ObservationKind.ecg, ObservationKind.eeg]),
  visit(DetailGroup.records, [ObservationKind.visit]),
  photo(DetailGroup.records),
  temperature(DetailGroup.measurements, [ObservationKind.temperature]),
  oxygenSaturation(DetailGroup.measurements, [
    ObservationKind.oxygenSaturation,
  ]),
  pulse(DetailGroup.measurements, [ObservationKind.pulse]),
  weight(DetailGroup.measurements, [ObservationKind.weight]),
  fatigue(DetailGroup.daily),
  pain(DetailGroup.daily),
  falls(DetailGroup.daily),
  choking(DetailGroup.daily),
  bowelMovement(DetailGroup.daily),
  vomiting(DetailGroup.daily),
  form(DetailGroup.treatment),
  dropsPerMl(DetailGroup.treatment),
  expiresOn(DetailGroup.treatment),
  missedReason(DetailGroup.treatment),
  givenBy(DetailGroup.treatment),
  oxygenAfter(DetailGroup.treatment),
  responds(DetailGroup.episode),
  colourChange(DetailGroup.episode),
  breathingPause(DetailGroup.episode),
  stridor(DetailGroup.episode),
  swallowing(DetailGroup.episode),
  ownType(DetailGroup.episode),
  series(DetailGroup.episode),
  continuation(DetailGroup.episode),
  place(DetailGroup.episode),
  doctorConfirmed(DetailGroup.episode),
  backToUsual(DetailGroup.episode);

  const Detail(this.group, [this.kinds = const []]);

  final DetailGroup group;

  /// Какво се записва в `observations`; празно, ако полето е другаде.
  final List<ObservationKind> kinds;

  static Detail? ofKind(ObservationKind kind) =>
      values.where((detail) => detail.kinds.contains(kind)).firstOrNull;
}

extension ChildDetails on Child {
  bool shows(Detail detail) => enabledDetails.contains(detail.name);
}

extension DetailLabels on AppLocalizations {
  String detailGroup(DetailGroup group) => switch (group) {
    DetailGroup.records => detailsGroupRecords,
    DetailGroup.measurements => detailsGroupMeasurements,
    DetailGroup.daily => detailsGroupDaily,
    DetailGroup.treatment => detailsGroupTreatment,
    DetailGroup.episode => detailsGroupEpisode,
  };

  String detail(Detail detail) => switch (detail) {
    Detail.symptom => detailsSymptom,
    Detail.skill => detailsSkill,
    Detail.procedure => detailsProcedure,
    Detail.test => detailsTest,
    Detail.visit => detailsVisit,
    Detail.photo => detailsPhoto,
    Detail.temperature => enumObservationTemperature,
    Detail.oxygenSaturation => enumObservationOxygenSaturation,
    Detail.pulse => enumObservationPulse,
    Detail.weight => enumObservationWeight,
    Detail.fatigue => detailsFatigue,
    Detail.pain => detailsPain,
    Detail.falls => detailsFalls,
    Detail.choking => detailsChoking,
    Detail.bowelMovement => detailsBowelMovement,
    Detail.vomiting => detailsVomiting,
    Detail.form => detailsForm,
    Detail.dropsPerMl => detailsDropsPerMl,
    Detail.expiresOn => detailsExpiresOn,
    Detail.missedReason => detailsMissedReason,
    Detail.givenBy => detailsGivenBy,
    Detail.oxygenAfter => detailsOxygenDetail,
    Detail.responds => detailsEpisodeResponds,
    Detail.colourChange => detailsEpisodeColourChange,
    Detail.breathingPause => detailsEpisodeBreathingPause,
    Detail.stridor => detailsEpisodeStridor,
    Detail.swallowing => detailsEpisodeSwallowing,
    Detail.ownType => detailsEpisodeOwnType,
    Detail.series => detailsEpisodeSeries,
    Detail.continuation => detailsEpisodeContinuation,
    Detail.place => detailsEpisodePlace,
    Detail.doctorConfirmed => detailsEpisodeDoctorConfirmed,
    Detail.backToUsual => detailsEpisodeBackToUsual,
  };

  /// Какво точно се записва или за какво служи.
  String detailHint(Detail detail) => switch (detail) {
    Detail.symptom => detailsSymptomHint,
    Detail.skill => detailsSkillHint,
    Detail.procedure => detailsProcedureHint,
    Detail.test => detailsTestHint,
    Detail.visit => detailsVisitHint,
    Detail.photo => detailsPhotoHint,
    Detail.oxygenSaturation => detailsSaturationHint,
    Detail.choking => detailsChokingHint,
    Detail.dropsPerMl => detailsDropsPerMlHint,
    Detail.oxygenAfter => detailsOxygenDetailHint,
    Detail.temperature => detailsTemperatureHint,
    Detail.pulse => detailsPulseHint,
    Detail.weight => detailsWeightHint,
    Detail.fatigue => detailsFatigueHint,
    Detail.pain => detailsPainHint,
    Detail.falls => detailsFallsHint,
    Detail.bowelMovement => detailsBowelMovementHint,
    Detail.vomiting => detailsVomitingHint,
    Detail.form => detailsFormHint,
    Detail.expiresOn => detailsExpiresHint,
    Detail.missedReason => detailsMissedReasonHint,
    Detail.givenBy => detailsGivenByHint,
    Detail.responds => detailsEpisodeRespondsHint,
    Detail.colourChange => detailsEpisodeColourChangeHint,
    Detail.breathingPause => detailsEpisodeBreathingPauseHint,
    Detail.stridor => detailsEpisodeStridorHint,
    Detail.swallowing => detailsEpisodeSwallowingHint,
    Detail.ownType => detailsEpisodeOwnTypeHint,
    Detail.series => detailsEpisodeSeriesHint,
    Detail.continuation => detailsEpisodeContinuationHint,
    Detail.place => detailsEpisodePlaceHint,
    Detail.doctorConfirmed => detailsEpisodeDoctorConfirmedHint,
    Detail.backToUsual => detailsEpisodeBackToUsualHint,
  };
}

extension ObservationKindSymbol on ObservationKind {
  Symbol get symbol => switch (this) {
    ObservationKind.temperature => (
      icon: Icons.thermostat,
      tone: BadgeTone.blue,
    ),
    ObservationKind.oxygenSaturation => (icon: Icons.air, tone: BadgeTone.blue),
    ObservationKind.pulse => (
      icon: Icons.monitor_heart_outlined,
      tone: BadgeTone.blue,
    ),
    ObservationKind.weight => (
      icon: Icons.monitor_weight_outlined,
      tone: BadgeTone.blue,
    ),
    ObservationKind.symptom => (
      icon: Icons.sick_outlined,
      tone: BadgeTone.plum,
    ),
    ObservationKind.skillLost || ObservationKind.skillGained => (
      icon: Icons.accessibility_new,
      tone: BadgeTone.green,
    ),
    ObservationKind.procedure => (
      icon: Icons.local_hospital_outlined,
      tone: BadgeTone.navy,
    ),
    ObservationKind.ecg ||
    ObservationKind.eeg => (icon: Icons.show_chart, tone: BadgeTone.navy),
    ObservationKind.visit => (
      icon: Icons.medical_information_outlined,
      tone: BadgeTone.navy,
    ),
    ObservationKind.other => (icon: Icons.more_horiz, tone: BadgeTone.slate),
  };
}
