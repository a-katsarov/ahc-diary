// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/formats.dart';
import '../../../app/l10n.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../domain/models.dart';
import '../../../domain/time.dart';
import '../../../widgets/widgets.dart';
import '../data/diary_index.dart';
import '../data/report_labels.dart';
import '../reports_routes.dart';
import 'diary_chart.dart';

/// Графиката на екрана: докосване или плъзгане избира ден, а думите за него
/// са отдолу. Екранният четец минава по дните с „увеличи“ и „намали“.
class ChartView extends StatefulWidget {
  const ChartView({
    super.key,
    required this.sources,
    required this.days,
    required this.changes,
    this.maxHours,
    this.childId,
  });

  final ReportSources sources;
  final List<Day> days;

  /// Номерират се по реда си; списъкът на екрана е със същите номера.
  final List<PlanChange> changes;

  /// Обща ос, когато графиките са няколко една под друга.
  final int? maxHours;

  /// Само за дете, което не е избраното.
  final String? childId;

  @override
  State<ChartView> createState() => _ChartViewState();
}

class _ChartViewState extends State<ChartView> {
  int? _selected;
  late List<ChartDay> _days;

  @override
  void initState() {
    super.initState();
    _build();
  }

  @override
  void didUpdateWidget(ChartView old) {
    super.didUpdateWidget(old);
    if (old.days.firstOrNull != widget.days.firstOrNull ||
        old.days.length != widget.days.length) {
      _selected = null;
      _build();
    } else if (old.sources != widget.sources) {
      _build();
    }
  }

  void _build() {
    _days = [for (final day in widget.days) ChartDay.of(widget.sources, day)];
  }

  void _select(int? index) {
    if (index != null && index != _selected) setState(() => _selected = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = context.formats;
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final selected = _selected;
    final day = selected == null ? null : widget.days[selected];
    final summary = day == null
        ? null
        : formats.daySummary(widget.sources, day);
    final missing = _days.where((day) => !day.hasData).length;
    String describe(int index) => [
      formats.fullDate(widget.days[index]),
      ...formats.daySummary(widget.sources, widget.days[index]),
    ].join('. ');
    final last = widget.days.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final chart = DiaryChart(
              days: _days,
              markers: chartMarkers(widget.changes, widget.days),
              formats: formats,
              width: constraints.maxWidth,
              fontSize: 12 * scale.clamp(1, 1.5),
              maxHours: widget.maxHours,
            );
            return Semantics(
              container: true,
              slider: true,
              label:
                  '${l10n.reportsChartDescription(formats.period(widget.days))}'
                  ' ${l10n.reportsChartNoDataDays(missing, _days.length)}',
              value: selected == null
                  ? l10n.reportsChartHint
                  : describe(selected),
              increasedValue: describe(math.min(last, (selected ?? -1) + 1)),
              decreasedValue: describe(math.max(0, (selected ?? 1) - 1)),
              onIncrease: () => _select(math.min(last, (selected ?? -1) + 1)),
              onDecrease: () => _select(math.max(0, (selected ?? 1) - 1)),
              child: GestureDetector(
                excludeFromSemantics: true,
                onTapUp: (tap) => _select(chart.dayAt(tap.localPosition.dx)),
                onHorizontalDragUpdate: (drag) =>
                    _select(chart.dayAt(drag.localPosition.dx)),
                child: CustomPaint(
                  size: Size(constraints.maxWidth, chart.height),
                  painter: _ChartPainter(
                    chart,
                    AppColors.of(context),
                    selected,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        const ChartLegend(),
        const SizedBox(height: 8),
        if (day == null || summary == null)
          Hint(l10n.reportsChartHint)
        else ...[
          Text(
            formats.fullDate(day),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final line in summary) Hint(line),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () =>
                  context.push(ReportsRoutes.day(day, childId: widget.childId)),
              child: Text(l10n.reportsOpenDay),
            ),
          ),
        ],
      ],
    );
  }
}

/// Кой знак какво значи. Формите се различават и без цвят.
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    Widget item(void Function(ChartCanvas) draw, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: CustomPaint(
            size: const Size.square(12),
            painter: _SignPainter(draw, colors),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(child: Hint(text)),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: [
        item(
          (canvas) => canvas.diamond(6, 6, 5, ChartInk.seizure),
          l10n.reportsLegendSeizure,
        ),
        item(
          (canvas) => canvas.square(6, 6, 4, ChartInk.other),
          l10n.reportsLegendOtherType,
        ),
        item(
          (canvas) => canvas.rect(0, 3, 12, 6, ChartInk.muted),
          l10n.commonNoData,
        ),
        item(
          (canvas) => canvas.frame(1, 3, 10, 6, ChartInk.text),
          l10n.reportsLegendUnclear,
        ),
        Hint(l10n.reportsLegendChange),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  const _ChartPainter(this.chart, this.colors, this.selected);

  final DiaryChart chart;
  final AppColors colors;
  final int? selected;

  @override
  void paint(Canvas canvas, Size size) {
    if (selected case final selected?) {
      final span = chart.spanOf(selected);
      canvas.drawRect(
        Rect.fromLTWH(span.left, 0, span.width, size.height),
        Paint()..color = colors.ink.withValues(alpha: 0.22),
      );
    }
    chart.paint(FlutterChartCanvas(canvas, colors));
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.selected != selected ||
      old.colors != colors ||
      old.chart.days != chart.days ||
      old.chart.width != chart.width ||
      old.chart.fontSize != chart.fontSize ||
      old.chart.maxHours != chart.maxHours ||
      old.chart.formats.l10n != chart.formats.l10n ||
      old.chart.markers.join() != chart.markers.join();
}

class _SignPainter extends CustomPainter {
  const _SignPainter(this.draw, this.colors);

  final void Function(ChartCanvas) draw;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) =>
      draw(FlutterChartCanvas(canvas, colors));

  @override
  bool shouldRepaint(_SignPainter old) => old.colors != colors;
}

class FlutterChartCanvas implements ChartCanvas {
  const FlutterChartCanvas(this.canvas, this.colors);

  final Canvas canvas;
  final AppColors colors;

  Color _color(ChartInk ink) => switch (ink) {
    ChartInk.text => colors.ink,
    ChartInk.muted => colors.muted,
    ChartInk.line => colors.line,
    ChartInk.soft => colors.soft,
    ChartInk.background => colors.card,
    ChartInk.plegia => colors.plegia,
    ChartInk.dystonia => colors.dystonia,
    ChartInk.seizure => colors.seizure,
    ChartInk.other => colors.otherEpisode,
  };

  Paint _stroke(ChartInk ink, double width) => Paint()
    ..color = _color(ink)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  // На екрана редовете имат надписи; щрихът е нужен само на хартия.
  @override
  void rect(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink, {
    bool hatched = false,
  }) => canvas.drawRect(
    Rect.fromLTWH(left, top, width, height),
    Paint()..color = _color(ink),
  );

  @override
  void pill(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink,
  ) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, width, height),
      Radius.circular(height / 2),
    ),
    Paint()..color = _color(ink),
  );

