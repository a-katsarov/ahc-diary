// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'enums.dart';
import 'time.dart';

/// Общите полета на всеки запис. Часовете тук са в UTC.
abstract class DiaryRecord {
  const DiaryRecord({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.revision,
    required this.deviceId,
    this.author,
    this.deletedAt,
  });

  /// UUIDv7.
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Започва от 1 и расте с всяка промяна.
  final int revision;
  final String deviceId;
  final String? author;

  /// Отметка за изтриване; записът остава заради сливането.
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;
}

/// Запис, който принадлежи на дете.
abstract class ChildRecord extends DiaryRecord {
  const ChildRecord({
    required super.id,
    required this.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
  });

  final String childId;
}

/// Човек, на когото се звъни, както го е въвел родителят.
final class EmergencyContact {
  const EmergencyContact({required this.name, required this.phone});

  final String name;
  final String phone;

  @override
  bool operator ==(Object other) =>
      other is EmergencyContact && other.name == name && other.phone == phone;

  @override
  int get hashCode => Object.hash(name, phone);
}

class Child extends DiaryRecord {
  const Child({
    required super.id,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.name,
    required this.birthDate,
    this.variant,
    required this.avatarColor,
    this.epilepsy,
    this.qtcMs,
    this.qtcDate,
    this.apnea,
    this.anaesthesia,
    this.allergies,
    this.contacts,
    this.doctorPlan,
    this.selectedFactors,
    this.origin = ChildOrigin.own,
    this.archiveDate,
    this.consentConfirmedAt,
    this.usualEpisode,
    this.calming,
    this.feeding,
    this.enabledDetails = const [],
    this.doNotGive,
    this.contactList = const [],
    this.doctorPlanChangedOn,
  });

  /// Да не се дава, по думите на лекаря.
  final String? doNotGive;

  /// За спешната карта; [contacts] остава за бележка.
  final List<EmergencyContact> contactList;

  /// Кога последно е променен [doctorPlan].
  final Day? doctorPlanChangedOn;

  final ChildOrigin origin;

  /// За пациент: от кога е внесеният архив.
  final Day? archiveDate;

  /// За пациент: кога лекарят е потвърдил, че има съгласие.
  final DateTime? consentConfirmedAt;

  /// За спешната карта, свободен текст.
  final String? usualEpisode;
  final String? calming;
  final String? feeding;

  /// Кодове на включените допълнителни полета; по подразбиране няма.
  final List<String> enabledDetails;

  bool get isPatient => origin == ChildOrigin.patient;

  final String name;
  final Day birthDate;

  /// Генетичен вариант, свободен текст.
  final String? variant;

  /// Пореден цвят от палитрата за аватари.
  final int avatarColor;
  final Answer? epilepsy;
  final int? qtcMs;
  final Day? qtcDate;
  final Answer? apnea;
  final String? anaesthesia;
  final String? allergies;
  final String? contacts;

  /// Планът от лекаря, както го е въвел родителят.
  final String? doctorPlan;

  /// `null` значи, че родителят още не е избирал: показват се всички.
  final List<String>? selectedFactors;
}

class Episode extends ChildRecord {
  const Episode({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.startedAt,
    required this.startedAtOffset,
    required this.startPrecision,
    this.endedAt,
    this.endedAtOffset,
    this.ending,
    required this.type,
    this.severity,
    this.pain,
    this.breathing,
    this.seizureOpinion,
    this.aidEffect,
    this.note,
    this.beforeAnswer,
    this.endPrecision,
    this.ownType,
    this.approximateCount,
    this.continuesEpisodeId,
    this.joinedIntoId,
    this.movedToId,
    this.place,
    this.doctorConfirmed,
    this.responds,
    this.colourChange,
    this.breathingPause,
    this.stridor,
    this.swallowing,
    this.backToUsual,
  });

  /// „Нищо особено“ или „не знам“; самите фактори са в `exposures`.
  final BeforeAnswer? beforeAnswer;

  /// `null` значи, че не е отбелязано.
  final EndPrecision? endPrecision;

  /// Свой вид, когато [type] е `other`.
  final String? ownType;

  /// Приблизителен брой в серия от кратки пристъпи. Записът е един.
  final int? approximateCount;

  /// Пристъпът, чието продължение е този, например след сън.
  final String? continuesEpisodeId;

  /// Само за изтрит пристъп: в кой е събран при внасяне. Пише го сливането.
  final String? joinedIntoId;

  /// Само за изтрит пристъп: новият запис при детето, при което е преместен.
  final String? movedToId;
  final Place? place;

