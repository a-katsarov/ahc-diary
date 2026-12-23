// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import '../../../app/formats.dart';
import '../../../app/l10n.dart';
import '../../../app/labels.dart';
import '../../../domain/enums.dart';
import '../../../domain/models.dart';
import '../../../domain/rules/rules.dart';
import '../../../domain/time.dart';
import '../../details/detail.dart';
import '../../details/ready_answers.dart';
import '../../episode/episode_text.dart';
import '../../treatment/given_dose.dart';
import '../../treatment/plan_text.dart';
import 'diary_index.dart';
import 'report_labels.dart';

typedef StateRow = ({String label, String value, String? detail});

/// Отговорите от „Подробности“ за деня и за пристъпа. Показва се каквото е
/// отговорено, и когато полето вече е изключено; без отговор няма ред.
final _grades = <Detail, StateGrade? Function(DayEntry)>{
  Detail.fatigue: (e) => e.fatigue,
  Detail.pain: (e) => e.pain,
};
final _counts = <Detail, int? Function(DayEntry)>{
  Detail.falls: (e) => e.falls,
  Detail.choking: (e) => e.choking,
};
final _dayAnswers = <Detail, Answer? Function(DayEntry)>{
  Detail.bowelMovement: (e) => e.bowelMovement,
  Detail.vomiting: (e) => e.vomiting,
};
final _episodeAnswers = <Detail, Answer? Function(Episode)>{
  Detail.responds: (e) => e.responds,
  Detail.colourChange: (e) => e.colourChange,
  Detail.breathingPause: (e) => e.breathingPause,
  Detail.stridor: (e) => e.stridor,
  Detail.swallowing: (e) => e.swallowing,
  Detail.doctorConfirmed: (e) => e.doctorConfirmed,
  Detail.backToUsual: (e) => e.backToUsual,
};

extension ReportAnswers on AppLocalizations {
  /// Отговореното за един ден: „Умора: лека“.
  List<(String, String)> dayAnswers(List<DayEntry> entries) => [
    for (final (label, read) in _detailFields)
      if (answersOf(entries, read) case final text?) (label, text),
  ];

  List<(String, String? Function(DayEntry))> get _detailFields => [
    for (final MapEntry(key: field, value: of) in _grades.entries)
      (detail(field), _reads(of, (v) => stateGrade(v).toLowerCase())),
    for (final MapEntry(key: field, value: of) in _counts.entries)
      (detail(field), _reads(of, (v) => '$v')),
    for (final MapEntry(key: field, value: of) in _dayAnswers.entries)
      (detail(field), _reads(of, (v) => answer(v).toLowerCase())),
  ];

  /// Въпросите за деня с надписа им и как се чете отговорът; отговорът за
  /// пристъпите е отделно, в `statusOn`.
  List<(String, String? Function(DayEntry))> get _dayFields => [
    (
      reportsDayOverall,
      _reads((e) => e.overall, (v) => overall(v).toLowerCase()),
    ),
    (reportsDayWalking, _reads((e) => e.walking, usualLevel)),
    (reportsDaySpeech, _reads((e) => e.speech, usualLevel)),
    (reportsDayEating, _reads((e) => e.eating, usualLevel)),
    (reportsDayMood, _reads((e) => e.mood, usualLevel)),
    ..._detailFields,
    (reportsDaySleep, _reads((e) => e.sleepHours, sleepText)),
    (reportsDayAwakenings, _reads((e) => e.awakenings, (v) => '$v')),
  ];

  static String? Function(DayEntry) _reads<T extends Object>(
    T? Function(DayEntry) read,
    String Function(T) labelOf,
  ) =>
      (entry) => switch (read(entry)) {
        final value? => labelOf(value),
        null => null,
      };

  String sleepText(double hours) =>
      Formats(this)
          .hoursOrMinutes(Duration(minutes: (hours * 60).round()), unit: true);

  /// Дали има различни отговори извън този за пристъпите.
  bool differsBesidesStatus(DiaryIndex index, Day day) =>
      _dayFields.any(
        (field) => distinctAnswers(index.entriesOn(day), field.$2).length > 1,
      ) ||
      StateKind.values.any(
        (kind) =>
            distinctAnswers(index.statesOn(day, kind), stateText).length > 1,
      );

  /// Различните отговори за [day], с имената: „Сън: Мама – 8 ч / Татко – 6,5 ч“.
  List<String> differingOn(DiaryIndex index, Day day) {
    final entries = index.entriesOn(day);
    bool differ<T extends DiaryRecord>(
      List<T> records,
      String? Function(T) read,
    ) => distinctAnswers(records, read).length > 1;
    return [
      if (differ(entries, statusText))
        '$reportsDayStatus: ${statusOn(index, day)}',
      for (final (label, read) in _dayFields)
        if (differ(entries, read)) '$label: ${answersOf(entries, read)}',
      for (final kind in StateKind.values)
        if (differ(index.statesOn(day, kind), stateText))
          '${stateKind(kind)}: ${stateOn(index, day, kind)}',
    ];
  }

