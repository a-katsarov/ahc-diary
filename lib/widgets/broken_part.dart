// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_theme.dart' show bodyFont;

/// Стои на мястото на част от екран, която не се е показала. Може да попадне
/// навсякъде, затова не разчита на нищо отгоре: нито на тема, нито на език,
/// нито на Directionality. Никога не хвърля.
class BrokenPart extends LeafRenderObjectWidget {
  const BrokenPart({
    super.key,
    required this.text,
    required this.textScale,
    required this.dark,
  });

  final String text;
  final double textScale;
  final bool dark;

  @override
  RenderBrokenPart createRenderObject(BuildContext context) =>
      RenderBrokenPart(text: text, textScale: textScale, dark: dark);

  @override
  void updateRenderObject(BuildContext context, RenderBrokenPart renderObject) {
    renderObject.update(text: text, textScale: textScale, dark: dark);
  }
}

class RenderBrokenPart extends RenderBox {
  RenderBrokenPart({
    required String text,
    required double textScale,
    required bool dark,
  }) {
    update(text: text, textScale: textScale, dark: dark);
  }

  static const _padding = 16.0;

  /// Ширина, когато отгоре няма граница.
  static const _freeWidth = 320.0;

  late String _text;
  late Color _background;
  TextPainter? _current;
  TextPainter get _painter => _current!;
  bool _fits = false;

  /// Побрал ли се е текстът. Иначе остава само фонът.
  @visibleForTesting
  bool get showsText => _fits;

  void update({
    required String text,
    required double textScale,
    required bool dark,
  }) {
    final colors = dark ? AppColors.dark : AppColors.light;
    _text = text;
    _background = colors.background;
    _current?.dispose();
    _current = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      textScaler: TextScaler.linear(
        textScale.isFinite && textScale > 0 ? textScale : 1,
      ),
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: bodyFont,
          fontSize: 16,
          height: 1.4,
          color: colors.ink,
        ),
      ),
    );
    markNeedsLayout();
    markNeedsSemanticsUpdate();
  }

  /// Височината с текста при тази ширина; `null`, когато дума не се събира.
  double? _heightFor(double width) {
    try {
      final inner = width - 2 * _padding;
      if (inner <= 0) return null;
      _painter.layout(maxWidth: inner);
      if (_painter.minIntrinsicWidth > inner) return null;
      return _painter.height + 2 * _padding;
    } on Object {
      return null;
    }
  }

  (Size, bool) _measure(BoxConstraints constraints) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : math.max(constraints.minWidth, _freeWidth);
    final height = _heightFor(width);
    final size = constraints.constrain(Size(width, height ?? 0));
    return (size, height != null && height <= size.height);
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _freeWidth;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heightFor(width.isFinite ? width : _freeWidth) ?? 0;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _measure(constraints).$1;

  @override
  void performLayout() {
    final (size, fits) = _measure(constraints);
    this.size = size;
    _fits = fits;
  }

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    try {
      context.canvas.drawRect(offset & size, Paint()..color = _background);
      if (!_fits) return;
      // Сухото измерване може да е сменило ширината на текста.
      if (_heightFor(size.width) == null) return;
      _painter.paint(
        context.canvas,
        offset +
            Offset(
              (size.width - _painter.width) / 2,
              (size.height - _painter.height) / 2,
            ),
      );
    } on Object {
      // Остава празно поле.
    }
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..label = _text
      ..textDirection = TextDirection.ltr;
  }

  @override
  void dispose() {
    _current?.dispose();
    super.dispose();
  }
}
