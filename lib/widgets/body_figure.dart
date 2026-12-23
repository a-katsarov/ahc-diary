// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../app/l10n.dart';
import '../app/labels.dart';
import '../app/theme/app_colors.dart';
import '../domain/enums.dart';
import 'app_card.dart';
import 'choices.dart';

/// Фигурата и бързият избор на половина под нея.
class BodyPartsPicker extends StatelessWidget {
  const BodyPartsPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.tone = BadgeTone.red,
  });

  final Set<BodyPart> selected;
  final ValueChanged<Set<BodyPart>> onChanged;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BodyFigure(
        selected: selected,
        tone: tone,
        onToggle: (part) => onChanged(
          selected.contains(part)
              ? selected.difference({part})
              : {...selected, part},
        ),
      ),
      Hint(context.l10n.bodyFrontHint),
      const SizedBox(height: 12),
      SegmentedChoice<BodySide>(
        label: context.l10n.bodyLabel,
        // В реда на фигурата: дясната страна на детето е отляво.
        values: const [BodySide.right, BodySide.both, BodySide.left],
        labelOf: context.l10n.bodySide,
        selected: BodySide.of(selected),
        // Второ докосване на същата половина я изчиства.
        onChanged: (side) => onChanged(
          BodySide.of(selected) == side
              ? selected.difference(side.limbs)
              : side.applyTo(selected),
        ),
      ),
    ],
  );
}

/// Детска фигура, гледана отпред: дясната страна на детето е отляво.
/// Без [onToggle] е само за показване.
class BodyFigure extends StatelessWidget {
  const BodyFigure({
    super.key,
    required this.selected,
    this.onToggle,
    this.tone = BadgeTone.red,
    this.height = 250,
  });

  final Set<BodyPart> selected;
  final ValueChanged<BodyPart>? onToggle;
  final BadgeTone tone;
  final double height;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final painter = _BodyPainter(
      selected: selected,
      colors: AppColors.of(context),
      tone: tone,
      l10n: l10n,
      onToggle: onToggle,
      textDirection: Directionality.of(context),
    );
    final size = Size(height * _BodyPainter.aspect, height);
    final figure = CustomPaint(size: size, painter: painter);
    return Semantics(
      container: true,
      explicitChildNodes: onToggle != null,
      label: onToggle == null
          ? '${l10n.bodyLabel}: ${l10n.bodyParts(selected)}'
          : l10n.bodyLabel,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        // Фигурата не се обръща при езици отдясно наляво.
        textDirection: TextDirection.ltr,
        children: [
          Flexible(child: _SideMark(l10n.bodyRightMark)),
          onToggle == null
              ? figure
              : GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapUp: (details) {
                    final part = painter.partAt(details.localPosition, size);
                    if (part != null) onToggle!(part);
                  },
                  child: figure,
                ),
          Flexible(child: _SideMark(l10n.bodyLeftMark)),
        ],
      ),
    );
  }
}

class _SideMark extends StatelessWidget {
  const _SideMark(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: AppColors.of(context).muted),
      ),
    ),
  );
}

class _BodyPainter extends CustomPainter {
  _BodyPainter({
    required this.selected,
    required this.colors,
    required this.tone,
    required this.l10n,
    required this.onToggle,
    required this.textDirection,
  });

  final Set<BodyPart> selected;
  final AppColors colors;
  final BadgeTone tone;
  final AppLocalizations l10n;
  final ValueChanged<BodyPart>? onToggle;
  final TextDirection textDirection;

  // Координатите са от SVG в мокъпа: част от viewBox 230 x 250.
  static const _left = 34.0;
  static const _width = 162.0;
  static const _height = 250.0;
  static const aspect = _width / _height;

  /// Докосване до толкова dp встрани пак се брои за частта.
  static const _slack = 22.0;

