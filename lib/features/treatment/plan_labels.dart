// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../app/l10n.dart';
import '../../domain/enums.dart';

/// Надписите на изборите само за CBD и кислород.
extension PlanLabels on AppLocalizations {
  String cbdType(CbdType value) => switch (value) {
    CbdType.pharmaceutical => treatmentCbdPharmaceutical,
    CbdType.isolate => treatmentCbdIsolate,
    CbdType.broadSpectrum => treatmentCbdBroad,
    CbdType.fullSpectrum => treatmentCbdFull,
    CbdType.unknown => treatmentUnknown,
  };

  String foodRule(FoodRule value) => switch (value) {
    FoodRule.withFood => treatmentFoodWith,
    FoodRule.withoutFood => treatmentFoodWithout,
    FoodRule.varies => treatmentFoodVaries,
    FoodRule.unknown => treatmentUnknown,
  };

  String oxygenDevice(OxygenDevice value) => switch (value) {
    OxygenDevice.reservoirMask => treatmentDeviceReservoir,
    OxygenDevice.simpleMask => treatmentDeviceSimple,
    OxygenDevice.nasalCannula => treatmentDeviceCannula,
    OxygenDevice.other => treatmentOther,
  };

  String oxygenSource(OxygenSource value) => switch (value) {
    OxygenSource.largeCylinder => treatmentSourceLarge,
    OxygenSource.smallCylinder => treatmentSourceSmall,
    OxygenSource.concentrator => treatmentSourceConcentrator,
    OxygenSource.other => treatmentOther,
  };
}
