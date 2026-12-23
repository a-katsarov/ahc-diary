// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import 'package:ahc_diary/app/labels.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/app_lock.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/days_repository.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/observations_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/data/video/video_failure.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/daily_details_card.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/details_routes.dart';
import 'package:ahc_diary/features/details/observation_list.dart';
import 'package:ahc_diary/features/details/photo_camera.dart';
import 'package:ahc_diary/features/details/photo_card.dart';
import 'package:ahc_diary/features/details/photo_service.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:ahc_diary/features/details/unfilled_days_card.dart';
import 'package:ahc_diary/features/video/video_camera.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import '../video/video_fakes.dart';
import 'details_support.dart';

/// Най-малката картинка, която се отваря.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9'
  'awAAAABJRU5ErkJggg==',
);

/// Отключено, докато тестът не заключи.
class _Lock extends AppLock {
  @override
  AppLockState build() => const AppLockState(LockPhase.open);

  void lock() => state = const AppLockState(LockPhase.locked);
}

void main() {
  setUpAll(loadAppFonts);

  /// Другият родител, на друг телефон.
  RecordStamp dad(DateTime at) =>
      RecordStamp(deviceId: 'dad', author: 'Татко', clock: () => at);

  group('дневните полета', () {
    Future<DayEntry?> entry(TestDiary diary, [int index = 0]) async {
      final entries = await diary.container
          .read(dayEntriesRepositoryProvider)
          .forChild(await diary.childId(index));
      final stamp = diary.container.read(recordStampProvider);
      return entries.where(stamp.signs).firstOrNull;
    }

    testWidgets('виждат се само включените; без тях няма нищо', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
      final l10n = diary.l10n;
      await diary.show((child) => DailyDetailsCard(child: child, day: today));
      expect(find.text(l10n.detailsDailyTitle), findsNothing);
      await diary.turnOn([Detail.fatigue, Detail.falls, Detail.vomiting]);
      expect(find.text(l10n.detailsFatigue), findsOneWidget);
      expect(find.text(l10n.detailsPain), findsNothing);

      await diary.tapText(l10n.enumGradeModerate);
      await diary.tapText(l10n.commonNotSure);
      final more = find.byTooltip(l10n.commonIncrease(l10n.detailsFallsCount));
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await tester.tap(more);
      }
      await tester.pumpAndSettle();
      final saved = (await entry(diary))!;
      expect(saved.fatigue, StateGrade.moderate);
      expect(saved.vomiting, Answer.unknown);
      expect(saved.falls, 3);
      // Неотговореното остава без отговор, а статусът за пристъпите също.
      expect(saved.pain, isNull);
      expect(saved.episodeStatus, isNull);
      expect(await entry(diary, 1), isNull);

      // Второ докосване изчиства; изключеното поле с отговор остава видимо.
      await diary.tapText(l10n.enumGradeModerate);
      expect((await entry(diary))!.fatigue, isNull);
      await diary.turnOn([]);
      expect(find.text(l10n.detailsFallsCount), findsOneWidget);
      expect(find.text(l10n.detailsFatigue), findsNothing);
    });

    testWidgets('отговорът на другия родител се вижда и не се променя', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final id = await diary.childId();
      final other = DayEntriesRepository(diary.database, dad(testNow));
      await other.save(
        id,
        today,
        const DayEntriesCompanion(pain: Value(StateGrade.severe)),
      );
      await diary.turnOn([Detail.pain]);
      await diary.show((child) => DailyDetailsCard(child: child, day: today));
      expect(find.text('Татко: ${l10n.enumGradeSevere}'), findsOneWidget);
      bool chosen(String label) => tester
          .widget<ChoiceTile>(find.widgetWithText(ChoiceTile, label))
          .selected;
      // Чуждият отговор не изглежда като свой.
      expect(chosen(l10n.enumGradeSevere), isFalse);
      await diary.tapText(l10n.enumGradeMild);
      expect((await entry(diary))!.pain, StateGrade.mild);
      expect(chosen(l10n.enumGradeMild), isTrue);
      expect(find.text('Татко: ${l10n.enumGradeSevere}'), findsOneWidget);
      expect(
        [
          for (final e in await other.forChild(id))
            if (other.stamp.signs(e)) e.pain,
        ],
        [StateGrade.severe],
      );
    });

    testWidgets('броячът е своят, чуждият брой е отдолу', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final id = await diary.childId();
      final other = DayEntriesRepository(diary.database, dad(testNow));
      await other.save(id, today, const DayEntriesCompanion(falls: Value(4)));
      await diary.turnOn([Detail.falls]);
      await diary.show((child) => DailyDetailsCard(child: child, day: today));
      expect(find.text('?'), findsOneWidget);
      expect(find.text('Татко: 4'), findsOneWidget);
      final more = find.byTooltip(l10n.commonIncrease(l10n.detailsFallsCount));
      // Първото „+“ е едно, а първото „−“ казва, че не е имало.
      await diary.tap(more);
      expect((await entry(diary))!.falls, 1);
      await diary.tapText(l10n.dailyClear(l10n.detailsFallsCount));
      await diary.tap(
        find.byTooltip(l10n.commonDecrease(l10n.detailsFallsCount)),
      );
      expect((await entry(diary))!.falls, 0);
      expect(find.text('Татко: 4'), findsOneWidget);
    });

    testWidgets('неуспешен запис се казва', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      await diary.turnOn([Detail.bowelMovement]);
      await diary.show((child) => DailyDetailsCard(child: child, day: today));
      await diary.refuse('day_entries');
      await diary.tapText(diary.l10n.commonYes);
      expect(find.text(diary.l10n.commonSaveError), findsOneWidget);
      expect(await entry(diary), isNull);
    });
  });

  group('непопълнените дни', () {
    Future<void> status(
      TestDiary diary,
      int back,
      EpisodeDayStatus? value,
    ) async => diary.container
        .read(dayEntriesRepositoryProvider)
        .save(
          await diary.childId(),
          today.addDays(-back),
          DayEntriesCompanion(
            episodeStatus: Value(value),
            mood: const Value(UsualLevel.usual),
          ),
        );

    testWidgets('нов дневник не показва дни отпреди него', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      await diary.show((child) => UnfilledDaysCard(childId: child.id));
      expect(find.text(diary.l10n.detailsUnfilledTitle), findsNothing);
      await status(diary, 1, EpisodeDayStatus.none);
      await tester.pumpAndSettle();
      expect(find.text(diary.l10n.detailsUnfilledTitle), findsNothing);
    });

    for (final kind in ['състояние', 'фактор', 'прием', 'измерване']) {
      testWidgets('ден само със $kind не е „няма запис“', (tester) async {
        final diary = await pumpDiary(tester, children: ['Първо']);
        final l10n = diary.l10n;
        final child = await diary.childId();
        final day = today.addDays(-1);
        await status(diary, 10, EpisodeDayStatus.none);
        await status(diary, 2, EpisodeDayStatus.none);
        await status(diary, 3, EpisodeDayStatus.none);
        await diary.show((c) => UnfilledDaysCard(childId: c.id));
        expect(find.text(l10n.detailsUnfilledNone), findsOneWidget);
        switch (kind) {
          case 'състояние':
            await diary.container
                .read(dayStatesRepositoryProvider)
                .save(child, day, StateKind.weakness, grade: StateGrade.mild);
          case 'фактор':
            await diary.container
                .read(exposuresRepositoryProvider)
                .setFactor(child, day, 'water', present: true);
          case 'прием':
            final item = await diary.product('Продукт');
            await diary.container
                .read(intakesRepositoryProvider)
                .add(
                  IntakesCompanion(
                    childId: Value(child),
                    planItemId: Value(item),
                    day: Value(day),
                    status: const Value(IntakeStatus.given),
                  ),
                );
          default:
            await diary.observe(ObservationKind.pulse, value: 100, day: day);
        }
        await tester.pumpAndSettle();
        expect(find.text(l10n.detailsUnfilledNone), findsNothing);
        expect(find.text(l10n.detailsUnfilledPartly), findsOneWidget);
      });
    }

    testWidgets('до три дни назад, без днес, и отваря деня', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
      final l10n = diary.l10n;
      await status(diary, 10, EpisodeDayStatus.none);
      await status(diary, 2, EpisodeDayStatus.mayHaveMissed);
      await status(diary, 1, null);
      await diary.show((child) => UnfilledDaysCard(childId: child.id));
      expect(find.text('Monday, 21 December'), findsOneWidget);
      expect(find.text(l10n.detailsUnfilledPartly), findsOneWidget);
      expect(find.text('Sunday, 20 December'), findsNothing);
      expect(find.text('Saturday, 19 December'), findsOneWidget);
      expect(find.text(l10n.detailsUnfilledNone), findsOneWidget);
      expect(find.text('Friday, 18 December'), findsNothing);
      await diary.tapText('Saturday, 19 December');
      expect(find.text(l10n.dailyTitle('Първо')), findsOneWidget);
      expect(find.text('Saturday, 19 December'), findsOneWidget);
    });
  });

  group('историята', () {
    testWidgets('отпадналото при внасяне е с кого, без час', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: AppLanguage.bulgarian,
        children: ['Първо'],
      );
      final child = await diary.childId();
      final id = await diary.observe(ObservationKind.temperature, value: 37.8);
      await diary.database
          .into(diary.database.recordChanges)
          .insert(
            RecordChangesCompanion.insert(
              id: 'from-import',
              childId: child,
              changedTable: 'observations',
              recordId: id,
              changedAt: testNow,
              deviceId: 'mom',
              author: const Value('Мама'),
              before: const {'numeric_value': 37.0},
              fromImport: const Value(true),
            ),
          );
      await diary.push(DetailsRoutes.history(child, 'observations', id));
      expect(find.text('При внасяне е отпаднало (Мама)'), findsOneWidget);
      expect(
        find.text('${diary.l10n.detailsValue}: 37\u00A0°C'),
        findsOneWidget,
      );
      expect(find.textContaining('14:20'), findsNothing);
      expect(find.text(diary.l10n.detailsHistoryBefore), findsNothing);
    });

    testWidgets('казва какво е пишело, кога и кой го е сменил', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: AppLanguage.bulgarian,
        children: ['Първо'],
      );
      final l10n = diary.l10n;
      final id = await diary.observe(
        ObservationKind.temperature,
        value: 38.7,
        time: const ClockTime(9, 0),
      );
      await ObservationsRepository(
        diary.database,
        dad(testNow.add(const Duration(hours: 1))),
      ).patch(id, const ObservationsCompanion(numericValue: Value(37.8)));
      await diary.push(DetailsRoutes.edit(id));
      await diary.tapText(l10n.detailsHistory);
      expect(find.text('22 декември 2026, 15:20, Татко'), findsOneWidget);
      expect(find.text('${l10n.detailsValue}: 38,7\u00A0°C'), findsOneWidget);
      expect(find.textContaining('37,8'), findsNothing);
    });

    testWidgets('пристъп: старата тежест, махната и добавена част', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final child = await diary.childId();
      EpisodesRepository at(int minutes) => EpisodesRepository(
        diary.database,
        RecordStamp(
          deviceId: diary.container.read(settingsProvider).deviceId,
          clock: () => testNow.add(Duration(minutes: minutes)),
        ),
      );
      final id = await at(0).add(
        EpisodesCompanion(
          childId: Value(child),
          startedAt: Value(testNow),
          startedAtOffset: const Value(120),
          startPrecision: const Value(StartPrecision.seen),
          type: const Value(EpisodeType.plegia),
          severity: const Value(Severity.mild),
        ),
      );
      final episode = (await at(0).byId(id))!;
      await at(0).parts.setForEpisode(episode, {BodyPart.leftArm});
      await at(5)
          .patch(id, const EpisodesCompanion(severity: Value(Severity.severe)));
      await at(9).parts.setForEpisode(episode, {BodyPart.rightArm});
      await diary.push(DetailsRoutes.history(child, 'episodes', id));
      expect(find.textContaining(l10n.severity(Severity.mild)), findsOneWidget);
      expect(find.textContaining(l10n.severity(Severity.severe)), findsNothing);
      expect(
        find.text(l10n.detailsHistoryRemoved(l10n.bodyPart(BodyPart.leftArm))),
        findsOneWidget,
      );
      expect(
        find.text(l10n.detailsHistoryAdded(l10n.bodyPart(BodyPart.rightArm))),
        findsOneWidget,
      );
      expect(
        find.textContaining('14:29, ${l10n.dayStatusYou}'),
        findsOneWidget,
      );

      await at(20).remove(id);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await diary.push(DetailsRoutes.history(child, 'episodes', id));
      expect(find.text(l10n.detailsHistoryDeleted), findsOneWidget);
      // С изтрития пристъп частите не се изреждат отново.
      expect(
        find.text(l10n.detailsHistoryRemoved(l10n.bodyPart(BodyPart.rightArm))),
        findsNothing,
      );
    });

    testWidgets('дневният запис: отговори, състояния и фактори за деня', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final child = await diary.childId();
      final entries = diary.container.read(dayEntriesRepositoryProvider);
      for (final mood in [UsualLevel.worse, UsualLevel.better]) {
        await entries.save(
          child,
          today,
          DayEntriesCompanion(mood: Value(mood)),
        );
      }
      final factors = diary.container.read(exposuresRepositoryProvider);
      await factors.setFactor(child, today, 'water', present: true);
      await factors.setFactor(child, today, 'water', present: false);
      await diary.push(DetailsRoutes.dayHistory(child, today));
      expect(
        find.textContaining(l10n.usualLevel(UsualLevel.worse)),
        findsOneWidget,
      );
      expect(
        find.text(l10n.detailsHistoryRemoved(l10n.factor(Factor.water))),
        findsOneWidget,
      );
      await diary.go(DetailsRoutes.dayHistory(child, today.addDays(-1)));
      expect(find.text(l10n.detailsHistoryNone), findsOneWidget);
    });
  });

  testWidgets('денят показва и проява, продължила от по-рано', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    Future<void> rash(String text, int from, int? until) => diary.observe(
      ObservationKind.symptom,
      text: text,
      day: today.addDays(-from),
      until: until == null ? null : today.addDays(-until),
    );
    await rash('Until today', 4, 0);
    await rash('Over', 4, 1);
    // Без записан край не се твърди, че още я има.
    await rash('No end', 4, null);
    await diary.show((c) => DayObservationsCard(childId: c.id, day: today));
    expect(find.text('Until today'), findsOneWidget);
    expect(find.text('Over'), findsNothing);
    expect(find.text('No end'), findsNothing);
  });

  group('снимката на опаковка', () {
    Future<(TestDiary, String)> start(
      WidgetTester tester,
      MemoryVideoStore store,
      FakePhotoCamera camera,
    ) async {
      final diary = await pumpDiary(
        tester,
        children: ['Първо', 'Второ'],
        overrides: [
          ...videoOverrides(store),
          photoCameraProvider.overrideWithValue(() => camera),
          appLockProvider.overrideWith(_Lock.new),
        ],
      );
      final item = await diary.product('Примерен продукт');
      return (diary, item);
    }

    Future<List<Attachment>> photos(TestDiary diary) async => diary.container
        .read(attachmentsRepositoryProvider)
        .forChild(await diary.childId());

    testWidgets('снима се, шифрова се и незащитеното се трие', (tester) async {
      final store = MemoryVideoStore(), camera = FakePhotoCamera();
      final (diary, item) = await start(tester, store, camera);
      final l10n = diary.l10n;
      await diary.show(
        (child) => PlanItemPhotosCard(child: child, planItemId: item),
      );
      expect(find.text(l10n.detailsPhoto), findsNothing);
      await diary.turnOn([Detail.photo]);
      await diary.tapText(l10n.detailsPhotoTake);
      expect(camera.calls, ['open']);
      await diary.tapText(l10n.detailsPhotoTake);
      final photo = (await photos(diary)).single;
      expect(photo.kind, AttachmentKind.photo);
      expect(photo.planItemId, item);
      expect(photo.episodeId, isNull);
      expect(store.files, {photo.fileName});
      expect(store.discarded, ['/tmp/CAP-test.jpg']);
      expect(camera.calls.last, 'close');
      expect(find.text('22 December 2026'), findsOneWidget);
      await diary.tapText(l10n.commonUndo);
      expect(await photos(diary), isEmpty);
    });

    testWidgets('неуспешен запис: казва се и няма следа', (tester) async {
      final store = MemoryVideoStore()..problem = VideoProblem.noSpace;
      final (diary, item) = await start(tester, store, FakePhotoCamera());
      final l10n = diary.l10n;
      await diary.push(DetailsRoutes.takePhoto(await diary.childId(), item));
      final cleaned = store.cleaned;
      await diary.tapText(l10n.detailsPhotoTake);
      expect(find.textContaining(l10n.detailsPhotoNotSaved), findsOneWidget);
      expect(store.discarded, hasLength(1));
      expect(store.recordings, 0);
      expect(store.cleaned, greaterThan(cleaned));
      expect(await photos(diary), isEmpty);

      store.problem = null;
      await diary.refuse('attachments');
      await diary.tapText(l10n.detailsPhotoTake);
      expect(find.textContaining(l10n.detailsPhotoNotSaved), findsOneWidget);
      expect(store.files, isEmpty);
      expect(store.discarded, hasLength(2));
    });

    testWidgets('без достъп до камерата се казва защо', (tester) async {
      final camera = FakePhotoCamera()
        ..problem = const CameraFailure(CameraProblem.denied);
      final (diary, item) = await start(tester, MemoryVideoStore(), camera);
      await diary.push(DetailsRoutes.takePhoto(await diary.childId(), item));
      expect(find.textContaining(diary.l10n.videoDenied), findsOneWidget);
      expect(find.text(diary.l10n.detailsPhotoTake), findsNothing);
    });

    testWidgets('заключено, пациент и изтрито дете: камерата не се пуска', (
      tester,
    ) async {
      final camera = FakePhotoCamera();
      final (diary, item) = await start(tester, MemoryVideoStore(), camera);
      final patient = await diary.patient();
      for (final id in [patient.child, 'няма-такова']) {
        await diary.go(DetailsRoutes.takePhoto(id, item));
        expect(find.text(diary.l10n.commonLoadError), findsOneWidget);
        expect(find.text(diary.l10n.detailsPhotoTake), findsNothing);
      }
      expect(camera.calls, isEmpty);

      await diary.go(DetailsRoutes.takePhoto(await diary.childId(), item));
      expect(camera.calls, ['open']);
      (diary.container.read(appLockProvider.notifier) as _Lock).lock();
      await tester.pumpAndSettle();
      expect(camera.calls, ['open', 'close']);
    });

    testWidgets('изгубен ключ: казва се преди снимката и се приема нов', (
      tester,
    ) async {
      final store = MemoryVideoStore()..keyLost = true;
      final (diary, item) = await start(tester, store, FakePhotoCamera());
      await diary.push(DetailsRoutes.takePhoto(await diary.childId(), item));
      expect(find.textContaining(diary.l10n.videoKeyLost), findsOneWidget);
      await diary.tapText(diary.l10n.detailsPhotoTake);
      expect(store.acceptedNewKey, [true]);
      expect(await photos(diary), hasLength(1));
    });

    testWidgets('снимка, която не се отваря, и изтриване с „Отмени“', (
      tester,
    ) async {
      final store = MemoryVideoStore();
      final (diary, item) = await start(tester, store, FakePhotoCamera());
      final l10n = diary.l10n;
      await diary.turnOn([Detail.photo]);
      await diary.show(
        (child) => PlanItemPhotosCard(child: child, planItemId: item),
      );
      await diary.tapText(l10n.detailsPhotoTake);
      await diary.tapText(l10n.detailsPhotoTake);
      store.problem = VideoProblem.damaged;
      await diary.tapText('22 December 2026');
      expect(find.text(l10n.detailsPhotoUnreadable), findsOneWidget);
      await diary.tapText(l10n.commonDelete);
      expect(await photos(diary), isEmpty);
      await diary.tapText(l10n.commonUndo);
      expect(await photos(diary), hasLength(1));
      // Файлът чака „Отмени“; трие го почистването на видеата.
      expect(store.files, hasLength(1));
    });
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      testWidgets('320 dp и 200 %: ${language.code}, ${theme.name}', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        final diary = await pumpDiary(
          tester,
          language: language,
          theme: theme,
          textScale: 2,
          size: const Size(320, 640),
          children: ['Първо', 'Второ'],
          overrides: [
            ...videoOverrides(MemoryVideoStore()),
            photoCameraProvider.overrideWithValue(FakePhotoCamera.new),
            photoBytesProvider.overrideWith((ref, id) async => _pixel),
          ],
        );
        final broken = <String>[];
        Future<void> check(String where) async {
          expect(tester.takeException(), isNull, reason: where);
          try {
            expectWholeWords(tester, where);
          } on TestFailure catch (failure) {
            broken.add('${failure.message}');
          }
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        final child = await diary.childId();
        final item = await diary.product('Продукт');
        await diary.turnOn(Detail.values);
        final photo = await diary.container
            .read(attachmentsRepositoryProvider)
            .add(
              AttachmentsCompanion(
                childId: Value(child),
                planItemId: Value(item),
                kind: const Value(AttachmentKind.photo),
                fileName: const Value(
                  '01900000-0000-7000-8000-000000000001.vid',
                ),
                byteSize: Value(_pixel.length),
                takenAt: Value(testNow),
                takenAtOffset: const Value(120),
              ),
            );
        final id = await diary.observe(
          ObservationKind.symptom,
          text: 'Обрив',
          grade: StateGrade.mild,
          planItemId: item,
        );
        await diary.observe(ObservationKind.weight, value: 18.4);
        await diary.container
            .read(observationsRepositoryProvider)
            .patch(id, const ObservationsCompanion(grade: Value(null)));
        await diary.container
            .read(dayEntriesRepositoryProvider)
            .save(
              child,
              today.addDays(-9),
              const DayEntriesCompanion(
                episodeStatus: Value(EpisodeDayStatus.none),
              ),
            );
        for (final route in [
          DetailsRoutes.details,
          DetailsRoutes.settings(child),
          for (final detail in Detail.values)
            if (detail.kinds.isNotEmpty) DetailsRoutes.add(child, detail),
          DetailsRoutes.edit(id),
          DetailsRoutes.history(child, 'observations', id),
          DetailsRoutes.takePhoto(child, item),
          DetailsRoutes.photo(photo),
        ]) {
          await diary.go(route);
          await check(route);
        }
        await diary.show(
          (child) => Column(
            children: [
              UnfilledDaysCard(childId: child.id),
              DailyDetailsCard(child: child, day: today),
              DayObservationsCard(childId: child.id, day: today),
              PlanItemPhotosCard(child: child, planItemId: item),
            ],
          ),
        );
        await check('компонентите');
        expect(broken, isEmpty);
        semantics.dispose();
      });
    }
  }
}
