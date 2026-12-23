// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

// Имената на стойностите се пазят в базата и в архива: не се преименуват.

/// Вид на пристъпа.
enum EpisodeType { plegia, dystonia, mixed, seizure, eyes, unknown, other }

/// Колко точно е началото: видяно, приблизително или детето е заварено така.
enum StartPrecision { seen, approximate, found }

enum EpisodeEnding { awake, withSleep, notSeen }

/// `cannotTell` е отговор; липсващ отговор е `null`.
enum Severity {
  mild,
  moderate,
  severe,
  cannotTell;

  /// По-тежката от двете; „не мога да преценя“ отстъпва на всяка степен.
  static Severity? heavier(Severity? a, Severity? b) {
    int rank(Severity? value) => switch (value) {
      null => -2,
      cannotTell => -1,
      _ => value.index,
    };
    return rank(b) > rank(a) ? b : a;
  }
}

enum Answer { no, yes, unknown }

enum AidEffect { stopped, eased, unchanged, cannotTell }

enum BodyPart { face, rightArm, leftArm, trunk, rightLeg, leftLeg }

enum EpisodeEventType {
  /// Стойност: `EpisodeType.name`.
  typeChanged,

  /// Стойност: имена на `BodyPart`, разделени със запетая.
  partsChanged,
  sideSwitched,
  fellAsleep,
  wokeUp,

  /// Стойност: `AfterSleep.name`.
  afterSleep,
  breathing,
  pain,
  video,

  /// Стойност: причината.
  oxygenNotGiven,

  /// Стойност: `Answer.name`.
  responds,

  // Признаци: без стойност е началото, „passed“ е краят.
  colourChange,
  breathingPause,
  stridor,
  swallowing,

  /// Стойност: `Severity.name`.
  severity,
}

enum AfterSleep { gone, milder, same }

enum Tolerance { yes, partly, no }

/// Какво казва родителят за пристъпите през деня.
enum EpisodeDayStatus { none, allRecorded, mayHaveMissed }

/// Денят спрямо обичайното: индексът е 0–6 от PRD-то.
enum OverallState {
  muchWorse,
  worse,
  slightlyWorse,
  usual,
  slightlyBetter,
  better,
  muchBetter,
}

enum UsualLevel { worse, usual, better }

/// Състояние извън пристъпите: слабост или скованост.
enum StateKind { weakness, stiffness }

/// Степента е 0–3 от PRD-то; няма ред в базата значи „няма данни“.
enum StateGrade { none, mild, moderate, severe }

enum DayPart { morning, afternoon, evening }

/// Вградените фактори. В базата е `name`; собствен фактор е `custom:текст`.
enum Factor {
  water,
  emotion,
  temperature,
  exertion,
  tiredness,
  light,
  illness,
  travel,
  food,
  noise,
  medicineOrProcedure,
  painOrConstipation,
  routineChange,
  menstruation,
  alcohol;

  /// Показват се, докато родителят не е избирал сам.
  static const defaults = [
    water,
    emotion,
    temperature,
    exertion,
    tiredness,
    light,
    illness,
    travel,
    food,
    noise,
  ];
}

enum PlanRole { ongoing, duringEpisode }

enum PlanCategory { medicine, supplement, cbd, diet, oxygen, measure, other }

enum DoseUnit { mg, ml, mcg, g, iu, drops, tablets, capsules }

enum GivingRoute { mouth, cheek, nose, rectal, tube, inhaled, other }

enum CbdType { pharmaceutical, isolate, broadSpectrum, fullSpectrum, unknown }

enum FoodRule { withFood, withoutFood, varies, unknown }

enum OxygenDevice { reservoirMask, simpleMask, nasalCannula, other }

enum OxygenSource { largeCylinder, smallCylinder, concentrator, other }

enum PlanChangeType {
  started,
  stopped,
  doseChanged,
  timeChanged,
  other,
  daysChanged,
}

enum IntakeStatus { given, partly, missed, vomited, later, unknown }

/// Отговор за „преди пристъпа“, когато не е отбелязан фактор.
enum BeforeAnswer { nothing, unknown }

/// Колко точно е краят. Часовете се смятат еднакво, но се казва „около“.
enum EndPrecision { exact, approximate, unknown }

enum Place { home, away }

/// Свое дете или пациент, внесен от архив само за четене.
enum ChildOrigin { own, patient }

enum ObservationKind {
  /// Градуси по Целзий.
  temperature,

  /// Проценти.
  oxygenSaturation,

  /// Удари в минута.
  pulse,

  /// Килограми.
  weight,
  symptom,
  skillLost,
  skillGained,
  procedure,
  ecg,
  eeg,
  visit,
  other,
}

enum AttachmentKind { video, photo }

/// Представка на собствен фактор в `exposures.factor`.
const customFactorPrefix = 'custom:';

/// Половина от тялото: бърз избор на ръката и крака.
enum BodySide {
  left({BodyPart.leftArm, BodyPart.leftLeg}),
  right({BodyPart.rightArm, BodyPart.rightLeg}),
  both({
    BodyPart.leftArm,
    BodyPart.leftLeg,
    BodyPart.rightArm,
    BodyPart.rightLeg,
  });

  const BodySide(this.limbs);

  final Set<BodyPart> limbs;

  /// Половината, която точно съвпада с избраните крайници, или `null`.
  static BodySide? of(Set<BodyPart> parts) {
    final limbs = parts.intersection(both.limbs);
    for (final side in values) {
      if (limbs.length == side.limbs.length && limbs.containsAll(side.limbs)) {
        return side;
      }
    }
    return null;
  }

  /// Сменя крайниците в [parts] с тази половина; лицето и тялото остават.
  Set<BodyPart> applyTo(Set<BodyPart> parts) => {
    ...parts.difference(both.limbs),
    ...limbs,
  };
}
