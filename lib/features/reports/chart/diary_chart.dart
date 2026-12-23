// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

import '../../../app/formats.dart';
import '../../../app/l10n.dart';
import '../../../app/labels.dart';
import '../../../domain/enums.dart';
import '../../../domain/models.dart';
import '../../../domain/rules/rules.dart';
import '../../../domain/time.dart';
import '../data/diary_index.dart';

/// Толкова дни се събират на една графика, без стълбовете да се слеят.
const chartDays = 84;

/// Всеки цвят на графиката. Екранът ги взима от темата, а PDF файлът от
/// светлата тема, защото хартията е бяла.
enum ChartInk {
  text,
  muted,
  line,
  soft,
  background,
  plegia,
  dystonia,
  seizure,
  other,
}

enum ChartAlign { start, middle, end }

/// Върху какво се рисува: платно на Flutter или страница от PDF. Координатите
/// са от горния ляв ъгъл, а [text] получава основната линия на реда.
abstract interface class ChartCanvas {
  void rect(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink, {
    bool hatched = false,
  });
  void pill(double left, double top, double width, double height, ChartInk ink);
  void line(
    double x1,
    double y1,
    double x2,
    double y2,
    ChartInk ink, {
    double width = 1,
    bool dashed = false,
  });

  /// Правоъгълник само с контур.
  void frame(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink,
  );

  /// Ромб, запълнен.
  void diamond(double x, double y, double radius, ChartInk ink);

  /// Квадрат само с контур.
  void square(double x, double y, double radius, ChartInk ink);

  /// С [halo] под буквите има фон, за да се четат върху линия.
  void text(
    String text,
    double x,
    double baseline,
    double size,
    ChartInk ink, {
    ChartAlign align = ChartAlign.start,
    bool bold = false,
    bool halo = false,
  });
}

class ChartDay {
  const ChartDay({
    required this.day,
    required this.plegia,
    required this.dystonia,
    required this.weakness,
    required this.stiffness,
    required this.hasData,
    required this.isUnclear,
    required this.seizure,
    required this.otherType,
    required this.illness,
    required this.travel,
    required this.symptom,
  });

  factory ChartDay.of(ReportSources sources, Day day) {
    final index = sources.index;
    final started = episodesStartedOn(index.episodesNear(day), day);
    final factors = index.factorsOn(day);
    return ChartDay(
      day: day,
      plegia: index.time(day, EpisodeFilter.plegia),
      dystonia: index.time(day, EpisodeFilter.dystonia),
      weakness: index.stateOn(day, StateKind.weakness)?.grade.index,
      stiffness: index.stateOn(day, StateKind.stiffness)?.grade.index,
      hasData: index.category(day).hasData,
      isUnclear: index.category(day) == DayCategory.unclear,
      seizure: started.any((e) => EpisodeFilter.seizure.matches(e.type)),
      otherType: started.any(
        (e) => !const [
          EpisodeFilter.plegia,
          EpisodeFilter.dystonia,
          EpisodeFilter.seizure,
        ].any((filter) => filter.matches(e.type)),
      ),
      illness: factors.contains(Factor.illness.name),
      travel: factors.contains(Factor.travel.name),
      symptom: sources.observations.any(
        (item) =>
            !item.isDeleted &&
            item.kind == ObservationKind.symptom &&
            item.day <= day &&
            (item.endedOn ?? item.day) >= day,
      ),
    );
  }

  final Day day;
  final EpisodeTime plegia;
  final EpisodeTime dystonia;

  /// Степен 0–3; `null` е „няма отговор“ и има собствен знак.
  final int? weakness;
  final int? stiffness;
  final bool hasData;

  /// Няма записан пристъп, но не е потвърдено, че е нямало.
  final bool isUnclear;
  final bool seizure;

  /// Очи, „не знам“ или друго: без ленти, но трябва да се вижда.
  final bool otherType;
  final bool illness;
  final bool travel;

  /// Записана проява или страничен ефект; без записан край само първият ден.
  final bool symptom;
}

/// Промяна в лечението върху графиката, например „1“ или „1–2“ за един ден.
typedef ChartMarker = ({int dayIndex, String label});

