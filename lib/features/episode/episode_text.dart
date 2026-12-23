// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:material_ui/material_ui.dart' hide Tolerance;

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../details/detail.dart';
import '../treatment/plan_text.dart';
import '../treatment/stored_text.dart';
import 'episode_actions.dart';

/// Причините да не е даден кислород: в базата е `name`.
enum NoOxygenReason { notAtHand, maskRefused, endedFirst, other }

extension AidCategory on AidGiven {
  PlanCategory? categoryOr(PlanItem? item) => productCategory ?? item?.category;
}

extension EpisodeLabels on AppLocalizations {
  /// Видът, а при „Друго“ името, което родителят е дал.
  String episodeKind(Episode episode) {
    final own = episode.ownType?.trim() ?? '';
    return episode.type == EpisodeType.other && own.isNotEmpty
        ? own
        : episodeType(episode.type);
  }

  /// „серия, около 8“; `null`, ако не е серия.
  String? seriesText(Episode episode) => switch (episode.approximateCount) {
    final count? => episodeSeriesAbout(count),
    null => null,
  };

  String episodeEnding(EpisodeEnding value) => switch (value) {
    EpisodeEnding.awake => episodeEndingAwake,
    EpisodeEnding.withSleep => episodeEndingSleep,
    EpisodeEnding.notSeen => episodeEndingNotSeen,
  };

  String aidEffect(AidEffect value) => switch (value) {
    AidEffect.stopped => episodeAidEffectStopped,
    AidEffect.eased => episodeAidEffectEased,
    AidEffect.unchanged => episodeAidEffectUnchanged,
    AidEffect.cannotTell => episodeAidEffectCannotTell,
  };

  String afterSleep(AfterSleep value) => switch (value) {
    AfterSleep.gone => episodeAfterSleepGone,
    AfterSleep.milder => episodeAfterSleepMilder,
    AfterSleep.same => episodeAfterSleepSame,
  };

  String tolerance(Tolerance value) => switch (value) {
    Tolerance.yes => commonYes,
    Tolerance.partly => episodeAidPartly,
    Tolerance.no => commonNo,
  };

  String startPrecision(StartPrecision value) => switch (value) {
    StartPrecision.seen => episodeTimeExact,
    StartPrecision.approximate => episodeTimeApproximate,
    StartPrecision.found => episodeFound,
  };

  String noOxygenReason(NoOxygenReason value) => switch (value) {
    NoOxygenReason.notAtHand => episodeAidNotAtHand,
    NoOxygenReason.maskRefused => episodeAidMaskRefused,
    NoOxygenReason.endedFirst => episodeAidEndedFirst,
    NoOxygenReason.other => commonOther,
  };

  /// Ред от „Ход на пристъпа“. [firstType] е за първия избор на вид.
  String episodeEvent(EpisodeEvent event, {bool firstType = false}) {
    final value = event.value;
    final asType = EpisodeType.values.asNameMap()[value];
    final type = asType == null ? '' : episodeType(asType).toLowerCase();
    final asState = AfterSleep.values.asNameMap()[value];
    final asReason = NoOxygenReason.values.asNameMap()[value];
    String sign(String name) =>
        value == passedSign ? episodeLogPassed(name) : name;
    return switch (event.type) {
      EpisodeEventType.responds => episodeLogResponds(
        answer(Answer.values.asNameMap()[value] ?? Answer.unknown)
            .toLowerCase(),
      ),
      EpisodeEventType.severity => switch (Severity.values.asNameMap()[value]) {
        final grade? when grade != Severity.cannotTell => severity(grade),
        _ => episodeLogSeverityUnclear,
      },
      EpisodeEventType.colourChange => sign(detail(Detail.colourChange)),
      EpisodeEventType.breathingPause => sign(detail(Detail.breathingPause)),
      EpisodeEventType.stridor => sign(detail(Detail.stridor)),
      EpisodeEventType.swallowing => sign(detail(Detail.swallowing)),
      EpisodeEventType.typeChanged =>
        firstType ? episodeLogType(type) : episodeLogChanged(type),
      EpisodeEventType.partsChanged => episodeLogParts(
        bodyParts(decodeParts(value)),
      ),
      EpisodeEventType.sideSwitched =>
        value == null
            ? episodeSwitchSides
            : episodeLogSwitched(bodyParts(decodeParts(value))),
      EpisodeEventType.fellAsleep => episodeFellAsleep,
      EpisodeEventType.wokeUp => episodeWokeUp,
      EpisodeEventType.afterSleep => episodeLogAfterSleep(
        asState == null ? value ?? '' : afterSleep(asState).toLowerCase(),
      ),
      EpisodeEventType.breathing =>
        value == passedSign
            ? episodeLogPassed(episodeBreathing)
            : episodeBreathing,
      EpisodeEventType.pain =>
        value == passedSign ? episodeLogPassed(episodePain) : episodePain,
      EpisodeEventType.video => episodeLogVideo,
      EpisodeEventType.oxygenNotGiven => episodeLogNoOxygen(
        asReason == null ? value ?? '' : noOxygenReason(asReason),
      ),
    };
  }