  /// Гърч ли е според лекар или ЕЕГ, отделно от [seizureOpinion].
  final Answer? doctorConfirmed;

  /// Реагира ли детето.
  final Answer? responds;
  final Answer? colourChange;
  final Answer? breathingPause;
  final Answer? stridor;

  /// „Да“ значи трудно гълтане.
  final Answer? swallowing;

  /// Върна ли се към обичайното.
  final Answer? backToUsual;

  final DateTime startedAt;
  final int startedAtOffset;
  final StartPrecision startPrecision;

  /// `null` значи, че пристъпът още тече.
  final DateTime? endedAt;
  final int? endedAtOffset;
  final EpisodeEnding? ending;
  final EpisodeType type;
  final Severity? severity;
  final bool? pain;

  /// Трудно дишане или гълтане.
  final bool? breathing;
  final Answer? seizureOpinion;
  final AidEffect? aidEffect;
  final String? note;

  bool get isOpen => endedAt == null;

  Moment get start => Moment(startedAt, startedAtOffset);

  Moment? get end => endedAt == null
      ? null
      : Moment(endedAt!, endedAtOffset ?? startedAtOffset);
}

class EpisodeEvent extends ChildRecord {
  const EpisodeEvent({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.episodeId,
    required this.happenedAt,
    required this.happenedAtOffset,
    required this.type,
    this.value,
  });

  final String episodeId;
  final DateTime happenedAt;
  final int happenedAtOffset;
  final EpisodeEventType type;
  final String? value;

  Moment get moment => Moment(happenedAt, happenedAtOffset);
}

class EpisodePart extends ChildRecord {
  const EpisodePart({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.episodeId,
    required this.part,
  });

  final String episodeId;
  final BodyPart part;
}

class AidGiven extends ChildRecord {
  const AidGiven({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.episodeId,
    this.planItemId,
    this.freeText,
    this.actualAmount,
    required this.givenAt,
    required this.givenAtOffset,
    this.endedAt,
    this.endedAtOffset,
    this.tolerance,
    this.stopReason,
    this.afterEffects,
    this.doseAmount,
    this.doseUnit,
    this.doseConcentration,
    this.doseFlow,
    this.doseMinutes,
    this.doseDropsPerMl,
    this.productName,
    this.productCategory,
  });

  /// Името и категорията на продукта в деня на даването. Остават и когато
  /// записът се премести при дете с друг план.
  final String? productName;
  final PlanCategory? productCategory;

  /// Дозата по плана в момента на отбелязването. Не следва плана: иначе
  /// поправка в него би сменила вече даденото.
  final String? doseAmount;
  final DoseUnit? doseUnit;
  final String? doseConcentration;
  final String? doseFlow;
  final String? doseMinutes;
  final double? doseDropsPerMl;

  GivenDose get dose => GivenDose(
    amount: doseAmount,
    unit: doseUnit,
    concentration: doseConcentration,
    flow: doseFlow,
    minutes: doseMinutes,
    dropsPerMl: doseDropsPerMl,
  );

  /// Защо е спряно по-рано.
  final String? stopReason;
  final String? afterEffects;

  final String episodeId;

  /// Продукт от плана; иначе е попълнен [freeText].
  final String? planItemId;
  final String? freeText;

  /// Реално даденото, както го е написал родителят. Планът не се променя.
  final String? actualAmount;
  final DateTime givenAt;
  final int givenAtOffset;

  /// За кислород: кога е спрян.
  final DateTime? endedAt;
  final int? endedAtOffset;
  final Tolerance? tolerance;

  Moment get start => Moment(givenAt, givenAtOffset);

  Moment? get end =>
      endedAt == null ? null : Moment(endedAt!, endedAtOffset ?? givenAtOffset);
}

class DayEntry extends ChildRecord {
  const DayEntry({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.day,
    this.episodeStatus,
    this.overall,
    this.walking,
    this.speech,
    this.eating,
    this.mood,
    this.sleepHours,
    this.awakenings,
    this.note,
    this.fatigue,
    this.falls,
    this.choking,
    this.bowelMovement,
    this.vomiting,
    this.pain,
    this.statusDecision,
  });

  /// Изрично решение при различни отговори: за кои чужди отговори важи
  /// [episodeStatus] тук, като `id` на записа и отговорът в него. Ако другият
  /// после смени своя, решението отпада.
  final Map<String, EpisodeDayStatus>? statusDecision;

  final StateGrade? fatigue;