/// Номерира промените по реда на [changes], който е и редът в списъка.
List<ChartMarker> chartMarkers(List<PlanChange> changes, List<Day> days) {
  final byDay = <int, List<int>>{};
  for (final (number, change) in changes.indexed) {
    if (days.isEmpty) break;
    final index = change.changedOn.daysSince(days.first);
    if (index < 0 || index >= days.length) continue;
    (byDay[index] ??= []).add(number + 1);
  }
  return [
    for (final MapEntry(key: index, value: numbers) in byDay.entries)
      (
        dayIndex: index,
        label: numbers.length == 1
            ? '${numbers.first}'
            : '${numbers.first}–${numbers.last}',
      ),
  ]..sort((a, b) => a.dayIndex.compareTo(b.dayIndex));
}

/// Графиката по дни: часове плегия и дистония, състояние извън пристъпите,
/// дни без данни и промени в лечението. Всеки ред има своя ос от нулата.
class DiaryChart {
  DiaryChart({
    required this.days,
    required this.markers,
    required this.formats,
    required this.width,
    required this.fontSize,
    this.hourHeight = 62,
    int? slots,
    int? maxHours,
  }) : slots = slots ?? math.max(28, days.length),
       maxHours = maxHours ?? maxHoursOf(days) {
    _placeMarkers();
  }

  final List<ChartDay> days;
  final List<ChartMarker> markers;
  final Formats formats;
  final double width;
  final double fontSize;

  /// Височината на редовете с часове.
  final double hourHeight;

  /// За колко дни е ширината; къс период не се разпъва на цялата.
  final int slots;

  /// Горният край на оста с часовете.
  final int maxHours;

  static int maxHoursOf(Iterable<ChartDay> days) {
    var longest = const Duration(hours: 4);
    for (final day in days) {
      if (day.plegia.total > longest) longest = day.plegia.total;
      if (day.dystonia.total > longest) longest = day.dystonia.total;
    }
    return (longest.inMinutes / 60).ceil();
  }

  AppLocalizations get _l10n => formats.l10n;

  final _markerRows = <int>[];

  double get _left => fontSize * 2.3;
  double get _slot => (width - _left - 4) / slots;
  double get _title => fontSize * 1.5;
  double get _gap => fontSize * 0.9;
  double get _markerSize => fontSize * 1.5;
  double get _stateHeight => hourHeight * 0.3;
  double get _markersHeight =>
      markers.isEmpty ? 0 : (_markerRows.reduce(math.max) + 1) * _markerSize;
  bool get _hasIllness => days.any((day) => day.illness);
  bool get _hasTravel => days.any((day) => day.travel);
  bool get _hasSeizure => days.any((day) => day.seizure);
  bool get _hasOther => days.any((day) => day.otherType);
  bool get _hasSymptom => days.any((day) => day.symptom);
  int get _strips =>
      (_hasIllness ? 1 : 0) + (_hasTravel ? 1 : 0) + (_hasSymptom ? 1 : 0);

  double get height =>
      _markersHeight +
      2 * (_title + hourHeight + _gap) +
      2 * (_title + _stateHeight + _gap) +
      ((_hasSeizure ? 1 : 0) + (_hasOther ? 1 : 0)) * fontSize +
      _strips * (_title + 8) +
      fontSize * 1.9;

  double _x(num index) => _left + index * _slot;

  /// Кой ден е под точката или `null` извън дните.
  int? dayAt(double x) {
    final index = ((x - _left) / _slot).floor();
    return index < 0 || index >= days.length ? null : index;
  }

  ({double left, double width}) spanOf(int index) =>
      (left: _x(index), width: _slot);

  double _markerWidth(ChartMarker marker) =>
      math.max(_markerSize, fontSize * (0.6 * marker.label.length + 0.5));

  double _markerLeft(ChartMarker marker) {
    final size = _markerWidth(marker);
    return (_x(marker.dayIndex) - size / 2).clamp(0, width - size);
  }

  /// Близките промени се редят на втори ред, за да не се застъпват номерата.
  void _placeMarkers() {
    final ends = <double>[];
    for (final marker in markers) {
      final left = _markerLeft(marker);
      var row = ends.indexWhere((end) => end + 1 <= left);
      if (row < 0) {
        row = ends.length;
        ends.add(0);
      }
      ends[row] = left + _markerWidth(marker);
      _markerRows.add(row);
    }
  }

