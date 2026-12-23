// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:ahc_diary/widgets/broken_part.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

const _text =
    'Тази част не се показа. Отворете друг екран или пуснете приложението '
    'отново.';

void main() {
  setUpAll(loadAppFonts);

  Future<RenderBrokenPart> pump(
    WidgetTester tester,
    Widget Function(Widget) around, {
    double textScale = 1,
  }) async {
    // Нарочно без MaterialApp: горе може да няма нищо.
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: around(
          BrokenPart(text: _text, textScale: textScale, dark: false),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    return tester.renderObject(find.byType(BrokenPart));
  }

  testWidgets('без нищо отгоре: текст и надпис за екранния четец', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        BrokenPart(text: _text, textScale: 2, dark: dark),
      );
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(_text), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('пише само при достатъчно място и никъде не хвърля', (
    tester,
  ) async {
    Widget box(double w, double h, Widget child) => Center(
      child: SizedBox(width: w, height: h, child: child),
    );
    expect((await pump(tester, (c) => box(320, 200, c))).showsText, isTrue);
    expect(
      (await pump(tester, (c) => box(320, 600, c), textScale: 2)).showsText,
      isTrue,
    );
    for (final (w, h) in [
      (0.0, 0.0),
      (24.0, 24.0),
      (320.0, 30.0),
      (60.0, 800.0),
    ]) {
      expect(
        (await pump(tester, (c) => box(w, h, c))).showsText,
        isFalse,
        reason: '$w x $h',
      );
    }
    for (final scale in [0.0, -1.0, double.nan, double.infinity, 50.0]) {
      await pump(tester, (c) => box(320, 200, c), textScale: scale);
    }
  });

  testWidgets('в списък, ред и мрежа е висока колкото текста', (tester) async {
    final inList = await pump(
      tester,
      (c) => SingleChildScrollView(child: Column(children: [c])),
    );
    expect(inList.showsText, isTrue);
    expect(inList.size.height, lessThan(200));
    final inRow = await pump(
      tester,
      (c) => Row(mainAxisSize: MainAxisSize.min, children: [c]),
    );
    expect(inRow.showsText, isTrue);
    final intrinsic = await pump(
      tester,
      (c) => Center(
        child: IntrinsicHeight(
          child: Row(children: [Expanded(child: c)]),
        ),
      ),
    );
    expect(intrinsic.showsText, isTrue);
    await pump(tester, (c) => Center(child: IntrinsicWidth(child: c)));
    await pump(tester, (c) => Wrap(children: [c]));
  });

  testWidgets('смяната на текста се вижда', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, (c) => c);
    await tester.pumpWidget(
      const BrokenPart(text: 'Друг текст', textScale: 1, dark: true),
    );
    expect(find.bySemanticsLabel('Друг текст'), findsOneWidget);
    semantics.dispose();
  });
}
