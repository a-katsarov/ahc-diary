// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:async';
import 'dart:io';

import 'package:ahc_diary/app/formats.dart';
import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/router.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/device/quick_record_device.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/quick_record/quick_record_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:ahc_diary/features/treatment/form_fields.dart' show PickerLabel;
import 'package:ahc_diary/features/treatment/plan_text.dart';
import 'package:ahc_diary/features/treatment/treatment_routes.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../features/quick_record/support.dart' show fakeDevice;
import '../features/treatment/plan_support.dart';
import 'filled_diary.dart';
import 'pump_app.dart';
import 'screen_checks.dart';

/// Въпросите от `confirm`: заглавие, текст, потвърждение и отказ. Ключът е
/// изразът за заглавието в кода; [_checkSources] пада, ако се появи нов.
Map<String, (String, String, String, String?)> _questions(
  AppLocalizations l10n,
) {
  final formats = Formats(l10n);
  final time = formats.time(const ClockTime(20, 0));
  final moment = '${formats.shortDate(Day(2026, 12, 21))}, $time';
  final name = l10n.localeName == 'bg' ? 'Примерно' : 'Example';
  return {
    'l10n.childDiscardTitle': (
      l10n.childDiscardTitle,
      l10n.childDiscardBody,
      // Най-дългият от трите бутона с този въпрос.
      l10n.treatmentStopMistake,
      l10n.childDiscardStay,
    ),
    'l10n.databaseMissingNewTitle': (
      l10n.databaseMissingNewTitle,
      l10n.databaseMissingNewBody,
      l10n.databaseMissingNew,
      null,
    ),
    'l10n.doctorJoinTitle': (
      l10n.doctorJoinTitle,
      l10n.doctorJoinBody(name, name),
      l10n.doctorJoin,
      null,
    ),
    'l10n.backupErasedQuestion': (
      l10n.backupErasedQuestion,
      l10n.backupErasedBody,
      l10n.backupErasedDelete,
      null,
    ),
    'l10n.backupUndoQuestion': (
      l10n.backupUndoQuestion,
      l10n.backupUndoBody,
      l10n.backupUndo,
      null,
    ),
    'l10n.videoDeleteTitle': (
      l10n.videoDeleteTitle,
      l10n.videoDeleteBody,
      l10n.videoDelete,
      null,
    ),
    'l10n.videoDiscardTitle': (
      l10n.videoDiscardTitle,
      l10n.videoDiscardBody,
      l10n.videoDiscard,
      null,
    ),
    'l10n.videoUnlinkedDeleteTitle(names.length)': (
      l10n.videoUnlinkedDeleteTitle(12),
      l10n.videoUnlinkedDeleteBody,
      l10n.videoUnlinkedDelete,
      null,
    ),
    r"'${l10n.treatmentPendingDrop}?'": (
      '${l10n.treatmentPendingDrop}?',
      l10n.treatmentPendingDropBody,
      l10n.treatmentPendingDrop,
      null,
    ),
    'l10n.treatmentDeleteTitle(_item!.name)': (
      l10n.treatmentDeleteTitle(name),
      l10n.treatmentDeleteBody,
      l10n.commonDelete,
      null,
    ),
    'l10n.treatmentAheadTitle(context.formats.time(time))': (
      l10n.treatmentAheadTitle(time),
      l10n.treatmentAheadBody,
      l10n.treatmentAheadConfirm,
      null,
    ),
    'l10n.quickRecordDeleteTitle': (
      l10n.quickRecordDeleteTitle,
      l10n.quickRecordDeleteBody,
      l10n.commonDelete,
      null,
    ),
    'l10n.episodeReopenTitle': (
      l10n.episodeReopenTitle,
      l10n.episodeReopenBody(moment),
      l10n.episodeReopen,
      null,
    ),
    'l10n.episodeLongTitle': (
      l10n.episodeLongTitle,
      l10n.episodeLongBody(moment, moment),
      l10n.commonYes,
      l10n.episodeLongFix,
    ),
    'l10n.episodeSecondTitle': (
      l10n.episodeSecondTitle,
      l10n.episodeSecondBody(moment),
      l10n.episodeSecondSave,
      null,
    ),
    'l10n.feedbackLongTitle': (
      l10n.feedbackLongTitle,
      l10n.feedbackLongBody,
      l10n.feedbackLongConfirm,
      null,
    ),
    'l10n.feedbackNoMailTitle': (
      l10n.feedbackNoMailTitle,
      l10n.feedbackNoMailBodyAddress('0@0'),
      l10n.feedbackCopy,
      l10n.commonClose,
    ),
    'l10n.settingsNoBrowserTitle': (
      l10n.settingsNoBrowserTitle,
      l10n.settingsNoBrowserBody('0://0.0'),
      l10n.settingsCopyAddress,
      l10n.commonClose,
    ),
    'l10n.doctorDeleteTitle': (
      l10n.doctorDeleteTitle,
      l10n.doctorDeleteBody,
      l10n.doctorDelete,
      null,
    ),
  };
}

