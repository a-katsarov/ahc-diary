// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';
import 'dart:io';

import 'package:ahc_diary/app/database_error_page.dart';
import 'package:ahc_diary/data/device/crash_log.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/db/database_key.dart';
import 'package:ahc_diary/data/db/open_database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/data/repositories/children_repository.dart';
import 'package:ahc_diary/data/repositories/episodes_repository.dart';
import 'package:ahc_diary/data/repositories/record_repository.dart';
import 'package:ahc_diary/data/settings_store.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/children/first_run_page.dart';
import 'package:ahc_diary/features/feedback/crash_card.dart';
import 'package:ahc_diary/features/feedback/feedback_config.dart';
import 'package:ahc_diary/features/feedback/feedback_letter.dart';
import 'package:ahc_diary/features/feedback/feedback_providers.dart';
import 'package:ahc_diary/features/feedback/feedback_routes.dart';
import 'package:ahc_diary/features/more/more_routes.dart';
import 'package:ahc_diary/features/settings/app_version.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';

const facts = DeviceFacts(
  version: '0.1.0 (1)',
  system: 'Android 16',
  model: 'Pixel 8',
  language: 'bg',
  textPercent: 100,
);

CrashReport report(CrashStage stage, {bool brokeScreen = false}) => CrashReport(
  day: Day(2026, 12, 21),
  type: 'StateError',
  frames: const ['#0 ReportPage.build (report_page.dart:84)'],
  facts: facts,
  stage: stage,
  brokeScreen: brokeScreen,
  earlier: true,
);

class _RefusingKeys implements DatabaseKeyStore {
  const _RefusingKeys();

  @override
  Future<String?> read() => throw StateError('Измислена, 12.5 mg');

  @override
  Future<void> write(String key) => throw UnimplementedError();
}

class _Phone {
  _Phone(this.tester, {this.hasMail = true}) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
  }

  final WidgetTester tester;
  final bool hasMail;
  final mails = <Uri>[];
  String? clipboard;

  Future<bool> open(Uri uri) async {
    if (hasMail) mails.add(uri);
    return hasMail;
  }
}

/// Полетата, както ги чете пощата: без „+“ като интервал.
Map<String, String> _fields(Uri uri) => {
  for (final part in uri.toString().split('?')[1].split('&'))
    part.split('=')[0]: Uri.decodeComponent(part.split('=')[1]),
};

