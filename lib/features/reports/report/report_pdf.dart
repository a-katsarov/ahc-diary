// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../app/theme/app_colors.dart';
import '../chart/diary_chart.dart';
import '../data/report_labels.dart';
import 'report_content.dart';

/// Шрифтовете от приложението: имат кирилица и не се теглят от мрежата.
class ReportFonts {
  const ReportFonts({
    required this.regular,
    required this.bold,
    required this.heading,
    required this.bodySigns,
    required this.headingSigns,
  });

  static Future<ReportFonts> load(AssetBundle assets) async {
    Future<ByteData> data(String name) => assets.load('assets/fonts/$name.ttf');
    Future<pw.Font> font(String name) async => pw.Font.ttf(await data(name));
    Future<Set<int>> signs(String name) async =>
        TtfParser(await data(name)).charToGlyphIndexMap.keys.toSet();
    return ReportFonts(
      bodySigns: (await signs('SourceSansPro-Regular'))
          .intersection(await signs('SourceSansPro-Semibold')),
      headingSigns: await signs('Raleway-Bold'),
      regular: await font('SourceSansPro-Regular'),
      bold: await font('SourceSansPro-Semibold'),
      heading: await font('Raleway-Bold'),
    );
  }

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font heading;

  /// Знаците, които шрифтът на текста и на заглавието могат да изпишат.
  final Set<int> bodySigns;
  final Set<int> headingSigns;
}

/// Заменя поредица знаци извън шрифта с „[?]“ и помни, че е заменяно: без това
/// на листа излизат празни карета или нищо.
class _Printable {
  _Printable(this.fonts);

  final ReportFonts fonts;
  bool replaced = false;

  String body(String text) => _clean(text, fonts.bodySigns);

  String heading(String text) => _clean(text, fonts.headingSigns);

  String _clean(String text, Set<int> known) {
    final result = StringBuffer();
    var gap = false;
    for (final rune in text.runes) {
      if (rune == 0x0A || known.contains(rune)) {
        result.writeCharCode(rune);
        gap = false;
      } else if (rune < 0x20 || rune == 0x2028 || rune == 0x2029) {
        // Табулация и друг край на ред са просто разстояние.
        result.write(' ');
        gap = false;
      } else if (!gap) {
        result.write('[?]');
        gap = replaced = true;
      }
    }
    return result.toString();
  }
}

const _margin = 12 * PdfPageFormat.mm;
const _width = 210 * PdfPageFormat.mm - 2 * _margin;

/// Отчетът на A4. Цветът никога не е единственият знак: всеки ред от
/// графиката има надпис, а дистонията и сковаността са щриховани.
Future<Uint8List> buildReportPdf(ReportContent content, ReportFonts fonts) {
  final printable = _Printable(fonts);
  final document = pw.Document(
    // Името и диагнозата не влизат в заглавието на файла.
    title: content.l10n.appFileName,
    theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold)
        .copyWith(
          defaultTextStyle: pw.TextStyle(
            font: fonts.regular,
            fontBold: fonts.bold,
            fontSize: 9,
            color: _color(AppColors.light.ink),
          ),
        ),
  );
  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(_margin),
      // Няколко години записи са десетки страници.
      maxPages: 500,
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      header: (context) => _header(context, content, fonts, printable),
      footer: (context) => _footer(context, content),
      build: (context) => [
        ..._body(content, fonts, printable),
        // След тялото, когато вече се знае дали е имало такива знаци.
        if (printable.replaced)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 5),
            child: pw.Text(content.l10n.reportsUnprintable, style: _small),
          ),
      ],
    ),
  );
  return document.save();
}

pw.Widget _header(
  pw.Context context,
  ReportContent content,
  ReportFonts fonts,
  _Printable printable,
) {
  final first = context.pageNumber == 1;
  return pw.Container(
    width: _width,
    margin: const pw.EdgeInsets.only(bottom: 5),
    padding: const pw.EdgeInsets.only(bottom: 5),
    decoration: pw.BoxDecoration(
      border: pw.Border(
        bottom: pw.BorderSide(
          color: _color(AppColors.light.plegia),
          width: first ? 2 : 1,
        ),
      ),
    ),
    child: first
        ? pw.Text(
            content.l10n.reportsReportTitle,
            style: pw.TextStyle(font: fonts.heading, fontSize: 15),
          )
        // Отделен лист пак трябва да показва чий е и за кога.
        : pw.Text(
            '${_clip(printable.body(content.heading))}. ${content.formats.period(content.days)}',
            style: _small,
          ),
  );
}

