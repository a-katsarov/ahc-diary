// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:io';
import 'dart:ui' show Size;

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/children/children_routes.dart';
import 'package:ahc_diary/features/daily/daily_routes.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/details_routes.dart';
import 'package:ahc_diary/features/details/photo_camera.dart';
import 'package:ahc_diary/features/details/photo_service.dart';
import 'package:ahc_diary/features/doctor/doctor_routes.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/episode/episode_actions.dart';
import 'package:ahc_diary/features/episode/episode_routes.dart';
import 'package:ahc_diary/features/reports/reports_routes.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:ahc_diary/features/video/video_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../features/details/details_support.dart' show FakePhotoCamera;
import '../features/video/video_fakes.dart';
import 'pump_app.dart';
import 'records.dart' show at;

final _photo = File('test/fixtures/photo.png').readAsBytesSync();

/// Дневник, в който всеки екран има какво да покаже: две деца, пациент,
/// лечение, пристъпи, подробности, снимка и видео. Всичко е измислено и е на
/// езика на екрана, за да личи останал текст на другия.
class FilledDiary {
  FilledDiary(this.diary, this.screens);

  final TestDiary diary;

  /// Адрес по име за съобщението при грешка.
  final Map<String, String> screens;
}

Future<FilledDiary> pumpFilledDiary(
  WidgetTester tester, {
  required AppLanguage language,
  required ThemeChoice theme,
  required double textScale,
  required Size size,
  List<Override> overrides = const [],
}) async {
  String t(String bg, String en) => language == AppLanguage.bulgarian ? bg : en;
  final store = MemoryVideoStore();
  VideoPlayerPlatform.instance = FakeVideoPlatform();
  final diary = await pumpDiary(
    tester,
    language: language,
    theme: theme,
    textScale: textScale,
    size: size,
    children: [t('Примерно', 'Example'), t('Второ', 'Second')],
    overrides: [
      ...videoOverrides(store),
      photoCameraProvider.overrideWithValue(FakePhotoCamera.new),
      photoBytesProvider.overrideWith((ref, id) => _photo),
      ...overrides,
    ],
  );
  final read = diary.container.read;
  final children = read(childrenRepositoryProvider);
  final plan = read(planItemsRepositoryProvider);
  final episodes = read(episodesRepositoryProvider);
  final actions = read(episodeActionsProvider);
  final observations = read(observationsRepositoryProvider);
  final attachments = read(attachmentsRepositoryProvider);
  final entries = read(dayEntriesRepositoryProvider);
  final child = (await read(childrenProvider.future)).first.id;
  final today = Day(2026, 12, 22), past = Day(2026, 12, 18);

  await children.patch(
    child,
    ChildrenCompanion(
      variant: Value(t('примерен вариант', 'example variant')),
      epilepsy: const Value(Answer.yes),
      qtcMs: const Value(430),
      qtcDate: Value(Day(2026, 11, 3)),
      apnea: const Value(Answer.unknown),
      anaesthesia: Value(t('Измислена бележка.', 'A made-up note.')),
      allergies: Value(t('измислена алергия', 'a made-up allergy')),
      doctorPlan: Value(t('Измислен план.', 'A made-up plan.')),
      doctorPlanChangedOn: Value(past),
      usualEpisode: Value(t('Обичаен ход.', 'The usual course.')),
      calming: Value(t('Тиха стая.', 'A quiet room.')),
      feeding: Value(t('Само седнало.', 'Only when seated.')),
      doNotGive: Value(t('Измислено средство', 'A made-up product')),
      contactList: Value([
        EmergencyContact(name: t('Баба', 'Grandma'), phone: '0000 000 000'),
      ]),
      enabledDetails: Value([for (final d in Detail.values) d.name]),
      selectedFactors: Value([
        Factor.water.name,
        Factor.noise.name,
        'custom:${t('Свой фактор', 'Own factor')}',
      ]),
    ),
  );

  Future<String> product(
    String name, {
    PlanRole role = PlanRole.ongoing,
    PlanCategory category = PlanCategory.medicine,
    List<ClockTime> times = const [],
    Day? until,
  }) => plan.add(
    PlanItemsCompanion(
      childId: Value(child),
      role: Value(role),
      category: Value(category),
      name: Value(name),
      amount: const Value('2'),
      unit: const Value(DoseUnit.ml),
      concentration: const Value('5 mg/ml'),
      route: const Value(GivingRoute.mouth),
      times: Value(times),
      prescribedBy: Value(t('д-р Измислен', 'Dr Made-up')),
      brandAndBatch: Value(t('партида 1', 'batch 1')),
      form: Value(t('разтвор', 'solution')),
      expiresOn: Value(Day(2027, 1, 5)),
      startedOn: Value(Day(2026, 10, 1)),
      endedOn: Value(until),
      reminder: const Value(true),
    ),
  );
  final ongoing = await product(
    t('Продукт едно', 'Product one'),
    times: const [ClockTime(8, 0), ClockTime(20, 0)],
  );
  final cbd = await product(
    t('Продукт две', 'Product two'),
    category: PlanCategory.cbd,
    times: const [ClockTime(8, 0)],
  );
  final stopped = await product(
    t('Продукт три', 'Product three'),
    times: const [ClockTime(12, 0)],
    until: Day(2026, 12, 1),
  );
  final rescue = await product(
    t('Помощ едно', 'Rescue one'),
    role: PlanRole.duringEpisode,
  );
  final oxygen = await plan.add(
    PlanItemsCompanion(
      childId: Value(child),
      role: const Value(PlanRole.duringEpisode),
      category: const Value(PlanCategory.oxygen),
      name: Value(t('Кислород', 'Oxygen')),
      flow: const Value('8'),
      minutes: const Value('15'),
      times: const Value([]),
      reminder: const Value(false),
    ),
  );
  await plan.patch(ongoing, const PlanItemsCompanion(amount: Value('3')));
  final intakes = read(intakesRepositoryProvider);
  for (final (day, time, status) in [
    (today, 8, IntakeStatus.given),
    (past, 8, IntakeStatus.given),
    (past, 20, IntakeStatus.missed),
  ]) {
    final missed = status == IntakeStatus.missed;
    await intakes.add(
      IntakesCompanion(
        childId: Value(child),
        planItemId: Value(ongoing),
        day: Value(day),
        plannedTime: Value(ClockTime(time, 0)),
        status: Value(status),
        missedReason: Value(missed ? t('повръщаше', 'was vomiting') : null),
        givenBy: Value(missed ? null : t('Баба', 'Grandma')),
      ),
    );
  }

  final first = await actions.start(
    child,
    at('2026-12-18', '10:00'),
    end: at('2026-12-18', '11:00'),
    type: EpisodeType.plegia,
    parts: {BodyPart.leftArm, BodyPart.leftLeg},
  );
  final done = await actions.start(
    child,
    at('2026-12-18', '13:00'),
    end: at('2026-12-18', '14:30'),
    type: EpisodeType.other,
    parts: {BodyPart.rightArm},
  );
  await episodes.patch(
    done,
    EpisodesCompanion(
      continuesEpisodeId: Value(first),
      ownType: Value(t('свой вид', 'own type')),
      severity: const Value(Severity.moderate),
      approximateCount: const Value(4),
      responds: const Value(Answer.no),
      colourChange: const Value(Answer.yes),
      stridor: const Value(Answer.unknown),
      place: const Value(Place.away),
      doctorConfirmed: const Value(Answer.no),
      backToUsual: const Value(Answer.yes),
      ending: const Value(EpisodeEnding.withSleep),
      seizureOpinion: const Value(Answer.no),
      aidEffect: const Value(AidEffect.eased),
      note: Value(t('Измислена бележка.', 'A made-up note.')),
    ),
  );
  final given = at('2026-12-18', '13:05'), stop = at('2026-12-18', '13:20');
  await episodes.aid.add(
    AidGivenTableCompanion(
      childId: Value(child),
      episodeId: Value(done),
      planItemId: Value(oxygen),
      actualAmount: const Value('8'),
      givenAt: Value(given.utc),
      givenAtOffset: Value(given.offsetMinutes),
      endedAt: Value(stop.utc),
      endedAtOffset: Value(stop.offsetMinutes),
      tolerance: const Value(Tolerance.partly),
      stopReason: Value(t('пристъпът свърши', 'the episode ended')),
      afterEffects: Value(t('кашлица', 'cough')),
    ),
  );
  await episodes.aid.add(
    AidGivenTableCompanion(
      childId: Value(child),
      episodeId: Value(done),
      planItemId: Value(rescue),
      givenAt: Value(stop.utc),
      givenAtOffset: Value(stop.offsetMinutes),
    ),
  );
  final live = await actions.start(
    child,
    at('2026-12-22', '14:00'),
    type: EpisodeType.seizure,
    parts: {BodyPart.leftArm},
  );
  await actions.switchSides(live);
  await actions.startSign(live, EpisodeEventType.breathing);

  Future<String> attach(
    AttachmentKind kind, {
    String? episode,
    String? item,
  }) async {
    final (:fileName, :byteSize) = await store.save(File('/tmp/none'));
    return attachments.add(
      AttachmentsCompanion(
        childId: Value(child),
        episodeId: Value(episode),
        planItemId: Value(item),
        kind: Value(kind),
        fileName: Value(fileName),
        byteSize: Value(byteSize),
        durationSeconds: Value(kind == AttachmentKind.video ? 65 : null),
        takenAt: Value(given.utc),
        takenAtOffset: Value(given.offsetMinutes),
      ),
    );
  }

  final video = await attach(AttachmentKind.video, episode: done);
  final photo = await attach(AttachmentKind.photo, item: ongoing);

  for (final day in [past, today]) {
    await entries.save(
      child,
      day,
      DayEntriesCompanion(
        episodeStatus: const Value(EpisodeDayStatus.mayHaveMissed),
        overall: const Value(OverallState.slightlyWorse),
        walking: const Value(UsualLevel.worse),
        sleepHours: const Value(8.5),
        awakenings: const Value(2),
        fatigue: const Value(StateGrade.moderate),
        falls: const Value(2),
        choking: const Value(1),
        vomiting: const Value(Answer.no),
        note: Value(t('Измислена бележка.', 'A made-up note.')),
      ),
    );
    await read(dayStatesRepositoryProvider).save(
      child,
      day,
      StateKind.weakness,
      grade: StateGrade.mild,
      parts: const {BodyPart.leftArm},
      dayParts: const {DayPart.evening},
    );
  }
  await entries.save(
    child,
    past,
    const DayEntriesCompanion(sleepHours: Value(9)),
  );
  await read(exposuresRepositoryProvider).add(
    ExposuresCompanion(
      childId: Value(child),
      day: Value(past),
      factor: Value(Factor.noise.name),
    ),
  );

  Future<String> observe(
    ObservationKind kind, {
    String? text,
    double? value,
    Answer? complications,
  }) => observations.add(
    ObservationsCompanion(
      childId: Value(child),
      kind: Value(kind),
      day: Value(past),
      time: const Value(ClockTime(9, 15)),
      description: Value(text),
      numericValue: Value(value),
      grade: Value(kind == ObservationKind.symptom ? StateGrade.mild : null),
      planItemId: Value(kind == ObservationKind.symptom ? ongoing : null),
      anaesthesia: Value(complications),
      hadComplications: Value(complications),
    ),
  );
  final symptom = await observe(
    ObservationKind.symptom,
    text: t('Обрив', 'Rash'),
  );
  final temperature = await observe(ObservationKind.temperature, value: 38.7);
  await observations.patch(
    temperature,
    const ObservationsCompanion(numericValue: Value(37.8)),
  );
  final procedure = await observe(
    ObservationKind.procedure,
    text: t('Измислена процедура', 'A made-up procedure'),
    complications: Answer.yes,
  );
  final skill = await observe(
    ObservationKind.skillGained,
    text: t('Качва стълби', 'Climbs stairs'),
  );

  const patient = 'patient-1', patientSymptom = 'patient-symptom';
  final stamp = DateTime.utc(2026, 12, 20);
  await children.writeAsIs(
    ChildrenCompanion.insert(
      id: patient,
      createdAt: stamp,
      updatedAt: stamp,
      revision: 1,
      deviceId: 'other',
      name: t('Пациент', 'Patient'),
      birthDate: Day(2020, 1, 1),
      avatarColor: 0,
      origin: const Value(ChildOrigin.patient),
      archiveDate: Value(Day(2026, 12, 20)),
    ),
  );
  final started = at('2026-12-18', '10:00'), ended = at('2026-12-18', '11:00');
  await episodes.writeAsIs(
    EpisodesCompanion.insert(
      id: 'patient-episode',
      childId: patient,
      createdAt: stamp,
      updatedAt: stamp,
      revision: 1,
      deviceId: 'other',
      startedAt: started.utc,
      startedAtOffset: started.offsetMinutes,
      startPrecision: StartPrecision.approximate,
      endedAt: Value(ended.utc),
      endedAtOffset: Value(ended.offsetMinutes),
      type: EpisodeType.dystonia,
      pain: const Value(true),
      note: Value(t('Измислена бележка.', 'A made-up note.')),
    ),
  );
  await observations.writeAsIs(
    ObservationsCompanion.insert(
      id: patientSymptom,
      childId: patient,
      createdAt: stamp,
      updatedAt: stamp,
      revision: 1,
      deviceId: 'other',
      day: past,
      kind: ObservationKind.symptom,
      description: Value(t('Обрив', 'Rash')),
    ),
  );
  await tester.pumpAndSettle();

  return FilledDiary(diary, {
    'днес': TodayRoutes.today,
    'текущ пристъп': EpisodeRoutes.liveOf(live),
    'въпроси след пристъпа': EpisodeRoutes.questions(done),
    'подробности за пристъп': EpisodeRoutes.details(done),
    'подробности за текущ пристъп': EpisodeRoutes.details(live),
    'минал пристъп': EpisodeRoutes.past,
    'дневен запис': DailyRoutes.entry(),
    'минал дневен запис': DailyRoutes.entry(past),
    'справки': ReportsRoutes.reports,
    'ден': ReportsRoutes.day(past),
    'отчет': ReportsRoutes.doctorReport,
    'лечение': TreatmentRoutes.treatment,
    'продукт': TreatmentRoutes.edit(ongoing),
    'продукт CBD': TreatmentRoutes.edit(cbd),
    'спрян продукт': TreatmentRoutes.edit(stopped),
    'помощ при пристъп': TreatmentRoutes.edit(rescue),
    'кислород': TreatmentRoutes.edit(oxygen),
    'приеми': TreatmentRoutes.intakes(),
    'приеми за минал ден': TreatmentRoutes.intakes(past),
    'спешна карта': EmergencyRoutes.card,
    'данни за картата': EmergencyRoutes.edit,
    'телефони за картата': EmergencyRoutes.contacts,
    'приеми в един час': SettingsRoutes.doseHour(today, const ClockTime(20, 0)),
    'фактори': SettingsRoutes.factors(child),
    'снимане на видео': VideoRoutes.record(live),
    'видео': VideoRoutes.play(video),
    'пациенти': DoctorRoutes.patients,
    'пациент': DoctorRoutes.patient(patient),
    'справки на пациент': ReportsRoutes.reportsFor(patient),
    'ден на пациент': ReportsRoutes.day(past, childId: patient),
    'отчет за пациент': ReportsRoutes.doctorReportFor(patient),
    'подробности': DetailsRoutes.details,
    'подробности на пациент': DetailsRoutes.detailsFor(patient),
    'избор на подробности': DetailsRoutes.settings(child),
    for (final detail in const [
      Detail.temperature,
      Detail.symptom,
      Detail.skill,
      Detail.procedure,
      Detail.test,
      Detail.visit,
    ])
      'ново: ${detail.name}': DetailsRoutes.add(child, detail),
    'проява': DetailsRoutes.edit(symptom),
    'измерване': DetailsRoutes.edit(temperature),
    'процедура': DetailsRoutes.edit(procedure),
    'умение': DetailsRoutes.edit(skill),
    'проява на пациент': DetailsRoutes.edit(patientSymptom),
    'история на измерване': DetailsRoutes.history(
      child,
      'observations',
      temperature,
    ),
    'история на пристъп': DetailsRoutes.history(child, 'episodes', done),
    'история на продукт': DetailsRoutes.history(child, 'plan_items', ongoing),
    'история на деня': DetailsRoutes.dayHistory(child, past),
    'снимане на опаковка': DetailsRoutes.takePhoto(child, ongoing),
    'снимка на опаковка': DetailsRoutes.photo(photo),
    'деца': ChildrenRoutes.list,
    'дете': ChildrenRoutes.edit(child),
  });
}