  @override
  void line(
    double x1,
    double y1,
    double x2,
    double y2,
    ChartInk ink, {
    double width = 1,
    bool dashed = false,
  }) {
    final from = Offset(x1, y1), to = Offset(x2, y2);
    final paint = _stroke(ink, width);
    if (!dashed) return canvas.drawLine(from, to, paint);
    final length = (to - from).distance;
    for (var at = 0.0; at < length; at += 7) {
      canvas.drawLine(
        Offset.lerp(from, to, at / length)!,
        Offset.lerp(from, to, math.min(1, (at + 4) / length))!,
        paint,
      );
    }
  }

  @override
  void frame(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink,
  ) => canvas.drawRect(
    Rect.fromLTWH(left, top, width, height).deflate(0.5),
    _stroke(ink, 1),
  );

  @override
  void diamond(double x, double y, double radius, ChartInk ink) =>
      canvas.drawPath(
        Path()
          ..moveTo(x, y - radius)
          ..lineTo(x + radius, y)
          ..lineTo(x, y + radius)
          ..lineTo(x - radius, y)
          ..close(),
        Paint()..color = _color(ink),
      );

  @override
  void square(double x, double y, double radius, ChartInk ink) =>
      canvas.drawRect(
        Rect.fromCircle(center: Offset(x, y), radius: radius),
        _stroke(ink, 1.6),
      );

  @override
  void text(
    String text,
    double x,
    double baseline,
    double size,
    ChartInk ink, {
    ChartAlign align = ChartAlign.start,
    bool bold = false,
    bool halo = false,
  }) {
    // Едрият текст вече е в размера, затова тук няма второ увеличение.
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: bodyFont,
          fontSize: size,
          fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          color: _color(ink),
          backgroundColor: halo ? _color(ChartInk.background) : null,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final shift = switch (align) {
      ChartAlign.start => 0.0,
      ChartAlign.middle => painter.width / 2,
      ChartAlign.end => painter.width,
    };
    painter
      ..paint(
        canvas,
        Offset(
          x - shift,
          baseline -
              painter.computeDistanceToActualBaseline(TextBaseline.alphabetic),
        ),
      )
      ..dispose();
  }
}