pw.Widget _footer(pw.Context context, ReportContent content) => pw.Padding(
  padding: const pw.EdgeInsets.only(top: 6),
  child: pw.Row(
    children: [
      pw.Expanded(child: pw.Text(content.footer, style: _small)),
      pw.Text(
        content.l10n.reportsReportPage(context.pageNumber, context.pagesCount),
        style: _small,
      ),
    ],
  ),
);

List<pw.Widget> _body(
  ReportContent content,
  ReportFonts fonts,
  _Printable printable,
) {
  final l10n = content.l10n;
  // Малко помощ се събира вдясно; иначе е на цялата ширина и може да
  // продължи на друга страница.
  final aidBeside = content.aidRows.length <= 6;
  final aid = content.aidRows.isEmpty
      ? pw.Text(l10n.reportsAidNone)
      : _table(printable, content.aidColumns, content.aidRows, const {
          0: pw.FlexColumnWidth(3),
          1: pw.FlexColumnWidth(),
          2: pw.FlexColumnWidth(2.2),
        });
  return [
    for (final part in _split(printable.heading(content.heading)))
      pw.Text(part, style: pw.TextStyle(font: fonts.heading, fontSize: 12.5)),
    for (final part in _split(printable.body(content.intro.join('. '))))
      pw.Text(part, style: _small),
    pw.SizedBox(height: 4),
    pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final fact in content.facts)
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  fact.value,
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(fact.label, style: _small),
              ],
            ),
          ),
      ],
    ),
    if (content.unclearNote case final note?) pw.Text(note, style: _small),
    pw.SizedBox(height: 4),
    pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 11,
          child: _section(l10n.reportsTypesTitle, [
            if (content.typeRows.isEmpty)
              pw.Text(content.noEpisodesText)
            else
              _table(printable, content.typeColumns, content.typeRows, const {
                0: pw.FlexColumnWidth(1.4),
                1: pw.FlexColumnWidth(0.8),
                2: pw.FlexColumnWidth(1.6),
                3: pw.FlexColumnWidth(1.8),
              }),
          ]),
        ),
        pw.SizedBox(width: 8 * PdfPageFormat.mm),
        pw.Expanded(
          flex: 9,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              if (aidBeside) _section(l10n.reportsAidTitle, [aid]),
              _section(l10n.reportsStatesTitle, [
                for (final row in content.stateRows) ...[
                  pw.RichText(
                    text: pw.TextSpan(
                      text: '${row.label}: ',
                      children: [
                        pw.TextSpan(
                          text: row.value,
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  if (row.detail case final detail?)
                    pw.Text(detail, style: _small),
                  pw.SizedBox(height: 2),
                ],
              ]),
            ],
          ),
        ),
      ],
    ),
    if (content.typeNotes.isNotEmpty)
      pw.Padding(
        padding: const pw.EdgeInsets.only(top: 3),
        child: pw.Text(content.typeNotes.join(' '), style: _small),
      ),
    if (!aidBeside) ...[..._title(l10n.reportsAidTitle), aid],
    ..._title(l10n.reportsTreatmentTitle),
    if (content.treatmentRows.isEmpty)
      pw.Text(l10n.reportsTreatmentNone)
    else
      _table(
        printable,
        null,
        [
          for (final row in content.treatmentRows)
            [row.name, row.dose, row.record],
        ],
        const {
          0: pw.FlexColumnWidth(1.5),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(3),
        },
        numbersRight: false,
      ),
    for (final (index, days) in content.chartPeriods.indexed)
      _chart(content, fonts, index, days.length),
    ..._title(l10n.reportsChangesTitle),
    if (content.changeRows.isEmpty)
      pw.Text(l10n.reportsChangesNone)
    else
      _table(
        printable,
        null,
        [
          for (final (index, row) in content.changeRows.indexed)
            ['${index + 1}. ${row.date}', row.name, row.text],
        ],
        const {
          0: pw.FlexColumnWidth(1.6),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(3),
        },
        numbersRight: false,
      ),
    if (content.hasMore) ...[
      ..._title(l10n.reportsMoreTitle, space: 170),
      for (final note in content.recurrenceNotes) pw.Text(note),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            flex: 9,
            child: content.summary.episodes.isEmpty
                ? pw.SizedBox()
                : _section(content.durationTitle, [
                    _table(
                      printable,
                      content.durationColumns,
                      content.durationRows,
                      const {0: pw.FlexColumnWidth(3), 1: pw.FlexColumnWidth()},
                    ),
                  ]),
          ),
          pw.SizedBox(width: 8 * PdfPageFormat.mm),
          pw.Expanded(
            flex: 11,
            child: content.sideRows.isEmpty
                ? pw.SizedBox()
                : _section(l10n.reportsSidesTitle, [
                    _table(
                      printable,
                      content.sideColumns,
                      content.sideRows,
                      const {
                        0: pw.FlexColumnWidth(2.2),
                        1: pw.FlexColumnWidth(),
                        2: pw.FlexColumnWidth(1.6),
                      },
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(l10n.reportsSidesNote, style: _small),
                  ]),
          ),
        ],
      ),
    ],
    if (content.differingRows.isNotEmpty) ...[
      ..._title(l10n.reportsDifferingTitle),
      _table(
        printable,
        null,
        [
          for (final row in content.differingRows) [row.date, row.text],
        ],
        const {0: pw.FlexColumnWidth(1), 1: pw.FlexColumnWidth(4)},
        numbersRight: false,
      ),
      pw.SizedBox(height: 3),
      pw.Text(l10n.reportsDifferingNote, style: _small),
    ],
    if (content.hasDetails) ...[
      ..._title(l10n.detailsTitle),
      for (final (title, rows) in content.answerTables)
        if (rows.isNotEmpty) ...[
          pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 2),
          _table(
            printable,
            null,
            [
              for (final row in rows) [row.label, row.value, row.detail!],
            ],
            const {
              0: pw.FlexColumnWidth(2),
              1: pw.FlexColumnWidth(2.6),
              2: pw.FlexColumnWidth(2.2),
            },
            numbersRight: false,
          ),
          pw.SizedBox(height: 4),
        ],
      if (content.detailRows.isNotEmpty)
        _table(
          printable,
          null,
          [
            for (final row in content.detailRows)
              [row.date, row.what, row.more],
          ],
          const {
            0: pw.FlexColumnWidth(2),
            1: pw.FlexColumnWidth(2.2),
            2: pw.FlexColumnWidth(2.6),
          },
          numbersRight: false,
        ),
      pw.SizedBox(height: 3),
      pw.Text(l10n.reportsDetailsNote, style: _small),
    ],
  ];
}