  /// Брой за деня; `null` е „няма отговор“, а не нула.
  final int? falls;
  final int? choking;
  final Answer? bowelMovement;
  final Answer? vomiting;
  final StateGrade? pain;

  final Day day;

  /// `null` значи, че родителят не е отговорил.
  final EpisodeDayStatus? episodeStatus;
  final OverallState? overall;
  final UsualLevel? walking;
  final UsualLevel? speech;
  final UsualLevel? eating;
  final UsualLevel? mood;
  final double? sleepHours;
  final int? awakenings;
  final String? note;
}

class DayState extends ChildRecord {
  const DayState({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.day,
    required this.kind,
    required this.grade,
    required this.parts,
    required this.dayParts,
  });

  final Day day;
  final StateKind kind;
  final StateGrade grade;
  final Set<BodyPart> parts;
  final Set<DayPart> dayParts;
}

class Exposure extends ChildRecord {
  const Exposure({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.day,
    required this.factor,
    this.time,
  });

  final Day day;

  /// `Factor.name` или `custom:текст`.
  final String factor;
  final ClockTime? time;
}

class PlanItem extends ChildRecord {
  const PlanItem({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.role,
    required this.category,
    required this.name,
    this.amount,
    this.unit,
    this.concentration,
    this.route,
    required this.times,
    this.whenToGive,
    this.repeatRule,
    this.prescribedBy,
    this.brandAndBatch,
    this.cbdType,
    this.food,
    this.flow,
    this.minutes,
    this.oxygenDevice,
    this.oxygenSource,
    required this.reminder,
    this.startedOn,
    this.endedOn,
    this.form,
    this.dropsPerMl,
    this.expiresOn,
    this.amountsByTime,
    this.weekdays,
    this.doNotStopAbruptly = false,
    this.continuesId,
  });

  /// Спреният продукт, който този започва отново. Без връзка в базата, за да
  /// не пречи редът при внасяне.
  final String? continuesId;

  /// Лекарят е казал да не се спира внезапно.
  final bool doNotStopAbruptly;

  /// Лекарствена форма, свободен текст.
  final String? form;

  /// От опаковката. С него не се смята доза.
  final double? dropsPerMl;

  /// Срок на годност.
  final Day? expiresOn;

  /// Количество за всеки от [times]; `null` значи, че [amount] е за всички.
  final Map<ClockTime, String>? amountsByTime;

  /// Дни от седмицата, 1 = понеделник; `null` или празно значи всеки ден.
  final Set<int>? weekdays;

  /// Количеството за приема в [time], както е въведено.
  String? amountAt(ClockTime? time) => amountsByTime?[time] ?? amount;

  /// В срок ли е планът и пада ли се [day] в избраните дни.
  bool isDueOn(Day day) =>
      isActiveOn(day) &&
      (weekdays == null ||
          weekdays!.isEmpty ||
          weekdays!.contains(day.weekday));

  final PlanRole role;
  final PlanCategory category;
  final String name;

  /// Текст, както е въведен. С него не се смята.
  final String? amount;
  final DoseUnit? unit;
  final String? concentration;
  final GivingRoute? route;
  final List<ClockTime> times;
  final String? whenToGive;
  final String? repeatRule;
  final String? prescribedBy;
  final String? brandAndBatch;
  final CbdType? cbdType;
  final FoodRule? food;

  /// Дебит на кислорода в л/мин, текст.
  final String? flow;
  final String? minutes;
  final OxygenDevice? oxygenDevice;
  final OxygenSource? oxygenSource;
  final bool reminder;
  final Day? startedOn;

  /// Първият ден, в който вече не се дава.
  final Day? endedOn;

  bool isActiveOn(Day day) =>
      !isDeleted &&
      (startedOn == null || startedOn! <= day) &&
      (endedOn == null || day < endedOn!);
}

class PlanChange extends ChildRecord {
  const PlanChange({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.planItemId,
    required this.changedOn,
    required this.type,
    this.before,
    this.after,
    this.reason,
    this.previous,
  });

  /// Продуктът отпреди промяната като JSON; пише и чете го само планът.
  final String? previous;

  final String planItemId;
  final Day changedOn;
  final PlanChangeType type;
  final String? before;
  final String? after;
  final String? reason;
}

/// Снимка на дозата за едно даване.
class GivenDose {
  const GivenDose({
    this.amount,
    this.unit,
    this.concentration,
    this.flow,
    this.minutes,
    this.dropsPerMl,
  });

