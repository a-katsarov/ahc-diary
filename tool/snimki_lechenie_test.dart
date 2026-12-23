// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/treatment/plan_support.dart';
import '../test/support/pump_app.dart';

// Снимки на „Лечение“ и спешната карта, за сравнение с мокъпа.
// Пуска се с: flutter test --update-goldens tool/snimki_lechenie_test.dart

void main() {
  setUpAll(loadAppFonts);
  // Без това сенките в тест се рисуват като черни рамки.
  setUp(() => debugDisableShadows = false);

  for (final (language, theme, scale) in [
    (AppLanguage.bulgarian, ThemeChoice.light, 1.0),
    (AppLanguage.english, ThemeChoice.dark, 1.0),
    (AppLanguage.bulgarian, ThemeChoice.light, 2.0),
  ]) {
    final suffix = scale == 1
        ? '${language.code}-${theme.name}'
        : '200-${language.code}-${theme.name}';
    testWidgets('лечение $suffix', (tester) async {
      final bulgarian = language == AppLanguage.bulgarian;
      Future<void> shoot(String name) => expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('../build/screenshots/lechenie-$name-$suffix.png'),
      );
      final diary = await pumpDiary(
        tester,
        language: language,
        theme: theme,
        textScale: scale,
        size: Size(scale == 1 ? 390 : 320, scale == 1 ? 1900 : 3000),
        children: bulgarian ? ['Пример', 'Проба'] : ['Example', 'Sample'],
      );
      await diary.seedPlan(bulgarian: bulgarian);
      final child = await diary.child();
      await diary.container
          .read(childrenRepositoryProvider)
          .patch(
            child.id,
            ChildrenCompanion(
              epilepsy: const Value(Answer.yes),
              doNotGive: Value(bulgarian ? 'Примерно вещество' : 'Substance'),
              doctorPlan: Value(bulgarian ? 'Примерен план' : 'Example plan'),
              doctorPlanChangedOn: Value(Day(2026, 12, 1)),
              contactList: Value([
                EmergencyContact(
                  name: bulgarian ? 'д-р Пример' : 'Dr Example',
                  phone: '0000 000 000',
                ),
              ]),
            ),
          );
      final items = await diary.items.forChild(child.id);
      await diary.items.patch(
        items.first.id,
        const PlanItemsCompanion(doNotStopAbruptly: Value(true)),
      );
      await diary.items.patch(
        items[3].id,
        PlanItemsCompanion(endedOn: Value(Day(2026, 12, 3))),
      );
      await diary.go(TreatmentRoutes.treatment);
      await shoot('plan');
      for (final (name, route) in [
        ('priemi', TreatmentRoutes.intakes()),
        ('dnes-priemi', TodayRoutes.today),
        ('priemi-minal-den', TreatmentRoutes.intakes(Day(2026, 12, 5))),
        ('lekarstvo', TreatmentRoutes.edit(items.first.id)),
        ('cbd', TreatmentRoutes.edit(items[1].id)),
        ('kislorod', TreatmentRoutes.edit(items[4].id)),
        ('spryano', TreatmentRoutes.edit(items[3].id)),
        ('novo', TreatmentRoutes.add),
        ('speshna-karta', EmergencyRoutes.card),
        ('speshna-karta-danni', EmergencyRoutes.edit),
      ]) {
        await diary.go(TreatmentRoutes.treatment);
        await diary.push(route);
        if (name == 'novo') {
          await tester.tap(find.text(bulgarian ? 'Постоянно' : 'Ongoing').last);
          await tester.pumpAndSettle();
        }
        await shoot(name);
        if (name == 'priemi') {
          await tester.tap(find.text(bulgarian ? 'Частично' : 'Partly').first);
          await tester.pumpAndSettle();
          await shoot('priem');
          await tester.tapAt(const Offset(20, 20));
          await tester.pumpAndSettle();
        }
      }
      debugDisableShadows = true;
    });
  }
}