pw.TextStyle get _small =>
    pw.TextStyle(fontSize: 8, color: _color(AppColors.light.muted));

PdfColor _color(Color color) => PdfColor.fromInt(color.toARGB32());

/// Само за реда най-горе на следващите страници: цялото име е на първата.
String _clip(String text) {
  final line = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  return line.runes.length <= 200
      ? line
      : '${String.fromCharCodes(line.runes.take(200))}…';
}

/// Дългият текст се дели на части до [_partLength] знака, за да може да мине
/// на друга страница. Нищо не се пропуска.
const _partLength = 240;

List<String> _split(String text) {
  final parts = <String>[];
  for (final line in text.split('\n')) {
    var rest = line.trim().runes.toList();
    while (rest.length > _partLength) {
      final space = rest.lastIndexOf(0x20, _partLength);
      final end = space > 0 ? space : _partLength;
      parts.add(String.fromCharCodes(rest.take(end)).trim());
      rest = rest.sublist(end);
    }
    parts.add(String.fromCharCodes(rest).trim());
  }
  return parts;
}

/// Заглавието не остава само в края на страницата.
List<pw.Widget> _title(String text, {double space = 48}) => [
  pw.NewPage(freeSpace: space),
  _titleBox(text, width: _width),
];

pw.Widget _titleBox(String text, {double? width}) => pw.Container(
  width: width,
  margin: const pw.EdgeInsets.only(top: 5, bottom: 2),
  padding: const pw.EdgeInsets.only(top: 3),
  decoration: pw.BoxDecoration(
    border: pw.Border(top: pw.BorderSide(color: _color(AppColors.light.line))),
  ),
  child: pw.Text(
    text,
    style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
  ),
);

pw.Widget _section(String title, List<pw.Widget> children) => pw.Column(
  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
  children: [_titleBox(title), ...children],
);

