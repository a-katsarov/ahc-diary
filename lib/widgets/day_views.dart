// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../app/formats.dart';
import '../app/l10n.dart';
import '../app/labels.dart';
import '../app/theme/app_colors.dart';
import '../domain/enums.dart';
import '../domain/rules/episode_end.dart';
import '../domain/rules/episode_time.dart';

/// Степен на оцветяване на ден в календара.
enum HeatLevel {
  noData,
  zero,
  one,
  two,
  three,
  four;

  /// Часове в пристъп: до 1, до 3, до 6 и над 6. Само за ден с данни.
  static HeatLevel ofEpisodeTime(Duration time) {
    if (time <= Duration.zero) return zero;
    if (time < const Duration(hours: 1)) return one;
    if (time < const Duration(hours: 3)) return two;
    if (time < const Duration(hours: 6)) return three;
    return four;
  }

  /// Степен на състоянието извън пристъпите; `null` е „няма данни“.
  static HeatLevel ofState(StateGrade? grade) => switch (grade) {
    null => noData,
    StateGrade.none => zero,
    StateGrade.mild => one,
    StateGrade.moderate => two,
    StateGrade.severe => four,
  };
}

/// Клетка за един ден: в календара и в „Последните 7 дни“.
class DayCell extends StatelessWidget {
  const DayCell({
    super.key,
    required this.top,
    required this.value,
    required this.level,
    required this.semanticLabel,
    this.isToday = false,
    this.onTap,
  });

  /// Числото на деня или денят от седмицата.
  final String top;

  /// Часовете или степента; при „няма данни“ се показва тире.
  final String value;
  final HeatLevel level;