  GivenDose.of(PlanItem item, [ClockTime? time])
    : amount = item.amountAt(time),
      unit = item.unit,
      concentration = item.concentration,
      flow = item.flow,
      minutes = item.minutes,
      dropsPerMl = item.unit == DoseUnit.drops ? item.dropsPerMl : null;

  final String? amount;
  final DoseUnit? unit;
  final String? concentration;

  /// За кислород.
  final String? flow;
  final String? minutes;

  /// Само за доза в капки: без него „5 капки“ не казва колко е дадено.
  final double? dropsPerMl;

  bool get isEmpty =>
      amount == null &&
      unit == null &&
      concentration == null &&
      flow == null &&
      minutes == null &&
      dropsPerMl == null;
}

class Intake extends ChildRecord {
  const Intake({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    required this.planItemId,
    required this.day,
    this.plannedTime,
    required this.status,
    this.takenAt,
    this.takenAtOffset,
    this.actualAmount,
    this.missedReason,
    this.givenBy,
    this.doseAmount,
    this.doseUnit,
    this.doseConcentration,
    this.doseFlow,
    this.doseMinutes,
    this.doseDropsPerMl,
  });

  /// Дозата по плана в момента на отбелязването. Не следва плана: иначе
  /// поправка в него би сменила вече даденото.
  final String? doseAmount;
  final DoseUnit? doseUnit;
  final String? doseConcentration;
  final String? doseFlow;
  final String? doseMinutes;
  final double? doseDropsPerMl;

  GivenDose get dose => GivenDose(
    amount: doseAmount,
    unit: doseUnit,
    concentration: doseConcentration,
    flow: doseFlow,
    minutes: doseMinutes,
    dropsPerMl: doseDropsPerMl,
  );

  final String? missedReason;
  final String? givenBy;

  final String planItemId;
  final Day day;

  /// `null`, когато продуктът няма час („през деня“).
  final ClockTime? plannedTime;
  final IntakeStatus status;
  final DateTime? takenAt;
  final int? takenAtOffset;
  final String? actualAmount;
}

/// Измерване, проява, умение, процедура или посещение в даден ден.
class Observation extends ChildRecord {
  const Observation({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    this.episodeId,
    this.planItemId,
    required this.day,
    this.time,
    required this.kind,
    this.numericValue,
    this.grade,
    this.endedOn,
    this.description,
    this.anaesthesia,
    this.hadComplications,
    this.complications,
  });

  /// За процедура: имало ли е упойка или седация.
  final Answer? anaesthesia;

  /// `null` е „не е отговорено“, а не „нямаше усложнения“.
  final Answer? hadComplications;
  final String? complications;

  final String? episodeId;

  /// Продуктът, с който родителят я свързва, например страничен ефект.
  final String? planItemId;
  final Day day;
  final ClockTime? time;
  final ObservationKind kind;

  /// В мярката на [kind].
  final double? numericValue;
  final StateGrade? grade;

  /// Последният ден, в който я е имало.
  final Day? endedOn;
  final String? description;
}

/// Описание на видео или снимка. Самият файл е извън базата.
class Attachment extends ChildRecord {
  const Attachment({
    required super.id,
    required super.childId,
    required super.createdAt,
    required super.updatedAt,
    required super.revision,
    required super.deviceId,
    super.author,
    super.deletedAt,
    this.episodeId,
    this.planItemId,
    required this.kind,
    required this.fileName,
    required this.byteSize,
    this.durationSeconds,
    required this.takenAt,
    required this.takenAtOffset,
  });

  final String? episodeId;
  final String? planItemId;
  final AttachmentKind kind;

  /// Само името, без папка.
  final String fileName;
  final int byteSize;
  final int? durationSeconds;
  final DateTime takenAt;
  final int takenAtOffset;

  Moment get taken => Moment(takenAt, takenAtOffset);
}

/// Какво е пишело в запис преди една промяна. Не се редактира.
class RecordChange {
  const RecordChange({
    required this.id,
    required this.childId,
    required this.changedTable,
    required this.recordId,
    required this.changedAt,
    required this.deviceId,
    this.author,
    required this.before,
    this.fromImport = false,
  });

  final String id;
  final String childId;

  /// Име на таблица и `id` на запис в нея.
  final String changedTable;
  final String recordId;
  final DateTime changedAt;
  final String deviceId;
  final String? author;

  /// Име на колона и старата ѝ стойност, както е в SQLite. Колона
  /// `deleted_at` значи изтриване (преди е `null`) или връщане.
  final Map<String, Object?> before;

  /// Версия, отпаднала при внасяне, а не поправка на човек. Пише го само
  /// сливането.
  final bool fromImport;
}
