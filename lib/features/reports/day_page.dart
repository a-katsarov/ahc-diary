// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/labels.dart';
import '../../app/theme/app_colors.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../daily/daily_routes.dart';
import '../details/history_link.dart';
import '../details/intake_details.dart';
import '../details/observation_list.dart';
import '../episode/episode_routes.dart';
import '../episode/episode_text.dart';
import '../treatment/given_dose.dart';
import '../treatment/intake_slots.dart';
import 'data/answers.dart';
import 'data/diary_index.dart';
import 'data/report_labels.dart';
import 'widgets/report_widgets.dart';

/// Всичко записано за един ден.
class DayPage extends ConsumerWidget {
  const DayPage({super.key, required this.day, this.childId});

  final Day day;

  /// `null` е избраното дете; иначе денят е само за четене.
  final String? childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    title: context.formats.dayTitle(day, ref.watch(todayProvider)),
    children: [
      ReportChildContent(
        childId: childId,
        builder: (context, child) => AsyncContent(
          value: ref.watch(reportSourcesProvider(child.id)),
          builder: (sources) =>
              _DayContent(child, day, sources, readOnly: childId != null),
        ),
      ),
    ],
  );
}

class _DayContent extends ConsumerWidget {
  const _DayContent(
    this.child,
    this.day,
    this.sources, {
    required this.readOnly,
  });

  final Child child;
  final Day day;
  final ReportSources sources;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final index = sources.index;
    final category = index.category(day);
    final ruleContext = index.context;
    final statusDiffers =
        distinctAnswers(index.entriesOn(day), l10n.statusText).length > 1;
    final episodes = episodesTouching(
      index.episodesNear(day),
      day,
      ruleContext,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (category == DayCategory.noData)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(l10n.reportsDayNoData),
                Text(l10n.reportsDayNoDataBody),
                // Днес още не е приключил, а утре не е започнал.
                if (!readOnly && day < index.today) ...[
                  const SizedBox(height: 14),
                  SecondaryButton(
                    label: l10n.reportsDayRememberNone,
                    onPressed: () => _markNone(context, ref),
                  ),
                  Hint(l10n.reportsDayLeave),
                ],
              ],
            ),
          )
        else ...[
          AppCard(
            // При едър текст надписите на лентите искат повече място.
            padding: EdgeInsets.symmetric(
              horizontal: isLargeText(context) ? 8 : 16,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(l10n.reportsDayLanes),
                DayLanes(
                  slices: slicesOf(episodes, day, ruleContext),
                  dayLength: lengthOfDay(day, ruleContext.zone),
                ),
              ],
            ),
          ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(l10n.reportsModeEpisodes),
                if (episodes.isEmpty)
                  Text(
                    category == DayCategory.withoutEpisode
                        ? l10n.reportsDayNoneConfirmed
                        : l10n.reportsDayNoneRecorded,
                  ),
                // И при записан пристъп: „може да съм пропуснал“ значи, че
                // броят не е пълен. „Нямаше“ без пристъпи вече е казано горе,
                // освен ако другият е отговорил различно.
                if (episodes.isNotEmpty ||
                    category != DayCategory.withoutEpisode ||
                    statusDiffers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: LabelledText(
                      label: l10n.reportsDayStatus,
                      value:
                          l10n.statusOn(index, day) ??
                          l10n.reportsDayStatusOpen,
                    ),
                  ),
                if (statusDiffers) Hint(l10n.reportsDifferingNote),
                for (final (number, episode) in episodes.indexed)
                  _EpisodeRow(
                    episode: episode,
                    day: day,
                    sources: sources,
                    divider: number > 0,
                    readOnly: readOnly,
                  ),
              ],
            ),
          ),
        ],
        _DayFacts(childId: child.id, day: day, sources: sources),
        if (!readOnly)
          SecondaryButton(
            label: l10n.reportsDayEdit,
            icon: Icons.edit_outlined,
            onPressed: day > index.today
                ? null
                : () => context.push(DailyRoutes.entry(day)),
          ),
        HistoryLink.day(childId: child.id, day: day),
      ],
    );
  }

  Future<void> _markNone(BuildContext context, WidgetRef ref) async {
    final entries = ref.read(dayEntriesRepositoryProvider);
    Future<void> save(EpisodeDayStatus? status) => entries.save(
      child.id,
      day,
      DayEntriesCompanion(episodeStatus: Value(status)),
    );
    final l10n = context.l10n;
    try {
      await save(EpisodeDayStatus.none);
      if (!context.mounted) return;
      showMessage(context, l10n.reportsDayMarked, onUndo: () => save(null));
    } on Object {
      if (context.mounted) showMessage(context, l10n.commonSaveError);
    }
  }
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({
    required this.episode,
    required this.day,
    required this.sources,
    required this.divider,
    required this.readOnly,
  });

  final Episode episode;
  final Day day;
  final ReportSources sources;
  final bool divider;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formats = context.formats;
    final time = formats.time(episode.start.time);
    final start = episode.start.day == day
        ? time
        : l10n.reportsEpisodeSince(formats.dayMonth(episode.start.day), time);
    return AppListRow(
      title:
          '${l10n.episodeKind(episode)}, ${context.durationText(episode, sources.index.context)}',
      subtitle: [
        [
          switch (episode.startPrecision) {
            StartPrecision.seen => start,
            StartPrecision.approximate => l10n.reportsEpisodeAbout(start),
            StartPrecision.found => l10n.reportsEpisodeFound(start),
          },
          if (chainOf(episode, sources.index.records.episodes) case final chain
              when chain.length > 1)
            l10n.reportsPart(chain.indexOf(episode) + 1, chain.length),
          ?l10n.seriesText(episode),
          l10n.bodyParts(sources.parts[episode.id] ?? const {}),
          if (episode.severity case final severity?)
            l10n.severity(severity).toLowerCase(),
        ].join(', '),
        for (final aid in sources.index.records.aid)
          if (!aid.isDeleted && aid.episodeId == episode.id)
            ...l10n.aidLines(
              aid,
              l10n.planItemOf(sources, aid.planItemId, day),
              day,
            ),
        // Пристъпът на пациент не се отваря: всичко записано е тук.
        for (final (label, value) in l10n.episodeAnswers(
          sources,
          episode,
          everything: readOnly,
        ))
          '$label: $value',
      ].join('\n'),
      leading: EpisodeMark(episode.type),
      trailing: readOnly
          ? null
          : Icon(Icons.chevron_right, color: AppColors.of(context).muted),
      divider: divider,
      onTap: readOnly
          ? null
          : () => context.push(EpisodeRoutes.details(episode.id)),
    );
  }
}

