// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'dart:convert';

import '../../app/labels.dart';
import '../../app/l10n.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/time.dart';
import '../details/observation_text.dart' show ObservationText;
import '../details/ready_answers.dart';
import 'plan_labels.dart';
import 'stored_text.dart';

/// Въведеното във формата за продукт, без датите. Записът се сравнява по
/// стойност, затова списъците са текст: [times] е „08:00, 20:00“, [amounts] е
/// количеството за всеки от тези часове на отделен ред, а [weekdays] е „135“.
/// Празно [amounts] значи еднакво количество, празно [weekdays] всеки ден.
typedef PlanDraft = ({
  String name,
  String? amount,
  DoseUnit? unit,
  String? concentration,
  GivingRoute? route,
  String times,
  String amounts,
  String weekdays,
  String? whenToGive,
  String? repeatRule,
  String? prescribedBy,
  String? brandAndBatch,
  CbdType? cbdType,
  FoodRule? food,
  String? flow,
  String? minutes,
  OxygenDevice? device,
  OxygenSource? source,
  String? form,
  double? dropsPerMl,
  Day? expiresOn,
  bool reminder,
});

PlanDraft draftOf(PlanItem item) => (
  name: item.name,
  amount: item.amount,
  unit: item.unit,
  concentration: item.concentration,
  route: item.route,
  times: joinTimes(item.times),
  amounts: _amountsInOrder(item).join('\n'),
  weekdays: joinWeekdays(item.weekdays ?? const {}),
  whenToGive: item.whenToGive,
  repeatRule: item.repeatRule,
  prescribedBy: item.prescribedBy,
  brandAndBatch: item.brandAndBatch,
  cbdType: item.cbdType,
  food: item.food,
  flow: item.flow,
  minutes: item.minutes,
  device: item.oxygenDevice,
  source: item.oxygenSource,
  form: item.form,
  dropsPerMl: item.dropsPerMl,
  expiresOn: item.expiresOn,
  reminder: item.reminder,
);

/// Количествата по реда на часовете; празно, ако не са за точно тези часове.
List<String> _amountsInOrder(PlanItem item) {
  final amounts = item.amountsByTime ?? const {};
  final ordered = [for (final time in item.times) ?amounts[time]];
  return ordered.length == item.times.length && ordered.length == amounts.length
      ? ordered
      : const [];
}

String joinWeekdays(Set<int> days) => (days.toList()..sort()).join();

Set<int> parseWeekdays(String text) => {
  for (final digit in text.split('')) int.parse(digit),
};

String joinTimes(List<ClockTime> times) => times.join(', ');

List<ClockTime> parseTimes(String text) => [
  if (text.isNotEmpty)
    for (final time in text.split(', ')) ClockTime.parse(time),
];

final _number = RegExp(r'^\d{1,6}([.,]\d{1,4})?([–-]\d{1,6}([.,]\d{1,4})?)?$');

/// Само формат: цяло или дробно число със запетая или точка, или обхват
/// „10–15“, както е предписан. Стойността не се оценява и с нея не се смята.
bool isNumber(String text) => _number.hasMatch(text);

/// Мярка извън списъка стои в самото количество: „2 лъжички“. Тук се дели на
/// числото и мярката.
({String number, String? unit}) splitAmount(String amount) {
  final space = amount.indexOf(' ');
  if (space < 0 || !isNumber(amount.substring(0, space))) {
    return (number: amount, unit: null);
  }
  return (
    number: amount.substring(0, space),
    unit: amount.substring(space + 1).trim(),
  );
}

/// Ненулева цяла част и точно три цифри след знака: „1,000“ е хиляда или едно
/// според държавата. „0,125“ и „2,5“ са ясни.
final _ambiguous = RegExp(r'(?<![\d.,])([1-9]\d{0,2})([.,])(\d{3})(?![\d.,])');

