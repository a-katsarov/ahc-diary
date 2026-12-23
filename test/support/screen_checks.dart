// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Tristate;

import 'package:ahc_diary/data/settings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Какво не е наред на показания екран: препълване, счупена дума, малка цел за
/// докосване, липсващ надпис, контраст и текст на другия език. Събира се, за
/// да се види всичко от едно пускане. Иска включена семантика.
///
/// [tall] е размер, в който се вижда целият екран: контрастът и целите се
/// мерят само за показаното.
///
/// [within] е прозорецът отгоре: текстът на екрана под него е затъмнен и не се
/// гледа. [system] е прозорец на самия Flutter (дата и час): размерите и
/// цветовете на дните са негови, затова се гледат само грешките и езикът.
Future<List<String>> problemsOn(
  WidgetTester tester, {
  required AppLanguage language,
  required Size tall,
  Finder? within,
  bool system = false,
}) async {
  final texts = within == null
      ? find.byType(RichText)
      : find.descendant(of: within, matching: find.byType(RichText));
  final problems = <String>[
    ..._thrown(tester),
    if (!system) ..._brokenWords(tester, texts),
  ];
  final narrow = tester.view.physicalSize;
  tester.view.physicalSize = tall;
  await tester.pumpAndSettle();
  problems.addAll(_thrown(tester));
  for (final (name, guideline) in [
    if (!system) ('48 dp', androidTapTargetGuideline),
    ('надпис', labeledTapTargetGuideline),
  ]) {
    final result = await guideline.evaluate(tester);
    if (result.passed) continue;
    for (final line in result.reason!.split('SemanticsNode#').skip(1)) {
      // Текст, който може да се маркира, не е бутон.
      if (line.contains('isReadOnly')) continue;
      final label = RegExp('label: "([^"]*)"').firstMatch(line)?[1];
      final size = RegExp(r'found (Size\([^)]*\))').firstMatch(line)?[1];
      // Седем клетки на ред: под 336 dp календарът взима колкото може.
      if (name == '48 dp' && _cell.hasMatch(size ?? '')) continue;
      problems.add('$name: „${label ?? line.split('\n').first}“ ${size ?? ''}');
    }
  }
  if (!system) problems.addAll(await _faint(tester, texts));
  problems.addAll(_foreign(tester, texts, language));
  tester.view.physicalSize = narrow;
  await tester.pumpAndSettle();
  return problems;
}

List<String> _thrown(WidgetTester tester) => [
  if (tester.takeException() case final error?) 'грешка: $error',
];

/// Както `expectWholeWords`, но без да спира на първата.
List<String> _brokenWords(WidgetTester tester, Finder texts) => [
  for (final paragraph in tester.renderObjectList<RenderParagraph>(texts))
    if (paragraph.text.toPlainText() case final text
        when text.contains(RegExp('[A-Za-zА-Яа-я]')) &&
            paragraph.maxLines != 1 &&
            paragraph.getMinIntrinsicWidth(double.infinity) >
                paragraph.size.width + 1)
      'счупена дума: „$text“',
];