  void paint(ChartCanvas canvas) {
    // Линиите са най-отдолу, за да не минават през надписите и стълбовете.
    _markerLines(canvas, height - fontSize * 1.9);
    var y = _markersHeight;
    y = _hours(
      canvas,
      y,
      _l10n.enumEpisodePlegia,
      ChartInk.plegia,
      (day) => day.plegia,
    );
    y = _hours(
      canvas,
      y,
      _l10n.enumEpisodeDystonia,
      ChartInk.dystonia,
      (day) => day.dystonia,
      hatched: true,
    );
    // Денят без отметка и непотвърденият ден не бива да приличат на „нямаше“.
    _missing(canvas, y, (day) => !day.hasData);
    _unclear(canvas, y);
    y = _states(
      canvas,
      y,
      _l10n.stateKind(StateKind.weakness),
      ChartInk.plegia,
      (day) => day.weakness,
    );
    y = _states(
      canvas,
      y,
      _l10n.stateKind(StateKind.stiffness),
      ChartInk.dystonia,
      (day) => day.stiffness,
      hatched: true,
    );
    // Гърч и друг вид в един ден: всеки знак е на свой ред.
    final radius = fontSize * 0.36;
    if (_hasSeizure) {
      for (final (index, day) in days.indexed) {
        if (!day.seizure) continue;
        canvas.diamond(
          _x(index + 0.5),
          y + fontSize * 0.5,
          radius,
          ChartInk.seizure,
        );
      }
      y += fontSize;
    }
    if (_hasOther) {
      for (final (index, day) in days.indexed) {
        if (!day.otherType) continue;
        canvas.square(
          _x(index + 0.5),
          y + fontSize * 0.5,
          radius * 0.8,
          ChartInk.other,
        );
      }
      y += fontSize;
    }
    if (_hasIllness) {
      y = _strip(canvas, y, _l10n.reportsChartIllness, (day) => day.illness);
    }
    if (_hasTravel) {
      y = _strip(canvas, y, _l10n.reportsChartTravel, (day) => day.travel);
    }
    if (_hasSymptom) {
      y = _strip(canvas, y, _l10n.detailsSymptom, (day) => day.symptom);
    }
    _dates(canvas, y);
    _markerLabels(canvas);
  }

  double _titleLine(ChartCanvas canvas, double y, String title) {
    canvas.text(
      title,
      // До началото, а не върху него: там може да е линия на промяна.
      _left + 3,
      y + fontSize * 1.1,
      fontSize * 1.05,
      ChartInk.text,
      bold: true,
      halo: true,
    );
    return y + _title;
  }

  double _hours(
    ChartCanvas canvas,
    double top,
    String title,
    ChartInk ink,
    EpisodeTime Function(ChartDay) valueOf, {
    bool hatched = false,
  }) {
    final from = _titleLine(canvas, top, title);
    final base = from + hourHeight;
    void axis(double y, String label) => canvas.text(
      label,
      _left - 4,
      y,
      fontSize,
      ChartInk.muted,
      align: ChartAlign.end,
    );
    axis(from + fontSize * 0.8, _l10n.formatHours(maxHours));
    axis(base, '0');
    canvas
      ..line(_left, from, width - 4, from, ChartInk.line, width: 0.5)
      ..line(_left, base, width - 4, base, ChartInk.line);
    for (final (index, day) in days.indexed) {
      final time = valueOf(day);
      if (time.total == Duration.zero && !time.atLeast) continue;
      // Кратък пристъп и пристъп с неизвестен край пак трябва да се виждат.
      final hours = time.total.inSeconds / 3600;
      final bar = math.max(1.5, hours / maxHours * hourHeight);
      _bar(canvas, index, base, bar, ink, hatched);
    }
    return base + _gap;
  }

