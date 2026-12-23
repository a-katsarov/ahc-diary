// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:ahc_diary/app/diary_app.dart';
import 'package:ahc_diary/app/router.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show EditableText, RichText;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'sofia_zone.dart';

/// 22.12.2026, 14:20 по софийско време: „сега“ във всички екранни тестове.
final testNow = DateTime.utc(2026, 12, 22, 12, 20);

/// Зарежда истинските шрифтове; без тях размерите в тестовете не са верни.
Future<void> loadAppFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// Никоя дума на екрана не е пречупена по средата, както става при едър текст
/// в тясна колона. Препълване за това не се отчита.
void expectWholeWords(WidgetTester tester, String where) {
  for (final paragraph in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    final text = paragraph.text.toPlainText();
    // Иконите са знаци от шрифт, а не думи.
    if (!text.contains(RegExp('[A-Za-zА-Яа-я]'))) continue;
    // Надпис на поле: един ред, който се отрязва, а не се пречупва.
    if (paragraph.maxLines == 1) continue;
    expect(
      paragraph.getMinIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(paragraph.size.width + 1),
      reason: '$where: „$text“',
    );
  }
}

class TestDiary {
  TestDiary(this.tester, this.database, this.container);

  final WidgetTester tester;
  final AppDatabase database;
  final ProviderContainer container;

  Future<void> go(String location) async {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }

  Future<void> push(String location) async {
    container.read(routerProvider).push(location);
    await tester.pumpAndSettle();
  }
}

/// Пише рождената дата в трите ѝ полета.
Future<void> enterBirthDate(WidgetTester tester, Day day) async {
  for (final (index, value) in [day.day, day.month, day.year].indexed) {
    final field = find
        .descendant(
          of: find.byType(BirthDateField),
          matching: find.byType(EditableText),
        )
        .at(index);
    await tester.ensureVisible(field);
    await tester.enterText(field, '$value');
  }
  await tester.pumpAndSettle();
}

/// База в паметта за екранен тест.
AppDatabase memoryDatabase() => AppDatabase(
  DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
);

/// Пуска цялото приложение с база в паметта и измислени деца. С [clock]
/// времето може да тече, а [existing] е вече отворена база.
Future<TestDiary> pumpDiary(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  ThemeChoice theme = ThemeChoice.light,
  double textScale = 1,
  Size size = const Size(390, 844),
  List<String> children = const [],
  Map<String, Object?> settings = const {},
  Directory? dataDirectory,
  DateTime Function()? clock,
  AppDatabase? existing,
  List<Override> overrides = const [],
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size
    ..padding = const FakeViewPadding(top: 34, bottom: 18)
    ..viewPadding = const FakeViewPadding(top: 34, bottom: 18);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  final database = existing ?? memoryDatabase();
  addTearDown(database.close);
  final repository = ChildrenRepository(
    database,
    RecordStamp(deviceId: 'device', clock: () => testNow),
  );
  for (final (index, name) in children.indexed) {
    await repository.add(
      ChildrenCompanion(
        name: Value(name),
        birthDate: Value(Day(2019 + 3 * index, 5, 4)),
        avatarColor: Value(index),
      ),
    );
  }
  final container = ProviderContainer(
    overrides: [
      settingsStoreProvider.overrideWithValue(
        SettingsStore.inMemory({
          'app.language': language.code,
          'app.theme': theme.name,
          ...settings,
        }),
      ),
      databaseOpeningProvider.overrideWith((ref) => database),
      // Несъществуваща: в екранен тест без своя папка няма какво да се намери.
      dataDirectoryProvider.overrideWithValue(
        dataDirectory ?? Directory('/no-such-test-folder'),
      ),
      clockProvider.overrideWithValue(clock ?? () => testNow),
      dayZoneProvider.overrideWithValue(const SofiaZone()),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const DiaryApp()),
  );
  await tester.pumpAndSettle();
  return TestDiary(tester, database, container);
}
