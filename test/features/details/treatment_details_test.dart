// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/models.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/details/detail.dart';
import 'package:ahc_diary/features/details/emergency_care.dart';
import 'package:ahc_diary/features/details/intake_details.dart';
import 'package:ahc_diary/features/details/oxygen_details.dart';
import 'package:ahc_diary/features/details/product_details.dart';
import 'package:ahc_diary/features/details/ready_answers.dart';
import 'package:ahc_diary/features/doctor/doctor_routes.dart';
import 'package:ahc_diary/features/settings/settings_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_app.dart';
import 'details_support.dart';

/// Държи черновата, както ще я държи екранът.
class _Host<D> extends StatefulWidget {
  const _Host({required this.create, required this.builder});

  final D Function(AppLocalizations l10n) create;
  final Widget Function(D draft, VoidCallback changed) builder;

  @override
  State<_Host<D>> createState() => _HostState<D>();
}

class _HostState<D> extends State<_Host<D>> {
  D? _draft;

  @override
  Widget build(BuildContext context) => widget.builder(
    _draft ??= widget.create(context.l10n),
    () => setState(() {}),
  );
}

void main() {
  setUpAll(loadAppFonts);

  Future<AidGiven> oxygen(TestDiary diary, {bool stopped = true}) async {
    final child = await diary.childId();
    final episodes = diary.container.read(episodesRepositoryProvider);
    final id = await episodes.add(
      EpisodesCompanion(
        childId: Value(child),
        startedAt: Value(testNow),
        startedAtOffset: const Value(120),
        startPrecision: const Value(StartPrecision.seen),
        type: const Value(EpisodeType.unknown),
      ),
    );
    final aid = await episodes.aid.add(
      AidGivenTableCompanion(
        childId: Value(child),
        episodeId: Value(id),
        freeText: const Value('Кислород'),
        givenAt: Value(testNow),
        givenAtOffset: const Value(120),
        endedAt: Value(stopped ? testNow : null),
        endedAtOffset: Value(stopped ? 120 : null),
      ),
    );
    return (await episodes.aid.byId(aid))!;
  }

  group('готовите отговори', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final bg = lookupAppLocalizations(const Locale('bg'));

    test('на всички езици са еднакъв брой и в един ред', () {
      for (final answers in ReadyAnswers.values) {
        expect(answers.on(en), hasLength(answers.on(bg).length));
      }
    });

    test('познават се и на другия език и се показват на този на екрана', () {
      const answers = ReadyAnswers.oxygenAfter;
      final stored = '37,5, ${answers.on(bg)[2]}, ${answers.on(bg)[4]}';
      expect(
        answers.translated(en, stored),
        '37,5, ${answers.on(en)[2]}, ${answers.on(en)[4]}',
      );
      expect(answers.isIn(stored, 2), isTrue);
      expect(answers.toggled(en, stored, 2), '37,5, ${answers.on(bg)[4]}');
      // Част от дума не е отговор.
      expect(answers.isIn('${answers.on(bg)[2]}та', 2), isFalse);
    });

    test('„нищо не забелязах“ и другите се изключват в двете посоки', () {
      const answers = ReadyAnswers.oxygenAfter;
      final options = answers.on(bg), nothing = options.length - 1;
      final two = answers.toggled(bg, options[0], 2);
      expect(two, '${options[0]}, ${options[2]}');
      expect(answers.toggled(bg, two, nothing), options.last);
      expect(
        answers.toggled(bg, 'мое, ${options.last}', 2),
        'мое, ${options[2]}',
      );
      // И когато е избрано на другия език.
      expect(answers.toggled(bg, answers.on(en).last, 0), options[0]);
    });

    test('непипнатото остава, както е записано', () {
      final form = ReadyAnswers.form;
      final draft = ProductDetailsDraft(
        PlanItem(
          id: 'i',
          childId: 'c',
          createdAt: testNow,
          updatedAt: testNow,
          revision: 1,
          deviceId: 'd',
          role: PlanRole.ongoing,
          category: PlanCategory.medicine,
          name: 'Продукт',
          times: const [],
          reminder: false,
          form: form.on(bg).first,
        ),
        en,
      );
      expect(draft.form.text, form.on(en).first);
      expect(draft.isChanged, isFalse);
      expect(draft.formFor(PlanCategory.medicine), form.on(bg).first);
      draft.dispose();
    });
  });

  testWidgets('след кислорода: пациентът е само за четене', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final given = await oxygen(diary);
    final patient = await diary.patient();
    final child = (await diary.container.read(patientsProvider.future))
        .firstWhere((c) => c.id == patient.child);
    await diary.show((_) => OxygenAfterFields(child: child, given: given));
    expect(find.byType(TextField), findsNothing);
  });

  group('форма, капки и срок', () {
    late ProductDetailsDraft draft;

    Future<TestDiary> start(
      WidgetTester tester, {
      PlanCategory category = PlanCategory.medicine,
      bool on = true,
    }) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      if (on) {
        await diary.turnOn([Detail.form, Detail.dropsPerMl, Detail.expiresOn]);
      }
      await diary.show(
        (child) => _Host(
          create: (l10n) => draft = ProductDetailsDraft(null, l10n),
          builder: (draft, changed) => ProductDetailsFields(
            child: child,
            draft: draft,
            category: category,
            today: today,
            checked: true,
            onChanged: changed,
          ),
        ),
      );
      return diary;
    }

    testWidgets('изключените не се виждат, а кислородът няма такива', (
      tester,
    ) async {
      await start(tester, on: false);
      expect(find.byType(TextField), findsNothing);
      await start(tester, category: PlanCategory.oxygen);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('готов отговор, капки с формат и чист отказ', (tester) async {
      final diary = await start(tester);
      final l10n = diary.l10n;
      expect(draft.isChanged, isFalse);
      final option = l10n.detailsFormOptions.split('; ')[2];
      await diary.tapText(option);
      expect(draft.formFor(PlanCategory.medicine), option);
      await diary.tap(find.widgetWithText(InkWell, option));
      expect(draft.formFor(PlanCategory.medicine), isNull);
      await diary.enter(l10n.detailsDropsPerMl, '20,5');
      expect(draft.dropsFor(PlanCategory.medicine), 20.5);
      await diary.enter(l10n.detailsDropsPerMl, '1,000');
      final child = (await diary.children).single;
      expect(draft.isDropsValid(child, PlanCategory.medicine), isFalse);
      // Скритото поле не спира записа и не влиза в него.
      expect(draft.isDropsValid(child, PlanCategory.oxygen), isTrue);
      expect(draft.dropsFor(PlanCategory.oxygen), isNull);
      expect(draft.formFor(PlanCategory.measure), isNull);
      expect(find.textContaining('from 1 to 200'), findsOneWidget);
      await diary.enter(l10n.detailsDropsPerMl, '');
      expect(draft.isDropsValid(child, PlanCategory.medicine), isTrue);
      expect(draft.isChanged, isFalse);
    });
  });

  group('приемът', () {
    late IntakeDetailsDraft draft;

    Future<TestDiary> start(WidgetTester tester, IntakeStatus status) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      await diary.turnOn([Detail.missedReason, Detail.givenBy]);
      final item = await diary.product('Продукт');
      await diary.container
          .read(intakesRepositoryProvider)
          .add(
            IntakesCompanion(
              childId: Value(await diary.childId()),
              planItemId: Value(item),
              day: Value(today),
              status: const Value(IntakeStatus.given),
              givenBy: const Value('Баба'),
            ),
          );
      await diary.show(
        (child) => _Host(
          create: (l10n) => draft = IntakeDetailsDraft(null, l10n),
          builder: (draft, changed) => IntakeDetailsFields(
            child: child,
            draft: draft,
            status: status,
            onChanged: changed,
          ),
        ),
      );
      return diary;
    }

    testWidgets('пропуснат: пита за причина, не за даващия', (tester) async {
      final diary = await start(tester, IntakeStatus.missed);
      final l10n = diary.l10n;
      expect(find.text(l10n.detailsGivenBy), findsNothing);
      final reason = l10n.detailsMissedReasonOptions.split('; ').first;
      await diary.tapText(reason);
      expect(draft.missedReasonFor(IntakeStatus.missed), reason);
      // Сменен статус не оставя причина към даден прием.
      expect(draft.missedReasonFor(IntakeStatus.given), isNull);
    });

    testWidgets('даден: предлага вече писаните имена, без избор', (
      tester,
    ) async {
      final diary = await start(tester, IntakeStatus.given);
      expect(find.text(diary.l10n.detailsMissedReason), findsNothing);
      expect(draft.givenByFor(IntakeStatus.given), isNull);
      await diary.tapText('Баба');
      expect(draft.givenByFor(IntakeStatus.given), 'Баба');
      expect(draft.givenByFor(IntakeStatus.missed), isNull);
    });
  });

  group('след кислорода', () {
    Future<AidGiven> saved(TestDiary diary, String id) async =>
        (await diary.container.read(episodesRepositoryProvider).aid.byId(id))!;

    Future<void> show(TestDiary diary, String id) async {
      final child = await diary.childId();
      await diary.show(
        (c) => Consumer(
          builder: (_, ref, _) => OxygenAfterFields(
            child: c,
            given: ref
                .watch(aidGivenProvider(child))
                .requireValue
                .firstWhere((g) => g.id == id),
          ),
        ),
      );
    }

    testWidgets('пази се само; отговорите се събират с написаното', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final given = await oxygen(diary);
      diary.container.listen(
        aidGivenProvider(await diary.childId()),
        (_, _) {},
      );
      await tester.pumpAndSettle();
      await show(diary, given.id);
      expect(find.byType(TextField), findsNothing);
      await diary.turnOn([Detail.oxygenAfter]);
      final reasons = l10n.detailsOxygenStopOptions.split('; ');
      final effects = l10n.detailsOxygenAfterOptions.split('; ');
      await diary.tapText(reasons[1]);
      expect((await saved(diary, given.id)).stopReason, reasons[1]);
      await diary.enter(l10n.detailsOxygenAfter, 'Red cheek');
      await diary.tapText(effects[2]);
      await diary.tapText(effects[4]);
      expect(
        (await saved(diary, given.id)).afterEffects,
        'Red cheek, ${effects[2]}, ${effects[4]}',
      );
      await diary.tapText(effects[2]);
      expect(
        (await saved(diary, given.id)).afterEffects,
        'Red cheek, ${effects[4]}',
      );
      // Другото поле не е пипнато.
      expect((await saved(diary, given.id)).stopReason, reasons[1]);

      await diary.refuse('aid_given');
      await diary.tapText(effects[5]);
      expect(find.text(l10n.commonSaveError), findsOneWidget);
    });

    testWidgets('написаното не се пренарежда; „нищо“ е само; пациент не пише', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      final given = await oxygen(diary);
      final child = await diary.childId();
      diary.container.listen(aidGivenProvider(child), (_, _) {});
      await tester.pumpAndSettle();
      await diary.turnOn([Detail.oxygenAfter]);
      await show(diary, given.id);
      final effects = l10n.detailsOxygenAfterOptions.split('; ');
      await diary.enter(l10n.detailsOxygenAfter, 'беше 37,5,  после 38');
      await diary.tapText(effects[2]);
      await diary.tapText(effects[2]);
      expect(
        (await saved(diary, given.id)).afterEffects,
        'беше 37,5,  после 38',
      );
      await diary.tapText(effects[2]);
      await diary.tapText(effects.last);
      expect(
        (await saved(diary, given.id)).afterEffects,
        'беше 37,5,  после 38, ${effects.last}',
      );
      final reasons = l10n.detailsOxygenStopOptions.split('; ');
      await diary.enter(l10n.detailsOxygenStop, 'след 37,5');
      await diary.tapText(reasons[0]);
      await diary.tapText(reasons[2]);
      expect(
        (await saved(diary, given.id)).stopReason,
        'след 37,5, ${reasons[2]}',
      );
    });

    testWidgets('докато тече, не се пита', (tester) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      await diary.turnOn([Detail.oxygenAfter]);
      final given = await oxygen(diary, stopped: false);
      diary.container.listen(
        aidGivenProvider(await diary.childId()),
        (_, _) {},
      );
      await tester.pumpAndSettle();
      await show(diary, given.id);
      expect(find.byType(TextField), findsNothing);
    });
  });

  testWidgets('списъкът за кислорода има източник и не казва дебит', (
    tester,
  ) async {
    final diary = await pumpDiary(
      tester,
      language: AppLanguage.bulgarian,
      children: ['Първо'],
    );
    await diary.show((_) => const OxygenSafetyCard());
    expect(find.textContaining('NHS'), findsOneWidget);
    expect(find.textContaining('л/мин'), findsNothing);
    // Разстоянието е от доставчика, не от нас.
    expect(find.textContaining(RegExp(r'\d')), findsNothing);
  });

  group('спешната карта', () {
    testWidgets('последното тегло е с датата си и е само на това дете', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
      final l10n = diary.l10n;
      final child = (await diary.children).first;
      String? weight() => emergencyWeight(
        l10n,
        diary.container.read(latestWeightProvider(child.id)),
      );
      diary.container.listen(latestWeightProvider(child.id), (_, _) {});
      await tester.pumpAndSettle();
      expect(weight(), isNull);
      for (final (index, value, day) in [
        (0, 18.4, Day(2026, 12, 12)),
        (0, 17.0, Day(2026, 6, 1)),
        (1, 30.0, today),
      ]) {
        await diary.observe(
          ObservationKind.weight,
          index: index,
          value: value,
          day: day,
        );
      }
      await tester.pumpAndSettle();
      expect(weight(), '18.4\u00A0kg, measured on 12 December 2026');
    });

    test('докато се чете и при грешка не се мълчи, че няма тегло', () {
      final l10n = lookupAppLocalizations(const Locale('en'));
      expect(emergencyWeight(l10n, const AsyncLoading()), l10n.detailsLoading);
      expect(
        emergencyWeight(l10n, AsyncError(StateError('x'), StackTrace.empty)),
        l10n.commonLoadError,
      );
      expect(emergencyWeight(l10n, const AsyncData(null)), isNull);
    });

    testWidgets('трите полета влизат в записа, празното е „няма“', (
      tester,
    ) async {
      final diary = await pumpDiary(tester, children: ['Първо']);
      final l10n = diary.l10n;
      late EmergencyCareDraft draft;
      await diary.show(
        (child) => _Host(
          create: (_) => draft = EmergencyCareDraft(child),
          builder: (draft, changed) => EmergencyCareFields(
            child: child,
            draft: draft,
            onChanged: changed,
          ),
        ),
      );
      expect(find.textContaining(l10n.commonNoData), findsOneWidget);
      await diary.enter(l10n.detailsCalming, 'Dark room');
      expect(draft.isChanged, isTrue);
      final values = draft.addTo(const ChildrenCompanion());
      expect(values.calming, const Value('Dark room'));
      expect(values.feeding, const Value<String?>(null));
      await diary.tapText(l10n.detailsWeightAdd);
      expect(find.text(l10n.commonSave), findsOneWidget);
    });
  });

  testWidgets('до подробностите се стига от настройките и от пациента', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
    final l10n = diary.l10n;
    await diary.turnOn([Detail.pulse, Detail.weight]);
    await diary.push(SettingsRoutes.settings);
    expect(find.text(l10n.detailsSettingsCount(2)), findsOneWidget);
    await diary.tapText(l10n.detailsSettingsCount(2));
    expect(find.text(l10n.detailsTitleFor('Първо')), findsOneWidget);
    final patient = await diary.patient();
    await diary.go(DoctorRoutes.patient(patient.child));
    await diary.tapText(l10n.detailsTitle);
    expect(find.text('Обрив'), findsOneWidget);
    expect(find.text(l10n.detailsAdd), findsNothing);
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
          children: ['Първо'],
        );
        await diary.turnOn(Detail.values);
        final given = await oxygen(diary);
        for (final (name, builder) in <(String, Widget Function(Child))>[
          (
            'продукт',
            (child) => _Host(
              create: (l10n) => ProductDetailsDraft(null, l10n),
              builder: (draft, changed) => ProductDetailsFields(
                child: child,
                draft: draft,
                category: PlanCategory.medicine,
                today: today,
                checked: true,
                onChanged: changed,
              ),
            ),
          ),
          (
            'прием',
            (child) => _Host(
              create: (l10n) => IntakeDetailsDraft(null, l10n),
              builder: (draft, changed) => IntakeDetailsFields(
                child: child,
                draft: draft,
                status: IntakeStatus.partly,
                onChanged: changed,
              ),
            ),
          ),
          (
            'кислород',
            (child) => Column(
              children: [
                const OxygenSafetyCard(),
                OxygenAfterFields(child: child, given: given),
              ],
            ),
          ),
          (
            'спешна карта',
            (child) => _Host(
              create: (_) => EmergencyCareDraft(child),
              builder: (draft, changed) => EmergencyCareFields(
                child: child,
                draft: draft,
                onChanged: changed,
              ),
            ),
          ),
        ]) {
          await diary.show(builder);
          expect(tester.takeException(), isNull, reason: name);
          expectWholeWords(tester, name);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await tester.tap(find.byTooltip(diary.l10n.commonBack));
          await tester.pumpAndSettle();
        }
        semantics.dispose();
      });
    }
  }
}