/// Таблица, която минава на следваща страница само между два реда.
pw.Widget _table(
  _Printable printable,
  List<String>? columns,
  List<List<String>> rows,
  Map<int, pw.TableColumnWidth> widths, {
  bool numbersRight = true,
}) {
  pw.Widget cell(int column, String text, pw.TextStyle? style) => pw.Padding(
    padding: pw.EdgeInsets.only(
      top: 1.4,
      bottom: 1.4,
      left: numbersRight || column == 0 ? 0 : 6,
    ),
    child: pw.Text(
      text,
      style: style,
      textAlign: numbersRight && column > 0
          ? pw.TextAlign.right
          : pw.TextAlign.left,
    ),
  );
  return pw.Table(
    columnWidths: widths,
    border: pw.TableBorder(
      horizontalInside: pw.BorderSide(
        color: _color(AppColors.light.line),
        width: 0.5,
      ),
    ),
    children: [
      if (columns != null)
        pw.TableRow(
          repeat: true,
          verticalAlignment: pw.TableCellVerticalAlignment.bottom,
          children: [
            for (final (index, text) in columns.indexed)
              cell(index, text, _small),
          ],
        ),
      for (final row
          in rows
              .map((row) => row.map(printable.body).toList())
              .expand(_rowParts))
        pw.TableRow(
          children: [
            for (final (index, text) in row.indexed)
              cell(
                index,
                text,
                index == 0 && !numbersRight
                    ? pw.TextStyle(fontWeight: pw.FontWeight.bold)
                    : null,
              ),
          ],
        ),
    ],
  );
}

/// Ред с дълга клетка става няколко реда: ред, по-висок от страница, не може
/// да се отпечата.
Iterable<List<String>> _rowParts(List<String> row) {
  final cells = [
    for (final text in row)
      [
        for (final (i, _) in _split(text).indexed)
          if (i % _linesPerRow == 0)
            _split(text).skip(i).take(_linesPerRow).join('\n'),
      ],
  ];
  final count = cells.map((parts) => parts.length).reduce(math.max);
  return [
    for (var i = 0; i < count; i++)
      [for (final parts in cells) i < parts.length ? parts[i] : ''],
  ];
}

/// Толкова отделни реда в клетка, преди да продължи в следващ ред на
/// таблицата.
const _linesPerRow = 4;

/// Графиката със заглавието и легендата си, винаги на една страница.
pw.Widget _chart(
  ReportContent content,
  ReportFonts fonts,
  int period,
  int length,
) {
  final l10n = content.l10n;
  final days = content.chartPeriods[period];
  final from = period * chartDays;
  final chart = DiaryChart(
    days: content.chart.sublist(from, from + length),
    markers: chartMarkers(content.changes, days),
    formats: content.formats,
    width: _width,
    fontSize: 7.5,
    hourHeight: 26,
    maxHours: content.chartMaxHours,
    slots: content.chartPeriods.length > 1 ? chartDays : null,
  );
  pw.Widget legend(void Function(ChartCanvas) draw, String text) => pw.Row(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      _paint(const PdfPoint(9, 9), fonts, draw),
      pw.SizedBox(width: 3),
      pw.Text(text, style: _small),
    ],
  );
  return pw.Inseparable(
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: _width,
          child: _titleBox(
            content.chartPeriods.length == 1
                ? l10n.reportsChartTitle
                : '${l10n.reportsChartTitle}: ${content.formats.period(days)}',
          ),
        ),
        _paint(PdfPoint(_width, chart.height), fonts, chart.paint),
        pw.SizedBox(height: 3),
        pw.Wrap(
          spacing: 12,
          children: [
            legend(
              (canvas) => canvas.diamond(4.5, 4.5, 3.4, ChartInk.seizure),
              l10n.reportsLegendSeizure,
            ),
            legend(
              (canvas) => canvas.square(4.5, 4.5, 2.6, ChartInk.other),
              l10n.reportsLegendOtherType,
            ),
            legend(
              (canvas) => canvas.rect(0, 2, 9, 5, ChartInk.muted),
              l10n.commonNoData,
            ),
            legend(
              (canvas) => canvas.frame(0, 2.5, 9, 3.8, ChartInk.text),
              l10n.reportsLegendUnclear,
            ),
            pw.Text(l10n.reportsLegendChange, style: _small),
          ],
        ),
      ],
    ),
  );
}