/// Дневното състояние, приемите, факторите и бележката.
class _DayFacts extends StatelessWidget {
  const _DayFacts({
    required this.childId,
    required this.day,
    required this.sources,
  });

  final String childId;

  final Day day;
  final ReportSources sources;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final index = sources.index;
    final entry = index.entryOn(day);
    final factors = index.factorsOn(day);
    final entries = index.entriesOn(day);
    // При различни отговори са и двата: за пациент друго място няма.
    String answer<T extends Object>(
      T? Function(DayEntry) read,
      String Function(T) labelOf,
    ) =>
        l10n.answersOf(
          entries,
          (entry) => switch (read(entry)) {
            final value? => labelOf(value),
            null => null,
          },
        ) ??
        l10n.commonNoData;
    String level(UsualLevel? Function(DayEntry) read) =>
        answer(read, l10n.usualLevel);
    final note = dayNotes(entries);
    final intakes = _intakes(l10n);
    Widget lines(List<(String, String)> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: LabelledText(label: label, value: value),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.reportsDayTitle),
              lines([
                (
                  l10n.reportsDayOverall,
                  answer(
                    (e) => e.overall,
                    (value) => l10n.overall(value).toLowerCase(),
                  ),
                ),
                for (final kind in StateKind.values)
                  (l10n.stateKind(kind), l10n.stateOn(index, day, kind)),
                // Подробностите се показват само когато има поне една.
                if (entry?.walking != null ||
                    entry?.speech != null ||
                    entry?.eating != null ||
                    entry?.mood != null) ...[
                  (l10n.reportsDayWalking, level((e) => e.walking)),
                  (l10n.reportsDaySpeech, level((e) => e.speech)),
                  (l10n.reportsDayEating, level((e) => e.eating)),
                  (l10n.reportsDayMood, level((e) => e.mood)),
                ],
                ...l10n.dayAnswers(entries),
                (
                  l10n.reportsDaySleep,
                  answer((e) => e.sleepHours, l10n.sleepText),
                ),
                if (entry?.awakenings != null)
                  (
                    l10n.reportsDayAwakenings,
                    answer((e) => e.awakenings, (count) => '$count'),
                  ),
                (
                  l10n.reportsDayFactors,
                  factors.isEmpty
                      ? l10n.reportsDayNothing
                      : l10n.factorsWithTime(index, day).join('; '),
                ),
              ]),
              if (l10n.differsBesidesStatus(index, day))
                Hint(l10n.reportsDifferingNote),
            ],
          ),
        ),
        if (intakes.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [CardTitle(l10n.reportsDayIntakes), lines(intakes)],
            ),
          ),
        DayObservationsCard(childId: childId, day: day),
        if (note != null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [CardTitle(l10n.reportsDayNote), Text(note)],
            ),
          ),
      ],
    );
  }

  /// Дозата на отметката [intake], а без нея тази по плана.
  GivenDose _doseOf(IntakeSlot slot, Intake? intake) => intake == null
      ? GivenDose.of(slot.item, slot.time)
      : intakeDoseOn(intake, slot.item, sources.changes);

  /// Всеки прием поотделно, с часа и дозата, които са важали тогава. Без
  /// отметка е „няма данни“, а не „пропуснато“.
  List<(String, String)> _intakes(AppLocalizations l10n) {
    final marks = {
      for (final mark in sources.index.marksOn(day))
        (mark.intake.planItemId, mark.intake.plannedTime): mark,
    };
    return [
      for (final slot in intakeSlots(
        l10n,
        items: sources.items,
        changes: sources.changes,
        intakes: sources.index.intakesOn(day),
        day: day,
      ))
        (
          [
            slot.item.name,
            ?slot.time?.toString(),
            ?l10n.doseWithConcentration(_doseOf(slot, slot.intake)),
          ].join(', '),
          switch (marks[(slot.item.id, slot.time)]) {
            null => l10n.commonNoData,
            final mark => [
              l10n.intakeText(mark.intake, _doseOf(slot, mark.intake)) +
                  l10n.markNote(mark),
              // При разлика се вижда и записът на другия родител, също и когато
              // само той е казал защо или кой е дал дозата.
              for (final other in slot.marks)
                if (other.id != mark.intake.id)
                  if (mark.differs ||
                      mark.detailsDiffer ||
                      addsIntakeDetails(mark.intake, other))
                    l10n.reportsOtherMark(
                      l10n.intakeText(
                        other,
                        _doseOf(slot, other),
                        withDose: mark.detailsDiffer,
                      ),
                    ),
            ].join('\n'),
          },
        ),
    ];
  }
}