  static final _parts = <BodyPart, Path>{
    BodyPart.rightArm: Path()
      ..moveTo(88, 78)
      ..cubicTo(70, 80, 62, 96, 56, 118)
      ..lineTo(44, 152)
      ..arcToPoint(
        const Offset(63, 160),
        radius: const Radius.circular(10),
        clockwise: false,
      )
      ..lineTo(80, 122)
      ..lineTo(90, 104)
      ..close(),
    BodyPart.leftArm: Path()
      ..moveTo(142, 78)
      ..relativeCubicTo(18, 2, 26, 18, 32, 40)
      ..relativeLineTo(12, 34)
      ..arcToPoint(const Offset(167, 160), radius: const Radius.circular(10))
      ..lineTo(150, 122)
      ..lineTo(140, 104)
      ..close(),
    BodyPart.rightLeg: Path()
      ..moveTo(86, 152)
      ..relativeLineTo(28, 0)
      ..relativeLineTo(-3, 78)
      ..relativeCubicTo(0, 9, -6, 12, -13, 12)
      ..lineTo(86, 242)
      ..relativeCubicTo(-7, 0, -8, -8, -1, -11)
      ..relativeLineTo(5, -3)
      ..close(),
    BodyPart.leftLeg: Path()
      ..moveTo(144, 152)
      ..relativeLineTo(-28, 0)
      ..relativeLineTo(3, 78)
      ..relativeCubicTo(0, 9, 6, 12, 13, 12)
      ..relativeLineTo(12, 0)
      ..relativeCubicTo(7, 0, 8, -8, 1, -11)
      ..relativeLineTo(-5, -3)
      ..close(),
    BodyPart.trunk: Path()
      ..moveTo(96, 74)
      ..relativeLineTo(38, 0)
      ..relativeCubicTo(12, 0, 16, 8, 15, 20)
      ..relativeLineTo(-4, 60)
      ..relativeCubicTo(0, 8, -6, 10, -12, 10)
      ..lineTo(97, 164)
      ..relativeCubicTo(-6, 0, -12, -2, -12, -10)
      ..relativeLineTo(-4, -60)
      ..relativeCubicTo(-1, -12, 3, -20, 15, -20)
      ..close(),
    BodyPart.face: Path()
      ..addOval(Rect.fromCircle(center: const Offset(115, 38), radius: 29)),
  };

  static final _hair = Path()
    ..moveTo(87, 32)
    ..relativeCubicTo(2, -20, 18, -27, 29, -27)
    ..relativeCubicTo(14, 0, 26, 9, 27, 27)
    ..relativeCubicTo(-9, -3, -14, -8, -17, -14)
    ..relativeCubicTo(-8, 10, -24, 14, -39, 14)
    ..close();

  static final _smile = Path()
    ..moveTo(107, 51)
    ..relativeQuadraticBezierTo(8, 6, 16, 0);

  /// Частта под пръста или най-близката до [_slack] dp.
  BodyPart? partAt(Offset position, Size size) {
    final scale = size.height / _height;
    final point = position / scale + const Offset(_left, 0);
    // Най-отгоре са последно нарисуваните.
    for (final MapEntry(key: part, value: path)
        in _parts.entries.toList().reversed) {
      if (path.contains(point)) return part;
    }
    BodyPart? nearest;
    var best = _slack / scale;
    for (final MapEntry(key: part, value: path) in _parts.entries) {
      for (final metric in path.computeMetrics()) {
        for (var at = 0.0; at < metric.length; at += 4) {
          final tangent = metric.getTangentForOffset(at);
          if (tangent == null) continue;
          final distance = (tangent.position - point).distance;
          if (distance < best) {
            best = distance;
            nearest = part;
          }
        }
      }
    }
    return nearest;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / _height;
    canvas
      ..save()
      ..scale(scale)
      ..translate(-_left, 0);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..color = colors.figureLine;
    for (final MapEntry(key: part, value: path) in _parts.entries) {
      canvas
        ..drawPath(
          path,
          Paint()
            ..color = selected.contains(part)
                ? colors.strongBadge(tone)
                : colors.figure,
        )
        ..drawPath(path, line);
    }
    final ink = Paint()..color = colors.figureInk;
    canvas
      ..drawPath(_hair, ink)
      ..drawCircle(const Offset(105, 41), 2.6, ink)
      ..drawCircle(const Offset(125, 41), 2.6, ink)
      ..drawPath(
        _smile,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.4
          ..color = colors.figureInk,
      )
      ..restore();
  }

  @override
  SemanticsBuilderCallback? get semanticsBuilder {
    final toggle = onToggle;
    if (toggle == null) return null;
    return (size) {
      final scale = size.height / _height;
      return [
        for (final part in BodyPart.values)
          CustomPainterSemantics(
            key: ValueKey(part),
            rect: _touchRect(part, scale),
            properties: SemanticsProperties(
              label: l10n.bodyPart(part),
              textDirection: textDirection,
              button: true,
              selected: selected.contains(part),
              onTap: () => toggle(part),
            ),
          ),
      ];
    };
  }

  Rect _touchRect(BodyPart part, double scale) {
    final bounds = _parts[part]!.getBounds().shift(const Offset(-_left, 0));
    final rect = Rect.fromLTRB(
      bounds.left * scale,
      bounds.top * scale,
      bounds.right * scale,
      bounds.bottom * scale,
    );
    return Rect.fromCenter(
      center: rect.center,
      width: rect.width < 48 ? 48 : rect.width,
      height: rect.height < 48 ? 48 : rect.height,
    );
  }

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.selected.length != selected.length ||
      !old.selected.containsAll(selected) ||
      old.colors != colors ||
      old.tone != tone;

  @override
  bool shouldRebuildSemantics(_BodyPainter old) => true;
}