/// Текст с контраст под 4,5:1, а едрият под 3:1. Цветът е от стила, а фонът е
/// най-честият цвят под текста: `textContrastGuideline` брои точките от
/// заглаждането на дребните букви и дава грешки, които ги няма.
Future<List<String>> _faint(WidgetTester tester, Finder texts) async {
  final view = tester.binding.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final layer = view.layer! as OffsetLayer;
  final size = tester.view.physicalSize;
  late final ByteData pixels;
  await tester.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    pixels = (await image.toByteData())!;
    image.dispose();
  });
  final width = size.width.round(), height = size.height.round();
  Color pixel(int x, int y) {
    final rgba = pixels.getUint32((y * width + x) * 4);
    return Color((rgba & 0xFF) << 24 | rgba >> 8);
  }

  double ratio(Color a, Color b) {
    final (one, two) = (a.computeLuminance(), b.computeLuminance());
    return (math.max(one, two) + 0.05) / (math.min(one, two) + 0.05);
  }

  // Изключеният бутон не е длъжен да е с контраст (WCAG 1.4.3).
  final disabled = {
    for (final data in _semantics(tester))
      if (data.flagsCollection.isEnabled == Tristate.isFalse) data.label,
  };
  final faint = <String>{};
  for (final paragraph in tester.renderObjectList<RenderParagraph>(texts)) {
    if (!paragraph.attached || !paragraph.hasSize) continue;
    final area = (paragraph.localToGlobal(Offset.zero) & paragraph.size)
        .intersect(Offset.zero & size);
    if (area.width < 2 || area.height < 2) continue;
    // Преливането на бутон и заглавие е от много близки цветове: броят се
    // групи от по 16 степени на канал.
    final counts = <int, ({Color color, int times})>{};
    for (var y = area.top.ceil(); y < math.min(area.bottom, height); y++) {
      for (var x = area.left.ceil(); x < math.min(area.right, width); x++) {
        final color = pixel(x, y);
        counts.update(
          color.toARGB32() & 0xF0F0F0,
          (found) => (color: found.color, times: found.times + 1),
          ifAbsent: () => (color: color, times: 1),
        );
      }
    }
    if (counts.isEmpty) continue;
    final total = counts.values.fold(0, (sum, found) => sum + found.times);
    paragraph.text.visitChildren((span) {
      if (span is! TextSpan) return true;
      final text = span.text ?? '';
      final style = span.style ?? paragraph.text.style;
      final color = style?.color ?? paragraph.text.style?.color;
      if (color == null ||
          disabled.contains(text) ||
          !text.contains(RegExp('[0-9A-Za-zА-Яа-я]'))) {
        return true;
      }
      // Самите букви не са фон, освен ако почти всичко е с техния цвят.
      final letters = counts[color.toARGB32() & 0xF0F0F0];
      final hidden = (letters?.times ?? 0) > total * 0.8;
      final candidates = [
        for (final found in counts.values)
          if (hidden || found != letters) found,
      ];
      if (candidates.isEmpty) return true;
      final background = candidates
          .reduce((a, b) => a.times >= b.times ? a : b)
          .color;
      final dp = paragraph.textScaler.scale(style?.fontSize ?? 14);
      final bold = (style?.fontWeight?.value ?? 400) >= 700;
      final found = ratio(Color.alphaBlend(color, background), background);
      if (found < (dp >= 24 || bold && dp >= 18.66 ? 3 : 4.5)) {
        faint.add('контраст ${found.toStringAsFixed(2)}: „$text“');
      }
      return true;
    });
  }
  return faint.toList();
}

/// Нарочно на английски: описанието в спешната карта за чужд лекар и
/// източниците за кислорода.
final _quoted = RegExp(
  r'Alternating Hemiplegia of Childhood\.[^А-Яа-я]*|'
  r'NHS|HPRA|London Fire Brigade',
);

/// Имена, мерки и съкращения, които са еднакви на двата езика.
final _shared = RegExp(
  r'\b(AHC|Diary|CBD|THC|PIN|Excel|CSV|PDF|QTc|GPL|WhatsApp|Viber|Android|'
  r'iPhone|[Ww]idget|mg|ml|mcg|iu|IU|ms|English|JSON|OK|ATP1A3|MB|dp)\b',
);

final _cell = RegExp(r'^Size\(45\.7, ');

List<String> _foreign(WidgetTester tester, Finder texts, AppLanguage language) {
  final shown = <String>{};
  for (final text in tester.widgetList<RichText>(texts)) {
    shown.add(text.text.toPlainText());
  }
  for (final data in _semantics(tester)) {
    shown.addAll([data.label, data.value, data.hint, data.tooltip]);
  }
  final foreign = language == AppLanguage.bulgarian
      ? RegExp('[A-Za-z]{2,}')
      : RegExp('[А-Яа-я]{2,}');
  return [
    for (final text in shown)
      // Името на езика е на самия език.
      if (foreign.hasMatch(
        text
            .replaceAll(_shared, '')
            .replaceAll(_quoted, '')
            .replaceAll('Български', ''),
      ))
        'друг език: „$text“',
  ];
}

List<SemanticsData> _semantics(WidgetTester tester) {
  final found = <SemanticsData>[];
  void walk(SemanticsNode node) {
    found.add(node.getSemanticsData());
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  walk(owner.rootSemanticsNode!);
  return found;
}