  /// Количеството от плана така, както се пази; на екрана минава през
  /// `amountText`. За кислород е само дебитът: минутите се записват реално,
  /// с пускане и спиране.
  String? planAmount(PlanItem item) {
    if (item.category != PlanCategory.oxygen) return storedDose(item);
    final flow = item.flow?.trim() ?? '';
    return flow.isEmpty ? null : episodeAidFlow(flow);
  }

  /// Какво е предвиждал планът при даването, както се пази. По-старите записи
  /// нямат своя доза и я взимат от [item].
  String? aidPlanAmount(AidGiven given, PlanItem? item) {
    final dose = given.dose;
    if (dose.isEmpty) {
      return item == null ? null : planAmount(item);
    }
    if (given.categoryOr(item) == PlanCategory.oxygen) {
      return dose.flow == null ? null : episodeAidFlow(dose.flow!);
    }
    final amount = dose.amount;
    if (amount == null) return null;
    return [amount, if (dose.unit case final unit?) doseUnit(unit)].join(' ');
  }

  /// Името от деня на даването. То остава и при преместен пристъп, когато
  /// продуктът е в плана на друго дете.
  String aidName(AidGiven given, PlanItem? item) =>
      switch ((given.productName, given.categoryOr(item))) {
        (final name?, final category) =>
          category == PlanCategory.oxygen && isOxygenName(name)
              ? enumCategoryOxygen
              : name,
        _ when item != null => planName(item),
        _ =>
          given.freeText ??
              (given.planItemId == null ? commonOther : episodeAidGone),
      };

  /// Само реално даденото: непотвърденото количество не се показва.
  String aidText(AidGiven given, PlanItem? item) => [
    aidName(given, item),
    if (given.actualAmount case final amount?) amountText(amount),
  ].join(', ');
}

extension EpisodeTexts on BuildContext {
  /// „14:05“, а за друг ден „21.12, 23:10“.
  String momentText(Moment moment, Day reference) => [
    if (moment.day != reference) formats.shortDate(moment.day),
    formats.time(moment.time),
  ].join(', ');

  /// Началото, с „около“, когато не е видяно точно.
  String startText(Episode episode, Day reference) {
    final text = momentText(episode.start, reference);
    return episode.startPrecision == StartPrecision.seen
        ? text
        : l10n.episodeAbout(text);
  }

  String durationText(Episode episode, RuleContext rules) {
    if (episode.isDurationUnknown) return l10n.episodeDurationUnknown;
    final time = episodeDuration(episode, rules);
    final text = formats.episodeTime(time);
    return !time.atLeast && hasApproximateTime(episode)
        ? l10n.episodeAbout(text)
        : text;
  }

  /// „около 23:10 до 23.12, 00:40“, „… още тече“ или „… краят не е известен“.
  String rangeText(Episode episode, Day reference) {
    final start = startText(episode, reference);
    if (episode.isOpen) return l10n.episodeOpenSince(start);
    if (episode.isEndUnknown) return l10n.episodeEndUnknown(start);
    final end = momentText(episode.end!, reference);
    return l10n.episodeRange(
      start,
      episode.endPrecision == EndPrecision.approximate
          ? l10n.episodeAbout(end)
          : end,
    );
  }
}