String _preview(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('feedback-preview'))).data!;

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting('bg');
  });

  Future<(TestDiary, _Phone, CrashLog)> open(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.bulgarian,
    ThemeChoice theme = ThemeChoice.light,
    double textScale = 1,
    Size size = const Size(390, 844),
    List<CrashReport> reports = const [],
    bool hasMail = true,
    String? address,
    AppDatabase? existing,
    List<String> children = const ['Първо'],
    String? route = FeedbackRoutes.feedback,
  }) async {
    final phone = _Phone(tester, hasMail: hasMail);
    final log = CrashLog.inMemory(facts: () => facts, reports: reports);
    final diary = await pumpDiary(
      tester,
      language: language,
      theme: theme,
      textScale: textScale,
      size: size,
      children: children,
      existing: existing,
      overrides: [
        crashLogProvider.overrideWithValue(log),
        mailOpenerProvider.overrideWithValue(phone.open),
        if (address != null) feedbackAddressProvider.overrideWithValue(address),
      ],
    );
    if (route != null) await diary.push(route);
    return (diary, phone, log);
  }

  group('писмото', () {
    final l10n = lookupAppLocalizations(const Locale('bg'));
    FeedbackLetter letter(String message, {bool technical = true}) =>
        FeedbackLetter(
          l10n,
          draft: FeedbackDraft(message: message, technical: technical),
          facts: facts,
          reports: [report(CrashStage.stopped)],
        );

    test('кирилицата и знаците стигат непроменени', () {
      const message = 'Щ ю + & = ? # % „кавички“\nвтори ред';
      final sent = letter(message, technical: false);
      final uri = sent.mailto(feedbackAddress);
      expect(
        '$uri',
        startsWith(
          'mailto:diary@ahcbg.org?subject=AHC%20%D0%B4%D0%BD%D0%B5%D0%B2'
          '%D0%BD%D0%B8%D0%BA%3A%20',
        ),
      );
      expect('$uri', isNot(contains('+')));
      expect(ascii.encode('$uri'), isNotEmpty);
      expect(_fields(uri), {
        'subject': 'AHC дневник: Грешка',
        'body': message.replaceAll('\n', '\r\n'),
      });
    });

    test('получателят е адресът от feedback_config.dart', () {
      expect(feedbackAddress, 'diary@ahcbg.org');
      final uri = letter('а').mailto(feedbackAddress);
      expect(uri.scheme, 'mailto');
      expect(uri.path, 'diary@ahcbg.org');
      expect('${letter('а').mailto('')}', startsWith('mailto:?subject='));
    });

    test('описанието носи и данните от деня на грешката, ако са други', () {
      const newer = DeviceFacts(
        version: '0.2.0',
        language: 'en',
        textPercent: 130,
      );
      final body = FeedbackLetter(
        l10n,
        draft: const FeedbackDraft(),
        facts: newer,
        reports: [report(CrashStage.stopped)],
      ).body;
      expect(
        body,
        'AHC Diary 0.2.0\nEnglish, размер на текста 130 %\n\n'
        '21 декември 2026\n'
        'AHC Diary 0.1.0 (1)\nAndroid 16, Pixel 8\nБългарски, размер на текста 100 %\n'
        'StateError\n#0 ReportPage.build (report_page.dart:84)',
      );
    });
  });

  testWidgets('прегледът, писмото и копието са един и същ текст', (
    tester,
  ) async {
    final (_, phone, _) = await open(
      tester,
      reports: [report(CrashStage.continued)],
    );
    await tester.enterText(find.byType(TextField), 'Не се отваря + 100 %\nтук');
    await _tap(tester, 'Виж какво точно се изпраща');
    final preview = _preview(tester);
    expect(
      preview,
      startsWith('Не се отваря + 100 %\nтук\n\nAHC Diary 0.1.0 (1)\n'),
    );
    expect(preview, endsWith('(report_page.dart:84)'));

    await _tap(tester, 'Отвори в пощата');
    final mail = _fields(phone.mails.single);
    expect(mail['body']!.replaceAll('\r\n', '\n'), preview);
    expect(find.text(mail['subject']!), findsOneWidget);
    expect(phone.mails.single.path, feedbackAddress);

    await _tap(tester, 'Копирай текста');
    expect(phone.clipboard, preview);
    expect(find.text('Текстът е копиран.'), findsOneWidget);
  });

  testWidgets('без технически данни се праща само съобщението', (tester) async {
    final (_, phone, _) = await open(
      tester,
      reports: [report(CrashStage.stopped)],
    );
    await tester.enterText(find.byType(TextField), 'Идея');
    await _tap(tester, 'Без тях');
    expect(find.text('Виж какво точно се изпраща'), findsNothing);
    await _tap(tester, 'Отвори в пощата');
    expect(_fields(phone.mails.single)['body'], 'Идея');
  });

  testWidgets('адресът се вижда и се копира отделно', (tester) async {
    final (_, phone, _) = await open(tester);
    await _tap(tester, 'diary@ahcbg.org');
    expect(phone.clipboard, 'diary@ahcbg.org');
    expect(find.text('Адресът е копиран.'), findsOneWidget);
  });

  testWidgets('без адрес: пощата е без получател и екранът го казва', (
    tester,
  ) async {
    final (_, phone, _) = await open(tester, address: '');
    expect(find.textContaining('Още няма адрес'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Въпрос');
    await _tap(tester, 'Отвори в пощата');
    expect(phone.mails.single.path, isEmpty);
  });

  testWidgets('празно съобщение не отваря пощата', (tester) async {
    final (_, phone, _) = await open(tester);
    await _tap(tester, 'Отвори в пощата');
    await _tap(tester, 'Копирай текста');
    expect(find.text('Напишете съобщение.'), findsOneWidget);
    expect(phone.mails, isEmpty);
    expect(phone.clipboard, isNull);
  });

  testWidgets('без поща: ясно съобщение с адреса и копиране', (tester) async {
    final (_, phone, _) = await open(tester, hasMail: false);
    await tester.enterText(find.byType(TextField), 'Здравейте');
    await _tap(tester, 'Отвори в пощата');
    expect(find.text('Не е намерено приложение за поща'), findsOneWidget);
    expect(find.textContaining('до diary@ahcbg.org'), findsOneWidget);
    await tester.tap(find.text('Копирай текста').last);
    await tester.pumpAndSettle();
    expect(phone.clipboard, startsWith('Здравейте\n\nAHC Diary'));
  });

  testWidgets('дългият текст се копира цял, писмото се отваря празно', (
    tester,
  ) async {
    final (_, phone, _) = await open(tester);
    final long = 'щ' * 4000;
    await tester.enterText(find.byType(TextField), long);
    // Иначе екранът се връща при курсора.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await _tap(tester, 'Отвори в пощата');
    expect(find.text('Текстът е дълъг'), findsOneWidget);
    // Преди потвърждението клипбордът не се пипа.
    expect(phone.clipboard, isNull);
    await tester.tap(find.text('Откажи'));
    await tester.pumpAndSettle();
    expect(phone.clipboard, isNull);
    expect(phone.mails, isEmpty);
    await _tap(tester, 'Отвори в пощата');
    await tester.tap(find.text('Копирай и отвори пощата'));
    await tester.pumpAndSettle();
    expect(phone.clipboard, startsWith('$long\n\nAHC Diary'));
    expect(_fields(phone.mails.single).keys, ['subject']);
  });

  testWidgets('текстът отговаря на случая и описанието се изтрива', (
    tester,
  ) async {
    final (_, _, log) = await open(
      tester,
      reports: [report(CrashStage.continued)],
    );
    expect(find.textContaining('продължи да работи'), findsOneWidget);
    expect(find.textContaining('спря неочаквано'), findsNothing);
    expect(
      find.textContaining(
        'Вече записаното не е изтрито. Проверете последния си запис.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('запазени'), findsNothing);
    await _tap(tester, 'Изтрий описанието на грешката');
    expect(log.reports, isEmpty);
    expect(find.textContaining('продължи да работи'), findsNothing);
    expect(find.text('Изтрий описанието на грешката'), findsNothing);
  });

  group('карта на „Днес“', () {
    testWidgets('след срив пита веднъж и е под „Пристъп сега“', (tester) async {
      final (diary, _, log) = await open(
        tester,
        route: null,
        reports: [report(CrashStage.stopped)],
      );
      expect(log.reports.single.offered, isTrue);
      final title = find.text('Приложението спря неочаквано на 21 декември.');
      expect(
        find.textContaining('Да прегледаме ли описанието?'),
        findsOneWidget,
      );
      expect(
        tester.getTopLeft(title).dy,
        greaterThan(tester.getBottomLeft(find.text('Пристъп сега')).dy),
      );
      await _tap(tester, 'Прегледай');
      expect(_preview(tester), contains('StateError'));
      await diary.go(TodayRoutes.today);
      expect(title, findsNothing);
      expect(log.reports, hasLength(1));
    });

    testWidgets('„Не“ маха описанието', (tester) async {
      final (_, _, log) = await open(
        tester,
        route: null,
        reports: [report(CrashStage.stopped)],
      );
      await _tap(tester, 'Не, изтрий го');
      expect(log.reports, isEmpty);
      expect(find.textContaining('спря неочаквано'), findsNothing);
    });

    testWidgets('за непоказан екран пита с верен текст', (tester) async {
      await open(
        tester,
        route: null,
        reports: [report(CrashStage.continued, brokeScreen: true)],
      );
      expect(
        find.text('На 21 декември екран не се показа както трябва.'),
        findsOneWidget,
      );
      expect(find.textContaining('спря'), findsNothing);
    });

    for (final onlyPatient in [false, true]) {
      testWidgets(
        'пита и без собствено дете, ${onlyPatient ? 'с пациент' : 'празно'}',
        (tester) async {
          final database = memoryDatabase();
          if (onlyPatient) {
            final id =
                await ChildrenRepository(
                  database,
                  RecordStamp(deviceId: 'device', clock: () => testNow),
                ).add(
                  ChildrenCompanion(
                    name: const Value('Пациент'),
                    birthDate: Value(Day(2019, 5, 4)),
                    avatarColor: const Value(0),
                  ),
                );
            // Хранилището не приема записи за пациент.
            await database.customStatement(
              'UPDATE children SET origin = ? WHERE id = ?',
              [ChildOrigin.patient.name, id],
            );
          }
          final (_, _, log) = await open(
            tester,
            route: null,
            children: const [],
            existing: database,
            reports: [report(CrashStage.stopped)],
          );
          expect(
            find.byType(FirstRunPage),
            onlyPatient ? findsNothing : findsOneWidget,
          );
          expect(find.byType(CrashCard), findsOneWidget);
          expect(log.reports.single.offered, isTrue);
          await _tap(tester, 'Прегледай');
          expect(_preview(tester), contains('StateError'));
        },
      );
    }

    testWidgets('не пита след преживяна грешка', (tester) async {
      await open(tester, route: null, reports: [report(CrashStage.continued)]);
      expect(find.text('Прегледай'), findsNothing);
    });

    testWidgets('при текущ пристъп я няма и не се брои за показана', (
      tester,
    ) async {
      final database = memoryDatabase();
      final stamp = RecordStamp(deviceId: 'device', clock: () => testNow);
      final child = await ChildrenRepository(database, stamp).add(
        ChildrenCompanion(
          name: const Value('Първо'),
          birthDate: Value(Day(2019, 5, 4)),
          avatarColor: const Value(0),
        ),
      );
      await EpisodesRepository(database, stamp).add(
        EpisodesCompanion(
          childId: Value(child),
          startedAt: Value(testNow),
          startedAtOffset: const Value(120),
          startPrecision: const Value(StartPrecision.seen),
          type: const Value(EpisodeType.unknown),
        ),
      );
      final (_, _, log) = await open(
        tester,
        route: null,
        children: const [],
        existing: database,
        reports: [report(CrashStage.stopped)],
      );
      expect(find.byType(CrashCard), findsNothing);
      expect(log.reports.single.offered, isFalse);
    });
  });

  testWidgets('съобщението се изчиства с бутон и може да се върне', (
    tester,
  ) async {
    final (diary, _, _) = await open(tester);
    expect(find.text('Изчисти съобщението'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Започнато');
    await tester.pumpAndSettle();
    await diary.go(TodayRoutes.today);
    await diary.push(FeedbackRoutes.feedback);
    // Само не се трие.
    expect(find.text('Започнато'), findsOneWidget);
    await _tap(tester, 'Изчисти съобщението');
    expect(find.text('Започнато'), findsNothing);
    expect(diary.container.read(feedbackDraftProvider).message, isEmpty);
    await tester.tap(find.text('Отмени'));
    await tester.pumpAndSettle();
    expect(find.text('Започнато'), findsOneWidget);
  });

  testWidgets('„Отмени“ връща съобщението и след затваряне на екрана', (
    tester,
  ) async {
    final (diary, _, _) = await open(tester);
    await tester.enterText(find.byType(TextField), 'Започнато');
    await tester.pumpAndSettle();
    await _tap(tester, 'Изчисти съобщението');
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Отмени'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Записът не стана. Опитайте пак.'), findsNothing);
    expect(diary.container.read(feedbackDraftProvider).message, 'Започнато');
    await diary.push(FeedbackRoutes.feedback);
    expect(find.text('Започнато'), findsOneWidget);
  });

  for (final reopened in [false, true]) {
    testWidgets('новият текст скрива „Отмени“ за стария'
        '${reopened ? ', и при нов екран' : ''}', (tester) async {
      final (diary, _, _) = await open(tester);
      await tester.enterText(find.byType(TextField), 'Старо');
      await tester.pumpAndSettle();
      await _tap(tester, 'Изчисти съобщението');
      if (reopened) {
        await tester.tap(find.byTooltip('Назад'));
        await tester.pumpAndSettle();
        await diary.push(FeedbackRoutes.feedback);
      }
      expect(find.text('Отмени'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Ново');
      await tester.pumpAndSettle();
      expect(find.text('Отмени'), findsNothing);
      expect(diary.container.read(feedbackDraftProvider).message, 'Ново');
    });
  }

  testWidgets('неотворена база: описание с вида, без текста на причината', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('feedback');
    addTearDown(() => directory.deleteSync(recursive: true));
    final log = CrashLog.inMemory(facts: () => facts, clock: () => testNow);
    final container = ProviderContainer(
      overrides: [
        dataDirectoryProvider.overrideWithValue(directory),
        settingsStoreProvider.overrideWithValue(SettingsStore.inMemory()),
        databaseKeyStoreProvider.overrideWithValue(const _RefusingKeys()),
        crashLogProvider.overrideWithValue(log),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      await expectLater(
        container.read(databaseOpeningProvider.future),
        throwsA(isA<DatabaseOpenException>()),
      );
    });
    final report = log.reports.single;
    expect(report.type, 'DatabaseOpenException<keyUnavailable, StateError>');
    expect(report.frames, isEmpty);
    final l10n = lookupAppLocalizations(const Locale('bg'));
    expect(
      whatHappened(l10n, log.reports),
      'Дневникът не можа да се отвори на 22 декември.',
    );
    final body = FeedbackLetter(
      l10n,
      draft: const FeedbackDraft(),
      facts: facts,
      reports: log.reports,
    ).body;
    expect(body, contains('keyUnavailable'));
    expect(body, isNot(contains('Измислена')));
  });

  test('версията и сглобката са тези от pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $appVersion+$appBuild\n'));
    expect(
      File('lib/main.dart').readAsStringSync(),
      contains(r"version: '$appVersion ($appBuild)'"),
    );
  });

  test('„запазени“ се казва само при отворена база', () {
    Future<bool> safe(Future<Never>? failure) async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final container = ProviderContainer(
        overrides: [
          databaseOpeningProvider.overrideWith(
            (ref) => failure ?? Future.value(database),
          ),
        ],
      );
      addTearDown(container.dispose);
      expect(container.read(recordsAreSafeProvider), isFalse);
      try {
        await container.read(databaseOpeningProvider.future);
      } on Object {
        // Очаквано при неотворена база.
      }
      return container.read(recordsAreSafeProvider);
    }

    return () async {
      expect(await safe(null), isTrue);
      expect(
        await safe(
          Future.error(const DatabaseOpenException(DatabaseProblem.cannotRead)),
        ),
        isFalse,
      );
    }();
  });

  testWidgets('от „Още“ се стига до екрана', (tester) async {
    final (diary, _, _) = await open(tester, route: null);
    await diary.go(MoreRoutes.more);
    await _tap(tester, 'Обратна връзка');
    expect(find.text('За какво пишете?'), findsOneWidget);
    expect(find.byType(DatabaseErrorPage), findsNothing);
  });

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('изглед: ${language.code}, ${theme.name}, '
            '${(scale * 100).round()} %, ширина 320', (tester) async {
          final semantics = tester.ensureSemantics();
          final (diary, _, _) = await open(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 640),
            reports: [report(CrashStage.stopped)],
            route: null,
          );
          expect(find.byType(CrashCard), findsOneWidget);
          expect(tester.takeException(), isNull);
          // Само картата: заглавието на „Днес“ е на друг етап.
          for (final text in tester.renderObjectList<RenderParagraph>(
            find.descendant(
              of: find.byType(CrashCard),
              matching: find.byType(RichText),
            ),
          )) {
            expect(
              text.getMinIntrinsicWidth(double.infinity),
              lessThanOrEqualTo(text.size.width + 1),
            );
          }
          final bg = language == AppLanguage.bulgarian;
          await _tap(tester, bg ? 'Прегледай' : 'Review');
          expect(diary.container.read(feedbackDraftProvider).preview, isTrue);
          expect(tester.takeException(), isNull);
          expectWholeWords(tester, 'Обратна връзка');
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          semantics.dispose();
        });
      }
    }
  }
}
