// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/daily_details_card.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/details_routes.dart';
import 'package:ahc_diary/features/details/emergency_care.dart';
import 'package:ahc_diary/features/details/intake_details.dart';
import 'package:ahc_diary/features/details/oxygen_details.dart';
import 'package:ahc_diary/features/details/photo_camera.dart';
import 'package:ahc_diary/features/details/photo_card.dart';
import 'package:ahc_diary/features/details/product_details.dart';
import 'package:ahc_diary/features/details/unfilled_days_card.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/details/details_support.dart';
import '../test/features/video/video_fakes.dart';
import '../test/support/pump_app.dart';

// Снимки на „Подробности“, за сравнение с мокъпа.
// Пуска се с: flutter test --update-goldens tool/snimki_podrobnosti_test.dart

const _folder = '../build/screenshots';

void main() {
  setUpAll(loadAppFonts);
  setUp(() => debugDisableShadows = false);

  for (final (language, theme, size, scale) in [
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(390, 1300), 1.0),
    (AppLanguage.english, ThemeChoice.dark, const Size(390, 1300), 1.0),
    (AppLanguage.bulgarian, ThemeChoice.light, const Size(320, 1300), 2.0),
  ]) {
    final name = [language.code, theme.name, if (scale > 1) '200'].join('-');
    testWidgets('подробности $name', (tester) async {
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        size: size,
        textScale: scale,
        children: ['Пример', 'Проба'],
        overrides: [
          ...videoOverrides(MemoryVideoStore()),
          photoCameraProvider.overrideWithValue(FakePhotoCamera.new),
        ],
      );
      Future<void> shoot(String screen) => expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_folder/podrobnosti-$screen-$name.png'),
      );
      final bulgarian = language == AppLanguage.bulgarian;
      final child = await diary.childId();
      await diary.push(DetailsRoutes.details);
      await shoot('prazno');
      final item = await diary.product(
        bulgarian ? 'Примерен продукт' : 'Example product',
      );
      await diary.turnOn(Detail.values);
      final temperature = await diary.observe(
        ObservationKind.temperature,
        value: 38.7,
        day: today.addDays(-1),
        time: const ClockTime(19, 40),
      );
      await diary.container
          .read(observationsRepositoryProvider)
          .patch(
            temperature,
            const ObservationsCompanion(numericValue: Value(37.8)),
          );
      final symptom = await diary.observe(
        ObservationKind.symptom,
        text: bulgarian ? 'Обрив' : 'Rash',
        day: today.addDays(-6),
        grade: StateGrade.mild,
        planItemId: item,
      );
      await diary.observe(
        ObservationKind.skillGained,
        text: bulgarian ? 'Качва стълби' : 'Climbs stairs',
        day: today.addDays(-20),
      );
      final entries = diary.container.read(dayEntriesRepositoryProvider);
      await entries.save(
        child,
        today.addDays(-9),
        const DayEntriesCompanion(episodeStatus: Value(EpisodeDayStatus.none)),
      );
      await entries.save(
        child,
        today,
        const DayEntriesCompanion(
          fatigue: Value(StateGrade.moderate),
          falls: Value(2),
        ),
      );
      for (final MapEntry(key: screen, value: route) in {
        'spisak': DetailsRoutes.details,
        'izbor': DetailsRoutes.settings(child),
        'proyava': DetailsRoutes.edit(symptom),
        'temperatura': DetailsRoutes.add(child, Detail.temperature),
        'umenie': DetailsRoutes.add(child, Detail.skill),
        'protsedura': DetailsRoutes.add(child, Detail.procedure),
        'istoriya': DetailsRoutes.history(child, 'observations', temperature),
        'snimane': DetailsRoutes.takePhoto(child, item),
      }.entries) {
        await diary.go(TodayRoutes.today);
        await diary.push(route);
        await shoot(screen);
      }
      await diary.show(
        (child) => Column(
          children: [
            UnfilledDaysCard(childId: child.id),
            DailyDetailsCard(child: child, day: today),
            PlanItemPhotosCard(child: child, planItemId: item),
          ],
        ),
      );
      await shoot('komponenti');
      for (final (screen, builder) in <(String, Widget Function(Child))>[
        (
          'produkt',
          (child) => ProductDetailsFields(
            child: child,
            draft: ProductDetailsDraft(null, diary.l10n),
            category: PlanCategory.medicine,
            today: today,
            checked: false,
            onChanged: () {},
          ),
        ),
        (
          'priem',
          (child) => IntakeDetailsFields(
            child: child,
            draft: IntakeDetailsDraft(null, diary.l10n),
            status: IntakeStatus.partly,
            onChanged: () {},
          ),
        ),
        ('kislorod', (_) => const OxygenSafetyCard()),
        (
          'speshna-karta',
          (child) => EmergencyCareFields(
            child: child,
            draft: EmergencyCareDraft(child),
            onChanged: () {},
          ),
        ),
      ]) {
        await diary.go(TodayRoutes.today);
        await diary.show(builder);
        await shoot(screen);
      }
      // Истинските екрани с включени полета.
      final dose = await diary.container
          .read(planItemsRepositoryProvider)
          .add(
            PlanItemsCompanion(
              childId: Value(child),
              role: const Value(PlanRole.ongoing),
              category: const Value(PlanCategory.medicine),
              name: Value(bulgarian ? 'Примерен продукт' : 'Example product'),
              amount: const Value('1'),
              unit: const Value(DoseUnit.drops),
              times: const Value([ClockTime(8, 0)]),
              reminder: const Value(false),
              form: Value(bulgarian ? 'капки' : 'drops'),
              dropsPerMl: const Value(20),
            ),
          );
      await diary.container
          .read(intakesRepositoryProvider)
          .mark(
            (await diary.container
                .read(planItemsRepositoryProvider)
                .byId(dose))!,
            today,
            const ClockTime(8, 0),
            IntakeStatus.partly,
            missedReason: bulgarian ? 'повръщаше' : 'was vomiting',
            givenBy: bulgarian ? 'Баба' : 'Grandma',
          );
      await diary.go(TodayRoutes.today);
      await diary.push(TreatmentRoutes.edit(dose));
      await shoot('ekran-produkt');
      await diary.go(TodayRoutes.today);
      await diary.push(TreatmentRoutes.intakes());
      await shoot('ekran-priemi');
      await diary.tapText(diary.l10n.enumIntakePartly);
      await shoot('ekran-priem');
      debugDisableShadows = true;
    });
  }
}