  /// Даденото при пристъпа с часа и каквото още е записано за него: край,
  /// поносимост, защо е спряно и какво е забелязано после.
  List<String> aidLines(AidGiven given, PlanItem? item, Day day) {
    final actual = _filled(given.actualAmount);
    final plan = actual == null ? aidPlanAmount(given, item) : null;
    final strength = _strength(
      given.dose.isEmpty ? item?.concentration : given.doseConcentration,
    );
    final start = _at(given.start, day);
    final isOxygen = given.categoryOr(item) == PlanCategory.oxygen;
    return [
      '${aidText(given, item)}${plan == null ? strength : ''}: '
          '${switch (given.end) {
            final end? => '$start–${_at(end, day)}',
            null when isOxygen => episodeAidNotStopped(start),
            null => start,
          }}',
      // Без промяна на буквите: „mL“ от плана не става „ml“.
      if (plan != null)
        '${episodeAidPlan('${amountText(plan)}$strength')}, '
            '$episodeAidUnconfirmed',
      if (given.tolerance case final value?)
        _line(episodeAidTolerated, tolerance(value).toLowerCase()),
      if (_ready(ReadyAnswers.oxygenStop, given.stopReason) case final reason?)
        _line(detailsOxygenStop, reason),
      if (_ready(ReadyAnswers.oxygenAfter, given.afterEffects)
          case final effects?)
        _line(detailsOxygenAfter, effects),
    ];
  }

  /// „ (1 mg/ml)“ след количеството: без нея милилитрите не казват колко е.
  String _strength(String? concentration) => switch (_filled(concentration)) {
    final value? => ' ($value)',
    null => '',
  };

  /// „5 ml (1 mg/ml)“; `null` без количество и концентрация.
  String? doseWithConcentration(GivenDose dose) =>
      _filled('${doseText(dose) ?? ''}${_strength(dose.concentration)}');

  /// „дадено, 2 ml (1 mg/ml), в 20:15“, а отдолу защо е пропуснат и кой го е
  /// дал. С [withDose] е и дозата от отметката, когато няма реално количество.
  String intakeText(Intake intake, GivenDose dose, {bool withDose = false}) => [
    [
      intakeStatus(intake.status).toLowerCase(),
      if (_filled(intake.actualAmount) case final amount?)
        '${amountText(amount)}${_strength(dose.concentration)}'
      else if (withDose)
        ?doseWithConcentration(dose),
      if (intake.takenAt case final at?)
        treatmentActualAt(
          _at(Moment(at, intake.takenAtOffset ?? 0), intake.day),
        ),
    ].join(', '),
    if (_ready(ReadyAnswers.missedReason, intake.missedReason)
        case final reason?)
      _line(detailsMissedReason, reason),
    if (_filled(intake.givenBy) case final giver?) _line(detailsGivenBy, giver),
  ].join('\n');

  /// Часът, а за друг ден и датата.
  String _at(Moment moment, Day day) {
    final formats = Formats(this);
    return [
      if (moment.day != day) formats.shortDate(moment.day),
      formats.time(moment.time),
    ].join(', ');
  }

  /// Надписът може да е и въпрос: след него няма двоеточие.
  String _line(String label, String value) =>
      label.endsWith('?') ? '$label $value' : '$label: $value';

  /// Готовият отговор е записан на езика на онзи телефон; тук е на този на
  /// екрана, а свободният текст остава дословно.
  String? _ready(ReadyAnswers answers, String? text) =>
      _filled(answers.translated(this, text));

  String? _filled(String? text) =>
      text == null || text.trim().isEmpty ? null : text.trim();

  /// „Шум, много хора (14:30)“; часовете са само когато са записани.
  List<String> factorsWithTime(DiaryIndex index, Day day) => [
    for (final code in index.factorsOn(day))
      [
        factorCode(code),
        if ({
              for (final exposure in index.exposuresOn(day))
                if (exposure.factor == code) ?exposure.time,
            }.toList()
            case final times when times.isNotEmpty)
          '(${(times..sort()).map(Formats(this).time).join(', ')})',
      ].join(' '),
  ];

  /// Отговореното за един запис на пристъп. С [everything] са и въпросите,
  /// които иначе се четат от екрана на пристъпа.
  List<(String, String)> episodeAnswers(
    ReportSources sources,
    Episode episode, {
    required bool everything,
  }) {
    String yesNo(bool value) => (value ? commonYes : commonNo).toLowerCase();
    final events = [
      for (final event in sources.events[episode.id] ?? const <EpisodeEvent>[])
        if (!event.isDeleted) event,
    ]..sort((a, b) => a.happenedAt.compareTo(b.happenedAt));
    final firstType = events
        .where((event) => event.type == EpisodeEventType.typeChanged)
        .firstOrNull;
    return [
      for (final MapEntry(key: field, value: of) in _episodeAnswers.entries)
        if (!everything || field != Detail.doctorConfirmed)
          if (of(episode) case final value?)
            (detail(field), answer(value).toLowerCase()),
      if (episode.place case final value?)
        (detail(Detail.place), place(value).toLowerCase()),
      if (everything) ...[
        if (episode.pain case final value?) (episodePain, yesNo(value)),
        if (episode.breathing case final value?)
          (episodeBreathing, yesNo(value)),
        if (episode.beforeAnswer case final value?)
          (reportsAnswerBefore, beforeAnswer(value).toLowerCase()),
        if (episode.aidEffect case final value?)
          (episodeAidEffect, aidEffect(value).toLowerCase()),
        if (episode.ending case final value?)
          (reportsAnswerEnding, episodeEnding(value).toLowerCase()),
        if (episode.seizureOpinion case final value?)
          (reportsAnswerSeizure, answer(value).toLowerCase()),
        // Мнението на лекаря е веднага след това на родителя.
        if (episode.doctorConfirmed case final value?)
          (detail(Detail.doctorConfirmed), answer(value).toLowerCase()),
        if (events.isNotEmpty)
          (
            episodeCourse,
            [
              for (final event in events)
                '${Formats(this).time(event.moment.time)} '
                    '${episodeEvent(event, firstType: event == firstType)}',
            ].join('; '),
          ),
        if (episode.note?.trim() case final note? when note.isNotEmpty)
          (episodeNote, note),
      ],
    ];
  }

  /// Колко пъти е даден всеки отговор и за колко дни е отговорено.
  List<StateRow> dayAnswerRows(List<DayEntry> entries) => [
    for (final MapEntry(key: field, value: of) in _grades.entries)
      ..._row(field, [for (final e in entries) ?of(e)], stateGrade, _days),
    for (final MapEntry(key: field, value: of) in _counts.entries)
      if ([for (final e in entries) ?of(e)] case final values
          when values.isNotEmpty)
        (
          label: detail(field),
          value: reportsAnswerTotal(
            values.fold(0, (sum, value) => sum + value),
          ),
          detail: _days(values.length),
        ),
    for (final MapEntry(key: field, value: of) in _dayAnswers.entries)
      ..._row(field, [for (final e in entries) ?of(e)], answer, _days),
  ];

  /// Същото за пристъпите. При пристъп на части „да“ в една от тях е „да“ за
  /// целия, а „не“ само ако никоя не е „не знам“. Мястото е от първата с
  /// отговор. Връщането към обичайното е само от последната част: ако там няма
  /// отговор, няма и за пристъпа.
  List<StateRow> episodeAnswerRows(List<List<Episode>> chains) => [
    for (final MapEntry(key: field, value: of) in _episodeAnswers.entries)
      ..._row(
        field,
        [
          for (final chain in chains)
            if (field == Detail.backToUsual)
              ?of(chain.last)
            else
              ?_answerOf([for (final part in chain) ?of(part)]),
        ],
        answer,
        _episodes,
      ),
    ..._row(
      Detail.place,
      [
        for (final chain in chains)
          ?[for (final part in chain) ?part.place].firstOrNull,
      ],
      place,
      _episodes,
    ),
  ];

  String _days(int count) => reportsAnswersDays(count);
  String _episodes(int count) => reportsAnswersEpisodes(count);

  List<StateRow> _row<T extends Enum>(
    Detail field,
    List<T> values,
    String Function(T) labelOf,
    String Function(int) answered,
  ) {
    if (values.isEmpty) return const [];
    final kinds = values.toSet().toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    return [
      (
        label: detail(field),
        value: [
          for (final kind in kinds)
            '${labelOf(kind).toLowerCase()}: '
                '${values.where((value) => value == kind).length}',
        ].join(', '),
        detail: answered(values.length),
      ),
    ];
  }

  /// „Не знам“ в една част стига, за да не е „не“ за целия пристъп.
  Answer? _answerOf(List<Answer> parts) => const [
    Answer.yes,
    Answer.unknown,
    Answer.no,
  ].where(parts.contains).firstOrNull;
}