pw.Widget _paint(
  PdfPoint size,
  ReportFonts fonts,
  void Function(ChartCanvas) draw,
) => pw.Builder(
  builder: (context) => pw.CustomPaint(
    size: size,
    painter: (canvas, size) => draw(
      PdfChartCanvas(
        canvas,
        size.y,
        regular: fonts.regular.getFont(context),
        bold: fonts.bold.getFont(context),
      ),
    ),
  ),
);

/// Същата графика върху страница от PDF, където нулата е долу вляво.
class PdfChartCanvas implements ChartCanvas {
  const PdfChartCanvas(
    this.canvas,
    this.height, {
    required this.regular,
    required this.bold,
  });

  final PdfGraphics canvas;
  final double height;
  final PdfFont regular;
  final PdfFont bold;

  static PdfColor _ink(ChartInk ink) => _color(switch (ink) {
    ChartInk.text => AppColors.light.ink,
    ChartInk.muted => AppColors.light.muted,
    ChartInk.line => AppColors.light.line,
    ChartInk.soft => AppColors.light.soft,
    ChartInk.background => AppColors.light.card,
    ChartInk.plegia => AppColors.light.plegia,
    ChartInk.dystonia => AppColors.light.dystonia,
    ChartInk.seizure => AppColors.light.seizure,
    ChartInk.other => AppColors.light.otherEpisode,
  });

  @override
  void rect(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink, {
    bool hatched = false,
  }) {
    final bottom = this.height - top - height;
    if (!hatched) {
      canvas
        ..setFillColor(_ink(ink))
        ..drawRect(left, bottom, width, height)
        ..fillPath();
      return;
    }
    canvas
      ..saveContext()
      ..setStrokeColor(_ink(ink))
      ..setLineWidth(0.7)
      ..drawRect(left, bottom, width, height)
      ..clipPath();
    for (var y = bottom - width; y < bottom + height; y += 2) {
      canvas.drawLine(left, y, left + width, y + width);
    }
    canvas
      ..strokePath()
      ..restoreContext()
      ..setStrokeColor(_ink(ink))
      ..setLineWidth(0.6)
      ..drawRect(left, bottom, width, height)
      ..strokePath();
  }

  @override
  void pill(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink,
  ) => canvas
    ..setFillColor(_ink(ink))
    ..drawRRect(
      left,
      this.height - top - height,
      width,
      height,
      height / 2,
      height / 2,
    )
    ..fillPath();

  @override
  void line(
    double x1,
    double y1,
    double x2,
    double y2,
    ChartInk ink, {
    double width = 1,
    bool dashed = false,
  }) => canvas
    ..saveContext()
    ..setStrokeColor(_ink(ink))
    ..setLineWidth(width * 0.7)
    ..setLineDashPattern(dashed ? const [3, 2] : const [])
    ..drawLine(x1, height - y1, x2, height - y2)
    ..strokePath()
    ..restoreContext();

  @override
  void frame(
    double left,
    double top,
    double width,
    double height,
    ChartInk ink,
  ) => canvas
    ..setStrokeColor(_ink(ink))
    ..setLineWidth(0.6)
    ..drawRect(left + 0.3, this.height - top - height, width - 0.6, height)
    ..strokePath();

  @override
  void diamond(double x, double y, double radius, ChartInk ink) => canvas
    ..setFillColor(_ink(ink))
    ..moveTo(x, height - y + radius)
    ..lineTo(x + radius, height - y)
    ..lineTo(x, height - y - radius)
    ..lineTo(x - radius, height - y)
    ..closePath()
    ..fillPath();

  @override
  void square(double x, double y, double radius, ChartInk ink) => canvas
    ..setStrokeColor(_ink(ink))
    ..setLineWidth(1)
    ..drawRect(x - radius, height - y - radius, 2 * radius, 2 * radius)
    ..strokePath();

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
    final font = bold ? this.bold : regular;
    final width = font.stringMetrics(text).advanceWidth * size;
    final shift = switch (align) {
      ChartAlign.start => 0.0,
      ChartAlign.middle => width / 2,
      ChartAlign.end => width,
    };
    if (halo) {
      canvas
        ..setFillColor(_ink(ChartInk.background))
        ..drawRect(x - shift, height - baseline - 1.5, width + 1, size)
        ..fillPath();
    }
    canvas
      ..setFillColor(_ink(ink))
      ..drawString(font, size, text, math.max(0, x - shift), height - baseline);
  }
}
