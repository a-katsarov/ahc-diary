// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/app/l10n.dart';
import 'package:ahc_diary/app/labels.dart';
import 'package:ahc_diary/app/theme/app_colors.dart';
import 'package:ahc_diary/app/theme/app_theme.dart';
import 'package:ahc_diary/domain/enums.dart';
import 'package:ahc_diary/domain/rules/rules.dart';
import 'package:ahc_diary/domain/time.dart';
import 'package:ahc_diary/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_app.dart';
import '../support/records.dart';

/// Витрина с всички общи компоненти в двете им състояния.
class Gallery extends StatelessWidget {
  const Gallery({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rules = RuleContext(zone: zone, now: testNow);
    final day = Day(2026, 12, 22);
    return AppPage(
      title: l10n.dailyTitle(l10n.childName),
      bottomBar: PrimaryButton(label: l10n.commonDone, onPressed: () {}),
      children: [
        SectionTitle(l10n.moreChildren, hint: l10n.childPrivacy, first: true),
        AdaptiveGrid(
          children: [
            for (final type in EpisodeType.values)
              ChoiceTile(
                label: l10n.episodeType(type),
                hint: l10n.episodeTypeHint(type),
                icon: type.symbol.icon,
                tone: type.symbol.tone,
                selected: type == EpisodeType.mixed,
                onTap: () {},
              ),
          ],
        ),
        const SizedBox(height: 12),
        BodyPartsPicker(
          selected: BodySide.left.limbs,
          tone: BadgeTone.blue,
          onChanged: (_) {},
        ),
        const SizedBox(height: 12),
        SegmentedChoice<UsualLevel>(
          values: UsualLevel.values,
          labelOf: l10n.usualLevel,
          selected: UsualLevel.usual,
          onChanged: (_) {},
        ),
        const SizedBox(height: 12),
        SegmentedChoice<StateKind>(
          values: StateKind.values,
          labelOf: l10n.stateKind,
          selected: null,
          onChanged: (_) {},
        ),
        const SizedBox(height: 12),
        ChipWrap(
          children: [
            for (final factor in Factor.values)
              ChoicePill(
                label: l10n.factor(factor),
                icon: factor.icon,
                selected: factor.index.isEven,
                onTap: () {},
              ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              CardTitle(l10n.navToday, icon: Icons.schedule),
              DayLanes(
                dayLength: lengthOfDay(day, zone),
                slices: slicesOf(
                  [
                    episode(
                      at('2026-12-22', '09:10'),
                      at('2026-12-22', '10:35'),
                    ),
                    episode(
                      at('2026-12-22', '12:00'),
                      null,
                      type: EpisodeType.seizure,
                    ),
                  ],
                  day,
                  rules,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final level in HeatLevel.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: DayCell(
                          top: '${level.index + 17}',
                          value: '1,4',
                          level: level,
                          semanticLabel: level.name,
                          isToday: level == HeatLevel.four,
                          onTap: () {},
                        ),
                      ),
                    ),
                ],
              ),
              NumberStepper(
                label: l10n.commonTime,
                valueText: '9,5',
                onDecrease: () {},
                onIncrease: () {},
              ),
              AppListRow(
                leading: const EpisodeMark(EpisodeType.mixed),
                title: l10n.enumEpisodeMixed,
                subtitle: l10n.bodyParts(BodySide.left.limbs),
                trailing: PillLabel(l10n.todayDailyOpen),
                onTap: () {},
              ),
            ],
          ),
        ),
        NoticeBox(
          title: l10n.databaseErrorTitle,
          body: l10n.databaseErrorAdvice,
        ),
        const SizedBox(height: 8),
        DateField(
          label: l10n.commonDate,
          value: day,
          first: day,
          last: day,
          onChanged: (_) {},
        ),
        TimeField(label: l10n.commonTime, value: null, onChanged: (_) {}),
        SecondaryButton(
          label: l10n.commonDelete,
          danger: true,
          onPressed: () {},
        ),
      ],
    );
  }
}

