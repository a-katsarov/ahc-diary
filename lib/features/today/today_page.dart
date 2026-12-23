// AHC Diary
// Copyright (C) 2026 The AHC Diary authors
// SPDX-License-Identifier: GPL-3.0-or-later
// This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/formats.dart';
import '../../app/l10n.dart';
import '../../app/theme/app_colors.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/models.dart';
import '../../domain/rules/rules.dart';
import '../../domain/time.dart';
import '../../widgets/widgets.dart';
import '../daily/daily_routes.dart';
import '../details/unfilled_days_card.dart';
import '../episode/episode_line.dart';
import '../episode/episode_records.dart';
import '../episode/episode_routes.dart';
import '../episode/episode_text.dart';
import '../episode/start_episode.dart';
import '../episode/ticking.dart';
import '../feedback/crash_card.dart';
import '../quick_record/quick_record_pending.dart';
import '../settings/opened_archive.dart';
import '../settings/reminder_cards.dart';
import '../setup/setup_card.dart';
import '../treatment/intakes_card.dart';
import '../video/unlinked_card.dart';
import '../video/unsaved_card.dart';
import 'week_card.dart';

/// „Днес“: пристъп с едно докосване и всичко за деня дотук.
class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    // Седмицата иска 7 × 48 dp: на тесен екран взима от страничния отстъп, а
    // всичко друго си остава на 16.
    final side = ref.watch(activeChildProvider).value == null
        ? 16.0
        : ((MediaQuery.sizeOf(context).width - 7 * 48) / 2).clamp(0.0, 16.0);
    final inset = EdgeInsets.symmetric(horizontal: 16 - side);
    return AppPage(
      sidePadding: side,
      // При едър текст месецът с думи не се събира до двата бутона.
      title: l10n.todayTitle(
        isLargeText(context)
            ? context.formats.shortDate(today)
            : context.formats.dayMonth(today),
      ),
      actions: const [_DarkModeButton(), EmergencyButton()],
      header: const ChildSwitcher(),
      children: [
        // При лекар само с пациенти няма друго място в „Днес“.
        if (ref.watch(activeChildProvider) case AsyncData(value: null))
          const UnlinkedVideosCard(),
        ActiveChildContent(
          builder: (context, child) => AsyncContent(
            // Бутонът чака да се знае дали вече тече пристъп.
            value: ref.watch(openEpisodesProvider(child.id)),
            builder: (open) => Column(
              key: ValueKey(child.id),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: inset,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (open.isEmpty)
                        BigActionButton(
                          label: l10n.todayEpisodeNow,
                          icon: Icons.timer_outlined,
                          onPressed: () =>
                              startEpisodeNow(context, ref, child.id),
                        ),
                      for (final episode in open)
                        _RunningEpisode(episode, key: ValueKey(episode.id)),
                      SecondaryButton(
                        label: l10n.todayAddPast,
                        icon: Icons.history,
                        onPressed: () => context.push(EpisodeRoutes.past),
                      ),
                      const SizedBox(height: 2),
                      const UnsavedVideosCard(),
                      const UnlinkedVideosCard(),
                      const SetupCard(),
                      const QuickRecordPending(),
                      const QuickRecordQuestions(),
                      const ReminderAlert(),
                      const OpenedArchiveCard(),
                      if (open.isEmpty) const CrashCard(),
                      _DailyCard(childId: child.id, today: today),
                      if (open.isEmpty) UnfilledDaysCard(childId: child.id),
                      _DaySoFar(childId: child.id, today: today),
                      IntakesCard(
                        childId: child.id,
                        day: today,
                        hideWhenEmpty: true,
                      ),
                    ],
                  ),
                ),
                WeekCard(childId: child.id),
              ],
            ),
          ),
        ),
        // И без собствено дете: празен дневник или само внесени пациенти.
        if (ref.watch(activeChildProvider) case AsyncData(value: null)) ...[
          const QuickRecordQuestions(),
          const CrashCard(),
        ],
      ],
    );
  }
}

/// След толкова време се пита дали пристъпът не е забравен отворен. Не е
/// преценка за него: той може да трае и дни. Сам никога не се затваря.
const _askAfter = Duration(hours: 12);

/// Кога родителят е потвърдил, че още трае. Пита се пак след [_askAfter] или
/// при ново отваряне на приложението.
final _stillGoingProvider =
    NotifierProvider<_StillGoing, Map<String, DateTime>>(_StillGoing.new);

class _StillGoing extends Notifier<Map<String, DateTime>> {
  @override
  Map<String, DateTime> build() => const {};

  void confirm(String episodeId, DateTime at) =>
      state = {...state, episodeId: at};
}

/// Текущ пристъп. Всеки отворен има своя карта, за да не се загуби.
class _RunningEpisode extends ConsumerWidget {
  const _RunningEpisode(this.episode, {super.key});