  /// Цялото изречение, например „4 декември: 2,2 часа“.
  final String semanticLabel;
  final bool isToday;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final text = Theme.of(context).textTheme;
    final heat = level.index - HeatLevel.one.index;
    final ink = heat >= 0 ? colors.onHeat[heat] : colors.ink;
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: switch (level) {
          HeatLevel.noData => Colors.transparent,
          HeatLevel.zero => colors.background,
          _ => colors.heat[heat],
        },
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: isToday
              ? BorderSide(color: colors.ink, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: CustomPaint(
            painter: level == HeatLevel.noData
                ? HatchPainter(colors.hatch)
                : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(top, style: text.labelMedium?.copyWith(color: ink)),
                      Text(
                        level == HeatLevel.noData ? '–' : value,
                        style: text.labelMedium?.copyWith(
                          color: ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Наклонен щрих за „няма данни“.
class HatchPainter extends CustomPainter {
  const HatchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var x = -size.height; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(HatchPainter old) => old.color != color;
}

/// Денонощието като три ленти: плегия, дистония и останалите.
/// Смесеният пристъп е и в двете първи ленти.
class DayLanes extends StatelessWidget {
  const DayLanes({super.key, required this.slices, required this.dayLength});

  /// От `slicesOf`.
  final List<EpisodeSlice> slices;

  /// От `lengthOfDay`: 23, 24 или 25 часа.
  final Duration dayLength;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final lanes = [
      (
        l10n.enumEpisodePlegia,
        colors.plegia,
        slices.where((s) => EpisodeFilter.plegia.matches(s.episode.type)),
      ),
      (
        l10n.enumEpisodeDystonia,
        colors.dystonia,
        slices.where((s) => EpisodeFilter.dystonia.matches(s.episode.type)),
      ),
      (
        l10n.dayLaneOther,
        colors.seizure,
        slices.where(
          (s) =>
              !EpisodeFilter.plegia.matches(s.episode.type) &&
              !EpisodeFilter.dystonia.matches(s.episode.type),
        ),
      ),
    ];
    return Semantics(
      container: true,
      label: _describe(context),
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final style = Theme.of(context).textTheme.labelMedium;
            final labelWidth = math.min(
              MediaQuery.textScalerOf(context).scale(80),
              constraints.maxWidth * 0.5,
            );
            return Column(
              children: [
                for (final (label, color, items) in lanes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      children: [
                        SizedBox(
                          width: labelWidth,
                          child: Text(label, style: style),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: CustomPaint(
                              size: const Size.fromHeight(18),
                              painter: _LanePainter(
                                slices: items.toList(),
                                dayLength: dayLength,
                                color: color,
                                background: colors.soft,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: EdgeInsetsDirectional.only(start: labelWidth),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: math.max(1, constraints.maxWidth - labelWidth),
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: 1.4,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final hour in const [
                              '0',
                              '6',
                              '12',
                              '18',
                              '24',
                            ])
                              Text(
                                hour,
                                style: style?.copyWith(color: colors.muted),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _describe(BuildContext context) {
    final l10n = context.l10n;
    if (slices.isEmpty) return l10n.dayLanesEmpty;
    return slices
        .map(
          (slice) => l10n.dayLanesItem(
            l10n.episodeType(slice.episode.type),
            _startOf(context, slice),
            _durationOf(context, slice),
          ),
        )
        .join('; ');
  }

  /// Часът на началото; за пристъп отпреди деня и датата.
  String _startOf(BuildContext context, EpisodeSlice slice) {
    final start = slice.episode.start;
    final time = context.formats.time(start.time);
    final earlier = slice.from == Duration.zero && start.time.minutesOfDay != 0;
    final text = earlier
        ? '${context.formats.dayMonth(start.day)}, $time'
        : time;
    return slice.episode.startPrecision == StartPrecision.seen
        ? text
        : context.l10n.dayLanesAbout(text);
  }

  /// Неизвестен край никога не се чете като „0 мин“.
  String _durationOf(BuildContext context, EpisodeSlice slice) {
    final episode = slice.episode;
    if (episode.isDurationUnknown) return context.l10n.dayLanesUnknownEnd;
    // Пристъп, който продължава и на другия ден, е точен за този.
    final endsToday = slice.to < dayLength;
    final text = context.formats.episodeTime((
      total: slice.to - slice.from,
      atLeast: endsToday && (episode.isOpen || episode.isEndUnknown),
    ));
    return endsToday && episode.endPrecision == EndPrecision.approximate
        ? context.l10n.dayLanesAbout(text)
        : text;
  }
}

class _LanePainter extends CustomPainter {
  const _LanePainter({
    required this.slices,
    required this.dayLength,
    required this.color,
    required this.background,
  });

  final List<EpisodeSlice> slices;
  final Duration dayLength;
  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    double x(Duration at) =>
        size.width * at.inSeconds / math.max(1, dayLength.inSeconds);
    for (final slice in slices) {
      final left = x(slice.from);
      // Кратък гърч пак трябва да се вижда.
      final width = math.max(4.0, x(slice.to) - left);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            math.min(left, size.width - width),
            2,
            width,
            size.height - 4,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_LanePainter old) =>
      old.slices != slices || old.color != color || old.dayLength != dayLength;
}

/// Знакът до пристъп в списък: формата различава вида и без цвят.
class EpisodeMark extends StatelessWidget {
  const EpisodeMark(this.type, {super.key});

  final EpisodeType type;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size.square(12),
      painter: _MarkPainter(type, AppColors.of(context)),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.type, this.colors);

  final EpisodeType type;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final square = RRect.fromRectAndRadius(area, const Radius.circular(3));
    switch (type) {
      case EpisodeType.plegia:
        canvas.drawRRect(square, Paint()..color = colors.plegia);
      case EpisodeType.dystonia:
        canvas.drawOval(area, Paint()..color = colors.dystonia);
      case EpisodeType.mixed:
        canvas
          ..save()
          ..clipRRect(square)
          ..drawRect(area, Paint()..color = colors.plegia)
          ..drawRect(
            Rect.fromLTRB(size.width / 2, 0, size.width, size.height),
            Paint()..color = colors.dystonia,
          )
          ..restore();
      case EpisodeType.seizure:
        canvas.drawPath(
          Path()
            ..moveTo(size.width / 2, 0)
            ..lineTo(size.width, size.height / 2)
            ..lineTo(size.width / 2, size.height)
            ..lineTo(0, size.height / 2)
            ..close(),
          Paint()..color = colors.seizure,
        );
      case EpisodeType.eyes || EpisodeType.unknown || EpisodeType.other:
        canvas.drawRRect(square, Paint()..color = colors.otherEpisode);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.type != type || old.colors != colors;
}
