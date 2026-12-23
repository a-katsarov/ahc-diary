// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/data/db/database.dart';
import 'package:ahc_diary/data/providers.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/features/emergency/dialer.dart';
import 'package:ahc_diary/features/emergency/emergency_number.dart';
import 'package:ahc_diary/features/emergency/emergency_routes.dart';
import 'package:ahc_diary/features/today/today_routes.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Идва с url_launcher; пряка зависимост би била само за теста.
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/link.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../support/pump_app.dart';
import '../../support/records.dart' show at;
import '../treatment/plan_support.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> press(WidgetTester tester, Finder finder) async {
    await waitForMessage(tester);
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final language in AppLanguage.values) {
    for (final theme in [ThemeChoice.light, ThemeChoice.dark]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('картата се събира: ${language.code}, ${theme.name}, '
            '${(scale * 100).round()} %, 320', (tester) async {
          final diary = await pumpDiary(
            tester,
            language: language,
            theme: theme,
            textScale: scale,
            size: const Size(320, 640),
            children: ['Първо'],
          );
          Future<void> check() async {
            for (final route in [EmergencyRoutes.card, EmergencyRoutes.edit]) {
              // С бутона за връщане заглавието е най-тясно.
              await diary.go(TodayRoutes.today);
              await diary.push(route);
              expect(tester.takeException(), isNull, reason: route);
              expectWholeWords(tester, route);
            }
          }

          await check();
          await diary.seedPlan(bulgarian: language == AppLanguage.bulgarian);
          await diary.container
              .read(childrenRepositoryProvider)
              .patch(
                (await diary.child()).id,
                ChildrenCompanion(
                  variant: const Value('X1Y'),
                  epilepsy: const Value(Answer.yes),
                  apnea: const Value(Answer.unknown),
                  qtcMs: const Value(1),
                  qtcDate: Value(Day(2026, 1, 2)),
                  allergies: const Value('a'),
                  contacts: const Value('b 000'),
                  doctorPlan: const Value('c'),
                ),
              );
          await tester.pumpAndSettle();
          await check();
        });
      }
    }
  }

  testWidgets('непопълненото е „nothing entered“, не „няма“', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.push(EmergencyRoutes.card);
    // Да не се дава, план, вариант, алергии, епилепсия, апнея, анестезия, контакти,
    // при пристъп и постоянно. Тегло, обичаен пристъп, успокояване и хранене
    // не заемат място, докато не са въведени.
    expect(find.text('nothing entered'), findsNWidgets(10));
    expect(find.text('no result entered'), findsOneWidget);
    expect(find.text('no records'), findsNWidgets(2));
    expect(find.text('No'), findsNothing);
  });

  testWidgets('езикът на картата е отделен от приложението', (tester) async {
    final diary = await pumpDiary(
      tester,
      language: AppLanguage.bulgarian,
      children: ['Първо'],
    );
    await diary.seedPlan();
    await diary.push(EmergencyRoutes.card);
    expect(find.text('Рискове'), findsOneWidget);
    expect(find.textContaining('Attacks of paralysis'), findsOneWidget);
    expect(find.textContaining('Старо лекарство'), findsNothing);
    expect(
      find.text('Кислород, 1 л/мин, 20 декември 2026 в 10:05'),
      findsOneWidget,
    );
    await press(tester, find.text('English'));
    expect(find.text('Risks'), findsOneWidget);
    // Име, мярка и десетичен знак следват езика на картата.
    expect(
      find.text('Oxygen, 1.5 L/min, 2 min, reservoir mask'),
      findsOneWidget,
    );
    expect(
      find.text('Oxygen, 1 L/min, 20 December 2026 at 10:05'),
      findsOneWidget,
    );
    expect(
      diary.container.read(settingsProvider).language,
      AppLanguage.bulgarian,
    );
  });

  testWidgets('попълване, изчистване на отговор и проверка на QTc', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.push(EmergencyRoutes.card);
    await press(tester, find.text('Fill in or change the card'));
    await tester.enterText(fieldOf('Allergies'), 'none, confirmed');
    await tester.enterText(fieldOf('QTc, in ms'), '4,1');
    await press(tester, find.text('Yes').first);
    await press(tester, find.text('Yes').last);
    await press(tester, find.text('Yes').last);
    await press(tester, find.text('Save'));
    expect(find.textContaining('Enter a whole number'), findsWidgets);
    await tester.enterText(fieldOf('QTc, in ms'), '');
    await press(tester, find.text('Save'));

    final child = await diary.child();
    expect(child.allergies, 'none, confirmed');
    expect(child.epilepsy, Answer.yes);
    expect(child.apnea, isNull);
    expect(child.qtcMs, isNull);
    expect(find.text('none, confirmed'), findsOneWidget);
    // „Да“ не се дописва с твърдение за гърч.
    expect(find.text('Yes'), findsOneWidget);
  });

  testWidgets('„не се спира внезапно“ е отметка, не разпознато име', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.addItem(const PlanItemsCompanion(name: Value('Флунаризин')));
    await diary.push(EmergencyRoutes.card);
    expect(find.textContaining('stopped suddenly'), findsNothing);
    final item = await diary.addItem(
      const PlanItemsCompanion(name: Value('Example')),
    );
    await diary.items.patch(
      item.id,
      const PlanItemsCompanion(doNotStopAbruptly: Value(true)),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Not to be stopped suddenly (as the doctor said): Example',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('последно дадено: всичко от пристъпа, с непотвърденото', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final child = (await diary.child()).id;
    final medicine = await diary.addItem(
      const PlanItemsCompanion(
        role: Value(PlanRole.duringEpisode),
        name: Value('Example'),
      ),
    );
    final oxygen = await diary.addItem(
      const PlanItemsCompanion(
        role: Value(PlanRole.duringEpisode),
        category: Value(PlanCategory.oxygen),
        name: Value('Кислород'),
      ),
    );
    final episodes = diary.container.read(episodesRepositoryProvider);
    Future<void> episode(
      String day,
      List<(String, String?, String)> aid,
    ) async {
      final start = at(day, '10:00');
      final id = await episodes.add(
        EpisodesCompanion(
          childId: Value(child),
          startedAt: Value(start.utc),
          startedAtOffset: Value(start.offsetMinutes),
          startPrecision: const Value(StartPrecision.seen),
          type: const Value(EpisodeType.plegia),
          endedAt: Value(start.utc.add(const Duration(hours: 1))),
        ),
      );
      for (final (item, amount, time) in aid) {
        await episodes.aid.add(
          AidGivenTableCompanion(
            childId: Value(child),
            episodeId: Value(id),
            planItemId: Value(item),
            actualAmount: Value(amount),
            givenAt: Value(at(day, time).utc),
            givenAtOffset: Value(start.offsetMinutes),
          ),
        );
      }
    }

    await episode('2026-12-18', [(medicine.id, '9 ml', '10:10')]);
    await episode('2026-12-20', [
      (medicine.id, null, '10:10'),
      (oxygen.id, '1,5 л/мин', '10:20'),
    ]);
    await diary.push(EmergencyRoutes.card);
    expect(
      find.text('Example, amount not confirmed, 20 December 2026 at 10:10'),
      findsOneWidget,
    );
    expect(
      find.text('Oxygen, 1.5 L/min, 20 December 2026 at 10:20'),
      findsOneWidget,
    );
    expect(find.textContaining('9 ml'), findsNothing);
  });

  testWidgets('Н5. и Н6. свободен текст и последните 24 часа', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final child = (await diary.child()).id;
    final episodes = diary.container.read(episodesRepositoryProvider);
    Future<void> give(String day, String time, String text) async {
      final moment = at(day, time);
      final id = await episodes.add(
        EpisodesCompanion(
          childId: Value(child),
          startedAt: Value(moment.utc),
          startedAtOffset: Value(moment.offsetMinutes),
          startPrecision: const Value(StartPrecision.seen),
          type: const Value(EpisodeType.plegia),
          endedAt: Value(moment.utc.add(const Duration(minutes: 5))),
        ),
      );
      await episodes.aid.add(
        AidGivenTableCompanion(
          childId: Value(child),
          episodeId: Value(id),
          freeText: Value(text),
          givenAt: Value(moment.utc),
          givenAtOffset: Value(moment.offsetMinutes),
        ),
      );
    }

    await give('2026-12-21', '14:00', 'older');
    await give('2026-12-21', '15:00', 'yesterday');
    await give('2026-12-22', '10:00', 'today');

    final item = await diary.addItem(
      const PlanItemsCompanion(
        name: Value('Planned'),
        amount: Value('3'),
        unit: Value(DoseUnit.ml),
        times: Value([ClockTime(8, 0), ClockTime(20, 0)]),
      ),
    );
    final intakes = diary.container.read(intakesRepositoryProvider);
    for (final (day, hour, status) in [
      (21, 8, IntakeStatus.given),
      (21, 20, IntakeStatus.given),
      (22, 8, IntakeStatus.partly),
    ]) {
      await intakes.mark(item, Day(2026, 12, day), ClockTime(hour, 0), status);
    }
    await diary.push(EmergencyRoutes.card);
    // „Сега“ е 14:20: 14:00 вчера вече е извън 24 часа.
    expect(find.textContaining('older'), findsNothing);
    expect(find.text('yesterday, 21 December 2026 at 15:00'), findsOneWidget);
    expect(find.text('today, 22 December 2026 at 10:00'), findsOneWidget);
    expect(
      find.text(
        'Planned: given 3 ml; planned time 21 December 2026 at 20:00, '
        'actual time not recorded',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Planned: partly, amount not confirmed; planned time '
        '22 December 2026 at 08:00, actual time not recorded',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('21 December 2026 at 08:00'), findsNothing);
  });

  test('Н8. „(0)“ след кода отпада, вътрешният номер не се набира', () {
    expect(dialable('+44 (0)20 0000 0000'), '+442000000000');
    expect(dialable('0044 (0) 20 0000'), '0044200000');
    expect(dialable('(02) 000 00 00'), '020000000');
    expect(dialable('02 000 000 вътр. 12'), isNull);
    expect(hasExtension('02 000 000 вътр. 12'), isTrue);
    expect(hasExtension('+000 12-34'), isFalse);
  });

  testWidgets('Н8. за вътрешен номер се казва къде да се напише', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.push(EmergencyRoutes.edit);
    await press(tester, find.text('Add a contact'));
    await tester.enterText(fieldOf('Name'), 'Person');
    await tester.enterText(fieldOf('Phone'), '000 000 ext 5');
    await tester.pumpAndSettle();
    await press(tester, find.text('Save'));
    expect(
      find.text('The phone cannot dial an extension. Write it in the note.'),
      findsWidgets,
    );
    expect((await diary.child()).contactList, isEmpty);
  });

  testWidgets('16. концентрация и партида са с надпис', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.addItem(
      const PlanItemsCompanion(
        category: Value(PlanCategory.supplement),
        name: Value('Example'),
        concentration: Value('1 mg/ml'),
        brandAndBatch: Value('A-1'),
      ),
    );
    await diary.push(EmergencyRoutes.card);
    expect(find.text('Strength: 1 mg/ml'), findsOneWidget);
    expect(find.text('Brand and batch: A-1'), findsOneWidget);
  });

  testWidgets('преместена от друго дете помощ: име и непотвърдено количество', (
    tester,
  ) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final child = (await diary.child()).id;
    final episodes = diary.container.read(episodesRepositoryProvider);
    final moment = at('2026-12-22', '10:00');
    final id = await episodes.add(
      EpisodesCompanion(
        childId: Value(child),
        startedAt: Value(moment.utc),
        startedAtOffset: Value(moment.offsetMinutes),
        startPrecision: const Value(StartPrecision.seen),
        type: const Value(EpisodeType.plegia),
        endedAt: Value(moment.utc.add(const Duration(minutes: 5))),
      ),
    );
    for (final (name, category, amount) in [
      ('Moved medicine', PlanCategory.medicine, null),
      ('Кислород', PlanCategory.oxygen, '1,5 л/мин'),
      ('Quiet room', PlanCategory.measure, null),
    ]) {
      await episodes.aid.add(
        AidGivenTableCompanion(
          childId: Value(child),
          episodeId: Value(id),
          productName: Value(name),
          productCategory: Value(category),
          actualAmount: Value(amount),
          givenAt: Value(moment.utc),
          givenAtOffset: Value(moment.offsetMinutes),
        ),
      );
    }
    await diary.push(EmergencyRoutes.card);
    const when = '22 December 2026 at 10:00';
    expect(
      find.text('Moved medicine, amount not confirmed, $when'),
      findsOneWidget,
    );
    expect(find.text('Oxygen, 1.5 L/min, $when'), findsOneWidget);
    expect(find.text('Quiet room, $when'), findsOneWidget);
  });

  testWidgets('друго дете в картата, без смяна в приложението', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо', 'Второ']);
    await diary.push(EmergencyRoutes.card);
    expect(find.text('Първо, 7 years'), findsOneWidget);
    await press(tester, find.text('Второ'));
    expect(find.text('Второ, 4 years'), findsOneWidget);
    // Редактира се само избраното в приложението дете.
    expect(find.text('Fill in or change the card'), findsNothing);
    expect(diary.container.read(activeChildProvider).value?.name, 'Първо');
  });

  testWidgets('общото за AHC е отделно от въведеното', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.push(EmergencyRoutes.card);
    expect(find.text('In general for AHC'), findsOneWidget);
    expect(
      find.text('Anaesthesia: risk of complications; tell the anaesthetist'),
      findsOneWidget,
    );
  });

  testWidgets('контакти, забранено, номер и дата на плана', (tester) async {
    final original = UrlLauncherPlatform.instance;
    addTearDown(() => UrlLauncherPlatform.instance = original);
    final phone = _FakePhone();
    UrlLauncherPlatform.instance = phone;
    final diary = await pumpDiary(tester, children: ['Първо']);
    final repository = diary.container.read(childrenRepositoryProvider);
    final id = (await diary.child()).id;
    await repository.patch(
      id,
      const ChildrenCompanion(contacts: Value('старата бележка')),
    );
    await diary.push(EmergencyRoutes.card);
    await press(tester, find.text('Fill in or change the card'));
    await tester.enterText(fieldOf('Do not give'), 'substance');
    await tester.enterText(fieldOf("Doctor's plan"), 'plan');
    await tester.enterText(fieldOf('Emergency number'), 'abc');
    await press(tester, find.text('Add a contact'));
    await tester.enterText(fieldOf('Name'), 'Person');
    await press(tester, find.text('Save'));
    expect(find.text('Enter a phone number.'), findsWidgets);
    await tester.enterText(fieldOf('Emergency number'), '911');
    await press(tester, find.text('Save'));
    expect(find.text('Enter the name and the phone.'), findsWidgets);
    await tester.enterText(fieldOf('Phone'), '+000 12-34');
    await press(tester, find.text('Save'));

    final child = await diary.child();
    expect(child.contactList.single.name, 'Person');
    expect(child.contacts, 'старата бележка');
    expect(child.doctorPlanChangedOn, Day(2026, 12, 22));
    expect(find.text('старата бележка'), findsOneWidget);
    expect(find.text('Last changed: 22 December 2026'), findsOneWidget);
    expect(
      find.textContaining('substance', findRichText: true),
      findsOneWidget,
    );
    await press(tester, find.byTooltip('Call Person'));
    await press(tester, find.text('Call 911'));
    expect(phone.opened, ['tel:+0001234', 'tel:911']);

    // Запис без промяна в плана не мести датата му.
    await repository.patch(
      id,
      ChildrenCompanion(doctorPlanChangedOn: Value(Day(2026, 1, 2))),
    );
    await tester.pumpAndSettle();
    await press(tester, find.text('Fill in or change the card'));
    await tester.enterText(fieldOf('Allergies'), 'x');
    await press(tester, find.text('Save'));
    expect((await diary.child()).doctorPlanChangedOn, Day(2026, 1, 2));
  });

  testWidgets('спрените през последните 30 дни са в картата', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    for (final (name, day) in [
      ('Recent', Day(2026, 12, 1)),
      ('Long ago', Day(2026, 11, 22)),
      ('Later', Day(2026, 12, 30)),
    ]) {
      await diary.addItem(
        PlanItemsCompanion(name: Value(name), endedOn: Value(day)),
      );
    }
    await diary.push(EmergencyRoutes.card);
    expect(find.text('Stopped in the last 30 days'), findsOneWidget);
    expect(find.text('stopped from 1 December 2026'), findsOneWidget);
    expect(find.text('Long ago'), findsNothing);
    expect(find.text('Later'), findsOneWidget);
  });

  testWidgets('насрочена промяна още не е в картата', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    final item = await diary.addItem(
      const PlanItemsCompanion(
        name: Value('Example'),
        amount: Value('9'),
        unit: Value(DoseUnit.ml),
        times: Value([ClockTime(9, 0)]),
      ),
    );
    await diary.container
        .read(planChangesRepositoryProvider)
        .add(
          PlanChangesCompanion(
            childId: Value(item.childId),
            planItemId: Value(item.id),
            changedOn: Value(Day(2026, 12, 23)),
            type: const Value(PlanChangeType.doseChanged),
            before: const Value('3 ml, 08:00'),
            after: const Value('9 ml, 09:00'),
          ),
        );
    await diary.push(EmergencyRoutes.card);
    expect(find.text('3 ml, 08:00'), findsOneWidget);
    expect(find.textContaining('9 ml'), findsNothing);
  });

  testWidgets('неуспешен запис: казва се и нищо не се губи', (tester) async {
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.push(EmergencyRoutes.edit);
    await tester.enterText(fieldOf('Allergies'), 'x');
    // Полето с фокус се превърта само; бутонът се търси след това.
    await tester.pumpAndSettle();
    await diary.failWrites('children');
    await press(tester, find.text('Save'));
    expect(
      find.text('This could not be saved. Please try again.'),
      findsOneWidget,
    );
    expect(find.text('x'), findsOneWidget);
    expect((await diary.child()).allergies, isNull);
  });

  testWidgets('112 отваря набирането, а без телефон показва номера', (
    tester,
  ) async {
    final original = UrlLauncherPlatform.instance;
    addTearDown(() => UrlLauncherPlatform.instance = original);
    final phone = _FakePhone();
    UrlLauncherPlatform.instance = phone;
    final diary = await pumpDiary(tester, children: ['Първо']);
    await diary.push(EmergencyRoutes.card);
    await press(tester, find.text('Call 112'));
    expect(phone.opened, ['tel:112']);
    expect(phone.modes, [PreferredLaunchMode.externalApplication]);
    expect(find.textContaining('Dial 112 yourself'), findsNothing);

    phone.answer = () => false;
    await press(tester, find.text('Call 112'));
    expect(find.textContaining('Dial 112 yourself'), findsOneWidget);
    phone.answer = () => throw PlatformException(code: 'no phone');
    expect(await openDialer('112'), isFalse);
  });
}

/// Телефон, който само помни какво е поискано.
class _FakePhone extends UrlLauncherPlatform {
  final opened = <String>[];
  final modes = <PreferredLaunchMode>[];
  bool Function() answer = () => true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    opened.add(url);
    modes.add(options.mode);
    return answer();
  }
}
