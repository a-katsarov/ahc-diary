// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../domain/enums.dart';
import 'plan_labels.dart';

/// Надписи от преводите, които стоят в базата като текст: в записани
/// количества, в „беше“ и „става“ на историята и в името на кислород без име.
/// Познават се на всеки от езиците, защото другият телефон може да е на друг.
///
/// Готовите отговори под свободен текст са в `ReadyAnswers`.
enum StoredText {
  /// Мерките по реда на `DoseUnit`, после дебитът и минутите.
  units,

  /// От понеделник.
  weekdays,

  /// Надписите на полетата в историята на лечението.
  fields,
  routes,
  cbdTypes,
  foods,
  devices,
  sources,

  /// „няма“ на мястото на празно поле.
  nothing,
  oxygen;

  List<String> on(AppLocalizations l10n) => switch (this) {
    units => [
      for (final unit in DoseUnit.values) l10n.doseUnit(unit),
      l10n.treatmentFlowValue('').trim(),
      l10n.treatmentMinutesValue('').trim(),
    ],
    weekdays => l10n.treatmentWeekdays.split(' '),
    fields => [
      l10n.treatmentName,
      l10n.treatmentStrength,
      l10n.detailsForm,
      l10n.detailsDropsPerMl,
      l10n.treatmentRoute,
      l10n.treatmentBrand,
      l10n.treatmentCbdType,
      l10n.treatmentFood,
      l10n.treatmentDevice,
      l10n.treatmentSource,
      l10n.treatmentWhenToGive,
      l10n.treatmentRepeat,
    ],
    routes => [for (final value in GivingRoute.values) l10n.givingRoute(value)],
    cbdTypes => [for (final value in CbdType.values) l10n.cbdType(value)],
    foods => [for (final value in FoodRule.values) l10n.foodRule(value)],
    devices => [
      for (final value in OxygenDevice.values) l10n.oxygenDevice(value),
    ],
    sources => [
      for (final value in OxygenSource.values) l10n.oxygenSource(value),
    ],
    nothing => [l10n.treatmentNothing],
    oxygen => [l10n.enumCategoryOxygen],
  };

  /// Текстове, които вече не се пишат, като „номер=текст“, разделени с „; “;
  /// номерата са от нула. Остават познати завинаги. При смяна на дума старият
  /// текст отива в нов ключ `…Former` на всеки език и се чете оттук, както в
  /// `ReadyAnswers`.
  String _former(AppLocalizations l10n) => switch (this) {
    _ => '',
  };

  static final _known = <StoredText, Map<String, int>>{};

  /// Номерът на [text] на който и да е от езиците; `null`, ако е непознат.
  int? indexOf(String text) => (_known[this] ??= {
    for (final locale in AppLocalizations.supportedLocales)
      if (lookupAppLocalizations(locale) case final l10n) ...{
        for (final former in _former(l10n).split('; '))
          if (former.indexOf('=') case final at when at > 0)
            former.substring(at + 1): int.parse(former.substring(0, at)),
        for (final (index, text) in on(l10n).indexed) text: index,
        // Дебитът на помощта при пристъп е отделен надпис.
        if (this == units)
          l10n.episodeAidFlow('').trim(): DoseUnit.values.length,
      },
  })[text];

  /// [text] на езика на [l10n]; непознатото остава дословно.
  String translated(AppLocalizations l10n, String text) =>
      switch (indexOf(text)) {
        final index? => on(l10n)[index],
        null => text,
      };
}

/// Мерките, както ги пишат хората: само тези точни форми, с малки букви. В
/// преводите са като „мярка=форма|форма“. Не се показват: на екрана остава
/// написаното.
final _writtenUnits = {
  for (final locale in AppLocalizations.supportedLocales)
    for (final group in lookupAppLocalizations(
      locale,
    ).treatmentWrittenUnits.split('; '))
      if (group.split('=') case [final unit, final forms])
        for (final form in forms.split('|')) form: DoseUnit.values.byName(unit),
};

/// Мярката в [text], записана от приложението или написана на ръка; `null`,
/// ако не е точно някоя от познатите.
DoseUnit? unitIn(String text) {
  final written = text.trim();
  final index = StoredText.units.indexOf(written);
  if (index != null) {
    return index < DoseUnit.values.length ? DoseUnit.values[index] : null;
  }
  return _writtenUnits[written.toLowerCase()];
}

/// „Кислород“ на някой от езиците: името, което приложението само е сложило.
bool isOxygenName(String name) => StoredText.oxygen.indexOf(name) != null;