/// Колко прозореца отваря всеки файл. Нов прозорец се добавя тук и в
/// [filledDialogs], за да не остане непроверен.
const _windows = {
  'lib/features/episode/episode_live_page.dart': 1,
  'lib/features/episode/move_button.dart': 1,
  'lib/features/more/more_page.dart': 1,
  'lib/features/quick_record/quick_record_question.dart': 1,
  'lib/features/reports/calendar_tab.dart': 1,
  'lib/features/settings/about_page.dart': 1,
  'lib/features/treatment/intake_sheet.dart': 3,
  'lib/features/treatment/plan_item_page.dart': 5,
  'lib/widgets/date_time_fields.dart': 2,
  'lib/widgets/feedback.dart': 1,
};

void _checkSources() {
  final windows = <String, int>{};
  final titles = <String>{};
  final opens = RegExp(
    r'\bshow(?:ModalBottomSheet|BottomSheet|Dialog|GeneralDialog|'
    r'AdaptiveDialog|Cupertino\w+|DatePicker|TimePicker|DateRangePicker|Menu|'
    r'LicensePage|AboutDialog)(?:<|\()',
  );
  final asks = RegExp(r'\bconfirm\(\s*context,\s*title: (.*?),\n');
  for (final file in Directory('lib').listSync(recursive: true)) {
    if (file is! File || !file.path.endsWith('.dart')) continue;
    final source = file.readAsStringSync();
    final count = opens.allMatches(source).length;
    if (count > 0) windows[file.path] = count;
    for (final match in asks.allMatches(source)) {
      titles.add(match[1]!.replaceFirst('context.l10n', 'l10n'));
    }
  }
  expect(windows, _windows);
  expect(
    titles,
    _questions(lookupAppLocalizations(const Locale('en'))).keys.toSet(),
  );
}

