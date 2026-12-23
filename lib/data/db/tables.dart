// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/models.dart';
import 'converters.dart';

// Няма ON DELETE CASCADE: изтриването е отметка, а INSERT OR REPLACE при
// сливане би изтрил всичко на детето.

/// Общите полета на всеки запис.
abstract class RecordTable extends Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer().map(const UtcConverter())();
  IntColumn get updatedAt => integer().map(const UtcConverter())();
  IntColumn get revision => integer()();
  TextColumn get deviceId => text()();
  TextColumn get author => text().nullable()();
  IntColumn get deletedAt => integer().map(const UtcConverter()).nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Запис, който принадлежи на дете.
abstract class ChildRecordTable extends RecordTable {
  TextColumn get childId => text().references(Children, #id)();
}

@UseRowClass(Child)
class Children extends RecordTable {
  TextColumn get name => text()();
  TextColumn get birthDate => text().map(const DayConverter())();
  TextColumn get variant => text().nullable()();
  IntColumn get avatarColor => integer()();
  TextColumn get epilepsy => textEnum<Answer>().nullable()();
  IntColumn get qtcMs => integer().nullable()();
  TextColumn get qtcDate => text().map(const DayConverter()).nullable()();
  TextColumn get apnea => textEnum<Answer>().nullable()();
  TextColumn get anaesthesia => text().nullable()();
  TextColumn get allergies => text().nullable()();
  TextColumn get contacts => text().nullable()();
  TextColumn get doctorPlan => text().nullable()();
  TextColumn get selectedFactors =>
      text().map(const StringsConverter()).nullable()();
  TextColumn get origin =>
      textEnum<ChildOrigin>().withDefault(const Constant('own'))();
  TextColumn get archiveDate => text().map(const DayConverter()).nullable()();
  IntColumn get consentConfirmedAt =>
      integer().map(const UtcConverter()).nullable()();
  TextColumn get usualEpisode => text().nullable()();
  TextColumn get calming => text().nullable()();
  TextColumn get feeding => text().nullable()();
  TextColumn get enabledDetails =>
      text().map(const StringsConverter()).withDefault(const Constant('[]'))();
  TextColumn get doNotGive => text().nullable()();
  TextColumn get contactList =>
      text().map(const ContactsConverter()).withDefault(const Constant('[]'))();
  TextColumn get doctorPlanChangedOn =>
      text().map(const DayConverter()).nullable()();
}

@UseRowClass(Episode)
@TableIndex(name: 'episodes_child_start', columns: {#childId, #startedAt})
class Episodes extends ChildRecordTable {
  IntColumn get startedAt => integer().map(const UtcConverter())();
  IntColumn get startedAtOffset => integer()();
  TextColumn get startPrecision => textEnum<StartPrecision>()();
  IntColumn get endedAt => integer().map(const UtcConverter()).nullable()();
  IntColumn get endedAtOffset => integer().nullable()();
  TextColumn get ending => textEnum<EpisodeEnding>().nullable()();
  TextColumn get type => textEnum<EpisodeType>()();
  TextColumn get severity => textEnum<Severity>().nullable()();
  BoolColumn get pain => boolean().nullable()();
  BoolColumn get breathing => boolean().nullable()();
  TextColumn get seizureOpinion => textEnum<Answer>().nullable()();
  TextColumn get aidEffect => textEnum<AidEffect>().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get beforeAnswer => textEnum<BeforeAnswer>().nullable()();
  TextColumn get endPrecision => textEnum<EndPrecision>().nullable()();
  TextColumn get ownType => text().nullable()();
  IntColumn get approximateCount => integer().nullable()();

  // Отложена проверка: двата пристъпа може да се внесат в произволен ред.
  TextColumn get continuesEpisodeId =>
      text().nullable().references(Episodes, #id, initiallyDeferred: true)();
  TextColumn get joinedIntoId =>
      text().nullable().references(Episodes, #id, initiallyDeferred: true)();

  // Без връзка в базата: другото дете може да е изтрито или извън архива.
  TextColumn get movedToId => text().nullable()();
  TextColumn get place => textEnum<Place>().nullable()();
  TextColumn get doctorConfirmed => textEnum<Answer>().nullable()();
  TextColumn get responds => textEnum<Answer>().nullable()();
  TextColumn get colourChange => textEnum<Answer>().nullable()();
  TextColumn get breathingPause => textEnum<Answer>().nullable()();
  TextColumn get stridor => textEnum<Answer>().nullable()();
  TextColumn get swallowing => textEnum<Answer>().nullable()();
  TextColumn get backToUsual => textEnum<Answer>().nullable()();
}

@UseRowClass(EpisodeEvent)
@TableIndex(name: 'episode_events_episode', columns: {#episodeId, #happenedAt})
@TableIndex(name: 'episode_events_child', columns: {#childId})
class EpisodeEvents extends ChildRecordTable {
  TextColumn get episodeId => text().references(Episodes, #id)();
  IntColumn get happenedAt => integer().map(const UtcConverter())();
  IntColumn get happenedAtOffset => integer()();
  TextColumn get type => textEnum<EpisodeEventType>()();
  TextColumn get value => text().nullable()();
}

@UseRowClass(EpisodePart)
@TableIndex(name: 'episode_parts_episode', columns: {#episodeId})
@TableIndex(name: 'episode_parts_child', columns: {#childId})
class EpisodeParts extends ChildRecordTable {
  TextColumn get episodeId => text().references(Episodes, #id)();
  TextColumn get part => textEnum<BodyPart>()();
}

/// Дозата по плана в момента на отбелязването.
mixin DoseColumns on Table {
  TextColumn get doseAmount => text().nullable()();
  TextColumn get doseUnit => textEnum<DoseUnit>().nullable()();
  TextColumn get doseConcentration => text().nullable()();
  TextColumn get doseFlow => text().nullable()();
  TextColumn get doseMinutes => text().nullable()();
  RealColumn get doseDropsPerMl => real().nullable()();
}

@UseRowClass(AidGiven)
@TableIndex(name: 'aid_given_episode', columns: {#episodeId})
@TableIndex(name: 'aid_given_child', columns: {#childId, #givenAt})
class AidGivenTable extends ChildRecordTable with DoseColumns {
  @override
  String get tableName => 'aid_given';

  TextColumn get episodeId => text().references(Episodes, #id)();
  TextColumn get planItemId => text().references(PlanItems, #id).nullable()();
  TextColumn get freeText => text().nullable()();
  TextColumn get actualAmount => text().nullable()();
  IntColumn get givenAt => integer().map(const UtcConverter())();
  IntColumn get givenAtOffset => integer()();
  IntColumn get endedAt => integer().map(const UtcConverter()).nullable()();
  IntColumn get endedAtOffset => integer().nullable()();
  TextColumn get tolerance => textEnum<Tolerance>().nullable()();
  TextColumn get stopReason => text().nullable()();
  TextColumn get afterEffects => text().nullable()();
  TextColumn get productName => text().nullable()();
  TextColumn get productCategory => textEnum<PlanCategory>().nullable()();
}

/// Индексът по ден не е уникален: след сливане двама родители може да имат
/// по един запис за същия ден.
@UseRowClass(DayEntry)
@TableIndex(name: 'day_entries_child_day', columns: {#childId, #day})
class DayEntries extends ChildRecordTable {
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get episodeStatus => textEnum<EpisodeDayStatus>().nullable()();
  TextColumn get overall => textEnum<OverallState>().nullable()();
  TextColumn get walking => textEnum<UsualLevel>().nullable()();
  TextColumn get speech => textEnum<UsualLevel>().nullable()();
  TextColumn get eating => textEnum<UsualLevel>().nullable()();
  TextColumn get mood => textEnum<UsualLevel>().nullable()();
  RealColumn get sleepHours => real().nullable()();
  IntColumn get awakenings => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get fatigue => textEnum<StateGrade>().nullable()();
  IntColumn get falls => integer().nullable()();
  IntColumn get choking => integer().nullable()();
  TextColumn get bowelMovement => textEnum<Answer>().nullable()();
  TextColumn get vomiting => textEnum<Answer>().nullable()();
  TextColumn get pain => textEnum<StateGrade>().nullable()();
  TextColumn get statusDecision =>
      text().map(const StatusDecisionConverter()).nullable()();
}

@UseRowClass(DayState)
@TableIndex(name: 'day_states_child_day', columns: {#childId, #day})
class DayStates extends ChildRecordTable {
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get kind => textEnum<StateKind>()();
  TextColumn get grade => textEnum<StateGrade>()();
  TextColumn get parts => text().map(bodyPartsConverter)();
  TextColumn get dayParts => text().map(dayPartsConverter)();
}

@UseRowClass(Exposure)
@TableIndex(name: 'exposures_child_day', columns: {#childId, #day})
class Exposures extends ChildRecordTable {
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get factor => text()();
  TextColumn get time => text().map(const ClockTimeConverter()).nullable()();
}

@UseRowClass(PlanItem)
@TableIndex(name: 'plan_items_child', columns: {#childId})
class PlanItems extends ChildRecordTable {
  TextColumn get role => textEnum<PlanRole>()();
  TextColumn get category => textEnum<PlanCategory>()();
  TextColumn get name => text()();
  TextColumn get amount => text().nullable()();
  TextColumn get unit => textEnum<DoseUnit>().nullable()();
  TextColumn get concentration => text().nullable()();
  TextColumn get route => textEnum<GivingRoute>().nullable()();
  TextColumn get times => text().map(const ClockTimesConverter())();
  TextColumn get whenToGive => text().nullable()();
  TextColumn get repeatRule => text().nullable()();
  TextColumn get prescribedBy => text().nullable()();
  TextColumn get brandAndBatch => text().nullable()();
  TextColumn get cbdType => textEnum<CbdType>().nullable()();
  TextColumn get food => textEnum<FoodRule>().nullable()();
  TextColumn get flow => text().nullable()();
  TextColumn get minutes => text().nullable()();
  TextColumn get oxygenDevice => textEnum<OxygenDevice>().nullable()();
  TextColumn get oxygenSource => textEnum<OxygenSource>().nullable()();
  BoolColumn get reminder => boolean()();
  TextColumn get startedOn => text().map(const DayConverter()).nullable()();
  TextColumn get endedOn => text().map(const DayConverter()).nullable()();
  TextColumn get form => text().nullable()();
  RealColumn get dropsPerMl => real().nullable()();
  TextColumn get expiresOn => text().map(const DayConverter()).nullable()();
  TextColumn get amountsByTime =>
      text().map(const AmountsByTimeConverter()).nullable()();
  TextColumn get weekdays => text().map(const WeekdaysConverter()).nullable()();
  BoolColumn get doNotStopAbruptly =>
      boolean().withDefault(const Constant(false))();
  TextColumn get continuesId => text().nullable()();
}

@UseRowClass(PlanChange)
@TableIndex(name: 'plan_changes_child', columns: {#childId, #changedOn})
@TableIndex(name: 'plan_changes_item', columns: {#planItemId})
class PlanChanges extends ChildRecordTable {
  TextColumn get planItemId => text().references(PlanItems, #id)();
  TextColumn get changedOn => text().map(const DayConverter())();
  TextColumn get type => textEnum<PlanChangeType>()();
  TextColumn get before => text().nullable()();
  TextColumn get after => text().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get previous => text().nullable()();
}

@UseRowClass(Intake)
@TableIndex(name: 'intakes_child_day', columns: {#childId, #day})
@TableIndex(name: 'intakes_item_day', columns: {#planItemId, #day})
class Intakes extends ChildRecordTable with DoseColumns {
  TextColumn get planItemId => text().references(PlanItems, #id)();
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get plannedTime =>
      text().map(const ClockTimeConverter()).nullable()();
  TextColumn get status => textEnum<IntakeStatus>()();
  IntColumn get takenAt => integer().map(const UtcConverter()).nullable()();
  IntColumn get takenAtOffset => integer().nullable()();
  TextColumn get actualAmount => text().nullable()();
  TextColumn get missedReason => text().nullable()();
  TextColumn get givenBy => text().nullable()();
}

@UseRowClass(Observation)
@TableIndex(name: 'observations_child_day', columns: {#childId, #day})
@TableIndex(name: 'observations_episode', columns: {#episodeId})
@TableIndex(name: 'observations_item', columns: {#planItemId})
class Observations extends ChildRecordTable {
  TextColumn get episodeId => text().references(Episodes, #id).nullable()();
  TextColumn get planItemId => text().references(PlanItems, #id).nullable()();
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get time => text().map(const ClockTimeConverter()).nullable()();
  TextColumn get kind => textEnum<ObservationKind>()();
  RealColumn get numericValue => real().nullable()();
  TextColumn get grade => textEnum<StateGrade>().nullable()();
  TextColumn get endedOn => text().map(const DayConverter()).nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get anaesthesia => textEnum<Answer>().nullable()();
  TextColumn get hadComplications => textEnum<Answer>().nullable()();
  TextColumn get complications => text().nullable()();
}

@UseRowClass(Attachment)
@TableIndex(name: 'attachments_child', columns: {#childId, #takenAt})
@TableIndex(name: 'attachments_episode', columns: {#episodeId})
@TableIndex(name: 'attachments_item', columns: {#planItemId})
class Attachments extends ChildRecordTable {
  TextColumn get episodeId => text().references(Episodes, #id).nullable()();
  TextColumn get planItemId => text().references(PlanItems, #id).nullable()();
  TextColumn get kind => textEnum<AttachmentKind>()();
  TextColumn get fileName => text()();
  IntColumn get byteSize => integer()();
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get takenAt => integer().map(const UtcConverter())();
  IntColumn get takenAtOffset => integer()();
}

/// История на поправките. Пише я само `RecordRepository`.
@UseRowClass(RecordChange)
@TableIndex(name: 'record_changes_record', columns: {#recordId, #changedAt})
@TableIndex(name: 'record_changes_child', columns: {#childId})
class RecordChanges extends Table {
  TextColumn get id => text()();
  TextColumn get childId => text().references(Children, #id)();
  TextColumn get changedTable => text()();
  TextColumn get recordId => text()();
  IntColumn get changedAt => integer().map(const UtcConverter())();
  TextColumn get deviceId => text()();
  TextColumn get author => text().nullable()();
  TextColumn get before => text().map(const JsonMapConverter())();
  BoolColumn get fromImport => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Белег за окончателно изтрито свое дете: само номерът му и кога. Без него
/// по-стар архив би върнал детето. Няма връзка към `children`.
@DataClassName('DeletedChild')
class DeletedChildren extends Table {
  TextColumn get id => text()();
  IntColumn get deletedAt => integer().map(const UtcConverter())();

  @override
  Set<Column> get primaryKey => {id};
}

/// Дребни неща само за този телефон, които не са за нешифрования файл с
/// настройките. Не влизат в архива и сливането.
class LocalValues extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
