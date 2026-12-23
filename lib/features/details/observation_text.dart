// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:intl/intl.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';

/// Мярката и границите на едно измерване. Границите само хващат грешно
/// написано число, например 365 вместо 36,5; не са здравна норма.
typedef Measure = ({num min, num max, int decimals});

extension ObservationMeasure on ObservationKind {
  Measure? get measure => switch (this) {
    ObservationKind.temperature => (min: 25, max: 45, decimals: 2),
    ObservationKind.oxygenSaturation => (min: 1, max: 100, decimals: 1),
    ObservationKind.pulse => (min: 1, max: 400, decimals: 0),
    ObservationKind.weight => (min: 0.3, max: 300, decimals: 3),
    _ => null,
  };
}

/// Чете „36,5“ и „36.5“. `null`, ако не е число, е извън границите или има
/// повече знаци, отколкото се пазят.
double? parseMeasure(String text, Measure measure) {
  final match = RegExp(r'^(\d{1,3})(?:[.,](\d+))?$').firstMatch(text.trim());
  if (match == null) return null;
  final decimals = match[2] ?? '';
  if (decimals.length > measure.decimals) return null;
  final value = double.parse(
    decimals.isEmpty ? match[1]! : '${match[1]}.$decimals',
  );
  return value < measure.min || value > measure.max ? null : value;
}

extension ObservationText on AppLocalizations {
  String unitOf(ObservationKind kind) => switch (kind) {
    ObservationKind.temperature => '°C',
    ObservationKind.oxygenSaturation => '%',
    ObservationKind.pulse => detailsUnitPulse,
    ObservationKind.weight => detailsUnitWeight,
    _ => '',
  };

  /// „36,5“ или „36.5“, както се въвежда.
  String measureNumber(num value) =>
      NumberFormat('0.###', localeName).format(value);

  /// Числото и мярката не се делят на два реда.
  String observationValue(Observation item) =>
      '${measureNumber(item.numericValue!)}\u00A0${unitOf(item.kind)}';

  /// „Температура: 36,5 °C“, „Проява: обрив“, „Загубено умение: …“.
  String observationTitle(Observation item) {
    final kind = switch (item.kind) {
      ObservationKind.symptom => null,
      final kind => observationKind(kind),
    };
    final what = item.kind.measure == null
        ? item.description
        : item.numericValue == null
        ? null
        : observationValue(item);
    return [?kind, ?what].join(': ').ifEmpty(observationKind(item.kind));
  }

  /// Кога, колко силно и останалото, по едно на ред от списъка.
  String observationDetails(Observation item, {String? product}) {
    final formats = Formats(this);
    final day = formats.fullDate(item.day);
    final time = item.time == null ? null : formats.time(item.time!);
    final start = time == null ? day : '$day, $time';
    return [
      switch ((item.kind, item.endedOn)) {
        (ObservationKind.symptom, null) => detailsSinceNoEnd(start),
        (ObservationKind.symptom, final end?) => detailsFromTo(
          start,
          formats.fullDate(end),
        ),
        _ => start,
      },
      if (item.grade case final grade?) detailsHowStrong(stateGrade(grade)),
      if (product != null) detailsWithProduct(product),
      if (item.anaesthesia case final value?)
        detailsLine(detailsAnaesthesia, answer(value)),
      if (item.hadComplications case final value?)
        detailsLine(detailsComplications, answer(value)),
      ?item.complications,
      if (item.kind.measure != null) ?item.description,
    ].join('\n');
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