/// Двата прочита на първото двусмислено число.
typedef AmbiguousNumber = ({String found, String whole, String fraction});

/// `null`, ако всяко число в [text] се чете по един начин.
AmbiguousNumber? ambiguousNumber(String text) {
  final match = _ambiguous.firstMatch(text);
  if (match == null) return null;
  final digits = match[3]!.replaceFirst(RegExp(r'0+$'), '');
  return (
    found: match[0]!,
    whole: '${match[1]}${match[3]}',
    fraction: digits.isEmpty ? match[1]! : '${match[1]}${match[2]}$digits',
  );
}

final _spacedDash = RegExp(r'\s*([–-])\s*');

/// „10 – 15“ става „10–15“: интервалът дели числото от мярката.
String tidyNumber(String text) =>
    text.trim().replaceAllMapped(_spacedDash, (match) => match[1]!);

/// Количествата по часове; празно, когато са еднакви.
List<String> draftAmounts(PlanDraft draft) =>
    draft.amounts == '' ? const [] : draft.amounts.split('\n');

/// Текстовете за продукт от плана, еднакви на всички екрани.
extension PlanTexts on AppLocalizations {
  /// За показване: „5 mg“ или „12 л/мин, 15 мин“; `null`, ако няма
  /// количество. В базата се пише [storedDose].
  String? planDose(PlanItem item) => switch (storedDose(item)) {
    final dose? => amountText(dose),
    null => null,
  };

  /// Количеството от плана с десетичния знак, с който е въведено.
  String? storedDose(PlanItem item) => draftDose(draftOf(item));

  /// Името за показване. Кислород, записан без име, носи името на категорията
  /// и то се превежда.
  String planName(PlanItem item) =>
      item.category == PlanCategory.oxygen && isOxygenName(item.name)
      ? enumCategoryOxygen
      : item.name;

  /// Записано количество на езика на екрана: „2,5 капки“ е „2.5 drops“.
  /// Непозната мярка и свободен текст остават дословно.
  String amountText(String stored) =>
      stored.split(', ').map(_amountPart).join(', ');

  String _amountPart(String text) {
    final match = _amountStart.firstMatch(text);
    if (match == null) return text;
    final number = match[1]!.replaceAllMapped(
      _decimal,
      // Записано двусмислено число остава дословно: иначе знакът му би казал
      // нещо, което родителят не е казал.
      (m) => ambiguousNumber(m[0]!) != null
          ? m[0]!
          : '${m[1]}${localeName == 'bg' ? ',' : '.'}${m[2]}',
    );
    final rest = text.substring(match.end);
    if (rest.isEmpty) return number;
    if (!rest.startsWith(' ')) return text;
    final unit = rest.trim();
    return '$number ${StoredText.units.translated(this, unit)}';
  }