Future<void> pumpWidgetInApp(
  WidgetTester tester,
  Widget child, {
  String language = 'en',
  Brightness brightness = Brightness.light,
  double textScale = 1,
  double width = 360,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, 4000);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
  });
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(brightness),
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  for (final language in ['en', 'bg']) {
    for (final brightness in Brightness.values) {
      testWidgets('витрината се събира при 200 %: $language, '
          '${brightness.name}', (tester) async {
        for (final width in [320.0, 360.0, 412.0]) {
          await pumpWidgetInApp(
            tester,
            const Gallery(),
            language: language,
            brightness: brightness,
            textScale: 2,
            width: width,
          );
          expect(tester.takeException(), isNull, reason: '$width');
          expectWholeWords(tester, '$width');
        }
      });
    }
  }

  testWidgets('докосваемото във витрината е поне 48 dp', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpWidgetInApp(tester, const Gallery(), width: 412);
    // Клетките на календара са по седем на ред и са по-тесни.
    final cells = find.byType(DayCell);
    expect(cells, findsWidgets);
    for (final type in [ChoiceTile, ChoicePill, OutlinedButton, IconButton]) {
      for (final element in find.byType(type).evaluate()) {
        final size = element.size!;
        expect(size.height, greaterThanOrEqualTo(48), reason: '$type');
        expect(size.width, greaterThanOrEqualTo(48), reason: '$type');
      }
    }
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  group('фигура на тялото', () {
    late Set<BodyPart> selected;

    Future<void> pumpPicker(WidgetTester tester, [Set<BodyPart>? initial]) {
      selected = initial ?? {};
      return pumpWidgetInApp(
        tester,
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => BodyPartsPicker(
              selected: selected,
              onChanged: (parts) => setState(() => selected = parts),
            ),
          ),
        ),
      );
    }

    /// Точка от фигурата в координатите на мокъпа.
    Offset point(WidgetTester tester, double x, double y) =>
        tester.getTopLeft(
          find.descendant(
            of: find.byType(BodyFigure),
            matching: find.byType(GestureDetector),
          ),
        ) +
        Offset(x - 34, y);

    testWidgets('всяка част се избира с докосване и се маха с второ', (
      tester,
    ) async {
      await pumpPicker(tester);
      const points = {
        BodyPart.face: (115.0, 40.0),
        BodyPart.trunk: (115.0, 110.0),
        BodyPart.rightArm: (66.0, 120.0),
        BodyPart.leftArm: (164.0, 120.0),
        BodyPart.rightLeg: (98.0, 200.0),
        BodyPart.leftLeg: (132.0, 200.0),
      };
      for (final MapEntry(key: part, value: (x, y)) in points.entries) {
        await tester.tapAt(point(tester, x, y));
        await tester.pump();
        expect(selected, {part});
        await tester.tapAt(point(tester, x, y));
        await tester.pump();
        expect(selected, isEmpty);
      }
      // Малко встрани от ръката пак е ръката.
      await tester.tapAt(point(tester, 40, 130));
      await tester.pump();
      expect(selected, {BodyPart.rightArm});
    });

    testWidgets('бързият избор сменя крайниците, но пази лицето', (
      tester,
    ) async {
      await pumpPicker(tester, {BodyPart.face, BodyPart.rightArm});
      await tester.tap(find.text('Left side'));
      await tester.pump();
      expect(selected, {BodyPart.face, ...BodySide.left.limbs});
      await tester.tap(find.text('Left side'));
      await tester.pump();
      expect(selected, {BodyPart.face});
    });

    testWidgets('екранният четец намира и избира частите', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPicker(tester, {BodyPart.leftArm});
      expect(
        find.semantics.byLabel('left arm').evaluate().single,
        isSemantics(isButton: true, isSelected: true, hasTapAction: true),
      );
      tester.semantics.tap(find.semantics.byLabel('right leg'));
      await tester.pump();
      expect(selected, {BodyPart.leftArm, BodyPart.rightLeg});
      semantics.dispose();
    });
  });

  testWidgets('описание на частите с думи', (tester) async {
    await pumpWidgetInApp(tester, const Gallery(), language: 'bg');
    final l10n = tester.element(find.byType(AppPage)).l10n;
    expect(l10n.bodyParts({}), 'мястото не е отбелязано');
    expect(l10n.bodyParts(BodySide.both.limbs), 'двете страни');
    expect(
      l10n.bodyParts({...BodySide.left.limbs, BodyPart.face}),
      'лява половина, лице',
    );
    expect(l10n.bodyParts({BodyPart.leftArm}), 'лява ръка');
    expect(l10n.factorCode('water'), 'Къпане, вода');
    expect(l10n.factorCode('custom:Люлка'), 'Люлка');
  });

  testWidgets('денонощието се чете с думи и без „0 мин“', (tester) async {
    final semantics = tester.ensureSemantics();
    final day = Day(2026, 12, 22);
    final start = at('2026-12-22', '09:10');
    for (final (language, unknown, atLeast) in [
      ('bg', 'Плегия, 09:10, с неизвестен край', 'поне 50 мин'),
      ('en', 'Plegia, 09:10, end time unknown', 'at least 50 min'),
    ]) {
      await pumpWidgetInApp(
        tester,
        Scaffold(
          body: DayLanes(
            dayLength: lengthOfDay(day, zone),
            slices: slicesOf(
              [
                episode(start, start, endPrecision: EndPrecision.unknown),
                // Краят не е видян, но има по-късно събитие.
                episode(
                  at('2026-12-22', '11:00'),
                  at('2026-12-22', '11:50'),
                  endPrecision: EndPrecision.unknown,
                ),
                episode(at('2026-12-22', '12:00'), at('2026-12-22', '12:30')),
              ],
              day,
              RuleContext(zone: zone, now: testNow),
            ),
          ),
        ),
        language: language,
      );
      final label = tester.getSemantics(find.byType(DayLanes)).label;
      expect(label, contains(unknown));
      expect(label, contains(atLeast));
      expect(label, contains(language == 'bg' ? '12:00, 30 мин' : '12:00, 30'));
      expect(label, isNot(matches(RegExp(r'\b0 (мин|min)'))));
    }
    semantics.dispose();
  });

  testWidgets('денонощието казва датата и „около“', (tester) async {
    final semantics = tester.ensureSemantics();
    final day = Day(2026, 12, 22);
    await pumpWidgetInApp(
      tester,
      Scaffold(
        body: DayLanes(
          dayLength: lengthOfDay(day, zone),
          slices: slicesOf(
            [
              episode(at('2026-12-21', '23:30'), at('2026-12-22', '01:00')),
              episode(
                at('2026-12-22', '09:00'),
                at('2026-12-22', '09:20'),
                startPrecision: StartPrecision.approximate,
                endPrecision: EndPrecision.approximate,
              ),
              episode(at('2026-12-22', '00:00'), at('2026-12-22', '00:10')),
            ],
            day,
            RuleContext(zone: zone, now: testNow),
          ),
        ),
      ),
      language: 'bg',
    );
    final label = tester.getSemantics(find.byType(DayLanes)).label;
    expect(label, contains('Плегия, 21 декември, 23:30, 1 ч'));
    expect(label, contains('Плегия, около 09:00, около 20 мин'));
    expect(label, contains('Плегия, 00:00, 10 мин'));
    semantics.dispose();
  });

  testWidgets('намалено движение: без пулс и без плъзгане', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: AppPage(
          title: '-',
          children: [
            BigActionButton(label: '-', icon: Icons.timer, onPressed: () {}),
          ],
        ),
      ),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  test('цветовете в календара следват часовете и степента', () {
    Duration h(int minutes) => Duration(minutes: minutes);
    expect(HeatLevel.ofEpisodeTime(Duration.zero), HeatLevel.zero);
    expect(HeatLevel.ofEpisodeTime(h(59)), HeatLevel.one);
    expect(HeatLevel.ofEpisodeTime(h(60)), HeatLevel.two);
    expect(HeatLevel.ofEpisodeTime(h(180)), HeatLevel.three);
    expect(HeatLevel.ofEpisodeTime(h(360)), HeatLevel.four);
    expect(HeatLevel.ofState(null), HeatLevel.noData);
    expect(HeatLevel.ofState(StateGrade.none), HeatLevel.zero);
  });
}