  double _states(
    ChartCanvas canvas,
    double top,
    String title,
    ChartInk ink,
    int? Function(ChartDay) gradeOf, {
    bool hatched = false,
  }) {
    final base = _titleLine(canvas, top, title) + _stateHeight;
    canvas
      ..text(
        '0–3',
        _left - 4,
        base,
        fontSize,
        ChartInk.muted,
        align: ChartAlign.end,
      )
      ..line(_left, base, width - 4, base, ChartInk.line);
    for (final (index, day) in days.indexed) {
      final grade = gradeOf(day);
      if (grade == null || grade == 0) continue;
      _bar(canvas, index, base, grade / 3 * _stateHeight, ink, hatched);
    }
    _missing(canvas, base + _gap, (day) => gradeOf(day) == null);
    return base + _gap;
  }

  double get _noteHeight => fontSize * 0.5;

  /// Плътна сива лента под оста: за тези дни няма отговор.
  void _missing(
    ChartCanvas canvas,
    double bottom,
    bool Function(ChartDay) test,
  ) => _runs(test, (from, to) {
    canvas.rect(
      _x(from),
      bottom - _noteHeight - fontSize * 0.2,
      (to - from) * _slot,
      _noteHeight,
      ChartInk.muted,
    );
  });

  /// Празна рамка на същото място: пристъп не е записан, но не е потвърдено.
  void _unclear(ChartCanvas canvas, double bottom) =>
      _runs((day) => day.isUnclear, (from, to) {
        canvas.frame(
          _x(from),
          bottom - _noteHeight - fontSize * 0.2,
          (to - from) * _slot,
          _noteHeight,
          ChartInk.text,
        );
      });

  void _bar(
    ChartCanvas canvas,
    int index,
    double base,
    double height,
    ChartInk ink,
    bool hatched,
  ) => canvas.rect(
    _x(index) + _slot * 0.1,
    base - height,
    _slot * 0.8,
    height,
    ink,
    hatched: hatched,
  );

  double _strip(
    ChartCanvas canvas,
    double top,
    String title,
    bool Function(ChartDay) test,
  ) {
    final y = _titleLine(canvas, top, title);
    _runs(test, (from, to) {
      canvas.rect(_x(from), y, (to - from) * _slot, 5, ChartInk.text);
    });
    return y + 8;
  }

  void _dates(ChartCanvas canvas, double top) {
    final long = days.length > 45;
    var next = double.negativeInfinity;
    void label(int index, String text) {
      final size = text.length * fontSize * 0.55;
      if (_x(index) < next || _x(index) + size > width) return;
      canvas
        ..line(_x(index), top, _x(index), top + 5, ChartInk.muted)
        ..text(text, _x(index), top + 5 + fontSize, fontSize, ChartInk.muted);
      next = _x(index) + size + 4;
    }

    if (!long && days.isNotEmpty && days.first.day.weekday != 1) {
      label(0, formats.shortDate(days.first.day));
    }
    for (final (index, day) in days.indexed) {
      if (long && day.day.day == 1) {
        final text = formats.monthYear(day.day);
        // Годината се пише само през януари.
        label(index, day.day.month == 1 ? text : text.split(' ').first);
      } else if (!long && day.day.weekday == 1) {
        label(index, formats.shortDate(day.day));
      }
    }
  }

  void _markerLines(ChartCanvas canvas, double bottom) {
    for (final (index, marker) in markers.indexed) {
      final x = _x(marker.dayIndex);
      final top = _markerRows[index] * _markerSize;
      canvas.line(
        x,
        top + _markerSize - 1,
        x,
        bottom,
        ChartInk.text,
        width: 1.2,
        dashed: true,
      );
    }
  }

  void _markerLabels(ChartCanvas canvas) {
    for (final (index, marker) in markers.indexed) {
      final top = _markerRows[index] * _markerSize;
      final left = _markerLeft(marker), size = _markerWidth(marker);
      canvas
        ..pill(left, top, size, _markerSize - 1, ChartInk.text)
        ..text(
          marker.label,
          left + size / 2,
          top + _markerSize / 2 + fontSize * 0.3,
          fontSize * 0.95,
          ChartInk.background,
          align: ChartAlign.middle,
          bold: true,
        );
    }
  }

  /// Поредните дни, за които [test] е вярно, като интервали.
  void _runs(bool Function(ChartDay) test, void Function(int, int) draw) {
    int? from;
    for (var i = 0; i <= days.length; i++) {
      final inside = i < days.length && test(days[i]);
      if (inside) from ??= i;
      if (!inside && from != null) {
        draw(from, i);
        from = null;
      }
    }
  }
}