  final Episode episode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final record = ref.watch(episodeRecordProvider(episode.id)).value;
    final type = record?.isTypeChosen ?? episode.type != EpisodeType.unknown
        ? l10n.episodeKind(episode)
        : l10n.todayTypeNotChosen;
    final now = ref.watch(ruleContextProvider).now;
    final confirmed = ref.watch(_stillGoingProvider)[episode.id];
    final asks = now.difference(confirmed ?? episode.startedAt) >= _askAfter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RunningButton(
          title: l10n.todayEpisodeRunning,
          detail: record?.isAsleep ?? false ? l10n.todayAsleep(type) : type,
          since: episode.startedAt,
          onPressed: () => context.push(EpisodeRoutes.fromToday(episode.id)),
        ),
        if (asks)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(
                  l10n.todayStillGoing,
                  icon: Icons.help_outline,
                  tone: BadgeTone.slate,
                ),
                SecondaryButton(
                  label: l10n.todayStillGoingYes,
                  onPressed: () => ref
                      .read(_stillGoingProvider.notifier)
                      .confirm(episode.id, now),
                ),
                SecondaryButton(
                  label: l10n.todayStillGoingNo,
                  onPressed: () =>
                      context.push(EpisodeRoutes.details(episode.id)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Червената карта от мокъпа. Когато часовникът не се събира вдясно, слиза
/// под надписа, вместо да чупи думите.
class _RunningButton extends StatelessWidget {
  const _RunningButton({
    required this.title,
    required this.detail,
    required this.since,
    required this.onPressed,
  });

  final String title;
  final String detail;
  final DateTime since;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        child: Material(
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.actionGradient,
              ),
            ),
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: text.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            detail,
                            style: text.bodyLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      ElapsedClock(since: since, style: text.headlineLarge),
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

class _DailyCard extends ConsumerWidget {
  const _DailyCard({required this.childId, required this.today});

  final String childId;
  final Day today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final records = ref.watch(diaryRecordsProvider(childId)).value;
    final entry = records == null ? null : entryFor(records.entries, today);
    final status = entry?.episodeStatus;
    final started =
        _hasAnswer(entry) ||
        (records?.states.any((state) => state.day == today) ?? false) ||
        (records?.exposures.any((e) => e.day == today) ?? false);
    final conflict =
        status == EpisodeDayStatus.none &&
        episodesTouching(
          records!.episodes,
          today,
          ref.watch(ruleContextProvider),
        ).isNotEmpty;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      onTap: () => context.push(DailyRoutes.entry()),
      child: AppListRow(
        divider: false,
        leading: conflict
            ? const IconBadge(Icons.priority_high, BadgeTone.crimson)
            : const IconBadge(Icons.edit_note, BadgeTone.green),
        title: l10n.todayDailyTitle,
        subtitle: conflict
            ? l10n.todayDailyConflict
            : status != null
            ? l10n.todayDailyDone
            : started
            ? l10n.todayDailyStarted
            : l10n.todayDailyEmpty,
        trailing: PillLabel(
          status == null ? l10n.todayDailyOpen : l10n.todayDailyView,
        ),
      ),
    );
  }

  /// Записът остава и когато всички отговори са върнати на празно.
  bool _hasAnswer(DayEntry? entry) =>
      entry != null &&
      [
        entry.episodeStatus,
        entry.overall,
        entry.walking,
        entry.speech,
        entry.eating,
        entry.mood,
        entry.sleepHours,
        entry.awakenings,
        entry.note,
        entry.fatigue,
        entry.pain,
        entry.falls,
        entry.choking,
        entry.bowelMovement,
        entry.vomiting,
      ].any((answer) => answer != null);
}

class _DaySoFar extends ConsumerWidget {
  const _DaySoFar({required this.childId, required this.today});

  final String childId;
  final Day today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rules = ref.watch(ruleContextProvider);
    return AppCard(
      child: AsyncContent(
        value: ref.watch(episodesProvider(childId)),
        builder: (episodes) {
          final touching = episodesTouching(episodes, today, rules);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardTitle(l10n.todayDayTitle, icon: Icons.schedule),
              DayLanes(
                slices: slicesOf(episodes, today, rules),
                dayLength: lengthOfDay(today, rules.zone),
              ),
              const SizedBox(height: 10),
              if (touching.isEmpty) Hint(l10n.todayNoEpisodes),
              for (final (index, episode) in touching.indexed)
                EpisodeLine(episode, day: today, divider: index > 0),
            ],
          );
        },
      ),
    );
  }
}

class _DarkModeButton extends ConsumerWidget {
  const _DarkModeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: context.l10n.todayDarkMode,
      isSelected: dark,
      icon: const Icon(Icons.dark_mode_outlined, color: Colors.white),
      selectedIcon: const Icon(Icons.dark_mode, color: Colors.white),
      onPressed: () => ref
          .read(settingsProvider.notifier)
          .setTheme(dark ? ThemeChoice.light : ThemeChoice.dark),
    );
  }
}