  /// При различни количества: „2 + 3 ml“.
  String? draftDose(PlanDraft draft) {
    final amounts = draftAmounts(draft);
    final parts = [
      if (amounts.isNotEmpty)
        _withUnit(amounts.join(' + '), draft.unit)
      else if (draft.amount case final amount?)
        _withUnit(amount, draft.unit),
      if (draft.flow case final flow?) treatmentFlowValue(flow),
      if (draft.minutes case final minutes?) treatmentMinutesValue(minutes),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  String _withUnit(String amount, DoseUnit? unit) =>
      unit == null ? amount : '$amount ${doseUnit(unit)}';

  /// „пн чт“; празно за всеки ден.
  String weekdayNames(Set<int> days) {
    final names = treatmentWeekdays.split(' ');
    return [for (final day in days.toList()..sort()) names[day - 1]].join(' ');
  }

  /// Часовете и дните за ред в списък: „08:00, 20:00, пн чт“.
  String planTimes(PlanItem item) {
    final draft = draftOf(item);
    return [
      draft.times == '' ? treatmentAllDay : draft.times,
      if (draft.weekdays != '') weekdayNames(parseWeekdays(draft.weekdays)),
    ].join(', ');
  }

  /// Режимът от [planOn] за показване: при различни количества всяко е до
  /// часа си.
  String versionText(PlanVersion plan) => [
    if (plan.amounts.isNotEmpty)
      for (final time in plan.times)
        '$time ${amountText(plan.amounts[time] ?? '')}'.trim()
    else ...[
      if (plan.dose case final dose?) amountText(dose),
      ...plan.times.map((time) => '$time'),
    ],
    if (plan.weekdays.isNotEmpty) weekdayNames(plan.weekdays),
  ].join(', ');

  /// Целият режим на продукта за показване.
  String scheduleText(PlanItem item) =>
      versionText(PlanVersion.parse(draftSchedule(draftOf(item)) ?? ''));

  /// Записаното „беше“ или „става“ на езика на екрана.
  String historyText(PlanChange change, String? text) {
    if (text == null) return treatmentNothing;
    return switch (change.type) {
      PlanChangeType.other => text.split('\n').map(detailLine).join('; '),
      _ => versionText(PlanVersion.parse(text)),
    };
  }

  /// Ред „надпис: стойност“ от историята на езика на екрана. Написаното от
  /// човека и непознатият надпис остават дословно.
  String detailLine(String line) {
    final at = line.indexOf(': ');
    final field = at < 0
        ? null
        : StoredText.fields.indexOf(line.substring(0, at));
    if (field == null) return line;
    final label = StoredText.fields.on(this)[field];
    final value = line.substring(at + 2);
    final choices = {
      treatmentRoute: StoredText.routes,
      treatmentCbdType: StoredText.cbdTypes,
      treatmentFood: StoredText.foods,
      treatmentDevice: StoredText.devices,
      treatmentSource: StoredText.sources,
    }[label];
    final text = StoredText.nothing.indexOf(value) != null
        ? treatmentNothing
        : label == detailsForm
        ? ReadyAnswers.form.translated(this, value)!
        : label == detailsDropsPerMl
        ? amountText(value)
        : choices?.translated(this, value) ?? value;
    return '$label: $text';
  }

  /// Дозата, часовете и дните: „5 mg, 08:00, 20:00, пн чт“, а при различни
  /// количества „08:00 2 ml, 20:00 3 ml“. Числата са както са въведени.
  /// Така се пишат в историята и оттам
  /// [planOn] чете какво е важало в минал ден.
  String? draftSchedule(PlanDraft draft) {
    final amounts = draftAmounts(draft);
    final times = parseTimes(draft.times);
    final parts = [
      if (amounts.isNotEmpty)
        for (final (index, time) in times.indexed)
          '$time ${_withUnit(amounts[index], draft.unit)}'
      else ...[?draftDose(draft), if (draft.times != '') draft.times],
      if (draft.weekdays != '') weekdayNames(parseWeekdays(draft.weekdays)),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// Останалите полета, чиято промяна влиза в историята. Срокът на годност само
  /// се пази: нова опаковка не е промяна на лечението.
  Map<String, String> draftDetails(PlanDraft draft) => {
    treatmentName: draft.name,
    treatmentStrength: ?draft.concentration,
    detailsForm: ?draft.form,
    if (draft.dropsPerMl case final value?)
      detailsDropsPerMl: measureNumber(value),
    if (draft.route case final value?) treatmentRoute: givingRoute(value),
    treatmentBrand: ?draft.brandAndBatch,
    if (draft.cbdType case final value?) treatmentCbdType: cbdType(value),
    if (draft.food case final value?) treatmentFood: foodRule(value),
    if (draft.device case final value?) treatmentDevice: oxygenDevice(value),
    if (draft.source case final value?) treatmentSource: oxygenSource(value),
    treatmentWhenToGive: ?draft.whenToGive,
    treatmentRepeat: ?draft.repeatRule,
  };

  /// Надписите на полетата, сменени между [old] и [now]. Попълнени за пръв път
  /// форма и капки не са промяна: лечението е същото, само е описано.
  List<String> changedDetails(PlanDraft old, PlanDraft now) {
    final was = draftDetails(old), fresh = draftDetails(now);
    return [
      for (final label in {...was.keys, ...fresh.keys})
        if (!_isSameDetail(label, was[label], fresh[label]) &&
            !(was[label] == null &&
                (label == detailsForm || label == detailsDropsPerMl)))
          label,
    ];
  }

  /// Готов отговор или име, сложено от приложението, е същото и на другия език.
  bool _isSameDetail(String label, String? a, String? b) =>
      a == b ||
      (a != null &&
          b != null &&
          (label == detailsForm
              ? ReadyAnswers.form.translated(this, a) ==
                    ReadyAnswers.form.translated(this, b)
              : label == treatmentName && isOxygenName(a) && isOxygenName(b)));
}

/// Записано количество без оглед на езика, само за сравнение: „5 капки“ от
/// единия телефон и „5 drops“ от другия са едно и също.
String amountKey(String stored) {
  final l10n = lookupAppLocalizations(AppLocalizations.supportedLocales.first);
  return l10n
      .amountText(stored)
      .split(', ')
      .map((part) {
        final (:number, :unit) = splitAmount(part);
        final known = unit == null ? null : unitIn(unit);
        return known == null ? part : '$number ${known.name}';
      })
      .join(', ');
}

final _amountStart = RegExp(
  r'^(\d+(?:[.,]\d+)?(?:(?: \+ |[–-])\d+(?:[.,]\d+)?)*)(?= |$)',
);
final _decimal = RegExp(r'(\d+)[.,](\d+)');

/// Какво е важало за един продукт в един ден.
class PlanVersion {
  const PlanVersion({
    this.dose,
    this.times = const [],
    this.amounts = const {},
    this.weekdays = const {},
  });

  /// Чете текст от [PlanTexts.draftSchedule], на който и да е от езиците.
  factory PlanVersion.parse(String text) {
    var rest = text;
    var weekdays = const <int>{};
    final comma = text.lastIndexOf(', ');
    final last = comma < 0 ? text : text.substring(comma + 2);
    final days = last.split(' ').map(StoredText.weekdays.indexOf);
    if (!days.contains(null)) {
      weekdays = {for (final day in days) day! + 1};
      rest = comma < 0 ? '' : text.substring(0, comma);
    }
    if (_timeWithAmount.hasMatch(rest)) {
      final amounts = {
        for (final part in rest.split(_beforeTime))
          ClockTime.parse(part.substring(0, 5)): part.substring(6),
      };
      return PlanVersion(
        times: amounts.keys.toList(),
        amounts: amounts,
        weekdays: weekdays,
      );
    }
    final match = _trailingTimes.firstMatch(rest);
    final dose = match == null ? rest : rest.substring(0, match.start);
    return PlanVersion(
      dose: dose.isEmpty ? null : dose,
      times: match == null ? const [] : parseTimes(match[1]!),
      weekdays: weekdays,
    );
  }

  static final _timeWithAmount = RegExp(r'^\d\d:\d\d [^,]');
  static final _beforeTime = RegExp(r', (?=\d\d:\d\d )');
  static final _trailingTimes = RegExp(r'(?:^|, )(\d\d:\d\d(?:, \d\d:\d\d)*)$');

  final String? dose;
  final List<ClockTime> times;

  /// Количествата с мярката, когато са различни по часове.
  final Map<ClockTime, String> amounts;

  /// 1 е понеделник; празно значи всеки ден.
  final Set<int> weekdays;

  String? doseAt(ClockTime? time) => amounts[time] ?? dose;

  bool isDueOn(Day day) => weekdays.isEmpty || weekdays.contains(day.weekday);
}

/// Продуктът с всичките си полета, какъвто е на [day]. Единственото място,
/// което решава коя доза, концентрация и час важат: при промяна „от утре“ самият
/// [item] вече носи новите.
///
/// Напомнянето, отметката „не се спира внезапно“ и датите са винаги сегашните.
PlanItem planItemOn(PlanItem item, Iterable<PlanChange> changes, Day day) {
  PlanChange? next, schedule;
  for (final change in changes) {
    if (change.isDeleted ||
        change.planItemId != item.id ||
        change.changedOn <= day ||
        change.type == PlanChangeType.started ||
        change.type == PlanChangeType.stopped) {
      continue;
    }
    if (next == null || _isBefore(change, next)) next = change;
    if (isScheduleChange(change.type) &&
        (schedule == null || _isBefore(change, schedule))) {
      schedule = change;
    }
  }
  if (next == null) return item;
  if (next.previous case final snapshot?) return readSnapshot(item, snapshot);
  // Записана без снимка: знае се само режимът от „беше“. Сегашната
  // концентрация не се слага до тогавашната доза.
  if (schedule == null) return item;
  final plan = PlanVersion.parse(schedule.before ?? '');
  return readSnapshot(
    item,
    jsonEncode({
      ..._snapshotOf(item),
      'concentration': null,
      'form': null,
      'dropsPerMl': null,
      'expiresOn': null,
      'amount': plan.dose,
      'unit': null,
      'flow': null,
      'minutes': null,
      'times': [for (final time in plan.times) '$time'],
      'amountsByTime': plan.amounts.isEmpty
          ? null
          : {for (final e in plan.amounts.entries) '${e.key}': e.value},
      'weekdays': plan.weekdays.isEmpty ? null : plan.weekdays.toList(),
    }),
  );
}

/// Режимът на [day] е прочетен от промяна без снимка: концентрацията тогава не е
/// записана, макар сега да я има.
bool isStrengthUnknownOn(
  PlanItem item,
  Iterable<PlanChange> changes,
  Day day,
) =>
    item.concentration != null &&
    planItemOn(item, changes, day).concentration == null &&
    changes.any(
      (c) =>
          !c.isDeleted &&
          c.planItemId == item.id &&
          c.changedOn > day &&
          c.previous == null &&
          isScheduleChange(c.type),
    );

/// Един и същ продукт, който важи в повече от един ред: двамата родители са го
/// започнали отново поотделно и записите са слети.
List<List<PlanItem>> duplicateItems(Iterable<PlanItem> items, Day today) {
  final groups = <String, List<PlanItem>>{};
  for (final item in items) {
    if (item.isDeleted || (item.endedOn != null && item.endedOn! <= today)) {
      continue;
    }
    (groups[item.continuesId ?? item.id] ??= []).add(item);
  }
  return [
    for (final group in groups.values)
      if (group.length > 1) group,
  ];
}

/// Дали [key] е от режима. Капките в 1 ml казват колко е дозата само когато тя
/// е в капки.
bool _isRegimeField(
  String key,
  Map<String, Object?> before,
  Map<String, Object?> after,
) =>
    _regimeFields.contains(key) ||
    (key == 'dropsPerMl' &&
        (before['unit'] == DoseUnit.drops.name ||
            after['unit'] == DoseUnit.drops.name));

/// Полетата на режима: сменят се и се поправят само заедно.
const _regimeFields = {
  'amount',
  'unit',
  'concentration',
  'times',
  'amountsByTime',
  'weekdays',
  'flow',
  'minutes',
};

/// Последната промяна на режима на [item]. Поправка на грешка стига дотук и
/// никога през нея; `null` значи, че режимът е същият от самото начало.
PlanChange? lastRegimeChange(PlanItem item, Iterable<PlanChange> changes) {
  final history = [
    for (final change in changes)
      if (!change.isDeleted &&
          change.planItemId == item.id &&
          change.type != PlanChangeType.started &&
          change.type != PlanChangeType.stopped)
        change,
  ]..sort((a, b) => _isBefore(a, b) ? -1 : 1);
  var after = _snapshotOf(item);
  for (final change in history.reversed) {
    if (change.previous == null) {
      if (isScheduleChange(change.type)) return change;
      continue;
    }
    final before = _snapshotOf(readSnapshot(item, change.previous!));
    if (after.keys.any(
      (key) =>
          _isRegimeField(key, before, after) &&
          jsonEncode(before[key]) != jsonEncode(after[key]),
    )) {
      return change;
    }
    after = before;
  }
  return null;
}

/// Поправя [snapshot], взета след последната промяна на режима: целият режим
/// наведнъж, а другите полета само където още са били като в [was].
String correctSnapshot(String snapshot, PlanItem was, PlanItem now) {
  final json = (jsonDecode(snapshot) as Map).cast<String, Object?>();
  final before = _snapshotOf(was), after = _snapshotOf(now);
  return jsonEncode({
    ...json,
    for (final key in after.keys)
      if (_isRegimeField(key, before, after) ||
          jsonEncode(json[key]) == jsonEncode(before[key]))
        key: after[key],
  });
}

/// Допълва празните форма, капки и срок в [snapshot]: описват същата опаковка.
String fillSnapshot(String snapshot, PlanItem now) {
  final json = (jsonDecode(snapshot) as Map).cast<String, Object?>();
  final after = _snapshotOf(now);
  final empty = [
    for (final key in const ['form', 'dropsPerMl', 'expiresOn'])
      if (json[key] == null && after[key] != null) key,
  ];
  return empty.isEmpty
      ? snapshot
      : jsonEncode({...json, for (final key in empty) key: after[key]});
}

/// Поправя само името в [snapshot]: то не е доза и се поправя за всички дни.
String correctName(String snapshot, PlanItem was, PlanItem now) {
  final json = (jsonDecode(snapshot) as Map).cast<String, Object?>();
  return json['name'] == was.name
      ? jsonEncode({...json, 'name': now.name})
      : snapshot;
}

/// [item] с режима от [draft], преди да е записан.
PlanItem withDraft(PlanItem item, PlanDraft draft) {
  final times = parseTimes(draft.times), amounts = draftAmounts(draft);
  return readSnapshot(
    item,
    jsonEncode({
      ..._snapshotOf(item),
      'name': draft.name,
      'amount': draft.amount,
      'unit': draft.unit?.name,
      'concentration': draft.concentration,
      'form': draft.form,
      'dropsPerMl': draft.dropsPerMl,
      'expiresOn': draft.expiresOn?.iso,
      'flow': draft.flow,
      'minutes': draft.minutes,
      'times': [for (final time in times) '$time'],
      'amountsByTime': amounts.isEmpty || amounts.length != times.length
          ? null
          : {
              for (final (index, time) in times.indexed)
                '$time': amounts[index],
            },
    }),
  );
}

/// Снимка на полетата, които се сменят с промяна на лечението.
String takeSnapshot(PlanItem item) => jsonEncode(_snapshotOf(item));

Map<String, Object?> _snapshotOf(PlanItem item) => {
  'name': item.name,
  'amount': item.amount,
  'unit': item.unit?.name,
  'concentration': item.concentration,
  'route': item.route?.name,
  'times': [for (final time in item.times) '$time'],
  'amountsByTime': item.amountsByTime == null
      ? null
      : {for (final e in item.amountsByTime!.entries) '${e.key}': e.value},
  'weekdays': item.weekdays == null ? null : (item.weekdays!.toList()..sort()),
  'whenToGive': item.whenToGive,
  'repeatRule': item.repeatRule,
  'prescribedBy': item.prescribedBy,
  'brandAndBatch': item.brandAndBatch,
  'cbdType': item.cbdType?.name,
  'food': item.food?.name,
  'flow': item.flow,
  'minutes': item.minutes,
  'oxygenDevice': item.oxygenDevice?.name,
  'oxygenSource': item.oxygenSource?.name,
  'form': item.form,
  'dropsPerMl': item.dropsPerMl,
  'expiresOn': item.expiresOn?.iso,
};

/// [item] с полетата от [snapshot].
PlanItem readSnapshot(PlanItem item, String snapshot) {
  final json = (jsonDecode(snapshot) as Map).cast<String, Object?>();
  T? pick<T extends Enum>(List<T> values, String key) =>
      values.asNameMap()[json[key]];
  return PlanItem(
    id: item.id,
    childId: item.childId,
    createdAt: item.createdAt,
    updatedAt: item.updatedAt,
    revision: item.revision,
    deviceId: item.deviceId,
    author: item.author,
    deletedAt: item.deletedAt,
    role: item.role,
    category: item.category,
    name: json['name'] as String? ?? item.name,
    amount: json['amount'] as String?,
    unit: pick(DoseUnit.values, 'unit'),
    concentration: json['concentration'] as String?,
    route: pick(GivingRoute.values, 'route'),
    times: [
      for (final time in (json['times'] as List? ?? const []))
        ClockTime.parse('$time'),
    ],
    amountsByTime: switch (json['amountsByTime']) {
      final Map amounts => {
        for (final e in amounts.entries)
          ClockTime.parse('${e.key}'): '${e.value}',
      },
      _ => null,
    },
    weekdays: (json['weekdays'] as List?)?.cast<int>().toSet(),
    whenToGive: json['whenToGive'] as String?,
    repeatRule: json['repeatRule'] as String?,
    prescribedBy: json['prescribedBy'] as String?,
    brandAndBatch: json['brandAndBatch'] as String?,
    cbdType: pick(CbdType.values, 'cbdType'),
    food: pick(FoodRule.values, 'food'),
    flow: json['flow'] as String?,
    minutes: json['minutes'] as String?,
    oxygenDevice: pick(OxygenDevice.values, 'oxygenDevice'),
    oxygenSource: pick(OxygenSource.values, 'oxygenSource'),
    form: json['form'] as String?,
    dropsPerMl: (json['dropsPerMl'] as num?)?.toDouble(),
    expiresOn: switch (json['expiresOn']) {
      final String day => Day.parse(day),
      _ => null,
    },
    reminder: item.reminder,
    startedOn: item.startedOn,
    endedOn: item.endedOn,
    doNotStopAbruptly: item.doNotStopAbruptly,
    continuesId: item.continuesId,
  );
}

/// Режимът на [item] на [day], за показване и за сравнение.
PlanVersion planOn(
  AppLocalizations l10n,
  PlanItem item,
  Iterable<PlanChange> changes,
  Day day,
) => PlanVersion.parse(
  l10n.draftSchedule(draftOf(planItemOn(item, changes, day))) ?? '',
);

/// Часовете, в които [item] се дължи на [day] по тогавашния режим; празно и за
/// продукт без час. За напомнянията, без превод и без екран.
List<ClockTime> dueTimesOn(
  PlanItem item,
  Iterable<PlanChange> changes,
  Day day,
) {
  if (item.role != PlanRole.ongoing) return const [];
  final then = planItemOn(item, changes, day);
  return then.isDueOn(day) ? then.times : const [];
}

/// Промените, чиито „беше“ и „става“ са целият режим на даване.
bool isScheduleChange(PlanChangeType type) =>
    type == PlanChangeType.doseChanged ||
    type == PlanChangeType.timeChanged ||
    type == PlanChangeType.daysChanged;

bool _isBefore(PlanChange a, PlanChange b) =>
    a.changedOn < b.changedOn ||
    (a.changedOn == b.changedOn && a.id.compareTo(b.id) < 0);