/// Листовете и диалозите на един език, в двете теми, при 200 % и ширина 320.
/// Своите прозорци се отварят с докосване, както от родителя.
void filledDialogs(AppLanguage language) {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting(language.code);
  });

  test('всеки прозорец и въпрос в lib е в проверката', _checkSources);

  for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
    testWidgets('листове и диалози: ${language.code}, ${theme.name}, 200 %', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final device = fakeDevice();
      final filled = await pumpFilledDiary(
        tester,
        language: language,
        theme: theme,
        textScale: 2,
        size: const Size(320, 640),
        overrides: [quickRecordDeviceProvider.overrideWithValue(device)],
      );
      final diary = filled.diary;
      final l10n = lookupAppLocalizations(Locale(language.code));
      final formats = Formats(l10n);
      final problems = <String>[];
      // Откъде е грешката: `takeException` дава само текста ѝ.
      final report = FlutterError.onError;
      FlutterError.onError = (details) {
        final own = '${details.stack}'
            .split('\n')
            .where((line) => line.contains('package:ahc_diary'))
            .take(2);
        problems.add('от: ${own.join(' | ')}');
        report?.call(details);
      };
      final checked = <String>[];

      Future<void> check(
        String name,
        Finder window, {
        bool system = false,
      }) async {
        // Прозорецът трябва да е отворен, иначе проверката би минала напразно.
        expect(window, findsOneWidget, reason: name);
        checked.add(name);
        for (final problem in await problemsOn(
          tester,
          language: language,
          tall: const Size(320, 4000),
          within: window,
          system: system,
        )) {
          problems.add('$name: $problem');
        }
      }

      final dialog = find.byType(Dialog), sheet = find.byType(BottomSheet);
      Future<void> press(String text) => tester.tapOn(find.text(text).last);
      Future<void> open(String screen) async {
        // Екранът под прозорец не се сменя, преди той да е затворен.
        for (final window in [dialog, sheet]) {
          while (window.evaluate().isNotEmpty) {
            Navigator.of(tester.element(window.last)).pop();
            await tester.pumpAndSettle();
          }
        }
        await diary.go(TodayRoutes.today);
        await diary.push(filled.screens[screen] ?? screen);
      }

      Future<void> close(String label) async {
        await tester.tap(
          find.descendant(of: dialog, matching: find.text(label)),
        );
        await tester.pumpAndSettle();
      }

      // При едър текст надписът е над полето, а не в него.
      Future<void> pick<T extends Widget>(
        String label,
        void Function(T field) choose,
      ) async {
        choose(
          tester.widget<T>(
            find.descendant(
              of: find.byWidgetPredicate(
                (widget) => widget is PickerLabel && widget.label == label,
              ),
              matching: find.byType(T),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      final bulgarian = language == AppLanguage.bulgarian;
      final product = bulgarian ? 'Продукт едно' : 'Product one';
      Future<void> edit(String screen, {String? strength}) async {
        await open(screen);
        if (strength == null) return;
        await tester.enterText(fieldOf(l10n.treatmentStrength), strength);
        await tester.pumpAndSettle();
      }

      Future<void> changed(Day from) async {
        await press(l10n.treatmentChangeReal);
        await pick<DateField>(
          l10n.treatmentChangeFrom,
          (field) => field.onChanged(from),
        );
        await press(l10n.commonSave);
      }

      // Неуспешно отваряне се записва и се продължава: така едно пускане
      // показва всичко.
      Future<void> step(int number, Future<void> Function() body) async {
        try {
          await body();
        } on Object catch (error) {
          final last = checked.isEmpty ? 'началото' : checked.last;
          problems.add('стъпка $number, след „$last“: ${'$error'.trim()}');
        }
      }

      // Листът за един прием и трите му прозореца.
      await step(1, () async {
        await open('приеми за минал ден');
        await press(product);
        await check('прием: пропуснат', sheet);
        await press(l10n.enumIntakeGiven);
        await check('прием: даден', sheet);
        await pick<TimeField>(
          l10n.treatmentActualTime,
          (field) => field.onChanged(const ClockTime(1, 0)),
        );
        await press(l10n.commonSave);
        await check('прием: в кой ден', dialog);
      });
      await step(2, () async {
        await open('приеми за минал ден');
        await press(bulgarian ? 'Продукт две' : 'Product two');
        await press(l10n.commonSave);
        await check('прием: няма избор', dialog);
        await close(l10n.commonClose);
      });
      // Пристъпът.
      await step(3, () async {
        await open('текущ пристъп');
        await tester.tapOn(
          find.widgetWithText(ChoiceTile, l10n.episodeBreathingOnly),
        );
        await check('знак: мина или грешка', dialog);
      });
      await step(4, () async {
        await open('подробности за пристъп');
        // Планираното количество пречи на местенето, докато не се потвърди.
        await press(l10n.episodeAidConfirmYes(l10n.amountText('2 ml')));
        await press(l10n.episodeMove);
        await check('преместване', dialog);
      });
      // Кога е бил бързият запис, когато часовникът е сгрешен.
      await step(5, () async {
        final child = (await diary.container.read(childrenProvider.future))
            .last;
        device
          ..tap(child.id, testNow.add(const Duration(hours: 5)))
          ..listener!();
        await tester.pumpAndSettle();
        await open(QuickRecordRoutes.lockScreen);
        await tester.scrollUntilVisible(
          find.text(l10n.quickRecordFutureChoose),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await press(l10n.quickRecordFutureChoose);
        await check('бърз запис: друг час', dialog);
      });
      // Въпросите при промяна в лечението.
      await step(6, () async {
        await edit('продукт', strength: '7 mg/ml');
        await changed(Day(2026, 12, 22));
        await check('промяна: днес вече е отбелязано', dialog);
      });
      await step(7, () async {
        await edit('продукт', strength: '7 mg/ml');
        await changed(Day(2026, 12, 10));
        await check('промяна: отметки със старата доза', dialog);
      });
      await step(8, () async {
        await edit('помощ при пристъп', strength: '7 mg/ml');
        await changed(Day(2026, 12, 10));
        await check('промяна: дадена помощ', dialog);
        await close(l10n.treatmentPastSome);
        await check('промяна: коя помощ', dialog);
      });
      await step(9, () async {
        await edit('продукт', strength: '7 mg/ml');
        await press(l10n.treatmentChangeFix);
        await press(l10n.commonSave);
        await check('поправка: и в отметките', dialog);
      });
      await step(10, () async {
        await edit('продукт');
        await pick<TimeField>(
          l10n.treatmentTimeOf(1),
          (field) => field.onChanged(const ClockTime(9, 0)),
        );
        await pick<TimeField>(
          l10n.treatmentTimeOf(2),
          (field) => field.onChanged(const ClockTime(10, 0)),
        );
        await press(l10n.treatmentChangeFix);
        await press(l10n.commonSave);
        await check('поправка: в кой час', dialog);
      });
      // Капките в 1 ml: първо попълване, после поправка.
      await step(11, () async {
        final plan = diary.container.read(planItemsRepositoryProvider);
        final drops = await diary.addItem(
          PlanItemsCompanion(
            name: Value(bulgarian ? 'Продукт капки' : 'Product drops'),
            amount: const Value('3'),
            unit: const Value(DoseUnit.drops),
            concentration: const Value('1 mg/ml'),
            times: const Value([ClockTime(8, 0)]),
            startedOn: Value(Day(2026, 12, 1)),
          ),
        );
        for (final day in [18, 19]) {
          await diary.container
              .read(intakesRepositoryProvider)
              .mark(
                (await plan.byId(drops.id))!,
                Day(2026, 12, day),
                const ClockTime(8, 0),
                IntakeStatus.given,
              );
        }
        Future<void> fill(String count) async {
          await open(TreatmentRoutes.edit(drops.id));
          await tester.enterText(fieldOf(l10n.detailsDropsPerMl), count);
          await tester.pumpAndSettle();
        }

        await fill('20');
        await press(l10n.commonSave);
        await check('капки: първо попълване', dialog);
        await close(l10n.commonYes);
        await fill('25');
        await press(l10n.treatmentChangeFix);
        await press(l10n.commonSave);
        await check('капки: поправка', dialog);
      });
      // Системните прозорци за дата, час и избор от списък.
      await step(12, () async {
        await open('отчет');
        await tester.tapOn(find.byType(DateField).first);
        await check('дата', dialog, system: true);
      });
      await step(13, () async {
        await open('ново: symptom');
        await tester.tapOn(find.byType(TimeField).first);
        await check('час', dialog, system: true);
      });
      await step(14, () async {
        // С един месец записи няма какво да се избира.
        await diary.container
            .read(exposuresRepositoryProvider)
            .setFactor(
              (await diary.child()).id,
              Day(2026, 11, 10),
              Factor.water.name,
              present: true,
            );
        await open('справки');
        await press(formats.monthYear(Day(2026, 12, 1)));
        await check('месец', dialog, system: true);
      });
      await step(15, () async {
        await open('продукт');
        final list = find.byWidgetPredicate(
          (widget) => widget is DropdownButtonFormField,
        );
        await tester.tapOn(list.first);
        await check('списък', find.byType(ListView).last);
      });
      // Въпросите с общия прозорец.
      await diary.go(TreatmentRoutes.treatment);
      final navigator = diary.container
          .read(routerProvider)
          .routerDelegate
          .navigatorKey;
      for (final (title, body, yes, no) in _questions(l10n).values) {
        unawaited(
          confirm(
            navigator.currentContext!,
            title: title,
            body: body,
            confirmLabel: yes,
            cancelLabel: no,
          ),
        );
        await tester.pumpAndSettle();
        await check('въпрос „$title“', dialog);
        await close(no ?? l10n.commonCancel);
      }

      FlutterError.onError = report;
      semantics.dispose();
      expect(problems.toSet().join('\n'), isEmpty);
      expect(checked, hasLength(19 + _questions(l10n).length));
    });
  }
}
