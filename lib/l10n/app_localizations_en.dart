// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'AHC Diary';

  @override
  String get appTaskName => 'AHC Diary';

  @override
  String get appFileName => 'Diary';

  @override
  String get navToday => 'Today';

  @override
  String get navReports => 'Reports';

  @override
  String get navTreatment => 'Treatment';

  @override
  String get navMore => 'More';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDone => 'Done';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get commonNotSure => 'Not sure';

  @override
  String get commonOn => 'On';

  @override
  String get commonOff => 'Off';

  @override
  String get commonOther => 'Other';

  @override
  String get commonNoData => 'no data';

  @override
  String get commonDate => 'Date';

  @override
  String get commonTime => 'Time';

  @override
  String commonDecrease(String label) {
    return 'Decrease: $label';
  }

  @override
  String commonIncrease(String label) {
    return 'Increase: $label';
  }

  @override
  String get commonSelected => 'selected';

  @override
  String get commonLoadError =>
      'This could not be loaded. Your records are not deleted.';

  @override
  String get commonSaveError => 'This could not be saved. Please try again.';

  @override
  String get commonComingSoon => 'This part is not ready yet.';

  @override
  String formatMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String formatHours(int hours) {
    return '$hours h';
  }

  @override
  String formatHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String formatAtLeast(String duration) {
    return 'at least $duration';
  }

  @override
  String formatCountOf(int count, int total) {
    return '$count of $total';
  }

  @override
  String formatAge(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
      zero: 'under 1 year',
    );
    return '$_temp0';
  }

  @override
  String todayTitle(String date) {
    return 'Today, $date';
  }

  @override
  String get todayDarkMode => 'Dark mode';

  @override
  String get todayEmergencyCard => 'Emergency card';

  @override
  String get todayEpisodeNow => 'Episode now';

  @override
  String get todayAddPast => 'Add a past episode';

  @override
  String get todayDailyTitle => 'Daily entry';

  @override
  String get todayDailyHint => 'Takes under a minute.';

  @override
  String get todayEpisodeRunning => 'Episode in progress';

  @override
  String get todayTypeNotChosen => 'type not chosen';

  @override
  String todayAsleep(String type) {
    return '$type, asleep';
  }

  @override
  String get todayStillGoing => 'Is it still going?';

  @override
  String get todayStillGoingYes => 'Yes, still going';

  @override
  String get todayStillGoingNo => 'No, it has ended';

  @override
  String get todayDayTitle => 'The day so far';

  @override
  String get todayNoEpisodes =>
      'No episodes recorded. That does not mean there were none: confirm in the daily entry.';

  @override
  String get todayDailyEmpty => 'Not filled in yet. Takes under a minute.';

  @override
  String get todayDailyStarted =>
      'Started. You have not said whether there were episodes.';

  @override
  String get todayDailyDone => 'Complete. You can change it.';

  @override
  String get todayDailyConflict =>
      'It says there were no episodes, but one is recorded. Please check.';

  @override
  String get todayDailyView => 'Open';

  @override
  String get todayWeekTitle => 'Last 7 days';

  @override
  String get todayWeekEpisodes => 'Hours in episodes';

  @override
  String get todayWeekLegend =>
      '≥ at least, ~ about, >0 end not known, ? not confirmed';

  @override
  String get todayWeekWeakness =>
      'Weakness through the day, outside episodes: from 0 (none) to 3 (severe). Hatched: no data.';

  @override
  String get todayWeekUnclear => 'no episode recorded, not confirmed';

  @override
  String get todayWeekUnknown => 'episode of unknown duration';

  @override
  String get todayDailyOpen => 'Fill in';

  @override
  String get todayNoChildTitle => 'Add a profile to start';

  @override
  String get todayNoChildBody =>
      'A name and a date of birth are enough. Everything stays on this phone.';

  @override
  String episodeLiveTitle(String name) {
    return '$name: episode';
  }

  @override
  String get episodeDetailsTitle => 'Episode';

  @override
  String get episodeStartSaved => 'Episode recorded.';

  @override
  String get episodeStartSavedHint =>
      'The time is saved. Everything else can wait.';

  @override
  String episodeStartedAt(String time) {
    return 'Started $time';
  }

  @override
  String episodeStartedAbout(String time) {
    return 'Started about $time';
  }

  @override
  String episodeFoundAt(String time) {
    return 'Start unknown, found at $time';
  }

  @override
  String episodeAbout(String time) {
    return 'about $time';
  }

  @override
  String episodeEarlier(int minutes) {
    return '$minutes min earlier';
  }

  @override
  String get episodeOtherStart => 'Another time';

  @override
  String get episodeFound => 'Found like this';

  @override
  String get episodeWhatSee => 'What do you see?';

  @override
  String get episodeWhatSeeHint =>
      'A limb that is weak all day goes in the daily entry.';

  @override
  String get episodeWhatSaw => 'What did you see?';

  @override
  String get episodeWhere => 'Where?';

  @override
  String get episodeWhatHappened => 'What happened?';

  @override
  String get episodeSwitchSides => 'Switched sides';

  @override
  String get episodeSideMissing => 'First mark which side is affected.';

  @override
  String get episodeFellAsleep => 'Fell asleep';

  @override
  String get episodeWokeUp => 'Woke up';

  @override
  String get episodeGave => 'Gave something for it';

  @override
  String get episodeVideo => 'Record video';

  @override
  String episodeLogPassed(String sign) {
    return '$sign: passed';
  }

  @override
  String get episodeSignQuestion => 'Has it passed, or was it a mistake?';

  @override
  String get episodeSignPassed => 'It passed';

  @override
  String get episodeSignMistake => 'It was a mistake';

  @override
  String get episodeBothSides => 'Both sides are already affected.';

  @override
  String get episodeSecondTitle => 'An episode is already in progress';

  @override
  String episodeSecondBody(String start) {
    return 'It started at $start. Save a second one that is still going?';
  }

  @override
  String get episodeSecondSave => 'Save a second one';

  @override
  String get episodeReopened => 'The episode is running again.';

  @override
  String get episodeReopenTitle => 'Is it still going?';

  @override
  String episodeReopenBody(String end) {
    return 'The end at $end will be removed, and all the time since then will count as part of the episode.';
  }

  @override
  String get episodeLongTitle => 'Longer than 24 hours?';

  @override
  String episodeLongBody(String start, String end) {
    return 'From $start to $end. Is that right?';
  }

  @override
  String get episodeLongFix => 'Correct it';

  @override
  String episodeAfterEnd(String what) {
    return 'Recorded after the end: $what. Check the end time.';
  }

  @override
  String get episodeAidNotGiven => 'I did not give it';

  @override
  String get episodeLogVideo => 'Video';

  @override
  String episodeLogResponds(String answer) {
    return 'Responds: $answer';
  }

  @override
  String get episodeBreathing => 'Trouble breathing or swallowing';

  @override
  String get episodeBreathingOnly => 'Trouble breathing';

  @override
  String get episodeBreathingHint => 'The emergency card is at the top right.';

  @override
  String get episodePain => 'In pain';

  @override
  String get episodeAfterSleep => 'How is it after sleep?';

  @override
  String get episodeAfterSleepGone => 'Gone';

  @override
  String get episodeAfterSleepMilder => 'Milder';

  @override
  String get episodeAfterSleepSame => 'The same';

  @override
  String get episodeAfterSleepGoneHint =>
      'If it has passed, tap “Episode ended”. If it returns within minutes, continue this record.';

  @override
  String get episodeSeizureAsk =>
      'Ask the doctor for a written plan and add it to the emergency card.';

  @override
  String get episodeSeizureTitle =>
      'No doctor\'s plan for seizures has been added.';

  @override
  String episodeSeizureBody(String number) {
    return 'If you are worried, call $number without waiting.';
  }

  @override
  String get episodeDoctorPlan => 'Doctor\'s plan:';

  @override
  String get episodeCourse => 'Course of the episode';

  @override
  String get episodeLogStart => 'Start';

  @override
  String get episodeLogEnd => 'End';

  @override
  String episodeLogType(String type) {
    return 'Type: $type';
  }

  @override
  String episodeLogChanged(String type) {
    return 'Changed to: $type';
  }

  @override
  String episodeLogParts(String parts) {
    return 'Affected: $parts';
  }

  @override
  String episodeLogSwitched(String parts) {
    return 'Switched sides: $parts';
  }

  @override
  String episodeLogAfterSleep(String state) {
    return 'After sleep: $state';
  }

  @override
  String episodeLogNoOxygen(String reason) {
    return 'Oxygen not given. $reason';
  }

  @override
  String episodeLogGiven(String what) {
    return 'Given: $what';
  }

  @override
  String episodeLogTried(String what) {
    return 'Tried: $what';
  }

  @override
  String episodeLogOxygenOn(String what) {
    return 'Started: $what';
  }

  @override
  String episodeLogOxygenOff(String duration) {
    return 'Oxygen stopped, after $duration';
  }

  @override
  String episodeLogRemove(String text) {
    return 'Remove: $text';
  }

  @override
  String episodeLogRemoved(String text) {
    return 'Removed: $text';
  }

  @override
  String get episodeEnded => 'Episode ended';

  @override
  String get episodeStillGoing => 'Still going, back to Today';

  @override
  String get episodeEndedEarlier => 'It ended earlier, or I don\'t know when';

  @override
  String get episodeNoneOpen => 'No episode in progress';

  @override
  String get episodeOtherOpen => 'Another episode is in progress';

  @override
  String get episodeMissing => 'This episode is not here';

  @override
  String get episodeMissingBody => 'It may have been deleted.';

  @override
  String get episodeToToday => 'Back to Today';

  @override
  String get episodeMove => 'Move to another profile';

  @override
  String get episodeMoveBody =>
      'Everything about the episode is moved: its course, affected parts, help given, observations and video. The daily entry and the factors for the day are not moved. The treatment plan stays in this profile too.';

  @override
  String episodeMoved(String name) {
    return 'Moved to $name.';
  }

  @override
  String get episodeMoveUnsavedVideo =>
      'Save the video first, then move the episode.';

  @override
  String episodeMoveUnconfirmed(String what) {
    return 'First confirm how much you gave: $what. The plan stays in this profile.';
  }

  @override
  String get episodeNotSavedStay =>
      'This could not be saved. Please try again, or leave with “Back”.';

  @override
  String episodeBeforeBoth(String answer, String factors) {
    return 'It says “$answer”, and for this day there is also: $factors. Both stay: the factor may have come after the episode.';
  }

  @override
  String get episodeSeriesHint =>
      'One record for the whole series. It counts as one episode.';

  @override
  String get episodeSeriesCount => 'About how many';

  @override
  String episodeSeriesAbout(int count) {
    return 'series, about $count';
  }

  @override
  String get episodeContinuesHint =>
      'If it is the same episode, both records count as one. The time between them is not counted.';

  @override
  String episodeContinuesSame(String type, String range) {
    return 'One episode with: $type, $range';
  }

  @override
  String get episodeContinuesNone =>
      'No episode ended in the 24 hours before this one.';

  @override
  String get episodeOwnTypeLabel => 'What do you call it?';

  @override
  String get episodeOwnTypeHint =>
      'Optional. Your own name is shown instead of “Other”.';

  @override
  String get episodeDoctorConfirmedHint =>
      'If there is no answer yet, leave it empty.';

  @override
  String get episodePastSaved => 'Saved.';

  @override
  String get episodeDelete => 'Delete record';

  @override
  String get episodeDeleted => 'The record was deleted.';

  @override
  String episodeAidTitle(String time) {
    return 'What did you give at $time?';
  }

  @override
  String get episodeAidTitlePast => 'What did you give?';

  @override
  String get episodeAidNone => 'Nothing has been entered for episodes yet.';

  @override
  String get episodeAidOther => 'Something else';

  @override
  String get episodeAidSetUp => 'Set up medicines and doses';

  @override
  String get episodeAidStartOxygen => 'Start oxygen';

  @override
  String get episodeAidNoOxygen => 'Didn\'t give oxygen? Why:';

  @override
  String get episodeAidNotAtHand => 'Not at hand';

  @override
  String get episodeAidMaskRefused => 'Won\'t tolerate the mask';

  @override
  String get episodeAidEndedFirst => 'Episode ended first';

  @override
  String episodeAidAgo(String time, String duration) {
    return 'At $time, $duration ago';
  }

  @override
  String episodeAidAfterStart(String time, String duration) {
    return 'At $time, $duration after the start';
  }

  @override
  String episodeAidRunning(String time, String duration) {
    return 'Started at $time, running for $duration';
  }

  @override
  String episodeAidStopped(String time, String duration) {
    return 'Started at $time, stopped after $duration';
  }

  @override
  String episodeAidNotStopped(String time) {
    return 'Started at $time, stop time not recorded';
  }

  @override
  String get episodeAidStop => 'Oxygen stopped';

  @override
  String get episodeAidTolerated => 'Did they tolerate the mask?';

  @override
  String get episodeAidPartly => 'Partly';

  @override
  String episodeAidPlan(String text) {
    return 'Per the plan: $text';
  }

  @override
  String get episodeAidConfirm => 'Did you give exactly this much?';

  @override
  String episodeAidConfirmYes(String amount) {
    return 'Yes, $amount';
  }

  @override
  String get episodeAidDifferent => 'I gave a different amount';

  @override
  String get episodeAidUnconfirmed => 'amount not confirmed';

  @override
  String get episodeAidActual => 'What and how much you actually gave';

  @override
  String get episodeAidName => 'What you gave';

  @override
  String get episodeAidAmount => 'How much you actually gave';

  @override
  String get episodeAidMissing => 'Enter what you gave.';

  @override
  String get episodeAidKept =>
      'What you actually gave is recorded. The plan does not change.';

  @override
  String get episodeAidGone => 'Removed from the plan';

  @override
  String get episodeAidEdit => 'Change';

  @override
  String get episodeAidDelete => 'Delete';

  @override
  String episodeAidFlow(String flow) {
    return '$flow L/min';
  }

  @override
  String get episodeAidGivenOn => 'Date given';

  @override
  String get episodeAidGivenAt => 'Time given';

  @override
  String get episodeAidStoppedOn => 'Date stopped';

  @override
  String get episodeAidStoppedAt => 'Time stopped';

  @override
  String get episodeQuestionsTitle => 'A few more questions';

  @override
  String get episodeQuestionsHint =>
      'Already saved. Everything below can be skipped.';

  @override
  String get episodeShowAll => 'Correct the time, type or place';

  @override
  String episodeRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String episodeOpenSince(String start) {
    return '$start, still going';
  }

  @override
  String episodeEndUnknown(String start) {
    return '$start, end not known';
  }

  @override
  String get episodeDurationUnknown => 'end not known';

  @override
  String get episodeTypeTitle => 'Type';

  @override
  String episodeTypesSeen(String types) {
    return 'During the episode: $types. If it was both plegia and dystonia, choose “Mixed”.';
  }

  @override
  String get episodeSeverityNow => 'How severe is it now?';

  @override
  String get episodeLogSeverityUnclear => 'Severity: can\'t tell';

  @override
  String get episodeSeverity => 'How severe was it?';

  @override
  String get episodeBefore => 'Was there anything before it?';

  @override
  String get episodeBeforeHint =>
      'Recorded for the whole day. You are only noting what was there, not what caused it.';

  @override
  String get episodeAidEffect => 'After the help, the episode';

  @override
  String get episodeAidEffectStopped => 'stopped';

  @override
  String get episodeAidEffectEased => 'eased';

  @override
  String get episodeAidEffectUnchanged => 'did not change';

  @override
  String get episodeAidEffectCannotTell => 'can\'t tell';

  @override
  String get episodeHowEnded => 'How did it end?';

  @override
  String get episodeEndingAwake => 'While awake';

  @override
  String get episodeEndingSleep => 'With sleep';

  @override
  String get episodeEndingNotSeen => 'Didn\'t see';

  @override
  String get episodeSeizureOpinion => 'Do you think it was a seizure?';

  @override
  String get episodeNote => 'Note';

  @override
  String get episodeNoteHint => 'Optional; keyboard dictation works too';

  @override
  String get episodeWhenStarted => 'When did it start?';

  @override
  String get episodeWhenEnded => 'When did it end?';

  @override
  String get episodeEndDate => 'End date';

  @override
  String get episodeEndTime => 'End time';

  @override
  String get episodeTimeExact => 'Exact time';

  @override
  String get episodeTimeApproximate => 'Approximate time';

  @override
  String get episodeSaveEnd => 'Save the end';

  @override
  String get episodeEndNotKnown => 'I don\'t know when it ended';

  @override
  String get episodeEndNotKnownHint =>
      'It will be closed without a made-up end time.';

  @override
  String get episodeReopen => 'It is still going';

  @override
  String get episodeErrorStartFuture =>
      'The start is in the future. Check the time.';

  @override
  String get episodeErrorEndFuture =>
      'The end is in the future. Check the time.';

  @override
  String get episodeErrorEndBefore =>
      'The end is before the start. Check the time.';

  @override
  String get episodeErrorTimeMissing => 'Choose a time.';

  @override
  String get episodeErrorFuture => 'This time is in the future.';

  @override
  String get episodeErrorStopBefore => 'Stopped before it was given.';

  @override
  String get episodeNotSavedYet =>
      'Not saved. The earlier time is kept until you correct this.';

  @override
  String get episodePastHour => 'An hour ago';

  @override
  String get episodePastMorning => 'This morning';

  @override
  String get episodePastNight => 'Last night';

  @override
  String get episodePastYesterday => 'Yesterday';

  @override
  String get episodeHowLong => 'How long did it last?';

  @override
  String get episodeBandUnder5 => 'under 5 min';

  @override
  String get episodeBand5 => '5–30 min';

  @override
  String get episodeBand30 => '30–60 min';

  @override
  String get episodeBand60 => '1–6 h';

  @override
  String get episodeBand360 => '6–12 h';

  @override
  String get episodeBand720 => '12–24 h';

  @override
  String get episodeBandOngoing => 'Still going';

  @override
  String get episodeBandExact => 'I know when it ended';

  @override
  String get episodeLengthMissing => 'Choose how long it lasted.';

  @override
  String get episodeLengthTooLong =>
      'Less time than that has passed since the start.';

  @override
  String get episodePastKept =>
      'Both when it happened and when you entered it are kept.';

  @override
  String get episodePastTitle => 'Past episode';

  @override
  String get dailyPreviousDay => 'Previous day';

  @override
  String get dailyNextDay => 'Next day';

  @override
  String dailyToday(String date) {
    return 'Today, $date';
  }

  @override
  String get dailySavedHint =>
      'Every tap is saved at once. Tap an answer again to clear it.';

  @override
  String get dailyEpisodesToday => 'Episodes today';

  @override
  String get dailyEpisodesDay => 'Episodes on this day';

  @override
  String dailyRecorded(int count) {
    return 'Recorded so far: $count';
  }

  @override
  String get dailyStatusNone => 'None';

  @override
  String get dailyStatusAll => 'All are recorded';

  @override
  String get dailyStatusMissed => 'I may have missed some';

  @override
  String get dailyConflict => 'The two do not match.';

  @override
  String get dailyConflictBody =>
      'You marked “None”, but an episode is recorded for this day. Nothing was changed: correct the answer or the episode.';

  @override
  String get dailyOverall => 'How was the day compared with usual?';

  @override
  String get dailyStates => 'State between episodes';

  @override
  String get dailyStatesHint =>
      'For a weak or stiff limb during the day with no clear start or end. Not counted as an episode.';

  @override
  String get dailyWeakness => 'Weakness, floppy limb';

  @override
  String get dailyWeaknessHint => 'Hemiplegic state';

  @override
  String get dailyStiffness => 'Stiffness, twisting';

  @override
  String get dailyStiffnessHint => 'Dystonic state';

  @override
  String get dailyWhere => 'Where?';

  @override
  String get dailyWhen => 'When?';

  @override
  String get dailyCleared => 'The answer was cleared.';

  @override
  String get dailyManaged => 'How did they manage?';

  @override
  String get dailyWalking => 'Walking';

  @override
  String get dailySpeech => 'Speech';

  @override
  String get dailyEating => 'Eating and swallowing';

  @override
  String get dailyMood => 'Mood';

  @override
  String get dailySleep => 'Night sleep';

  @override
  String get dailySleepHours => 'Hours of sleep';

  @override
  String get dailyAwakenings => 'Wake-ups';

  @override
  String dailyClear(String label) {
    return 'Clear: $label';
  }

  @override
  String get dailyFactorsToday => 'What happened today?';

  @override
  String get dailyFactorsDay => 'What happened that day?';

  @override
  String get dailyFactorsHint =>
      'Tick these even when there was no episode. Otherwise the comparison is misleading.';

  @override
  String get dailyNote => 'Note';

  @override
  String get dailyNoteHint => 'Optional; keyboard dictation works too';

  @override
  String get dailySaved => 'The day is saved.';

  @override
  String get dailySavedUnconfirmed =>
      'Saved. You have not said whether there were episodes, so the day stays unconfirmed.';

  @override
  String dailyTitle(String name) {
    return 'Daily entry: $name';
  }

  @override
  String treatmentTitle(String name) {
    return 'Treatment: $name';
  }

  @override
  String get treatmentAdd => 'Add treatment';

  @override
  String get treatmentAddTitle => 'Add treatment';

  @override
  String get treatmentEditTitle => 'Edit treatment';

  @override
  String get treatmentRowHint => 'Tap a row to change the dose, time or route.';

  @override
  String get treatmentDuring => 'During an episode';

  @override
  String get treatmentOngoing => 'Ongoing';

  @override
  String get treatmentDuringEmpty => 'Nothing entered for episodes yet.';

  @override
  String get treatmentOngoingEmpty => 'Nothing entered yet.';

  @override
  String get treatmentAllDay => 'during the day';

  @override
  String get treatmentNoRecords => 'no doses recorded yet';

  @override
  String get treatmentLastDays =>
      'Counts are of single doses due in the last 30 days, up to yesterday.';

  @override
  String get treatmentReminderOn => 'with a reminder';

  @override
  String treatmentPending(String date, String value) {
    return 'from $date: $value';
  }

  @override
  String treatmentPendingForm(String date) {
    return 'This is what applies from $date. The current one is in the list.';
  }

  @override
  String get treatmentPendingDrop => 'Remove the planned change';

  @override
  String get treatmentPendingDropBody =>
      'The planned change disappears from the history. What applies today stays.';

  @override
  String treatmentStartsOn(String date) {
    return 'starts on $date';
  }

  @override
  String treatmentStopsOn(String date) {
    return 'stops on $date';
  }

  @override
  String get treatmentStoppedTitle => 'Stopped';

  @override
  String treatmentStoppedOn(String date) {
    return 'stopped from $date';
  }

  @override
  String get treatmentHistory => 'Change history';

  @override
  String get treatmentHistoryEmpty => 'No changes recorded yet.';

  @override
  String treatmentDuplicate(String name) {
    return '$name is in the plan twice and both rows apply. Stop one of them.';
  }

  @override
  String treatmentDuplicateStop(String what) {
    return 'Stop: $what';
  }

  @override
  String treatmentSince(String date) {
    return 'from $date';
  }

  @override
  String treatmentHistoryAll(int count) {
    return 'Show all: $count';
  }

  @override
  String treatmentHistoryChange(String before, String after) {
    return 'was $before, now $after';
  }

  @override
  String treatmentHistoryWas(String before) {
    return 'was $before';
  }

  @override
  String treatmentHistoryReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get treatmentNothing => 'none';

  @override
  String get treatmentExact =>
      'Enter exactly what was prescribed or is printed on the pack. The app does not calculate or check doses.';

  @override
  String get treatmentWhen => 'When is it given?';

  @override
  String get treatmentWhat => 'What is it?';

  @override
  String get treatmentName => 'Name';

  @override
  String get treatmentMeasureName => 'What you do';

  @override
  String get treatmentOxygenName => 'Name, optional';

  @override
  String get treatmentDose => 'Amount per dose';

  @override
  String get treatmentAmount => 'Amount each time';

  @override
  String get treatmentUnit => 'Unit';

  @override
  String get treatmentUnitOther => 'another unit';

  @override
  String get treatmentUnitText => 'The unit in your own words';

  @override
  String get treatmentStrength => 'Strength';

  @override
  String get treatmentStrengthUnknown =>
      'strength at that time was not recorded';

  @override
  String get treatmentStrengthHint => 'As printed on the pack.';

  @override
  String get treatmentCbdStrength => 'CBD and THC per 1 ml';

  @override
  String get treatmentCbdStrengthHint => 'From the label.';

  @override
  String get treatmentCbdType => 'Type of oil';

  @override
  String get treatmentCbdPharmaceutical => 'pharmaceutical CBD';

  @override
  String get treatmentCbdIsolate => 'isolate';

  @override
  String get treatmentCbdBroad => 'no THC (broad-spectrum)';

  @override
  String get treatmentCbdFull => 'with THC (full-spectrum)';

  @override
  String get treatmentUnknown => 'not sure';

  @override
  String get treatmentFood => 'Food';

  @override
  String get treatmentFoodWith => 'always with food';

  @override
  String get treatmentFoodWithout => 'always without food';

  @override
  String get treatmentFoodVaries => 'varies';

  @override
  String get treatmentBrand => 'Brand and batch';

  @override
  String get treatmentRoute => 'Route';

  @override
  String get treatmentFlow => 'Flow, L/min';

  @override
  String get treatmentMinutes => 'Minutes';

  @override
  String treatmentFlowValue(String flow) {
    return '$flow L/min';
  }

  @override
  String get treatmentWrittenUnits =>
      'mg=mg|mg.|milligram|milligrams; ml=ml|ml.|milliliter|milliliters|millilitre|millilitres; mcg=µg|μg|ug|mcg|mcg.|microgram|micrograms; g=g|g.|gram|grams; iu=iu|iu.; drops=drop|drops; tablets=tablet|tablets|tab|tab.|tabs|tabs.; capsules=capsule|capsules|cap|cap.|caps|caps.';

  @override
  String treatmentMinutesValue(String minutes) {
    return '$minutes min';
  }

  @override
  String get treatmentDevice => 'Mask or cannula';

  @override
  String get treatmentDeviceReservoir => 'reservoir mask';

  @override
  String get treatmentDeviceSimple => 'simple mask';

  @override
  String get treatmentDeviceCannula => 'nasal cannula';

  @override
  String get treatmentSource => 'Oxygen source';

  @override
  String get treatmentSourceLarge => 'large cylinder';

  @override
  String get treatmentSourceSmall => 'small cylinder';

  @override
  String get treatmentSourceConcentrator => 'concentrator';

  @override
  String get treatmentOther => 'other';

  @override
  String get treatmentNotSet => 'not entered';

  @override
  String get treatmentOxygenNotice => 'Oxygen is used only on prescription.';

  @override
  String get treatmentWhenToGive => 'When to give it';

  @override
  String get treatmentRepeat => 'Repeat dose';

  @override
  String get treatmentPerPlan => 'Per the doctor\'s plan.';

  @override
  String get treatmentTimes => 'Dose times';

  @override
  String get treatmentTimesHint =>
      'Without a time it is marked once, during the day.';

  @override
  String get treatmentTimesPerDay => 'How many times a day?';

  @override
  String get treatmentTimesMore => 'More';

  @override
  String treatmentTimesOneMore(int count) {
    return '$count and one more';
  }

  @override
  String get treatmentTimesNone => 'No set time';

  @override
  String get treatmentTimesMissing => 'Choose how many times a day.';

  @override
  String get treatmentTime => 'Time';

  @override
  String treatmentTimeOf(int number) {
    return 'Dose $number, time';
  }

  @override
  String get treatmentTimeMissing => 'Enter a time for each dose.';

  @override
  String get treatmentTimeRepeated => 'Two doses have the same time.';

  @override
  String get treatmentSameAmount => 'Is the amount the same each time?';

  @override
  String get treatmentDifferentAmount => 'No, it differs';

  @override
  String get treatmentSameAmountMissing =>
      'Choose whether the amount is the same each time.';

  @override
  String treatmentAmountOf(int number) {
    return 'Amount $number';
  }

  @override
  String get treatmentAmountEachMissing => 'Enter the amount for each dose.';

  @override
  String get treatmentDays => 'On which days?';

  @override
  String get treatmentDaysEvery => 'Every day';

  @override
  String get treatmentDaysChosen => 'On chosen days';

  @override
  String get treatmentDaysQuestion => 'Choose every day or chosen days.';

  @override
  String get treatmentDaysMissing => 'Choose at least one day.';

  @override
  String get treatmentWeekdays => 'Mon Tue Wed Thu Fri Sat Sun';

  @override
  String get treatmentTimeAdd => 'Add a time';

  @override
  String treatmentTimeRemove(String time) {
    return 'Remove $time';
  }

  @override
  String get treatmentRemind => 'Remind at these times?';

  @override
  String get treatmentPrescribedBy => 'Prescribed by and when';

  @override
  String get treatmentKeepGoing => 'The doctor said not to stop it suddenly';

  @override
  String get treatmentDiscussed => 'Discussed with a doctor, and when';

  @override
  String get treatmentTellDoctor =>
      'Tell the doctor about every oil and supplement: some affect medicines.';

  @override
  String get treatmentStartedOn => 'Started on';

  @override
  String get treatmentStartedHint => 'If you don\'t remember, leave it empty.';

  @override
  String get treatmentChooseWhen => 'Choose when it is given.';

  @override
  String get treatmentChooseWhat => 'Choose what it is.';

  @override
  String get treatmentNameMissing => 'Enter the name.';

  @override
  String get treatmentAmountMissing => 'Enter the amount.';

  @override
  String get treatmentUnitMissing => 'Choose the unit.';

  @override
  String get treatmentFlowMissing => 'Enter the flow.';

  @override
  String get treatmentMinutesMissing => 'Enter the minutes.';

  @override
  String get treatmentNumberInvalid =>
      'Enter a number. A decimal comma or point is fine.';

  @override
  String treatmentAmbiguous(String number) {
    return '“$number” can be read in two ways. Which one is it?';
  }

  @override
  String get treatmentChangeQuestion => 'What happened?';

  @override
  String get treatmentChangeReal => 'The treatment changed';

  @override
  String get treatmentChangeRealHint => 'kept in the history';

  @override
  String get treatmentChangeFix => 'I am fixing a typing mistake';

  @override
  String get treatmentChangeFixHint => 'it was never given like that';

  @override
  String get treatmentChangeMissing =>
      'Choose whether the treatment changed or you are fixing a mistake.';

  @override
  String treatmentFixSince(String date) {
    return 'The correction applies from $date, the last change of the treatment. Earlier days stay as they are.';
  }

  @override
  String get treatmentFixAll => 'The correction applies from the start.';

  @override
  String treatmentFixMarksTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doses are marked with the old amount',
      one: '1 dose is marked with the old amount',
    );
    return '$_temp0';
  }

  @override
  String get treatmentFixMarksBody => 'Correct what is recorded for them too?';

  @override
  String get treatmentFixMarksYes => 'Correct those too';

  @override
  String get treatmentFixMarksNo => 'Leave them as recorded';

  @override
  String treatmentPastTitle(int count, String from, String to, String old) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $from to $to there are $count doses marked with $old',
      one: 'From $from to $to there is 1 dose marked with $old',
    );
    return '$_temp0';
  }

  @override
  String treatmentPastBody(String now) {
    return 'Were they given with $now?';
  }

  @override
  String get treatmentPastAll => 'Yes, all with the new one';

  @override
  String get treatmentPastNone => 'No, with the old one';

  @override
  String get treatmentPastSome => 'Not all';

  @override
  String treatmentPastAidTitle(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $from to $to it was given $count times during an episode',
      one: 'From $from to $to it was given once during an episode',
    );
    return '$_temp0';
  }

  @override
  String treatmentTodayAidTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It was already given $count times during an episode today',
      one: 'It was already given once during an episode today',
    );
    return '$_temp0';
  }

  @override
  String treatmentPastAidRecorded(String old) {
    return 'Recorded with: $old.';
  }

  @override
  String get treatmentPastAidKept => 'The amount you entered does not change.';

  @override
  String treatmentPastAidChoose(String now) {
    return 'Which were given with $now?';
  }

  @override
  String treatmentFixAidTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Aid during an episode is recorded $count times with the old dose or strength',
      one: 'Aid during an episode is recorded once with the old dose or strength',
    );
    return '$_temp0';
  }

  @override
  String get treatmentChangeFrom => 'Change applies from';

  @override
  String treatmentMarkedTitle(String date) {
    return 'A dose is already marked on $date';
  }

  @override
  String get treatmentMarkedBody =>
      'When does the change apply from? What is already marked keeps the amount it was marked with. If the time is new and you choose the earlier date, the marks move to the new time.';

  @override
  String treatmentMoveTitle(String time) {
    return 'Marks at $time';
  }

  @override
  String get treatmentMoveBody =>
      'Several times have changed. Which new time is the same dose?';

  @override
  String treatmentMoveTo(String time) {
    return 'It is now $time';
  }

  @override
  String treatmentMoveStay(String time) {
    return 'Leave them at $time';
  }

  @override
  String treatmentFromDay(String date) {
    return 'From $date';
  }

  @override
  String get treatmentReason => 'Reason, optional';

  @override
  String get treatmentDateMissing => 'Choose the date.';

  @override
  String get treatmentSaved => 'Saved.';

  @override
  String treatmentSavedDose(String what) {
    return 'Saved: $what.';
  }

  @override
  String treatmentDoseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doses',
      one: '1 dose',
    );
    return '$_temp0';
  }

  @override
  String get treatmentStopTitle => 'Stopping';

  @override
  String get treatmentStopNotice => 'Before stopping,';

  @override
  String get treatmentStopNoticeBody =>
      'talk to the doctor. Stopping some medicines suddenly is risky.';

  @override
  String get treatmentStopFrom => 'First day without it';

  @override
  String get treatmentStop => 'Stopped from this date';

  @override
  String get treatmentStopSaved => 'The stop is recorded.';

  @override
  String get treatmentStopMistake => 'It was not stopped';

  @override
  String get treatmentResumeTitle => 'Starting again';

  @override
  String get treatmentResumeHint =>
      'The break stays in the records. It continues with what is filled in above.';

  @override
  String get treatmentResumeFrom => 'Starts again from';

  @override
  String get treatmentResume => 'Start again from this date';

  @override
  String treatmentContinuesFrom(String date) {
    return 'Started again from $date.';
  }

  @override
  String get treatmentHistoryHint =>
      'The old dose stays in the history and the change appears on the timeline. Episodes already recorded keep the dose given at the time.';

  @override
  String get treatmentDelete => 'Added by mistake, delete';

  @override
  String treatmentDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get treatmentDeleteBody =>
      'It will disappear together with its history. If it was really given, record a stop instead.';

  @override
  String get treatmentDeleteUsed =>
      'There are doses, aid given or signs recorded for this, so it cannot be deleted. Record a stop instead.';

  @override
  String get treatmentDeleted => 'Deleted.';

  @override
  String get treatmentIntakes => 'Medicines and supplements';

  @override
  String get treatmentIntakesToday => 'Medicines and supplements today';

  @override
  String get treatmentHourGiven => 'All given';

  @override
  String treatmentDoseOf(int number, int total) {
    return 'dose $number of $total';
  }

  @override
  String get treatmentIntakesOpen => 'Doses by day';

  @override
  String treatmentIntakesTitle(String name) {
    return 'Doses: $name';
  }

  @override
  String get treatmentIntakesEmpty =>
      'There is nothing in the plan for this day.';

  @override
  String get treatmentIntakesHint =>
      'A dose without a mark stays “no record”, not “missed”.';

  @override
  String get treatmentNoRecord => 'No record';

  @override
  String treatmentLateDoses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Yesterday evening: $count doses without a mark',
      one: 'Yesterday evening: 1 dose without a mark',
    );
    return '$_temp0';
  }

  @override
  String treatmentMarkedByTwo(String marks) {
    return 'marked by two people: $marks';
  }

  @override
  String get treatmentOtherStatus => 'Other';

  @override
  String get treatmentAllGiven => 'Everything was given';

  @override
  String get treatmentAllGivenSoFar => 'Everything so far was given';

  @override
  String get treatmentPreviousDay => 'Previous day';

  @override
  String get treatmentNextDay => 'Next day';

  @override
  String treatmentPlanned(String value) {
    return 'Per the plan: $value';
  }

  @override
  String get treatmentStatusMissing => 'Choose what happened.';

  @override
  String get treatmentActualTime => 'Actual time, optional';

  @override
  String get treatmentActualDay => 'Day of the actual time';

  @override
  String treatmentWhichDay(String time) {
    return 'Which day was $time?';
  }

  @override
  String treatmentSameDayAt(String date) {
    return 'Same day, $date';
  }

  @override
  String treatmentNextDayAt(String date) {
    return 'Next day, $date';
  }

  @override
  String get treatmentActualAmount => 'Amount actually given, optional';

  @override
  String get treatmentActualHint =>
      'If you gave a different amount, what you actually gave is recorded and the plan stays the same.';

  @override
  String treatmentActualAt(String time) {
    return 'at $time';
  }

  @override
  String get treatmentTimeAhead => 'This time has not come yet.';

  @override
  String treatmentAheadTitle(String time) {
    return '$time has not come yet';
  }

  @override
  String get treatmentAheadBody =>
      'Mark it now only if it has already been given or decided.';

  @override
  String get treatmentAheadConfirm => 'Mark it';

  @override
  String treatmentMarkedByOther(String who) {
    return 'Marked by $who. That mark is removed on the phone where it was made; here you can record your own.';
  }

  @override
  String get treatmentOtherParent => 'another phone';

  @override
  String get treatmentThisPhone => 'this phone';

  @override
  String get treatmentOtherPhone => 'another phone';

  @override
  String get treatmentClearMark => 'Remove the mark';

  @override
  String get treatmentCleared => 'The mark is removed. There is no record.';

  @override
  String reportsTitle(String name) {
    return 'Reports: $name';
  }

  @override
  String get reportsTabCalendar => 'Calendar';

  @override
  String get reportsTabTimeline => 'Timeline';

  @override
  String get reportsTabFactors => 'Factors';

  @override
  String get reportsDoctorReport => 'Doctor\'s report';

  @override
  String get reportsModeLabel => 'What to show';

  @override
  String get reportsModeEpisodes => 'Episodes';

  @override
  String get reportsPreviousMonth => 'Previous month';

  @override
  String get reportsNextMonth => 'Next month';

  @override
  String reportsChooseMonth(String month) {
    return 'Choose a month, now $month';
  }

  @override
  String reportsCellHours(String date, String hours) {
    return '$date: $hours in episodes';
  }

  @override
  String reportsCellAtLeast(String date, String hours) {
    return '$date: at least $hours in episodes';
  }

  @override
  String reportsCellNoEpisode(String date) {
    return '$date: no episodes, confirmed';
  }

  @override
  String reportsCellUnconfirmed(String date) {
    return '$date: no recorded episode, not confirmed';
  }

  @override
  String reportsCellNoData(String date) {
    return '$date: no data';
  }

  @override
  String get reportsLegendZero => '0 h';

  @override
  String get reportsLegendUnder1 => 'under 1 h';

  @override
  String get reportsLegend1to3 => '1–3 h';

  @override
  String get reportsLegend3to6 => '3–6 h';

  @override
  String get reportsLegendOver6 => 'over 6 h';

  @override
  String get reportsFilledDays => 'completed days';

  @override
  String get reportsDaysWithEpisode => 'days with an episode';

  @override
  String get reportsDaysWithoutEpisode => 'days without an episode';

  @override
  String reportsEpisodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'episodes',
      one: 'episode',
    );
    return '$_temp0';
  }

  @override
  String get reportsHoursTotal => 'in episodes';

  @override
  String get reportsHoursLongest => 'longest known';

  @override
  String reportsEpisodesWithAid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'episodes with help given',
      one: 'episode with help given',
    );
    return '$_temp0';
  }

  @override
  String reportsUnclearDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'On $count more completed days no episode is recorded, but it is not confirmed that there was none.',
      one: 'On 1 more completed day no episode is recorded, but it is not confirmed that there was none.',
    );
    return '$_temp0';
  }

  @override
  String get reportsStatesTitle => 'State between episodes';

  @override
  String reportsStateDays(int count, int total) {
    return '$count of $total days';
  }

  @override
  String reportsStateWithoutEpisode(int count) {
    return '$count of them had no episode at all';
  }

  @override
  String get reportsChartTitle => 'Episodes and daily state';

  @override
  String get reportsChartHint => 'Touch the chart to see a day.';

  @override
  String reportsChartDescription(String period) {
    return 'Hours of plegia and dystonia and the state between episodes for each day, $period.';
  }

  @override
  String reportsChartNoDataDays(int count, int total) {
    return 'No data for $count of $total days.';
  }

  @override
  String get reportsChartEarlier => 'Earlier period';

  @override
  String get reportsChartLater => 'Later period';

  @override
  String get reportsChartIllness => 'Illness';

  @override
  String get reportsChartTravel => 'Travel';

  @override
  String get reportsLegendSeizure => 'seizure';

  @override
  String get reportsLegendOtherType => 'other type';

  @override
  String get reportsLegendChange => '1, 2: treatment change';

  @override
  String get reportsOpenDay => 'Open this day';

  @override
  String reportsPeriodRange(String from, String to) {
    return '$from to $to';
  }

  @override
  String get reportsChangesTitle => 'Treatment changes';

  @override
  String get reportsChangesNone =>
      'No treatment changes recorded in this period.';

  @override
  String reportsChangeFromTo(String before, String after) {
    return 'from $before to $after';
  }

  @override
  String get reportsChangeUnknownItem => 'treatment';

  @override
  String reportsComparisonTitle(String date) {
    return 'Recorded before and after $date';
  }

  @override
  String get reportsBefore => 'before';

  @override
  String get reportsAfter => 'after';

  @override
  String get reportsRowDays => 'Days in period';

  @override
  String get reportsRowFilled => 'Completed days';

  @override
  String get reportsRowWithEpisode => 'Days with an episode';

  @override
  String get reportsRowEpisodes => 'Episodes';

  @override
  String get reportsRowWithAid => 'Episodes with help given';

  @override
  String get reportsRowMissed => 'Days with a missed dose';

  @override
  String reportsRowState(String state) {
    return '$state, days';
  }

  @override
  String get reportsRowIllness => 'Days with illness';

  @override
  String get reportsRowTravel => 'Travel days';

  @override
  String get reportsComparisonStates =>
      'Weakness, stiffness and missed doses are out of the days for which something was recorded about them.';

  @override
  String reportsComparisonBeforeShort(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Only $days days before the change, less than 4 weeks.',
      one: 'Only 1 day before the change, less than 4 weeks.',
      zero: 'No recorded days before the change.',
    );
    return '$_temp0';
  }

  @override
  String reportsComparisonAfterShort(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Only $days days since the change, less than 4 weeks.',
      one: 'Only 1 day since the change, less than 4 weeks.',
    );
    return '$_temp0';
  }

  @override
  String get reportsComparisonNoneAfter =>
      'No full day has passed since the change yet.';

  @override
  String get reportsComparisonNote =>
      'Episodes also vary on their own. These numbers do not show whether the medicine helps. Discuss them with the doctor.';

  @override
  String get reportsFactorsIntro => 'What happened on the same days.';

  @override
  String get reportsFactorsNoCause => 'This does not show cause.';

  @override
  String get reportsOutcomeEpisode => 'episode';

  @override
  String get reportsOutcomeWeakness => 'weakness';

  @override
  String get reportsOutcomeStiffness => 'stiffness';

  @override
  String reportsFactorWith(String outcome, int hits, int days) {
    return 'Days with this: $outcome on $hits of $days';
  }

  @override
  String reportsFactorWithout(String outcome, int hits, int days) {
    return 'Other days: $outcome on $hits of $days';
  }

  @override
  String reportsFactorsNote(int days) {
    return 'Only completed days are counted. Factors with fewer than $days days are not shown.';
  }

  @override
  String get reportsFactorsEmpty => 'No factor to show for this period';

  @override
  String get reportsPeriodLabel => 'Period';

  @override
  String get reportsPeriod4Weeks => '4 weeks';

  @override
  String get reportsPeriod12Weeks => '12 weeks';

  @override
  String get reportsPeriod6Months => '6 months';

  @override
  String get reportsPeriodYear => '1 year';

  @override
  String get reportsFrom => 'From';

  @override
  String get reportsTo => 'To';

  @override
  String reportsReportHeading(String name, String age) {
    return '$name, $age, AHC';
  }

  @override
  String reportsReportPeriod(String from, String to) {
    return 'Period: $from to $to. Recorded at home.';
  }

  @override
  String get reportsReportTitle => 'AHC Diary: doctor\'s report';

  @override
  String reportsReportFooter(String date) {
    return 'Home diary. Not a medical assessment. Created on $date.';
  }

  @override
  String reportsReportPage(int page, int total) {
    return 'Page $page of $total';
  }

  @override
  String get reportsReportEmpty => 'Nothing is recorded in this period';

  @override
  String get reportsColumnType => 'Type';

  @override
  String get reportsColumnCount => 'Count';

  @override
  String get reportsColumnMedian => 'Median';

  @override
  String get reportsColumnTotal => 'Total';

  @override
  String get reportsColumnTimes => 'times';

  @override
  String get reportsColumnMinutes => 'time to giving, median';

  @override
  String get reportsTypesTitle => 'Episodes by type';

  @override
  String get reportsTypesNote =>
      'An episode is counted on the day it started. The total time covers only this period, and overlapping minutes count once.';

  @override
  String reportsBilateral(int count, int total) {
    return 'Both sides: $count of $total with an arm or leg marked.';
  }

  @override
  String reportsEndUnknown(int count) {
    return 'With an unknown end: $count. They are not part of the median or of “ended within 30 min”.';
  }

  @override
  String reportsWithin30(int count, int total) {
    return 'Ended within 30 min: $count of $total with a known end.';
  }

  @override
  String reportsLongest(String duration) {
    return 'Longest of known duration: $duration.';
  }

  @override
  String reportsWithAid(int count, int total) {
    return 'With help given: $count of $total.';
  }

  @override
  String reportsStartNotSeen(int count, int total) {
    return 'Start or end time approximate: $count of $total.';
  }

  @override
  String get reportsAidTitle => 'Help during episodes';

  @override
  String get reportsAidNone => 'No help recorded.';

  @override
  String get reportsLegendUnclear => 'no episode recorded, not confirmed';

  @override
  String reportsDoses(int given, int missed, int unmarked, int due) {
    return 'given $given, missed $missed, no record $unmarked of $due due';
  }

  @override
  String reportsDosesOther(int count) {
    return 'partly, vomited or not sure: $count';
  }

  @override
  String reportsDosesOffPlan(int count) {
    return 'outside the plan: $count';
  }

  @override
  String reportsDosesDiffer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'for $count doses two people recorded different answers; the newer ones count',
      one: 'for 1 dose two people recorded different answers; the newer one counts',
    );
    return '$_temp0';
  }

  @override
  String reportsOtherMark(String text) {
    return 'the other record: $text';
  }

  @override
  String get reportsMarkedDetails =>
      'recorded by two people, with a different dose, amount or time';

  @override
  String get reportsMarkedByTwo => 'recorded by two people';

  @override
  String get reportsMarkedDiffers =>
      'two people recorded different answers, the newer one is shown';

  @override
  String get reportsAnsweredDiffers => 'two people answered differently';

  @override
  String reportsComparisonOther(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In this period there are also other changes: $list.',
      one: 'In this period there is also another change: $list.',
    );
    return '$_temp0';
  }

  @override
  String get reportsComparisonFactors =>
      'Illness and travel are counted only when recorded. No record does not mean there was none.';

  @override
  String get reportsFactorsMissing =>
      'A completed day with no record for a factor is counted among the other days. No record does not mean the factor was not there.';

  @override
  String reportsFactorsUnclear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'On $count of the completed days it is not confirmed that there was no episode. They are counted as days without a recorded episode.',
      one: 'On 1 of the completed days it is not confirmed that there was no episode. It is counted as a day without a recorded episode.',
    );
    return '$_temp0';
  }

  @override
  String reportsReportFooterPatient(String archive, String date) {
    return 'Home diary. Not a medical assessment. Data as of $archive, printed on $date.';
  }

  @override
  String get reportsTreatmentTitle =>
      'Ongoing treatment and supplements, as recorded in the diary';

  @override
  String get reportsTreatmentNoRecord => 'no doses recorded';

  @override
  String reportsDoseStrength(String value) {
    return 'strength $value';
  }

  @override
  String reportsTreatmentFrom(String date) {
    return 'from $date';
  }

  @override
  String reportsTreatmentAgain(String date) {
    return 'started again on $date';
  }

  @override
  String reportsSeries(int records, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      records,
      locale: localeName,
      other:
          'Series of short episodes: $records records, each counted as one, with about $episodes episodes in all.',
      one:
          'Series of short episodes: 1 record, counted as one, with about $episodes episodes in it.',
    );
    return '$_temp0';
  }

  @override
  String reportsInParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count episodes are recorded in parts marked as one; their duration is the sum of the parts.',
      one: '1 episode is recorded in parts marked as one; its duration is the sum of the parts.',
    );
    return '$_temp0';
  }

  @override
  String reportsOwnTypes(String list) {
    return 'Under “Other”: $list.';
  }

  @override
  String reportsRecurrenceContinued(int count) {
    return 'Later parts of the same episode, not counted here: $count.';
  }

  @override
  String reportsPart(int number, int total) {
    return 'part $number of $total of the same episode';
  }

  @override
  String get reportsMoreTitle => 'More about the episodes';

  @override
  String reportsRecurrence(int count, int total) {
    return 'Started within 2 hours after the previous one ended: $count of $total for which the end of the previous one is known.';
  }

  @override
  String reportsRecurrenceOverlap(int count) {
    return 'Started while another one was still going on: $count.';
  }

  @override
  String reportsRecurrenceUnknown(int count) {
    return 'The end of the previous one is not known: $count.';
  }

  @override
  String reportsDurationsTitle(int count) {
    return 'Episodes by duration: $count';
  }

  @override
  String get reportsColumnDuration => 'Duration';

  @override
  String get reportsBandUpTo1 => 'up to 1 h';

  @override
  String get reportsBandUpTo6 => 'over 1 to 6 h';

  @override
  String get reportsBandUpTo12 => 'over 6 to 12 h';

  @override
  String get reportsBandUpTo24 => 'over 12 to 24 h';

  @override
  String get reportsBandOver24 => 'over 24 h';

  @override
  String get reportsBandOpen => 'still going on';

  @override
  String get reportsSidesTitle => 'Plegia and dystonia by side';

  @override
  String get reportsColumnSide => 'Side';

  @override
  String get reportsSideUnmarked => 'side not recorded';

  @override
  String get reportsSidesNote =>
      'An episode that changed sides is in both rows. The hours cover only this period and include episodes that started before it.';

  @override
  String reportsMeasures(String kind, int count) {
    return '$kind: $count measurements';
  }

  @override
  String reportsMeasuresRange(
    String low,
    String high,
    String first,
    String last,
  ) {
    return 'from $low to $high; first $first, last $last';
  }

  @override
  String reportsMixedTypes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count of the episodes in parts have parts of different types: they are counted under the type of the first part, and the hours of each part are under its own type.',
      one: '1 of the episodes in parts has parts of different types: it is counted under the type of the first part, and the hours of each part are under its own type.',
    );
    return '$_temp0';
  }

  @override
  String get reportsNoDiaryYet => 'There are no daily records yet.';

  @override
  String reportsCountedSince(String date) {
    return 'The diary starts on $date. The days before it are not counted.';
  }

  @override
  String reportsStartedNoEnd(String start) {
    return 'started on $start, no end recorded';
  }

  @override
  String get reportsAnswersDayTitle => 'Answers about the days';

  @override
  String get reportsAnswersEpisodeTitle => 'Answers about the episodes';

  @override
  String reportsAnswersDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'answered for $count days',
      one: 'answered for 1 day',
    );
    return '$_temp0';
  }

  @override
  String reportsAnswersEpisodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'answered for $count episodes',
      one: 'answered for 1 episode',
    );
    return '$_temp0';
  }

  @override
  String reportsAnswerTotal(int count) {
    return '$count in total';
  }

  @override
  String get reportsAnswerBefore => 'Before the episode';

  @override
  String get reportsAnswerEnding => 'How it ended';

  @override
  String get reportsAnswerSeizure => 'Seizure, as judged at home';

  @override
  String get reportsDetailsNoCause => 'This does not show what caused it.';

  @override
  String get reportsDetailsNote =>
      'What was recorded in the diary and when. This does not show what caused it.';

  @override
  String reportsTreatmentCountedFrom(String date) {
    return 'start date not given; counted from the first recorded dose, $date';
  }

  @override
  String get reportsTreatmentNoStart => 'start date not given';

  @override
  String get reportsUnprintable =>
      'Characters that cannot be printed are shown as [?].';

  @override
  String reportsTreatmentUntil(String date) {
    return 'until $date';
  }

  @override
  String get reportsTreatmentNone => 'No ongoing treatment recorded.';

  @override
  String get reportsPrint => 'Print or save as PDF';

  @override
  String get reportsShare => 'Share the PDF';

  @override
  String get reportsPrintHint =>
      'This opens the phone\'s print dialog, where you choose a printer or “Save as PDF”. The file is made on the phone itself, without internet.';

  @override
  String get reportsShareWarning =>
      'The PDF has no password. Whoever receives it sees the name and the records.';

  @override
  String get reportsOutputError =>
      'The report could not be created. Please try again.';

  @override
  String get reportsOtherFormats => 'Other formats';

  @override
  String get reportsDayLanes => 'The 24 hours';

  @override
  String get reportsDifferingTitle => 'Days with different answers';

  @override
  String get reportsDifferingNote =>
      'When answers differ, the first one is counted for the day.';

  @override
  String get reportsDayStatus => 'Answer about episodes';

  @override
  String get reportsDayStatusOpen => 'No answer';

  @override
  String get reportsDayNoneConfirmed => 'No episodes, confirmed.';

  @override
  String get reportsDayNoneRecorded =>
      'No episodes recorded. That does not mean there were none.';

  @override
  String get reportsDayNoData => 'No episode data for this day';

  @override
  String get reportsDayNoDataBody =>
      'It counts neither as a day with an episode nor as a day without one.';

  @override
  String get reportsDayRememberNone => 'I remember: no episodes';

  @override
  String get reportsDayLeave => 'If you don\'t remember, leave it as it is.';

  @override
  String get reportsDayMarked => 'Marked: no episodes on this day.';

  @override
  String get reportsDayTitle => 'The day';

  @override
  String get reportsDayOverall => 'Compared with usual';

  @override
  String get reportsDayWalking => 'Walking';

  @override
  String get reportsDaySpeech => 'Speech';

  @override
  String get reportsDayEating => 'Eating';

  @override
  String get reportsDayMood => 'Mood';

  @override
  String get reportsDaySleep => 'Sleep';

  @override
  String reportsDaySleepHours(String hours) {
    return '$hours h';
  }

  @override
  String get reportsDayAwakenings => 'Awakenings';

  @override
  String get reportsDayFactors => 'Factors';

  @override
  String get reportsDayNothing => 'nothing recorded';

  @override
  String get reportsDayNote => 'Note';

  @override
  String get reportsDayIntakes => 'Medicines and supplements';

  @override
  String get reportsDayEdit => 'Fill in or change the day';

  @override
  String reportsEpisodeSince(String date, String time) {
    return 'from $date, $time';
  }

  @override
  String reportsEpisodeAbout(String time) {
    return 'about $time';
  }

  @override
  String reportsEpisodeFound(String time) {
    return 'found at $time';
  }

  @override
  String get videoTitle => 'Video';

  @override
  String get videoListTitle => 'Videos';

  @override
  String get videoRecordTitle => 'Record video';

  @override
  String get videoStart => 'Start recording';

  @override
  String get videoStop => 'Stop and save';

  @override
  String videoRecording(String time, String limit) {
    return 'Recording: $time of up to $limit';
  }

  @override
  String get videoGuideFirst => 'Safety comes first. Film only if it is safe.';

  @override
  String get videoGuideFrame =>
      'Step back a little so the whole body is in view. Talk while filming, so the video shows the response.';

  @override
  String get videoGuideStored =>
      'The video is kept in the app, encrypted, and does not go to the gallery. It enters a backup only if you choose.';

  @override
  String get videoPicture => 'What the camera sees';

  @override
  String get videoSaving => 'Saving the video';

  @override
  String get videoSavingBody =>
      'It is being encrypted. Please keep the app open for a moment.';

  @override
  String get videoSaved => 'Video saved, only in the app.';

  @override
  String get videoSaveError =>
      'The recording could not be written on the phone.';

  @override
  String videoLittleSpace(String limit) {
    return 'Little free space: you can record up to $limit.';
  }

  @override
  String get videoNoSpace => 'Not enough free space for a video.';

  @override
  String get videoNoSpaceBody =>
      'Free up some space on the phone and try again. The episode is still being timed.';

  @override
  String get videoDenied => 'The app may not use the camera.';

  @override
  String get videoDeniedBody =>
      'Allow it in the phone settings if you want to record video. Everything else works without it.';

  @override
  String get videoNoCamera => 'The camera did not start.';

  @override
  String get videoNoCameraBody =>
      'Another app may be using it. The episode is still being timed.';

  @override
  String get videoTryAgain => 'Try again';

  @override
  String get videoOpening => 'Opening the video…';

  @override
  String get videoPlay => 'Play';

  @override
  String get videoPause => 'Pause';

  @override
  String get videoMissing => 'The file is not on this phone.';

  @override
  String get videoNoKey => 'The video cannot be unlocked on this phone.';

  @override
  String get videoDamaged =>
      'The video cannot be played: the file is damaged or locked with a key that is no longer on this phone.';

  @override
  String get videoGone => 'This video has been deleted.';

  @override
  String videoMegabytes(String size) {
    return '$size MB';
  }

  @override
  String videoLengthLabel(String time) {
    return 'length $time';
  }

  @override
  String get videoDelete => 'Delete video';

  @override
  String videoDeleteOne(String time) {
    return 'Delete the video from $time';
  }

  @override
  String get videoDeleteTitle => 'Delete the video?';

  @override
  String get videoDeleteBody =>
      'It will be deleted from this phone for good. The episode stays. If another phone has the video, that copy is kept: when your backup is imported there, the app asks whether to delete it.';

  @override
  String get videoDeleted => 'Video deleted.';

  @override
  String get videoInArchive => 'Include the videos and photos';

  @override
  String videoInArchiveHint(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos and photos',
      one: '1 video or photo',
    );
    return '$_temp0, $size. The backup becomes larger and sending it may take longer.';
  }

  @override
  String get videoFromArchive => 'Import the videos and photos too';

  @override
  String videoFromArchiveHint(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos and photos',
      one: '1 video or photo',
    );
    return '$_temp0, $size on this phone.';
  }

  @override
  String videoFromArchiveFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos and photos were not imported',
      one: '1 video or photo was not imported',
    );
    return '$_temp0. Import the same file again to retry.';
  }

  @override
  String get videoFromArchiveSpace =>
      'There is not enough free space for the videos and photos. The records can be imported without them.';

  @override
  String get detailsTitle => 'Details';

  @override
  String detailsTitleFor(String name) {
    return 'Details: $name';
  }

  @override
  String get detailsMoreHint => 'side effects, measurements, visits';

  @override
  String detailsForChild(String name) {
    return 'For $name';
  }

  @override
  String get detailsGroupRecords => 'Signs and events';

  @override
  String get detailsGroupMeasurements => 'Measurements';

  @override
  String get detailsGroupDaily => 'In the daily entry';

  @override
  String get detailsGroupEpisode => 'During an episode';

  @override
  String get detailsEpisodeResponds => 'Whether there is a response';

  @override
  String get detailsEpisodeColourChange => 'Change of colour';

  @override
  String get detailsEpisodeBreathingPause => 'Pause in breathing';

  @override
  String get detailsEpisodeStridor => 'Whistling breath (stridor)';

  @override
  String get detailsEpisodeSwallowing => 'Trouble swallowing';

  @override
  String get detailsEpisodeOwnType => 'My own type of episode';

  @override
  String get detailsEpisodeSeries => 'Series of short episodes';

  @override
  String get detailsEpisodeContinuation => 'Continues after sleep';

  @override
  String get detailsEpisodePlace => 'Where it happened';

  @override
  String get detailsEpisodeDoctorConfirmed =>
      'According to a doctor or EEG, was it a seizure?';

  @override
  String get detailsEpisodeBackToUsual => 'Back to usual afterwards';

  @override
  String get detailsSymptom => 'Signs and side effects';

  @override
  String get detailsSymptomHint => 'what, from when to when and how strong';

  @override
  String get detailsSkill => 'Skills';

  @override
  String get detailsSkillHint => 'a new or lost skill, with a date';

  @override
  String get detailsProcedure => 'Procedures and anaesthesia';

  @override
  String get detailsProcedureHint => 'with complications, if there were any';

  @override
  String get detailsTest => 'ECG and EEG';

  @override
  String get detailsTestHint => 'the date and what the doctor said';

  @override
  String get detailsVisit => 'Doctor\'s visits';

  @override
  String get detailsVisitHint => 'who you saw and what was said';

  @override
  String get detailsPhoto => 'Photo of the package or label';

  @override
  String get detailsPhotoHint => 'for each product in the treatment';

  @override
  String get detailsSaturationHint =>
      'oxygen in the blood, if you have a device';

  @override
  String get detailsFatigue => 'Fatigue';

  @override
  String get detailsPain => 'Pain';

  @override
  String get detailsFalls => 'Falls';

  @override
  String get detailsFallsCount => 'Falls, count';

  @override
  String get detailsChoking => 'Choking';

  @override
  String get detailsChokingHint => 'on food, drink or saliva';

  @override
  String get detailsChokingCount => 'Choking, times';

  @override
  String get detailsBowelMovement => 'Bowel movement';

  @override
  String get detailsVomiting => 'Vomiting';

  @override
  String get detailsSettingsWhy =>
      'Turn on only what you need or what the doctor asked for. The fewer fields there are, the easier it is to fill them in every day and the more accurate the records stay.';

  @override
  String get detailsSettingsKept =>
      'The choice is separate for each profile. If you turn a field off, what you recorded in it stays.';

  @override
  String get detailsSettingsHint =>
      'Extra fields, separate for each profile. They are hidden by default so that recording stays short.';

  @override
  String detailsSettingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are on',
      one: '1 is on',
      zero: 'none is on',
    );
    return '$_temp0';
  }

  @override
  String get detailsGroupTreatment => 'In the treatment';

  @override
  String get detailsForm => 'Form';

  @override
  String get detailsFormOptions =>
      'tablets; capsules; drops; solution; oil; powder';

  @override
  String get detailsDropsPerMl => 'Drops in 1 ml, from the pack';

  @override
  String get detailsDropsPerMlHint =>
      'This is only recorded. The app does not calculate a dose.';

  @override
  String detailsDropsIn(String count) {
    return '$count drops in 1 ml';
  }

  @override
  String detailsDropsMarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doses have no drops in 1 ml recorded',
      one: '1 dose has no drops in 1 ml recorded',
    );
    return '$_temp0';
  }

  @override
  String detailsDropsAid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Aid during an episode is recorded $count times with no drops in 1 ml',
      one: 'Aid during an episode is recorded once with no drops in 1 ml',
    );
    return '$_temp0';
  }

  @override
  String detailsDropsQuestion(String drops) {
    return 'Were they given with $drops?';
  }

  @override
  String detailsWasNow(String before, String after) {
    return 'Was: $before. Now: $after.';
  }

  @override
  String get detailsExpiresOn => 'Expiry date';

  @override
  String get detailsMissedReason => 'Why it was not given or not given in full';

  @override
  String get detailsMissedReasonOptions =>
      'we forgot; refused; was vomiting; was asleep; had an episode; ran out; doctor\'s advice';

  @override
  String get detailsGivenBy => 'Who gave the dose';

  @override
  String detailsGivenByShort(String name) {
    return 'given by $name';
  }

  @override
  String get detailsOxygenStop => 'Why was the oxygen stopped?';

  @override
  String get detailsOxygenStopHint => 'If it was stopped earlier than planned.';

  @override
  String get detailsOxygenStopFormer => '1=the child could not bear the mask';

  @override
  String get detailsOxygenStopOptions =>
      'the episode ended; the mask could not be tolerated; the oxygen ran out';

  @override
  String get detailsOxygenAfter => 'What did you notice after the oxygen?';

  @override
  String get detailsOxygenAfterOptions =>
      'dry mouth or nose; skin irritation; cough; blocked nose; nausea; change in breathing; sleepiness; I noticed nothing';

  @override
  String get detailsOxygenDetail => 'After oxygen';

  @override
  String get detailsOxygenDetailHint =>
      'why it was stopped and what you noticed';

  @override
  String get detailsOxygenSafety => 'Oxygen safety';

  @override
  String get detailsOxygenSafetySmoking =>
      'Nobody smokes nearby. No open flames or sparks.';

  @override
  String get detailsOxygenSafetyDistance =>
      'Away from open flames, electrical appliances and radiators, at the distance your supplier gives.';

  @override
  String get detailsOxygenSafetyGrease =>
      'No greasy creams, oils or petroleum jelly on the face and hands.';

  @override
  String get detailsOxygenSafetyAlarm =>
      'There are working smoke alarms at home.';

  @override
  String get detailsOxygenSafetyCylinder =>
      'The cylinder stands upright, is secured and protected from knocks.';

  @override
  String get detailsOxygenSafetySource =>
      'A reminder based on the NHS guidance on home oxygen, the medicinal oxygen product information (HPRA) and London Fire Brigade advice. The flow and the time come only from your doctor.';

  @override
  String detailsWeightOn(String weight, String date) {
    return '$weight, measured on $date';
  }

  @override
  String get detailsCareSection => 'General details';

  @override
  String get detailsOxygenSafetyChildren =>
      'Children cannot reach the equipment.';

  @override
  String get detailsExpiresOnHint =>
      'If the pack shows only a month, choose its last day.';

  @override
  String get detailsLoading => 'loading…';

  @override
  String get detailsWeightAdd => 'Record weight';

  @override
  String get detailsUsualEpisode => 'The usual episode';

  @override
  String get detailsUsualEpisodeHint =>
      'How it starts, which side, how long it lasts and what is different in a seizure.';

  @override
  String get detailsCalming => 'What helps calm';

  @override
  String get detailsCalmingHint =>
      'For example darkness, quiet, a familiar object, someone close nearby.';

  @override
  String get detailsFeeding => 'Feeding';

  @override
  String get detailsFeedingHint =>
      'By mouth or by tube, thickness, trouble swallowing.';

  @override
  String get detailsNoneTitle => 'Nothing is turned on yet';

  @override
  String get detailsNoneBody =>
      'Here you can record side effects, measurements, skills, procedures and visits. Most people do not need all of it.';

  @override
  String get detailsChoose => 'Choose what is shown';

  @override
  String get detailsAdd => 'New record';

  @override
  String get detailsRecorded => 'Recorded so far';

  @override
  String get detailsNothingRecorded => 'Nothing recorded yet.';

  @override
  String get detailsShowMore => 'Show more';

  @override
  String get detailsGone => 'This record is no longer here.';

  @override
  String get detailsKind => 'Kind';

  @override
  String get detailsKindMissing => 'Choose the kind.';

  @override
  String get detailsDayMissing => 'Choose the date.';

  @override
  String get detailsDayAhead => 'This date has not come yet.';

  @override
  String get detailsTimeAhead => 'This time has not come yet today.';

  @override
  String get detailsEndBeforeStart => 'The end is before the start.';

  @override
  String get detailsTextMissing => 'Write what it was.';

  @override
  String detailsNumberRange(String min, String max) {
    return 'Enter a number from $min to $max.';
  }

  @override
  String get detailsOptional => 'optional';

  @override
  String get detailsNote => 'Note';

  @override
  String get detailsToday => 'Today';

  @override
  String get detailsYesterday => 'Yesterday';

  @override
  String get detailsNow => 'Now';

  @override
  String get detailsTimeOptional =>
      'If you don\'t remember the time, leave it empty.';

  @override
  String get detailsSince => 'Since';

  @override
  String get detailsUntil => 'Until';

  @override
  String get detailsUntilHint =>
      'Leave it empty if it is still going on or you don\'t know.';

  @override
  String get detailsSymptomWhat => 'What did you notice?';

  @override
  String get detailsSkillWhat => 'Which skill?';

  @override
  String get detailsProcedureWhat => 'Which procedure?';

  @override
  String get detailsVisitWhat => 'Who did you see and what were you told?';

  @override
  String get detailsTestResult => 'What did the doctor say?';

  @override
  String get detailsHowStrongTitle => 'How strong';

  @override
  String detailsHowStrong(String grade) {
    return 'How strong: $grade';
  }

  @override
  String get detailsProduct => 'With which product?';

  @override
  String get detailsProductHint =>
      'Optional. This records what you noticed; it does not mean the product is the cause.';

  @override
  String detailsProductSince(String name, String date) {
    return '$name, since $date';
  }

  @override
  String detailsProductStopped(String name) {
    return '$name (stopped)';
  }

  @override
  String detailsWithProduct(String product) {
    return 'Recorded with: $product';
  }

  @override
  String get detailsAnaesthesia => 'Anaesthesia or sedation';

  @override
  String get detailsComplications => 'Complications';

  @override
  String get detailsComplicationsWhat => 'What complications?';

  @override
  String detailsLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String detailsSinceNoEnd(String start) {
    return 'Since $start, no end recorded';
  }

  @override
  String detailsFromTo(String start, String end) {
    return 'From $start to $end';
  }

  @override
  String get detailsUnitPulse => 'beats per minute';

  @override
  String get detailsUnitWeight => 'kg';

  @override
  String get detailsValue => 'Value';

  @override
  String get detailsSaved => 'Saved.';

  @override
  String get detailsDeleted => 'The record is deleted.';

  @override
  String get detailsDailyTitle => 'More about the day';

  @override
  String get detailsDailyHint =>
      'Fill in only what you noticed. What you leave empty stays “no data”.';

  @override
  String get detailsUnfilledTitle => 'Days with no answer about episodes';

  @override
  String get detailsUnfilledBody =>
      'If you remember something, you can add it. If not, leave them as they are: in reports they stay without an answer, not as “no episodes”.';

  @override
  String get detailsUnfilledNone => 'no record';

  @override
  String get detailsUnfilledPartly => 'something else is recorded for the day';

  @override
  String get detailsHistory => 'Correction history';

  @override
  String get detailsHistoryHint =>
      'What was written before each correction. The latest is first.';

  @override
  String detailsHistoryImport(String who) {
    return 'Dropped during import ($who)';
  }

  @override
  String get detailsHistoryImportDeletion => 'The deletion of this record.';

  @override
  String get detailsHistoryImportLive =>
      'The record as it was before it was deleted.';

  @override
  String get detailsHistoryNone => 'No corrections';

  @override
  String get detailsHistoryNoneBody => 'The record is as it was entered.';

  @override
  String get detailsHistoryParent => 'Patient or family';

  @override
  String get detailsHistoryBefore => 'Before this it said:';

  @override
  String get detailsHistoryEmpty => 'empty';

  @override
  String get detailsHistoryUnseen =>
      'Something that is not shown on the screen was changed.';

  @override
  String get detailsHistoryDeleted => 'The record was deleted.';

  @override
  String get detailsHistoryRestored => 'The record was restored.';

  @override
  String detailsHistoryAdded(String what) {
    return 'Added: $what';
  }

  @override
  String detailsHistoryRemoved(String what) {
    return 'Removed: $what';
  }

  @override
  String detailsHistoryReturned(String what) {
    return 'Restored: $what';
  }

  @override
  String get detailsPhotoStored =>
      'Photos stay only in the app, encrypted. They are not saved to the gallery.';

  @override
  String get detailsPhotoTake => 'Take a photo';

  @override
  String get detailsPhotoSaving => 'Saving…';

  @override
  String get detailsPhotoGuide =>
      'Take it up close and in good light so the text can be read. You can cover the name on a pharmacy label.';

  @override
  String get detailsPhotoSaved => 'The photo is saved, only in the app.';

  @override
  String get detailsPhotoDeleted => 'The photo is deleted.';

  @override
  String get detailsPhotoNotSaved => 'The photo was not saved.';

  @override
  String get detailsPhotoUnreadable =>
      'The photo cannot be opened on this phone.';

  @override
  String get detailsPhotoCameraBusy => 'Another app may be using it.';

  @override
  String get doctorTitle => 'Doctor mode';

  @override
  String get doctorMoreHint => 'several patients, read-only';

  @override
  String get doctorIntro =>
      'Patients whose backups have been sent to you. Their records are read-only.';

  @override
  String get doctorNone => 'No patients yet';

  @override
  String get doctorNoneBody =>
      'Ask the patient or their family for a backup with a password. The password is best sent separately from the file.';

  @override
  String get doctorImport => 'Import a patient\'s backup';

  @override
  String get doctorArchiveWhoseHint =>
      'If you are not a doctor, choose “My profile”, also when the backup is from another phone.';

  @override
  String get doctorEmergency => 'Emergency card details';

  @override
  String get doctorEmergencyFilled =>
      'Fields not filled in in the diary are not shown.';

  @override
  String get doctorResponsible =>
      'The doctor is responsible for the data on this phone. A patient can be fully deleted in one action.';

  @override
  String doctorArchiveFrom(String date) {
    return 'Backup from $date';
  }

  @override
  String doctorFilled(int filled, int days, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$filled of $days days filled in, $_temp0';
  }

  @override
  String get doctorFilledHint =>
      'The days are counted back from the date of the backup.';

  @override
  String doctorPatient(String name) {
    return 'Patient: $name';
  }

  @override
  String get doctorReadOnly => 'Read-only';

  @override
  String doctorConsentOn(String date) {
    return 'Consent confirmed on $date';
  }

  @override
  String get doctorAlsoOwn =>
      'This person is also among your own profiles. The copy here is separate and does not change your diary.';

  @override
  String get doctorReportHint => 'one page, for printing or PDF';

  @override
  String get doctorCalendar => 'Calendar, timeline and factors';

  @override
  String get doctorCalendarHint => 'by day, with treatment changes';

  @override
  String get doctorUpdate => 'Import a newer backup';

  @override
  String get doctorUpdateHint => 'it updates the same patient';

  @override
  String get doctorConsentTitle => 'Consent';

  @override
  String get doctorConsentBody =>
      'You are importing a patient\'s health data. They stay only on this phone and you are responsible for them.';

  @override
  String get doctorConsentCheck =>
      'The patient or their legal representative has agreed that I keep these records.';

  @override
  String get doctorConsentMissing => 'Confirm the consent first.';

  @override
  String get doctorOlder => 'This backup is older.';

  @override
  String doctorOlderBody(String date, String name, String known) {
    return 'It is from $date, and you already have $name from $known. Only what is missing will be added; newer records stay.';
  }

  @override
  String get doctorImportButton => 'Import as patient';

  @override
  String get doctorImported => 'The patient has been imported';

  @override
  String get doctorImportedBody =>
      'The records are read-only and separate from your own profiles.';

  @override
  String get doctorDelete => 'Delete patient';

  @override
  String get doctorDeleteTitle => 'Delete the patient for good?';

  @override
  String get doctorDeleteBody =>
      'All records and videos of this patient will be deleted from this phone. This cannot be undone. The patient\'s own diary does not change.';

  @override
  String get doctorDeleted => 'The patient has been deleted.';

  @override
  String get doctorDeleteError =>
      'The patient could not be deleted. Try again.';

  @override
  String get doctorGone => 'This patient is no longer on the phone.';

  @override
  String get videoSaveNoSpace => 'There is no free space left on the phone.';

  @override
  String get videoNotSaved => 'The video is not saved yet.';

  @override
  String get videoKept =>
      'The recording waits here and on Today. Do not close the app until it is saved.';

  @override
  String get videoDiscard => 'Give up on the video';

  @override
  String get videoDiscardTitle => 'Give up on the video?';

  @override
  String get videoDiscardBody =>
      'The recording is not saved and will be deleted. The episode stays.';

  @override
  String get videoCameraStopped =>
      'The camera stopped and the recording was lost. The episode is still being timed.';

  @override
  String get videoKeyLost =>
      'The key for the videos and photos saved so far is missing.';

  @override
  String get videoKeyLostBody =>
      'They cannot be opened, but their files are not deleted. New ones will be locked with a new key.';

  @override
  String get videoInUse =>
      'There is already a video with this name. Nothing was changed.';

  @override
  String get videoNoSound => 'No sound: the microphone is not allowed.';

  @override
  String get videoPosition => 'Position in the video';

  @override
  String videoSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count videos and photos could not be opened and are not included.',
      one: '1 video or photo could not be opened and is not included.',
    );
    return '$_temp0';
  }

  @override
  String get videoCountDeleted =>
      'Videos and photos to be deleted from this phone';

  @override
  String get backupPhotoConflict =>
      'This photo has been deleted on the other phone, and its file is on this phone. If you delete it here too, it is gone for good.';

  @override
  String get videoConflictBody =>
      'This video has been deleted on the other phone, and its file is on this phone. If you delete it here too, it is gone for good.';

  @override
  String get videoConflictEpisode =>
      'It has a video on this phone. If the episode is deleted, the video is deleted too.';

  @override
  String get doctorImportStart =>
      'A backup sent by the patient or their family';

  @override
  String get doctorCountUpdated => 'Changed since the last backup';

  @override
  String get doctorCountDeleted => 'Deleted since the last backup';

  @override
  String get doctorImportUndoable =>
      'If versions differ, the newer one is used. The import can be undone.';

  @override
  String get doctorJoin => 'It is the same patient';

  @override
  String get doctorJoinTitle => 'Merge two patients?';

  @override
  String doctorJoinBody(String theirs, String mine) {
    return 'The records of “$theirs” from the file will be added to “$mine”. Do this only if you are sure it is the same patient.';
  }

  @override
  String get videoUnlinkedToo => 'Delete the videos with no record too';

  @override
  String videoUnlinkedWhose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'There are $count videos and photos on this phone with no record',
      one: 'There is 1 video or photo on this phone with no record',
    );
    return '$_temp0. It is not known which profile or patient they belong to. Deleted ones cannot be recovered; if you do not choose this, they stay.';
  }

  @override
  String get videoUnlinkedTitle => 'Videos from the previous diary';

  @override
  String videoUnlinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'There are $count videos and photos on this phone with no record in this diary',
      one: 'There is 1 video or photo on this phone with no record in this diary',
    );
    return '$_temp0. If you import the backup of the previous diary, they return to their episodes, even if the backup has no videos.';
  }

  @override
  String get videoUnlinkedLater => 'Keep them for now';

  @override
  String get videoUnlinkedDelete => 'Delete them for good';

  @override
  String videoUnlinkedDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count videos and photos?',
      one: 'Delete 1 video or photo?',
    );
    return '$_temp0';
  }

  @override
  String get videoUnlinkedDeleteBody =>
      'They cannot be recovered. A backup without videos does not bring them back either.';

  @override
  String videoUnlinkedKept(String page) {
    return 'They are also in “$page”.';
  }

  @override
  String get videoUnlinkedDeleted => 'The videos have been deleted.';

  @override
  String get videoUnlinkedNotDeleted =>
      'Not all videos were deleted. Please try again.';

  @override
  String get videoUnsavedTitle => 'There is an unsaved video';

  @override
  String get videoLostTitle => 'A video was not saved';

  @override
  String get videoLostBody =>
      'The app was closed before the last video was saved, and the recording is gone. The episode itself is kept.';

  @override
  String get videoLostOk => 'Understood';

  @override
  String get doctorCountDiffers => 'Different answers';

  @override
  String doctorDoubts(int episodes, int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes possible duplicate episodes. ',
      one: '1 possible duplicate episode. ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'In $answers places the answers differ; the newer one is shown.',
      one: 'In 1 place the answers differ; the newer one is shown.',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get videoEpisodeDeleted =>
      'The episode has been deleted, so the video has nowhere to go. If you undo the deletion, try again; otherwise the video is deleted too.';

  @override
  String get emergencyTitle => 'Emergency card';

  @override
  String emergencyCallFailed(String number) {
    return 'The phone app did not open. Dial $number yourself.';
  }

  @override
  String emergencyCall(String number) {
    return 'Call $number';
  }

  @override
  String get emergencyNumber => 'Emergency number';

  @override
  String get emergencyNumberHint =>
      'It is dialled from the card. 112 works across the European Union.';

  @override
  String get emergencyNumberInvalid => 'Enter a phone number.';

  @override
  String get emergencyLanguage => 'Card language';

  @override
  String get emergencyChild => 'Whose card';

  @override
  String get emergencyLanguageHint =>
      'What you typed yourself stays in the language you typed it in.';

  @override
  String get emergencyDiagnosis => 'Alternating Hemiplegia of Childhood (AHC)';

  @override
  String get emergencySummary =>
      'Alternating Hemiplegia of Childhood. Attacks of paralysis or dystonia; not every attack is an epileptic seizure.';

  @override
  String emergencyBorn(String date) {
    return 'Date of birth: $date';
  }

  @override
  String get emergencyVariant => 'Genetic variant';

  @override
  String get emergencyRisks => 'Risks';

  @override
  String get emergencyGeneral => 'In general for AHC';

  @override
  String get emergencyDoNotGive => 'Do not give (as the doctor said)';

  @override
  String get emergencyDoNotGiveLabel => 'Do not give';

  @override
  String get emergencyDoNotGiveHint =>
      'Medicines or substances the doctor said not to give.';

  @override
  String get emergencyKeepGoing =>
      'Not to be stopped suddenly (as the doctor said)';

  @override
  String get emergencyEpilepsy => 'Epilepsy';

  @override
  String get emergencyQtc => 'Heart, QTc';

  @override
  String emergencyQtcValue(int ms, String date) {
    return '$ms ms, $date';
  }

  @override
  String get emergencyNoDate => 'date not entered';

  @override
  String get emergencyNoResult => 'no result entered';

  @override
  String get emergencyApnea => 'Breathing pauses';

  @override
  String get emergencyAnaesthesia => 'Anaesthesia';

  @override
  String get emergencyAnaesthesiaNote =>
      'risk of complications; tell the anaesthetist';

  @override
  String get emergencyAllergies => 'Allergies';

  @override
  String get emergencyNoData => 'nothing entered';

  @override
  String get emergencyContacts => 'Contacts';

  @override
  String get emergencyContactName => 'Name';

  @override
  String get emergencyContactPhone => 'Phone';

  @override
  String get emergencyContactAdd => 'Add a contact';

  @override
  String emergencyContactRemove(int number) {
    return 'Remove contact $number';
  }

  @override
  String emergencyContactCall(String name) {
    return 'Call $name';
  }

  @override
  String get emergencyContactsNote => 'Contacts, note';

  @override
  String get emergencyContactMissing => 'Enter the name and the phone.';

  @override
  String get emergencyContactExtension =>
      'The phone cannot dial an extension. Write it in the note.';

  @override
  String get emergencyDoctorPlan => 'Doctor\'s plan';

  @override
  String emergencyPlanChanged(String date) {
    return 'Last changed: $date';
  }

  @override
  String get emergencyOngoing => 'Ongoing treatment and supplements';

  @override
  String emergencyDuplicate(String name) {
    return '$name is in the plan twice and both rows apply. It is not certain which one is given.';
  }

  @override
  String get emergencyStopped => 'Stopped in the last 30 days';

  @override
  String get emergencyDuring => 'During an episode, per the doctor\'s plan';

  @override
  String emergencyPrescribedBy(String name) {
    return 'Prescribed by: $name';
  }

  @override
  String get emergencyChangePlan => 'Change medicines and doses';

  @override
  String get emergencyLastGiven =>
      'Given during episodes: the last one and the last 24 hours';

  @override
  String get emergencyIntakes => 'Marked doses in the last 24 hours';

  @override
  String emergencyDoseGiven(String amount) {
    return 'given $amount';
  }

  @override
  String emergencyDosePlanTime(String time) {
    return 'planned time $time, actual time not recorded';
  }

  @override
  String emergencyDosePlanned(String time) {
    return 'planned for $time';
  }

  @override
  String get emergencyDoseLater => 'given later, the time was not recorded';

  @override
  String get emergencyDoseUnsure => 'not certain whether it was given';

  @override
  String get emergencyDoseDiffers => 'two people marked it differently';

  @override
  String get emergencyAmountOpen => 'amount not confirmed';

  @override
  String get emergencyNoRecords => 'no records';

  @override
  String emergencyGivenAt(String date, String time) {
    return '$date at $time';
  }

  @override
  String get emergencyEdit => 'Fill in or change the card';

  @override
  String get emergencyEditTitle => 'Emergency card details';

  @override
  String get emergencyEditHint =>
      'Write only what the doctor has told you. Anything left empty is shown on the card as not entered.';

  @override
  String get emergencyQtcMs => 'QTc, in ms';

  @override
  String get emergencyQtcInvalid => 'Enter a whole number of milliseconds.';

  @override
  String get emergencyQtcDate => 'Date of the ECG';

  @override
  String get emergencyAnaesthesiaHint =>
      'What the doctors have said about anaesthesia and sedation.';

  @override
  String get emergencyAllergiesHint =>
      'If there are none, write that. Empty means “not entered”.';

  @override
  String get emergencyContactsHint => 'Free text next to the contacts.';

  @override
  String get emergencyDoctorPlanHint => 'The plan as the doctor wrote it.';

  @override
  String get backupTitle => 'Backup and export';

  @override
  String get backupImportTitle => 'Import a file';

  @override
  String get backupFormatArchive => 'Encrypted backup';

  @override
  String get backupFormatArchiveHint =>
      'everything, also deleted entries and old versions; with a password; can be imported back';

  @override
  String get backupFormatXlsx => 'Excel';

  @override
  String get backupFormatXlsxHint => 'a table for the doctor or for you';

  @override
  String get backupFormatCsv => 'CSV';

  @override
  String get backupFormatCsvHint => 'for other programs';

  @override
  String get backupPasswordTitle => 'Backup password';

  @override
  String get backupPasswordField => 'Password';

  @override
  String get backupPasswordHint =>
      'Suggested by the app. Write it down outside the phone and give it to the recipient by another channel.';

  @override
  String get backupPasswordAnother => 'Suggest another';

  @override
  String get backupPasswordMine => 'Use my own password';

  @override
  String get backupPasswordSuggested => 'Use a suggested password';

  @override
  String get backupPasswordOwn => 'Your password';

  @override
  String get backupPasswordOwnHint =>
      'It is shown so that you can copy it exactly. Do not reuse a password you have elsewhere. The app does not keep it.';

  @override
  String backupPasswordLength(int count) {
    return 'At least $count characters.';
  }

  @override
  String get backupPasswordWritten => 'I have written the password down';

  @override
  String get backupPasswordWrittenMissing =>
      'Write the password down first and tick here.';

  @override
  String get backupPasswordShow => 'Show the password';

  @override
  String get backupPasswordHide => 'Hide the password';

  @override
  String get backupForgottenTitle =>
      'A forgotten password cannot be recovered.';

  @override
  String get backupForgottenBody => 'Without it nobody can open the file.';

  @override
  String get backupAuthor => 'Who is making the backup';

  @override
  String get backupAuthorHint =>
      'For example your name, or Mum. It appears only inside the backup and next to new records from this phone.';

  @override
  String backupSheetPreview(String name) {
    return '“$name” sheet';
  }

  @override
  String get backupXlsxSheets =>
      'More sheets: Days (with weakness and stiffness between episodes), Plan, Doses, Episode aid, Episode course, Observations, Changes, Summary and Description.';

  @override
  String get backupCsvFiles => 'One file for each chosen table.';

  @override
  String get backupCsvWhich => 'Which tables';

  @override
  String get backupCsvNone => 'Choose at least one table.';

  @override
  String get backupNoEpisodes => 'No recorded episodes for this period.';

  @override
  String get backupUnprotectedTitle => 'The file is not protected.';

  @override
  String get backupUnprotectedBody =>
      'Anyone who receives it can read it. It contains the name and the records.';

  @override
  String get backupDelimiter => 'Separator';

  @override
  String get backupDelimiterHint =>
      'If everything opens in one column, choose the other one.';

  @override
  String get backupDelimiterSemicolon => 'semicolon';

  @override
  String get backupDelimiterComma => 'comma';

  @override
  String get backupForWhom => 'For';

  @override
  String get backupAllChildren => 'All profiles';

  @override
  String get backupPeriod => 'Period';

  @override
  String get backupPeriodAll => 'Everything';

  @override
  String backupPeriodMonths(int count) {
    return 'Last $count months';
  }

  @override
  String get backupPeriodVisit => 'Since the last visit';

  @override
  String get backupVisitDate => 'Date of the last visit';

  @override
  String get backupDateMissing => 'Choose a date.';

  @override
  String get backupWorking => 'Creating. This may take a few seconds.';

  @override
  String get backupCreateShare => 'Create and share';

  @override
  String get backupCreateSave => 'Save as a file';

  @override
  String get backupDone => 'Done.';

  @override
  String get backupCancelled =>
      'Cancelled. The temporary files have been deleted.';

  @override
  String backupLast(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last backup: $days days ago.',
      one: 'Last backup: 1 day ago.',
      zero: 'Last backup: today.',
    );
    return '$_temp0 Without a backup, a broken or lost phone means lost data.';
  }

  @override
  String get backupLastNone =>
      'No backup yet. Without a backup, a broken or lost phone means lost data.';

  @override
  String get backupImportStart =>
      'A backup from another phone, for example a family member\'s, or from an old phone';

  @override
  String get backupImportStartBody =>
      'Choose the file the app made with “Encrypted backup”. Excel and CSV files cannot be imported.';

  @override
  String get backupImportPick => 'Choose a file';

  @override
  String get backupImportSafe =>
      'You see what is in the file before anything is added.';

  @override
  String backupImportFile(String name) {
    return 'File: $name';
  }

  @override
  String get backupImportPassword => 'Backup password';

  @override
  String get backupImportPasswordHint =>
      'Exactly as written down: with the small letters and the hyphens.';

  @override
  String get backupImportOpen => 'Open';

  @override
  String get backupImportOther => 'Choose another file';

  @override
  String backupImportRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count records',
      one: 'Import 1 record',
    );
    return '$_temp0';
  }

  @override
  String get backupImportUndoable =>
      'Nothing is overwritten silently. The import can be undone.';

  @override
  String backupImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records imported',
      one: '1 record imported',
    );
    return '$_temp0';
  }

  @override
  String backupFrom(String date) {
    return 'Backup from $date';
  }

  @override
  String backupFromAuthor(String author, String date) {
    return 'Backup from “$author”, $date';
  }

  @override
  String get backupInFile => 'In the file';

  @override
  String get backupSideMine => 'On this phone';

  @override
  String get backupCountNew => 'New records';

  @override
  String get backupCountSame => 'Already here';

  @override
  String get backupCountUpdated => 'Changed on the other phone';

  @override
  String get backupCountDeleted => 'Deleted on the other phone';

  @override
  String get backupCountConflicts => 'Changed in both places';

  @override
  String get backupCountDuplicates => 'Possible duplicates';

  @override
  String get backupNothingNew =>
      'Nothing new. Everything in this file is already here.';

  @override
  String get backupAnswerFirst =>
      'Answer the question about the profile first.';

  @override
  String backupChildKnown(String name) {
    return '$name, recognised';
  }

  @override
  String backupChildQuestion(String name) {
    return 'Which profile is “$name”?';
  }

  @override
  String get backupChildQuestionBody =>
      'In the file the profile was added separately. If it is for the same person, the records are put together.';

  @override
  String backupChildSame(String name) {
    return 'The same person: $name';
  }

  @override
  String get backupChildOther => 'Another profile, add it';

  @override
  String get backupChildPlanTwice =>
      'Treatments may appear twice if you both entered them. Check the plan after importing.';

  @override
  String get backupConflictBody =>
      'It was changed in both places. Which one should stay?';

  @override
  String get backupKeptWithAdded => 'kept, with everything added to it';

  @override
  String get backupConflictDeleted =>
      'One of you deleted it, and the other changed it or added to it, for example a medicine given. What should stay?';

  @override
  String get backupConflictChild =>
      'The profile was deleted in one place. If it comes back, its records from the file come back too.';

  @override
  String get backupConflictSameDay =>
      'You both filled this in, but differently. Which answer should stay?';

  @override
  String get backupDeletedVersion => 'deleted';

  @override
  String get backupKeptVersion => 'kept';

  @override
  String get backupEmptyValue => 'empty';

  @override
  String get backupDuplicateTitle => 'Is this the same episode?';

  @override
  String get backupDuplicateYes => 'Yes, the same';

  @override
  String get backupDuplicateNo => 'No, two episodes';

  @override
  String get backupDuplicateKept =>
      'One record stays, with everything both of you entered. If the same aid is recorded twice, delete the repeated one.';

  @override
  String get backupDuplicateFields =>
      'You answered differently. Choose which answer stays for each field; the other one stays in the history of the episode. The body parts, the course and the aid stay from both of you.';

  @override
  String get backupDuplicateAid =>
      'If the same aid is recorded twice, delete the repeated one.';

  @override
  String get backupDuplicateFirst => 'First answer the possible duplicate.';

  @override
  String get backupUpdatedTitle => 'What changes';

  @override
  String get backupUpdatedInside => 'a change in the course, body parts or aid';

  @override
  String get backupDeletedTitle => 'What is deleted';

  @override
  String backupFuture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records are',
      one: '1 record is',
    );
    return '$_temp0 dated in the future. Check the clock of the phone the backup came from.';
  }

  @override
  String get backupInvalidTitle => 'Some records cannot go into the backup';

  @override
  String get backupInvalidBody =>
      'They contain a value that is not valid. Correct them or make a backup without them. Nothing is deleted from the phone.';

  @override
  String backupInvalidSkip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Create without $count records',
      one: 'Create without 1 record',
    );
    return '$_temp0';
  }

  @override
  String get backupInvalidHistory => 'History of corrections';

  @override
  String backupSavedPartly(int saved, int count) {
    return '$saved of $count files were saved.';
  }

  @override
  String backupLastFor(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last backup for $name: $days days ago.',
      one: 'Last backup for $name: 1 day ago.',
      zero: 'Last backup for $name: today.',
    );
    return '$_temp0 Without a backup, a broken or lost phone means lost data.';
  }

  @override
  String backupLastNoneFor(String name) {
    return 'No backup yet for $name. Without a backup, a broken or lost phone means lost data.';
  }

  @override
  String get backupConflictFields =>
      'You both changed the same thing. Choose for each field. The other changes are already combined.';

  @override
  String get backupSettingsTitle => 'Settings from the other phone';

  @override
  String get backupSettingsBody =>
      'What is ticked will change here too. The PIN and the lock are not carried over.';

  @override
  String backupSettingNumber(String number) {
    return 'Emergency number: $number';
  }

  @override
  String backupSettingReminder(String time) {
    return 'Daily reminder at $time';
  }

  @override
  String get backupSettingReminderOff => 'No daily reminder';

  @override
  String backupSettingHere(String value) {
    return 'Now here: $value';
  }

  @override
  String get backupTroubleUndo =>
      'The records were imported, but the import cannot be undone.';

  @override
  String get backupTroubleSettings =>
      'The records were imported, but the settings could not be saved.';

  @override
  String get backupTroubleVideos =>
      'The records were imported, but the videos and photos could not be added.';

  @override
  String get backupTroubleDeletion =>
      'The records were imported, but the profile could not be deleted. Delete it from “Profiles”.';

  @override
  String get backupImportedFinal =>
      'Deleting a profile is permanent, so this import cannot be undone.';

  @override
  String backupMovedAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count episodes were moved to another profile and will not be in this backup.',
      one: '1 episode was moved to another profile and will not be in this backup.',
    );
    return '$_temp0 Choose “All profiles” to include them.';
  }

  @override
  String get backupUndoneInPart =>
      'The import was undone, but the settings could not be restored. Check the emergency number and the reminder.';

  @override
  String backupMoreChanges(int count) {
    return 'and $count more';
  }

  @override
  String backupSharedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days were',
      one: '1 day was',
    );
    return '$_temp0 filled in by both of you. Both records are kept, and empty answers are filled in from the other one.';
  }

  @override
  String get backupUndoTitle => 'Last import';

  @override
  String get backupUndo => 'Undo the import';

  @override
  String get backupUndoQuestion => 'Undo the import?';

  @override
  String get backupUndoBody =>
      'The diary goes back to how it was before it. Anything changed since then stays.';

  @override
  String get backupUndone => 'The import has been undone.';

  @override
  String backupUndoneKept(int count) {
    return 'The import has been undone. $count rows changed since then were kept.';
  }

  @override
  String get backupErrorNotBackup => 'This is not a backup made by the app.';

  @override
  String get backupErrorNewer =>
      'The backup is from a newer version. Update the app and try again.';

  @override
  String get backupErrorCannotOpen =>
      'The file cannot be opened. The password is wrong or the file is damaged. Nothing was changed.';

  @override
  String get backupErrorTooLarge => 'The file is too large.';

  @override
  String get backupErrorInvalid =>
      'The records in the file are not valid and cannot be imported. Nothing was changed.';

  @override
  String get backupErrorChanged =>
      'The diary changed in the meantime. Review again and confirm.';

  @override
  String get backupErrorNoUndo =>
      'The copy needed to undo could not be saved, so nothing was imported. Try again.';

  @override
  String get backupErrorCreate => 'The file could not be created. Try again.';

  @override
  String get backupErrorImport =>
      'That did not work. Your records were not changed.';

  @override
  String get backupSheetEpisodes => 'Episodes';

  @override
  String get backupSheetDays => 'Days';

  @override
  String get backupSheetPlan => 'Plan';

  @override
  String get backupSheetIntakes => 'Doses';

  @override
  String get backupSheetAid => 'Episode aid';

  @override
  String get backupSheetCourse => 'Episode course';

  @override
  String get backupSheetChanges => 'Changes';

  @override
  String get backupSheetSummary => 'Summary';

  @override
  String get backupSheetFields => 'Description';

  @override
  String get backupColChild => 'Name';

  @override
  String get backupColChildInfo => 'The name as entered.';

  @override
  String get backupColDateInfo => 'In local time when recorded.';

  @override
  String get backupColStart => 'Start';

  @override
  String get backupColStartInfo => 'Local time of the start.';

  @override
  String get backupColPrecision => 'Start accuracy';

  @override
  String get backupColPrecisionInfo =>
      'Whether the time is exact or approximate, or the episode was already under way when found.';

  @override
  String get backupColEndDate => 'End date';

  @override
  String get backupColEndDateInfo =>
      'Empty if the episode is still going or the end is not known.';

  @override
  String get backupColEnd => 'End';

  @override
  String get backupColEndInfo => 'Local time of the end. Empty if not known.';

  @override
  String get backupColMinutes => 'Minutes';

  @override
  String get backupColMinutesInfo =>
      'From start to end. Empty if there is no known end.';

  @override
  String get backupColType => 'Type';

  @override
  String get backupColTypeInfo => 'The type chosen when recording.';

  @override
  String get backupColWhere => 'Where';

  @override
  String get backupColWhereInfo =>
      'The body parts marked. Empty if none were marked.';

  @override
  String get backupColSeverity => 'Severity';

  @override
  String get backupColSeverityInfo =>
      'The most severe marked for the episode: mild, moderate or severe.';

  @override
  String get backupColPain => 'Pain';

  @override
  String get backupColBreathing => 'Trouble breathing or swallowing';

  @override
  String get backupColAnswerInfo => 'Yes or no. Empty if not answered.';

  @override
  String get backupColSeizure => 'Was it a seizure';

  @override
  String get backupColSeizureInfo =>
      'An opinion recorded at home, not a diagnosis.';

  @override
  String get backupColEnding => 'How it ended';

  @override
  String get backupColEndingInfo => 'While awake, with sleep, or not seen.';

  @override
  String get backupColAid => 'Aid';

  @override
  String get backupColAidInfo =>
      'What was given and the actual amount, if recorded.';

  @override
  String get backupColAidEffect => 'After the aid';

  @override
  String get backupColAidEffectInfo =>
      'What was noticed. It does not show whether the aid was the cause.';

  @override
  String get backupColNote => 'Note';

  @override
  String get backupColNoteInfo => 'Free text from the diary.';

  @override
  String get backupColAuthor => 'Recorded by';

  @override
  String get backupColAuthorInfo => 'Who last changed the record, if stated.';

  @override
  String get backupColDayInfo =>
      'Only days with some record. A missing day means there is no data.';

  @override
  String get backupColStatus => 'Episodes that day';

  @override
  String get backupColStatusInfo =>
      'The answer for the day. Empty if not answered.';

  @override
  String get backupColStarted => 'Episodes started';

  @override
  String get backupColStartedInfo =>
      'Those that started that day. Zero when it was marked that there were none, or when there is only an episode continuing from the day before. Empty when not known.';

  @override
  String get backupColDayMinutes => 'Minutes in episodes';

  @override
  String get backupColDayMinutesInfo =>
      'Overlapping minutes are counted once. An episode still going is counted until the file was made, and one without a known end until the last certain time.';

  @override
  String get backupColOverall => 'Day overall';

  @override
  String get backupColWalking => 'Walking';

  @override
  String get backupColSpeech => 'Speech';

  @override
  String get backupColEating => 'Eating and swallowing';

  @override
  String get backupColMood => 'Mood';

  @override
  String get backupColUsualInfo =>
      'Compared with what is usual. With two records for a day, the last changed one.';

  @override
  String get backupColSleep => 'Hours of sleep';

  @override
  String get backupColSleepInfo => 'During the night. Empty if not answered.';

  @override
  String get backupColAwakenings => 'Awakenings';

  @override
  String get backupColAwakeningsInfo =>
      'Number during the night. Empty if not answered.';

  @override
  String get backupColStateInfo =>
      'State between episodes. “None” is an answer, empty means no answer.';

  @override
  String backupColStateWhere(String state) {
    return '$state: where';
  }

  @override
  String backupColStateWhen(String state) {
    return '$state: when';
  }

  @override
  String get backupColStateWhenInfo => 'The parts of the day marked.';

  @override
  String get backupColFactors => 'What happened that day';

  @override
  String get backupColFactorsInfo =>
      'The factors marked. They are not the cause of an episode.';

  @override
  String get backupColProduct => 'Treatment';

  @override
  String get backupColProductInfo => 'The name as entered.';

  @override
  String get backupColRole => 'When it is used';

  @override
  String get backupColRoleInfo => 'Ongoing or only during an episode.';

  @override
  String get backupColCategory => 'What it is';

  @override
  String get backupColCategoryInfo => 'Medicine, supplement, oxygen or other.';

  @override
  String get backupColDose => 'Dose';

  @override
  String get backupColDoseInfo =>
      'For one dose, as entered. The app does not check it.';

  @override
  String get backupColStrength => 'Strength';

  @override
  String get backupColStrengthInfo => 'As entered from the package.';

  @override
  String get backupColRoute => 'How it is given';

  @override
  String get backupColRouteInfo => 'The way it is given.';

  @override
  String get backupColTimes => 'Times';

  @override
  String get backupColTimesInfo =>
      'The planned times. Empty if given during the day.';

  @override
  String get backupColWhen => 'When to give it';

  @override
  String get backupColWhenInfo =>
      'The instruction from the doctor\'s plan, as entered.';

  @override
  String get backupColRepeat => 'Repeat dose';

  @override
  String get backupColRepeatInfo => 'As entered from the doctor\'s plan.';

  @override
  String get backupColDetails => 'Details';

  @override
  String get backupColDetailsInfo =>
      'Brand, type of oil, food, mask and oxygen source.';

  @override
  String get backupColPrescribed => 'Prescribed by';

  @override
  String get backupColPrescribedInfo => 'Who and when, as entered.';

  @override
  String get backupColFrom => 'From';

  @override
  String get backupColFromInfo => 'First day. Empty if not stated.';

  @override
  String get backupColUntil => 'Until';

  @override
  String get backupColUntilInfo =>
      'The first day it is no longer given. Empty if ongoing.';

  @override
  String get backupColReminder => 'Reminder';

  @override
  String get backupColIntakeDayInfo =>
      'The day of the dose. A day without a row has no record and is not a missed dose.';

  @override
  String get backupColPlanned => 'Planned time';

  @override
  String get backupColPlannedInfo => 'Empty if there is no set time.';

  @override
  String get backupColIntake => 'Dose taken';

  @override
  String get backupColIntakeInfo => 'What was marked.';

  @override
  String get backupColTaken => 'Actual time';

  @override
  String get backupColTakenInfo =>
      'Empty if not recorded. With a date if given on another day.';

  @override
  String get backupColAmount => 'Actual amount';

  @override
  String get backupColAmountInfo => 'As recorded. Empty if not confirmed.';

  @override
  String get backupRecordGone => 'no longer there';

  @override
  String get backupColMarkedDose => 'Dose when marked';

  @override
  String get backupColMarkedDoseInfo =>
      'By the plan at the moment of marking. It does not change if the plan is corrected.';

  @override
  String get backupColGivenInfo => 'Local time it was given.';

  @override
  String get backupColEpisodeStart => 'Episode from';

  @override
  String get backupColEpisodeStartInfo =>
      'The start of the episode, to find it in the “Episodes” sheet.';

  @override
  String get backupColAidEndInfo => 'For oxygen: when it was stopped.';

  @override
  String get backupColTolerance => 'Tolerated';

  @override
  String get backupColToleranceInfo => 'Whether the mask was tolerated.';

  @override
  String get backupColEventTimeInfo => 'Local time of the change.';

  @override
  String get backupColEvent => 'What happened';

  @override
  String get backupColEventInfo => 'The changes during the episode, in order.';

  @override
  String get backupColChangeDayInfo => 'The day the change takes effect.';

  @override
  String get backupColChange => 'Change';

  @override
  String get backupColChangeInfo => 'Started, stopped, new dose or other.';

  @override
  String get backupColBefore => 'Before';

  @override
  String get backupColBeforeInfo => 'Before the change, as entered.';

  @override
  String get backupColAfter => 'After';

  @override
  String get backupColAfterInfo => 'After the change, as entered.';

  @override
  String get backupColReason => 'Reason';

  @override
  String get backupColReasonInfo => 'As written in the diary.';

  @override
  String get backupColPeriodInfo => 'The limits of the period in the file.';

  @override
  String get backupColDays => 'Days in the period';

  @override
  String get backupColDaysInfo => 'All days, including those without data.';

  @override
  String get backupColFilled => 'Days with data';

  @override
  String get backupColFilledInfo =>
      'With an answer about episodes or at least one episode.';

  @override
  String get backupColWith => 'Days with an episode';

  @override
  String get backupColWithInfo => 'Days touched by at least one episode.';

  @override
  String get backupColWithout => 'Days without an episode';

  @override
  String get backupColWithoutInfo =>
      'Only days explicitly marked as having none.';

  @override
  String get backupColCount => 'Number of episodes';

  @override
  String get backupColCountInfo => 'Started in the period.';

  @override
  String get backupColTotalInfo =>
      'For the whole period, overlapping minutes once.';

  @override
  String get backupColPlegia => 'Plegia minutes';

  @override
  String get backupColDystonia => 'Dystonia minutes';

  @override
  String get backupColMixedInfo => 'A mixed episode counts in both.';

  @override
  String get backupColSheet => 'Sheet';

  @override
  String get backupColColumn => 'Column';

  @override
  String get backupColMeaning => 'What it means';

  @override
  String get backupChildVariant => 'Genetic variant';

  @override
  String get backupChildEpilepsy => 'Epilepsy';

  @override
  String get backupChildQtc => 'QTc, milliseconds';

  @override
  String get backupChildQtcDate => 'QTc date';

  @override
  String get backupChildApnea => 'Breathing pauses';

  @override
  String get backupChildAnaesthesia => 'Anaesthesia';

  @override
  String get backupChildAllergies => 'Allergies';

  @override
  String get backupChildPlanChanged => 'Doctor\'s plan, last change';

  @override
  String get backupColNoStopInfo =>
      '“Yes” if the doctor said so. Empty means not marked, not that it is safe.';

  @override
  String get backupChildPlan => 'Doctor\'s plan';

  @override
  String get backupChildFactors => 'Chosen factors';

  @override
  String get backupErasedHere =>
      'This profile was deleted from this phone. Bring it back?';

  @override
  String get backupErasedReturn => 'Yes, bring it back from the file';

  @override
  String get backupErasedKeep => 'No, keep it deleted';

  @override
  String get backupErasedThere =>
      'This profile was deleted from the other phone. Delete it here too?';

  @override
  String get backupErasedDelete => 'Yes, delete for good';

  @override
  String get backupErasedStay => 'No, keep it here';

  @override
  String get backupErasedQuestion => 'Delete for good?';

  @override
  String get backupErasedBody =>
      'All of this profile\'s records on this phone will disappear. This and the whole import cannot be undone.';

  @override
  String get backupSheetObservations => 'Observations';

  @override
  String get backupColEndPrecision => 'End accuracy';

  @override
  String get backupColEndPrecisionInfo =>
      'Exact, approximate or unknown end. Empty if not marked.';

  @override
  String get backupColSeries => 'Approximate count';

  @override
  String get backupColSeriesInfo =>
      'When one record stands for several episodes in a row.';

  @override
  String get backupColSwallowing => 'Trouble swallowing';

  @override
  String get backupColResponds => 'Responds';

  @override
  String get backupColColour => 'Change of colour';

  @override
  String get backupColPause => 'Breathing pause';

  @override
  String get backupColStridor => 'Noisy breathing in';

  @override
  String get backupColDoctorInfo =>
      'Whether it was a seizure according to a doctor or EEG, as entered in the diary.';

  @override
  String get backupColBeforeIt => 'Before the episode';

  @override
  String get backupColBeforeItInfo =>
      '“Nothing special” or “not sure”. The factors marked are in the “Days” sheet.';

  @override
  String get backupColPlace => 'Place';

  @override
  String get backupColPlaceInfo => 'At home or away.';

  @override
  String get backupColUsual => 'Back to usual';

  @override
  String get backupColContinues => 'Continues';

  @override
  String get backupColContinuesInfo =>
      'The start of the episode that this record continues.';

  @override
  String get backupColFatigue => 'Fatigue';

  @override
  String get backupColDayPain => 'Pain during the day';

  @override
  String get backupColGradeInfo =>
      'Graded when recording. “None” is an answer, empty means no answer.';

  @override
  String get backupColFalls => 'Falls';

  @override
  String get backupColChoking => 'Choking';

  @override
  String get backupColNumberInfo =>
      'Number that day. Zero is an answer, empty means no answer.';

  @override
  String get backupColBowel => 'Bowel movement';

  @override
  String get backupColVomiting => 'Vomiting';

  @override
  String get backupColWeekdays => 'Days of the week';

  @override
  String get backupColWeekdaysInfo => 'Empty if it is for every day.';

  @override
  String get backupColAhead => 'Coming change';

  @override
  String get backupColAheadInfo =>
      'From which date and what the schedule will be. The dose, times and days on the left are before it.';

  @override
  String get backupColForm => 'Form';

  @override
  String get backupColFormInfo => 'Tablet, syrup or other, as entered.';

  @override
  String get backupColDrops => 'Drops in 1 ml';

  @override
  String get backupColDropsInfo => 'As entered from the package.';

  @override
  String get backupColExpires => 'Expiry date';

  @override
  String get backupColExpiresInfo => 'As entered from the package.';

  @override
  String get backupColPlannedAmount => 'Planned amount';

  @override
  String get backupColPlannedAmountInfo =>
      'For this time, by the plan in force that day.';

  @override
  String get backupColMissed => 'Why it was not given';

  @override
  String get backupColGivenBy => 'Given by';

  @override
  String get backupColGivenByInfo => 'Who gave it, as entered.';

  @override
  String get backupColByTwo => 'Two authors';

  @override
  String get backupColByTwoInfo =>
      'Marked when two people recorded this dose. Whatever the other person recorded differently, or only they recorded, is here with their name.';

  @override
  String get backupColDayByTwoInfo =>
      'The different answers for the day, with the name of who recorded each. The first one is counted. Empty when they are the same.';

  @override
  String backupShownBy(String who) {
    return 'the record of $who is shown';
  }

  @override
  String get backupColStopReason => 'Why it was stopped';

  @override
  String get backupColAfterEffects => 'Afterwards';

  @override
  String get backupColObservedInfo => 'Local time. Empty if not recorded.';

  @override
  String get backupColKind => 'What was observed';

  @override
  String get backupColKindInfo =>
      'A measurement, symptom, skill, test or visit.';

  @override
  String get backupColValue => 'Value';

  @override
  String get backupColValueInfo =>
      'The number measured. The app does not judge it.';

  @override
  String get backupColUnit => 'Unit';

  @override
  String get backupColUnitInfo => 'The unit of the value.';

  @override
  String get backupColGrade => 'Grade';

  @override
  String get backupColLastDay => 'Last day';

  @override
  String get backupColLastDayInfo => 'If it lasted several days.';

  @override
  String get backupColAnaesthesia => 'Anaesthesia or sedation';

  @override
  String get backupColHadComplications => 'Were there complications';

  @override
  String get backupColComplications => 'Complications';

  @override
  String get backupColText => 'Description';

  @override
  String get backupUnitPerMinute => 'beats per minute';

  @override
  String get backupUnitKilogram => 'kg';

  @override
  String get backupChildUsual => 'Usual episode';

  @override
  String get backupChildCalming => 'What calms';

  @override
  String get backupChildFeeding => 'Feeding';

  @override
  String get backupChildNoStop => 'Not to be stopped suddenly';

  @override
  String get quickRecordTitle => 'Lock screen';

  @override
  String get quickRecordMoreHint => 'quick entry without opening the app';

  @override
  String get quickRecordUnavailable =>
      'Quick entry is not available in this version of the app.';

  @override
  String get quickRecordIntroTitle => 'One tap when an episode starts';

  @override
  String get quickRecordIntro =>
      'The start time is saved at once. You add the details later in the app. “Daily entry” is only in the large widget and opens the app.';

  @override
  String get quickRecordPreviewLabel =>
      'How it looks: a button for an episode and a button for the daily entry';

  @override
  String quickRecordChildNumber(int number) {
    return '$number';
  }

  @override
  String get quickRecordCheckHint =>
      'After a tap, look: the button lights up and says “Saved” with the start time of this episode, and the widget starts counting. If not, tap again. A locked phone sometimes ignores a tap, and a second tap does not make a second entry.';

  @override
  String get quickRecordUndoHint =>
      'Tapped by mistake? The widget has “Undo” for 5 minutes, and in the app you can delete the episode at any time. A second tap never undoes: it only shows that the entry is saved.';

  @override
  String get quickRecordPrivacy =>
      'Apart from the name of the app, no diagnosis, type of episode or number of records is shown there. While an episode is running, its start time is visible.';

  @override
  String get quickRecordShowNames => 'Show names';

  @override
  String get quickRecordShowNamesHint =>
      'Anyone holding the phone will see them, also when the diary is locked. When off, it shows only “1” and “2”.';

  @override
  String get quickRecordTileTitle => 'Button on the lock screen';

  @override
  String get quickRecordTileSteps =>
      'Swipe down from the top of the screen twice.\nTap the pencil or “Edit”.\nDrag “Episode now” up to the other buttons.';

  @override
  String get quickRecordTileHint =>
      'Also records while the phone is locked, if the phone allows these buttons then: swipe down and tap. “Saved” is lit for a few seconds, then the button is ready again.';

  @override
  String get quickRecordTileLate =>
      'If the app was force-stopped, the time may be up to half a minute late. You can correct it in the episode.';

  @override
  String get quickRecordTileAdd => 'Add the button';

  @override
  String get quickRecordWidgetTitle => 'Widget on the home screen';

  @override
  String get quickRecordWidgetSteps =>
      'Touch and hold an empty place on the home screen.\nTap “Widgets” and find “AHC Diary”.\nDrag the widget where you want it.';

  @override
  String get quickRecordWidgetHint =>
      'A wide widget has a button for each profile. On some tablets and phones with a newer Android it can also be added to the lock screen, from the phone settings.';

  @override
  String get quickRecordWidgetAdd => 'Add the widget';

  @override
  String get quickRecordAppleControlTitle => 'Button on the lock screen';

  @override
  String get quickRecordAppleControlSteps =>
      'Touch and hold the lock screen, then tap “Customise” and “Lock Screen”.\nRemove one of the two buttons at the bottom.\nTap the plus and choose “Episode now” from “AHC Diary”.';

  @override
  String get quickRecordAppleControlHint =>
      'Needs iOS 18 or later. It can also be added to Control Centre. The iPhone may ask to be unlocked first.';

  @override
  String get quickRecordAppleWidgetTitle => 'Widget';

  @override
  String get quickRecordAppleWidgetSteps =>
      'Lock screen: touch and hold it, tap “Customise” and then the place under the clock.\nHome screen: touch and hold an empty place, tap “Edit” and “Add Widget”.\nChoose “AHC Diary”.';

  @override
  String get quickRecordAppleWidgetHint =>
      'From iOS 17 it records once the iPhone is unlocked. On iOS 16 it opens the app and starts the entry. On iOS 15 there is no quick entry.';

  @override
  String get quickRecordAgainHint =>
      'If an episode has been running for more than an hour, a new tap is kept separately and the app asks whether it is a new one.';

  @override
  String get quickRecordRestartHint =>
      'After the phone restarts, unlock it once: until then the buttons do not record.';

  @override
  String get quickRecordButtonChildTitle => 'Who is the button for?';

  @override
  String get quickRecordButtonChildHint =>
      'The lock screen button and the small widget record for the one chosen here. Reminders and the choice on other screens do not change it.';

  @override
  String get quickRecordButtonChildMissing =>
      'Choose who the button is for. Until then a tap is saved and the app asks whose it is.';

  @override
  String quickRecordButtonChildItem(String label, String name) {
    return '$label: $name';
  }

  @override
  String quickRecordWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String get quickRecordDamagedTitle => 'Damaged quick entry';

  @override
  String quickRecordDamagedBody(String when) {
    return 'The entry from $when is damaged. The time is kept, but not whose it is.';
  }

  @override
  String get quickRecordFutureTitle => 'Is the time right?';

  @override
  String quickRecordFutureBody(String when) {
    return 'A quick entry has the time $when, but it may be wrong: the phone clock seems to have been changed.';
  }

  @override
  String get quickRecordFutureKeep => 'Keep this time';

  @override
  String quickRecordCancelledTitle(String when) {
    return 'Undone quick entry from $when. Bring it back?';
  }

  @override
  String get quickRecordCancelledRestore => 'Bring it back';

  @override
  String get quickRecordCancelledDelete => 'No, delete it';

  @override
  String get quickRecordRunningTitle => 'Is this a new episode?';

  @override
  String quickRecordRunningBody(String since, String when) {
    return 'The episode from $since is still open, and at $when you tapped “Episode now”.';
  }

  @override
  String get quickRecordRunningNew => 'New, the old one has ended';

  @override
  String get quickRecordRunningSame => 'Still the same one';

  @override
  String get quickRecordRunningHint =>
      'If it is new, the end of the old one stays unknown. You can correct it in its details.';

  @override
  String get quickRecordSameTitle => 'Is it the same episode?';

  @override
  String quickRecordSameBody(String since, String when) {
    return 'You tapped “Episode now” at $when, and there is an episode recorded from $since.';
  }

  @override
  String quickRecordSameHint(String when) {
    return 'If it is the same one, its start becomes $when.';
  }

  @override
  String get quickRecordSameYes => 'The same one';

  @override
  String get quickRecordSameNo => 'Different episodes';

  @override
  String quickRecordPendingTitle(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quick entries are waiting, the first from $when',
      one: '1 quick entry from $when is waiting',
    );
    return '$_temp0';
  }

  @override
  String get quickRecordPendingBody =>
      'It is saved on the phone, but not in the diary yet.';

  @override
  String quickRecordPendingUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quick entries are waiting',
      one: '1 quick entry is waiting',
    );
    return '$_temp0';
  }

  @override
  String quickRecordQuestionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count quick entries are waiting for an answer',
      one: '1 quick entry is waiting for an answer',
    );
    return '$_temp0';
  }

  @override
  String quickRecordQuestionsBody(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The first tap was at $when.',
      one: 'You tapped at $when.',
    );
    return '$_temp0';
  }

  @override
  String get quickRecordQuestionsOpen => 'Answer';

  @override
  String quickRecordUnassignedBody(String when) {
    return 'You tapped at $when, before it was chosen who the button is for.';
  }

  @override
  String quickRecordFutureCorrected(String when) {
    return 'It started at $when';
  }

  @override
  String get quickRecordFutureChoose => 'Choose the time';

  @override
  String get quickRecordFutureChooseTitle => 'When did it start?';

  @override
  String get quickRecordFutureDay => 'Day';

  @override
  String get quickRecordFutureHour => 'Time';

  @override
  String get quickRecordWaitingTitle => 'Whose episode is this?';

  @override
  String quickRecordWaitingBody(String when) {
    return 'There is a quick entry from $when whose profile is not in the diary.';
  }

  @override
  String get quickRecordWaitingUnreadable =>
      'One quick entry is damaged and its time cannot be read.';

  @override
  String quickRecordWaitingAssign(String name) {
    return 'Add to $name';
  }

  @override
  String get quickRecordDeleteTitle => 'Delete this quick entry?';

  @override
  String get quickRecordDeleteBody => 'It cannot be brought back.';

  @override
  String get moreTitle => 'More';

  @override
  String get moreEmergencyHint => 'for the 112 crew and the anaesthetist';

  @override
  String get moreReportHint => 'one page, to print or save as PDF';

  @override
  String get moreBackup => 'Backup, Excel and CSV';

  @override
  String get moreBackupHint => 'save and share';

  @override
  String get moreImportHint => 'from another phone or an old one';

  @override
  String get moreChildren => 'Profiles';

  @override
  String get moreChildrenHint => 'name and date of birth';

  @override
  String get moreSettingsHint => 'reminder, lock, language';

  @override
  String get moreLicenses => 'Licences';

  @override
  String get moreLicensesHint => 'fonts and open-source software';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackMoreHint => 'a problem, an idea or a question';

  @override
  String feedbackStopped(String date) {
    return 'The app stopped unexpectedly on $date.';
  }

  @override
  String feedbackScreenFailed(String date) {
    return 'A screen was not shown properly on $date.';
  }

  @override
  String get feedbackReviewQuestion => 'Shall we look at the details?';

  @override
  String get feedbackDecline => 'No, delete them';

  @override
  String get feedbackClearMessage => 'Clear the message';

  @override
  String get feedbackMessageCleared => 'The message has been cleared.';

  @override
  String get feedbackLongConfirm => 'Copy and open email';

  @override
  String get feedbackCopyDetails => 'Copy the details';

  @override
  String get feedbackStartupTitle => 'The app could not open';

  @override
  String get feedbackStartupKept => 'Nothing has been deleted.';

  @override
  String get feedbackStartupAdvice =>
      'Try again. If it does not help, do not uninstall the app: that would delete the diary. Copy the details and send them to us.';

  @override
  String feedbackStartupAdviceAddress(String address) {
    return 'Try again. If it does not help, do not uninstall the app: that would delete the diary. Copy the details and send them to $address.';
  }

  @override
  String get feedbackBrokenPart =>
      'This part was not shown. Open another screen or restart the app.';

  @override
  String feedbackDatabase(String date) {
    return 'The diary could not be opened on $date.';
  }

  @override
  String get feedbackErrorContinued =>
      'There was an error in the app, but it kept working.';

  @override
  String get feedbackRecordsSafe =>
      'What was already saved has not been deleted. Check your last entry.';

  @override
  String get feedbackDetailsLocal =>
      'The error details stay on this phone unless you choose to send them.';

  @override
  String get feedbackReview => 'Review';

  @override
  String get feedbackAbout => 'What is it about?';

  @override
  String get feedbackKindBug => 'Problem';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindQuestion => 'Question';

  @override
  String get feedbackMessage => 'Message';

  @override
  String get feedbackHintBug => 'What did you do, and what happened?';

  @override
  String get feedbackHintIdea => 'What is missing or in your way?';

  @override
  String get feedbackHintQuestion => 'What would you like to ask?';

  @override
  String get feedbackNoHealthData =>
      'Do not include names or health details, or attach a backup or screenshots of the diary.';

  @override
  String get feedbackNoHealthDataWhy => 'We do not need them to help you.';

  @override
  String get feedbackTechnical => 'Technical details';

  @override
  String get feedbackTechnicalHint =>
      'They help us find the problem. They contain nothing from the diary.';

  @override
  String get feedbackTechnicalAdd => 'Include';

  @override
  String get feedbackTechnicalSkip => 'Leave out';

  @override
  String get feedbackHide => 'Hide';

  @override
  String get feedbackPreview => 'See exactly what is sent';

  @override
  String feedbackLanguageAndText(String language, int percent) {
    return '$language, text size $percent %';
  }

  @override
  String feedbackSubject(String kind) {
    return 'AHC Diary: $kind';
  }

  @override
  String get feedbackOpenMail => 'Open in email';

  @override
  String get feedbackCopy => 'Copy the text';

  @override
  String get feedbackCopied => 'The text has been copied.';

  @override
  String get feedbackNothingSent =>
      'The app does not connect to the internet and never sends anything by itself. Your email app opens and you decide whether to send.';

  @override
  String get feedbackAddressHint => 'our address, tap to copy';

  @override
  String get feedbackAddressCopied => 'The address has been copied.';

  @override
  String get feedbackNoAddress =>
      'There is no feedback address yet. Choose the recipient yourself in your email app.';

  @override
  String get feedbackDelete => 'Delete the error details';

  @override
  String get feedbackDeleted => 'The error details have been deleted.';

  @override
  String get feedbackWriteMessage => 'Write a message.';

  @override
  String get feedbackLongTitle => 'The text is long';

  @override
  String get feedbackLongBody =>
      'It may not fit in the email. The whole text will be copied: paste it into the empty email that opens.';

  @override
  String get feedbackNoMailTitle => 'No email app was found';

  @override
  String get feedbackNoMailBody =>
      'You can copy the text and send it another way.';

  @override
  String feedbackNoMailBodyAddress(String address) {
    return 'You can copy the text and send it to $address another way, for example from a web page or a computer.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageBulgarian => 'Български';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemeSystem => 'As the phone';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsDaily => 'Daily entry reminder';

  @override
  String get settingsDailyTime => 'Reminder time';

  @override
  String get settingsDailyRepeat =>
      'If the entry is still empty, remind once more after an hour?';

  @override
  String get settingsDailyHint =>
      'Skipped if the day is already complete for all profiles. The lock screen shows the name of the app, but not who the diary is for.';

  @override
  String get settingsPreview => 'It will look like this:';

  @override
  String get settingsDoses => 'Medicine reminders';

  @override
  String get settingsDosesFrom =>
      'Times come from Treatment, where each one can be turned on or off.';

  @override
  String get settingsDosesEmpty => 'No medicines with a dose time.';

  @override
  String get settingsDosesChange => 'Change times';

  @override
  String get settingsDosesRepeat =>
      'If not ticked, remind once more after 30 minutes?';

  @override
  String get settingsDoseNames => 'Medicine name in the notification';

  @override
  String get settingsDoseNamesHidden => 'Hidden';

  @override
  String get settingsDoseNamesShown => 'Shown';

  @override
  String get settingsDoseNamesHint =>
      'Anyone who sees the phone can read the medicine name. The name in the profile is never shown.';

  @override
  String get settingsDosesHint =>
      'Medicines due at the same time share one notification. It goes away when the next dose of the same medicine comes. None is sent for doses already ticked. An unticked dose stays “no record”, not “missed”.';

  @override
  String get settingsNoticeDailyTitle => 'How was the day?';

  @override
  String get settingsNoticeDailyBody => 'Takes under a minute.';

  @override
  String get settingsNoticeFill => 'Fill in';

  @override
  String get settingsNoticeInHour => 'In 1 hour';

  @override
  String settingsNoticeDosesTitle(String time) {
    return '$time: time for a dose';
  }

  @override
  String settingsNoticeYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String settingsNoticeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products.',
      one: '1 product.',
    );
    return '$_temp0';
  }

  @override
  String settingsNoticeFamily(int count, int children) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products',
      one: '1 product',
    );
    String _temp1 = intl.Intl.pluralLogic(
      children,
      locale: localeName,
      other: '$children',
      two: 'two',
    );
    return '$_temp0 for $_temp1.';
  }

  @override
  String get settingsNoticeAllGiven => 'All given';

  @override
  String settingsNoticeMissedTitle(String time) {
    return 'The $time dose is not ticked';
  }

  @override
  String settingsNoticeMissedYesterday(String time) {
    return 'Yesterday\'s $time dose is not ticked';
  }

  @override
  String get settingsNoticeMissedBody => 'Open to check.';

  @override
  String settingsHourTitle(String time) {
    return 'Doses at $time';
  }

  @override
  String get settingsRemindersFailedToday =>
      'Do not rely on them until this is fixed.';

  @override
  String get settingsAlarmsWarning =>
      'A phone setting opens. If you turn it off later, the phone closes the app and removes the waiting reminders. Open the app again to set them.';

  @override
  String get settingsZoneApple =>
      'On iPhone, open the app after you change the time zone, so that the reminders move to the new local time.';

  @override
  String get settingsScreenshotsRefused =>
      'The phone did not accept this choice. Screenshots may still be possible. Open the app again and check here.';

  @override
  String get settingsPinForgotten => 'I forgot the PIN';

  @override
  String get settingsPinForgottenTitle => 'If you forgot the PIN';

  @override
  String get settingsPinForgottenIntact =>
      'The records are intact and nothing is deleted, but without the PIN they cannot be opened, not even by us. Take your time and try again.';

  @override
  String get settingsPinForgottenBackup =>
      'If you have a backup: first make sure that you have the file outside this phone and its password. Records added after the backup will be lost.';

  @override
  String get settingsPinForgottenReinstall =>
      'Then uninstall the app, install it again and choose “I have a backup from another phone”.';

  @override
  String get settingsPinForgottenNoBackup =>
      'If you have no backup, do not uninstall the app: that would delete the records for good.';

  @override
  String get settingsNoticeWeekdays =>
      'Monday Tuesday Wednesday Thursday Friday Saturday Sunday';

  @override
  String settingsNoticeOnDay(String day, String time) {
    return '$day, $time';
  }

  @override
  String settingsNoticeMissedOn(String when) {
    return 'Not ticked: $when';
  }

  @override
  String settingsNoticeUnclearTitle(String when) {
    return 'Not recorded: $when';
  }

  @override
  String get settingsNoticeUnclearBody =>
      'You tapped “Given” after the next dose was due. Open and tick the right one.';

  @override
  String get settingsNoticeDosesBody => 'Open to see the details.';

  @override
  String get settingsNoticeGiven => 'Given';

  @override
  String get settingsNoticeInMinutes => 'In 15 min';

  @override
  String get settingsNoticeResumeTitle => 'Reminders are about to stop';

  @override
  String get settingsNoticeResumeBody => 'Open the app so that they continue.';

  @override
  String get settingsChannelDaily => 'Daily entry';

  @override
  String get settingsChannelDoses => 'Doses';

  @override
  String get settingsAccessOff => 'Notifications are not allowed.';

  @override
  String get settingsAccessOffBody =>
      'No reminder will arrive until you allow them.';

  @override
  String get settingsAccessAllow => 'Allow notifications';

  @override
  String get settingsAccessPartly =>
      'Some notifications are turned off in the phone settings.';

  @override
  String get settingsAccessPartlyBody => 'Those reminders will not arrive.';

  @override
  String get settingsAccessOpen => 'Open';

  @override
  String get settingsAlarmsOff => 'Medicine reminders may be late.';

  @override
  String get settingsAlarmsOffBody =>
      'To save battery, the phone may delay them, sometimes by an hour or more. Allow exact alarms if the time matters.';

  @override
  String get settingsAlarmsAllow => 'Allow exact alarms';

  @override
  String get settingsRemindersFailed => 'The reminders could not be set.';

  @override
  String get settingsRemindersFailedBody =>
      'Close the app, open it again and check here.';

  @override
  String get settingsDoseUnsaved =>
      'A dose you marked from a notification is not saved yet. Check the doses for the day.';

  @override
  String get settingsArchiveUnreadable =>
      'The other app did not hand over the file. Save it on the phone and pick it from “Import”.';

  @override
  String get settingsArchiveWhose => 'Whose diary is in this backup?';

  @override
  String get settingsArchiveOwn => 'My profile';

  @override
  String get settingsArchivePatient => 'A patient\'s, I am a doctor';

  @override
  String get settingsArchiveWaiting => 'A backup is waiting';

  @override
  String get settingsArchiveWaitingBody =>
      'You opened it from another app. Nothing is imported until you review it.';

  @override
  String get settingsArchiveReview => 'Review';

  @override
  String get settingsArchiveDiscard => 'Do not import';

  @override
  String get settingsArchiveCopying => 'Opening the file…';

  @override
  String get settingsArchiveLater => 'The backup is waiting in Today.';

  @override
  String get settingsBackup => 'Backup reminder';

  @override
  String get settingsBackupHint =>
      'At most one notification per period, and none if every profile has a recent backup. Without a backup the records are only on this phone.';

  @override
  String settingsBackupWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get settingsBackupEvery => 'How many weeks after the last backup?';

  @override
  String get settingsNoticeBackupTitle => 'A good time for a backup';

  @override
  String get settingsNoticeBackupBody =>
      'It keeps the diary if the phone is lost.';

  @override
  String get settingsChannelBackup => 'Backup';

  @override
  String get settingsLock => 'Fingerprint or face unlock';

  @override
  String get settingsLockHint =>
      'The diary asks for your fingerprint, face or phone code when you open it and when you come back to it.';

  @override
  String get settingsLockPinHint =>
      'The diary asks for your own PIN when you open it and when you come back to it.';

  @override
  String get settingsLockNone => 'This phone has no screen lock.';

  @override
  String get settingsLockNoneBody =>
      'Anyone who picks it up can open the diary. The best protection is to set a lock in the phone settings. You can also choose a PIN just for the diary.';

  @override
  String get settingsLockEmergency =>
      'Open the emergency card without unlocking?';

  @override
  String get settingsLockEmergencyHint =>
      'Without unlocking, anyone holding the phone will see the whole card of every profile: name, date of birth, weight, diagnosis and genetic variant, allergies, risks, contact phones, treatment, recently given medicines and whatever you wrote in it.';

  @override
  String get settingsLockedTitle => 'The diary is locked';

  @override
  String get settingsLockedBody => 'Unlock it to continue.';

  @override
  String get settingsLockRefused =>
      'The phone did not confirm that it is you. Try again, or lock and unlock the phone first.';

  @override
  String get settingsLockStorage =>
      'The secure storage of this phone did not respond. Your records are not deleted.';

  @override
  String get settingsUnlock => 'Unlock';

  @override
  String get settingsUnlockTitle => 'AHC Diary';

  @override
  String get settingsUnlockReason => 'Confirm that it is you';

  @override
  String get settingsPinTitle => 'PIN for the diary';

  @override
  String get settingsPinChoose => 'Choose a PIN';

  @override
  String get settingsPinChange => 'Change the PIN';

  @override
  String get settingsPinRemove => 'Remove the PIN';

  @override
  String get settingsPinToDevice => 'Use the phone lock instead';

  @override
  String get settingsPinEnter => 'Enter your PIN.';

  @override
  String get settingsPinCurrent => 'Current PIN';

  @override
  String get settingsPinNew => 'Choose 6 digits';

  @override
  String get settingsPinRepeat => 'Enter them once more';

  @override
  String get settingsPinDifferent => 'The two PINs are different. Start again.';

  @override
  String get settingsPinSaved => 'The PIN is set.';

  @override
  String get settingsPinErase => 'Delete the last digit';

  @override
  String get settingsPinWrong => 'Wrong PIN. Try again.';

  @override
  String get settingsPinForgot => 'A forgotten PIN cannot be recovered.';

  @override
  String get settingsPinForgotBody =>
      'The records stay on the phone and nothing is deleted, but you will not be able to open the diary. You would have to start again from a backup, so make one now and write the PIN down somewhere safe.';

  @override
  String get settingsPinBetter =>
      'A screen lock set in the phone settings protects everything on the phone and needs no separate PIN.';

  @override
  String get settingsPinBackup => 'Make a backup';

  @override
  String get settingsPinContinue => 'Continue';

  @override
  String get settingsScreenshots => 'Allow screenshots';

  @override
  String get settingsScreenshotsHint =>
      'When they are off, the phone does not let the diary be photographed or recorded from the screen. In the list of open apps the content is always covered.';

  @override
  String get settingsFactors => 'Factors shown';

  @override
  String get settingsFactorsHint =>
      'Pick only the factors that matter and add your own. That keeps the daily entry short.';

  @override
  String get settingsFactorsPageHint =>
      'Tap to show or hide a factor in the daily entry.';

  @override
  String get settingsFactorsOwn => 'Your own';

  @override
  String get settingsFactorName => 'New factor';

  @override
  String get settingsFactorAdd => 'Add';

  @override
  String get settingsFactorsKept =>
      'A hidden factor stays in the days where you marked it and in the reports.';

  @override
  String get settingsAbout => 'About the app';

  @override
  String get settingsAboutHint => 'what it is not, author, license';

  @override
  String get settingsAboutWhat =>
      'An offline diary for people with alternating hemiplegia and their families. You write down what happens and show it to the doctor.';

  @override
  String get settingsAboutNotDevice => 'Not a medical device';

  @override
  String get settingsAboutNotDeviceBody =>
      'This app is not a medical device and does not diagnose, treat, cure, or prevent any medical condition. It does not judge whether a treatment works and does not calculate doses.';

  @override
  String get settingsAboutDoctor =>
      'It does not replace the doctor. Discuss every change in treatment with the doctor. In an emergency, follow the doctor\'s plan and call 112 or your local emergency number.';

  @override
  String get settingsAboutData => 'The data stay on this phone';

  @override
  String get settingsAboutDataBody =>
      'There is no account and no server. If the phone is lost, only a backup you have made brings the records back.';

  @override
  String get settingsAboutQuestions => 'When you write to us with a question';

  @override
  String get settingsAboutQuestionsBody =>
      'Do not send names, photos, videos, reports, backups or passwords. Describe what you tapped and what the screen said. A screenshot can show health data: check it first.';

  @override
  String get settingsAboutAuthor => 'Author and license';

  @override
  String get settingsAboutSource => 'Source code';

  @override
  String get settingsAboutSourceHint => 'On GitHub. Opens the phone’s browser.';

  @override
  String get settingsNoBrowserTitle => 'No browser was found';

  @override
  String settingsNoBrowserBody(String address) {
    return 'The source code is at $address. You can copy the address and open it on another device.';
  }

  @override
  String get settingsCopyAddress => 'Copy the address';

  @override
  String get settingsAboutAuthorName =>
      'Anton Katsarov and the other authors of AHC Diary, 2026.';

  @override
  String get settingsAboutLicense =>
      'Free software under the GNU General Public License, version 3 or later, with an additional permission for application stores. You may use, study, share and change it.';

  @override
  String get settingsAboutWarranty =>
      'It comes with absolutely no warranty. The full text is under Licenses.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyHint => 'where the data are and who sees them';

  @override
  String get settingsPrivacyShort => 'In short';

  @override
  String get settingsPrivacyShortBody =>
      'We collect nothing. The app has no server, account, advertising or analytics and sends nothing by itself. The released Android version has no internet permission.';

  @override
  String get settingsPrivacyWhat => 'What you enter';

  @override
  String get settingsPrivacyWhatBody =>
      'In the profile: name, date of birth, genetic variant and an emergency card with allergies, risks and contact phone numbers. Health records: episodes with what was given and videos, daily entries and factors, treatment, doses and photos of medicine packages, measurements, symptoms and side effects, skills, tests, procedures and doctor visits. The history of corrections is kept too: what the record said, when it was changed and by whom. If you import a backup from someone else, their records are here as well; in doctor mode these are the patients\' records. Enter only what you need.';

  @override
  String get settingsPrivacyWhere => 'Where it is kept';

  @override
  String get settingsPrivacyWhereBody =>
      'In an encrypted database on this phone. The key is in the secure storage of the phone. The unlock only hides the screens; it does not change the encryption.';

  @override
  String get settingsPrivacySettingsFile =>
      'Some things are outside the database, in files that are not encrypted. The settings hold the language, appearance, reminders and their times, the lock, the choices for screenshots and the quick record, the emergency number, the name of the person making backups (and names used before on this phone), internal numbers of this phone and of the profiles, when the last backup was made, and up to when records from other phones were imported. Kept separately are taps on a notification or on the quick record button and snoozed reminders, with only the day, the time and internal numbers, until they are processed; for two days, the dose times you were already told are not ticked; and what that button shows: when a running episode started, the profiles\' internal numbers and colours and, only if you allow it, their names. There are no other health records in these files.';

  @override
  String get settingsPrivacyTemporary =>
      'Some copies are for a short time in the app\'s private temporary folder and are not encrypted: a video while it is recorded, waiting to be saved or watched; a photo while it is taken or viewed; and the PDF, Excel and CSV files you share or save. Shared files are deleted about 10 minutes later, the others right after use. If the app stops before that, they are deleted the next time it opens.';

  @override
  String get settingsPrivacyCloud =>
      'The app is excluded from the phone\'s cloud backup. On iPhone the system treats this as a request, but without the key a copy cannot be read.';

  @override
  String get settingsPrivacyLeaves => 'When data leave the phone';

  @override
  String get settingsPrivacyLeavesBody =>
      'Only when you save, print or share a backup, report or table. From then on, whoever receives the file and the app you send it with are responsible for it.';

  @override
  String get settingsPrivacyPlainFiles =>
      'Backups are encrypted with your password. PDF, Excel and CSV files are not encrypted.';

  @override
  String get settingsPrivacyErrors => 'Error descriptions';

  @override
  String get settingsPrivacyErrorsBody =>
      'The last three error descriptions are kept only on this phone, in an unencrypted file: the date, the type and place of the error in the code, the app version, the phone model and system, the language and the text size. There is nothing from the diary in them, and they do not enter backups. They leave the phone only if you send them from Feedback, and you can delete them there.';

  @override
  String get settingsPrivacyFeedback =>
      'Feedback opens a letter in your own mail app, and only you can send it. We receive only what you send, together with your email address, and use it only to reply and fix the problem.';

  @override
  String get settingsPrivacyUndo =>
      'After an import, the app keeps an encrypted copy of what the import changed, so that you can undo it. A backup opened from another app is copied for a short time to an internal folder, and the copy is deleted once the file is read or you decline. Nothing is imported that way until you review the file and confirm.';

  @override
  String get settingsPrivacyPin =>
      'If you choose your own PIN, the PIN itself is not kept: the phone\'s secure storage holds only a value used to check it and the number of wrong attempts.';

  @override
  String get settingsPrivacyAccessVibration =>
      'Vibration (Android): for the notifications.';

  @override
  String get settingsPrivacyVideo =>
      'Videos of episodes and photos of medicine packages are kept in encrypted files in the app, not in the phone\'s gallery. They enter a backup only if you choose.';

  @override
  String get settingsPrivacyAccessCamera =>
      'Camera: when you record a video of an episode or photograph a medicine package. Microphone: only for the video. Optional.';

  @override
  String get settingsPrivacyNotices => 'Notifications';

  @override
  String get settingsPrivacyNoticesBody =>
      'They never contain a person\'s name, and the condition shows only in the name of the app, “AHC Diary”. The phone keeps the waiting notifications outside the encrypted database: with the times and internal numbers. The medicine name is in them only if you allow it.';

  @override
  String get settingsPrivacyAccess => 'Permissions';

  @override
  String get settingsPrivacyAccessNotices =>
      'Notifications: for the reminders. Everything else works without them.';

  @override
  String get settingsPrivacyAccessAlarms =>
      'Exact alarms (Android): so that medicine reminders come on time. Optional. Without them a reminder may be late, sometimes by an hour or more.';

  @override
  String get settingsPrivacyAccessRestart =>
      'Start after a restart (Android): to set the reminders again.';

  @override
  String get settingsPrivacyAccessUnlock =>
      'Fingerprint, face or phone code: the phone does the check and tells the app only yes or no.';

  @override
  String get settingsPrivacyDelete => 'Deleting';

  @override
  String get settingsPrivacyDeleteBody =>
      '“Delete profile” removes the profile and all its records from this phone for good. Only a mark with an internal number and the time stays, so that an old backup does not bring the profile back. A single deleted entry disappears from the screens, but stays in full, marked as deleted, on this phone and in encrypted backups. So do the earlier versions of corrected entries. Whoever has a backup and its password gets them too, for example a family member or a doctor. Only an episode moved to another profile leaves nothing behind. Uninstalling the app removes the diary from this phone. On iPhone the database key and the PIN may stay in the phone\'s secure storage; without the diary the key opens nothing, and the PIN is erased when a new diary starts. Files you have already saved or shared, and copies on other phones, are not affected.';

  @override
  String get settingsPrivacyLimits => 'What it cannot protect';

  @override
  String get settingsPrivacyLimitsBody =>
      'A phone with malicious software, an unlocked phone in someone else\'s hands when the diary lock is off, and a backup whose password someone knows. The print preview is a window of Android and can stay visible from the recent apps until you close it. Close it before you hand the phone to someone.';

  @override
  String get settingsPrintOpen =>
      'Close the print preview before you hand the phone to someone: the diary lock does not cover it.';

  @override
  String get settingsPrivacyDate => 'Last changed: 23 December 2026.';

  @override
  String settingsFactorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are shown',
      one: '1 is shown',
      zero: 'none is shown',
    );
    return '$_temp0';
  }

  @override
  String settingsFactorsTitle(String name) {
    return 'Factors: $name';
  }

  @override
  String settingsFactorAdded(String name) {
    return 'Added: $name.';
  }

  @override
  String settingsPinEntered(int count, int total) {
    return '$count of $total digits entered';
  }

  @override
  String settingsPinWait(String time) {
    return 'Too many wrong attempts. Nothing is deleted. You can try again at $time.';
  }

  @override
  String settingsAboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get childWelcomeTitle => 'Welcome';

  @override
  String get childWelcomeAdd => 'Add a profile to get started';

  @override
  String get childWelcomeBody =>
      'A name and date of birth are enough. Everything stays on this phone, with no account and no internet.';

  @override
  String get childHaveArchive => 'I have a backup from another phone';

  @override
  String get childWelcomeNotice =>
      'The diary records and shows what you enter. It does not diagnose and does not replace your doctor.';

  @override
  String get childEdit => 'Edit';

  @override
  String get childListHint =>
      'With one profile, Today shows no selector at the top. It appears when you add a second one.';

  @override
  String get childVariant => 'Genetic variant';

  @override
  String get childVariantOptional => 'optional';

  @override
  String get childFormHint =>
      'A name and date of birth are enough. Risks, allergies and contacts go in the emergency card when you have time.';

  @override
  String get childDelete => 'Delete profile';

  @override
  String get childDeleteTitle =>
      'Delete this profile and all its records from this phone?';

  @override
  String get childDeleteBody => 'This cannot be undone. Make a backup first.';

  @override
  String get childDeleteRunning =>
      'An episode is running in this profile. It will be deleted too.';

  @override
  String get childDeleteBackup => 'Make a backup';

  @override
  String get childDeleteForever => 'Delete permanently';

  @override
  String get childDeleted => 'The profile and its records have been deleted.';

  @override
  String get childDeleteError =>
      'The profile was not deleted. Please try again.';

  @override
  String get childAdded => 'The profile has been added.';

  @override
  String get childUndoHasRecords =>
      'The profile already has records or changes and was kept. To remove it, use “Profiles”.';

  @override
  String get childSaved => 'Saved.';

  @override
  String get childVariantExample => 'e.g. ATP1A3, D801N';

  @override
  String get childListTitle => 'Profiles';

  @override
  String get childAdd => 'Add a profile';

  @override
  String get childAddTitle => 'New profile';

  @override
  String get childEditTitle => 'Profile details';

  @override
  String get childName => 'Name';

  @override
  String get childBirthDate => 'Date of birth';

  @override
  String get childNameMissing => 'Enter the name.';

  @override
  String get childBirthDay => 'Day';

  @override
  String get childBirthMonth => 'Month';

  @override
  String get childBirthYear => 'Year';

  @override
  String get childBirthDateHint => 'In numbers, the year with four digits.';

  @override
  String get childBirthDateInvalid =>
      'There is no such date, it is in the future, or it is more than 120 years ago.';

  @override
  String get childBirthDateMissing => 'Enter the day, month and year of birth.';

  @override
  String get childPrivacy =>
      'The name stays on this phone. It is never shown in notifications.';

  @override
  String get childNone => 'No profiles added yet.';

  @override
  String get childSwitcher => 'Profile';

  @override
  String get childDiscardTitle => 'Leave without saving?';

  @override
  String get childDiscardBody => 'What you changed here will be lost.';

  @override
  String get childDiscardLeave => 'Leave';

  @override
  String get childDiscardStay => 'Keep editing';

  @override
  String get databaseMissingTitle => 'The diary was not found';

  @override
  String get databaseMissingBody =>
      'A diary has been kept on this phone, but its file is not here now. The app has not deleted it.';

  @override
  String get databaseMissingAdvice =>
      'Restart the phone and try again. If you have a backup, import it. A new diary starts empty.';

  @override
  String get databaseMissingImport => 'Import a backup';

  @override
  String get databaseMissingNew => 'Start a new diary';

  @override
  String get databaseMissingNewTitle => 'Start an empty diary?';

  @override
  String get databaseMissingNewBody =>
      'If the old file turns up later, the app will no longer use it.';

  @override
  String get databaseErrorFull =>
      'There is no free space on the phone. Free up some space and try again.';

  @override
  String get databaseErrorRead =>
      'The phone could not read or write the diary file.';

  @override
  String get databaseErrorTitle => 'The diary could not be opened';

  @override
  String get databaseErrorKept =>
      'The app has not deleted or overwritten anything. The diary file is still on this phone.';

  @override
  String get databaseErrorFeedback => 'Write to us about this';

  @override
  String get databaseErrorKeyMissing =>
      'The key that unlocks the diary is missing from the secure storage of this phone.';

  @override
  String get databaseErrorKeyUnavailable =>
      'The secure storage of this phone did not respond. Unlock the phone and try again.';

  @override
  String get databaseErrorCannotRead =>
      'The diary file cannot be read with the saved key.';

  @override
  String get databaseErrorNoEncryption =>
      'Encryption is not available in this version of the app, so the diary was not opened.';

  @override
  String get databaseErrorOther =>
      'An unexpected error occurred while opening the diary.';

  @override
  String get databaseErrorAdvice =>
      'Do not uninstall the app: that would delete the records. Restart the phone and try again.';

  @override
  String get childEpisodeRunning => 'episode in progress';

  @override
  String get dayStatusDiffers => 'The answers differ';

  @override
  String dayStatusWho(String who, String answer) {
    return '$who: $answer';
  }

  @override
  String get dayStatusYou => 'You';

  @override
  String get dayStatusOther => 'Another phone';

  @override
  String get dayStatusChoose =>
      'Choose which one stays. The other answer is kept in its own entry.';

  @override
  String dayStatusDecided(String answer) {
    return 'You have chosen: $answer.';
  }

  @override
  String dayStatusKeep(String answer) {
    return 'Keep “$answer”';
  }

  @override
  String get dayLaneOther => 'Seizure, other';

  @override
  String get dayLanesEmpty => 'No recorded episodes';

  @override
  String dayLanesAbout(String value) {
    return 'about $value';
  }

  @override
  String get dayLanesUnknownEnd => 'end time unknown';

  @override
  String dayLanesItem(String type, String time, String duration) {
    return '$type, $time, $duration';
  }

  @override
  String get bodyLabel => 'Affected body parts';

  @override
  String get bodyLeftMark => 'left';

  @override
  String get bodyRightMark => 'right';

  @override
  String get bodyFrontHint =>
      'The figure faces you: left and right are the person\'s own, not yours.';

  @override
  String get bodyLeftSide => 'Left side';

  @override
  String get bodyRightSide => 'Right side';

  @override
  String get bodyBothSides => 'Both sides';

  @override
  String get bodyNotRecorded => 'body part not recorded';

  @override
  String get enumEpisodePlegia => 'Plegia';

  @override
  String get enumEpisodeDystonia => 'Dystonia';

  @override
  String get enumEpisodeMixed => 'Mixed';

  @override
  String get enumEpisodeSeizure => 'Seizure';

  @override
  String get enumEpisodeEyes => 'Eyes';

  @override
  String get enumEpisodeUnknown => 'Not sure';

  @override
  String get enumEpisodeOther => 'Other';

  @override
  String get enumEpisodePlegiaHint => 'floppy, weak';

  @override
  String get enumEpisodeDystoniaHint => 'stiff, twisted';

  @override
  String get enumEpisodeMixedHint => 'both';

  @override
  String get enumEpisodeSeizureHint => 'jerking, unresponsive';

  @override
  String get enumEpisodeEyesHint => 'flickering, darting';

  @override
  String get enumEpisodeUnknownHint => 'decide later';

  @override
  String get enumSeverityMild => 'Mild';

  @override
  String get enumSeverityModerate => 'Moderate';

  @override
  String get enumSeveritySevere => 'Severe';

  @override
  String get enumSeverityCannotTell => 'Can\'t tell';

  @override
  String get enumSeverityMildHint => 'can do some usual things';

  @override
  String get enumSeverityModerateHint =>
      'stops, but swallows and can be calmed';

  @override
  String get enumSeveritySevereHint =>
      'can\'t swallow or speak, or severe pain';

  @override
  String get enumBodyFace => 'face';

  @override
  String get enumBodyRightArm => 'right arm';

  @override
  String get enumBodyLeftArm => 'left arm';

  @override
  String get enumBodyTrunk => 'trunk';

  @override
  String get enumBodyRightLeg => 'right leg';

  @override
  String get enumBodyLeftLeg => 'left leg';

  @override
  String get enumStateWeakness => 'Weakness through the day';

  @override
  String get enumStateStiffness => 'Stiffness through the day';

  @override
  String get enumGradeNone => 'None';

  @override
  String get enumGradeMild => 'Mild';

  @override
  String get enumGradeModerate => 'Moderate';

  @override
  String get enumGradeSevere => 'Severe';

  @override
  String get enumGradeMildHint => 'moves, but weaker';

  @override
  String get enumGradeModerateHint => 'hard to use it';

  @override
  String get enumGradeSevereHint => 'can\'t use it';

  @override
  String get enumDayPartMorning => 'Morning';

  @override
  String get enumDayPartAfternoon => 'Afternoon';

  @override
  String get enumDayPartEvening => 'Evening';

  @override
  String get enumDayPartAll => 'All day';

  @override
  String get enumOverallMuchWorse => 'Much worse';

  @override
  String get enumOverallWorse => 'Worse';

  @override
  String get enumOverallSlightlyWorse => 'A little worse';

  @override
  String get enumOverallUsual => 'Usual';

  @override
  String get enumOverallSlightlyBetter => 'A little better';

  @override
  String get enumOverallBetter => 'Better';

  @override
  String get enumOverallMuchBetter => 'Much better';

  @override
  String get enumLevelWorse => 'Worse';

  @override
  String get enumLevelUsual => 'Usual';

  @override
  String get enumLevelBetter => 'Better';

  @override
  String get enumFactorWater => 'Bath, water';

  @override
  String get enumFactorEmotion => 'Excitement, stress';

  @override
  String get enumFactorTemperature => 'Hot or cold';

  @override
  String get enumFactorExertion => 'Exertion';

  @override
  String get enumFactorTiredness => 'Tired, little sleep';

  @override
  String get enumFactorLight => 'Bright light';

  @override
  String get enumFactorIllness => 'Illness, fever';

  @override
  String get enumFactorTravel => 'Travel, change';

  @override
  String get enumFactorFood => 'Food, missed meal';

  @override
  String get enumFactorNoise => 'Noise, crowds';

  @override
  String get enumFactorMedicineOrProcedure => 'New medicine or procedure';

  @override
  String get enumFactorPainOrConstipation => 'Pain or constipation';

  @override
  String get enumFactorRoutineChange => 'Change of routine';

  @override
  String get enumFactorMenstruation => 'Menstruation';

  @override
  String get enumFactorAlcohol => 'Alcohol';

  @override
  String get enumIntakeGiven => 'Given';

  @override
  String get enumIntakePartly => 'Partly';

  @override
  String get enumIntakeMissed => 'Missed';

  @override
  String get enumIntakeVomited => 'Vomited';

  @override
  String get enumIntakeLater => 'Later';

  @override
  String get enumIntakeUnknown => 'Not sure';

  @override
  String get enumCategoryMedicine => 'Medicine';

  @override
  String get enumCategorySupplement => 'Supplement';

  @override
  String get enumCategoryCbd => 'CBD, oil';

  @override
  String get enumCategoryDiet => 'Diet, food';

  @override
  String get enumCategoryOxygen => 'Oxygen';

  @override
  String get enumCategoryMeasure => 'Other measure';

  @override
  String get enumCategoryOther => 'Other';

  @override
  String get enumUnitMg => 'mg';

  @override
  String get enumUnitMl => 'ml';

  @override
  String get enumUnitMcg => 'µg';

  @override
  String get enumUnitG => 'g';

  @override
  String get enumUnitIu => 'IU';

  @override
  String get enumUnitDrops => 'drops';

  @override
  String get enumUnitTablets => 'tabs.';

  @override
  String get enumUnitCapsules => 'caps.';

  @override
  String get enumRouteMouth => 'by mouth';

  @override
  String get enumRouteCheek => 'in the cheek (buccal)';

  @override
  String get enumRouteNose => 'in the nose (nasal)';

  @override
  String get enumRouteRectal => 'rectal';

  @override
  String get enumRouteTube => 'by feeding tube';

  @override
  String get enumRouteInhaled => 'inhaled';

  @override
  String get enumRouteOther => 'other';

  @override
  String get enumChangeStarted => 'started';

  @override
  String get enumChangeStopped => 'stopped';

  @override
  String get enumChangeDose => 'new dose';

  @override
  String get enumChangeTime => 'new time';

  @override
  String get enumChangeDays => 'new days';

  @override
  String get enumBeforeNothing => 'Nothing special';

  @override
  String get enumBeforeUnknown => 'Not sure';

  @override
  String get enumEndExact => 'Exact end';

  @override
  String get enumEndApproximate => 'Approximate end';

  @override
  String get enumEndUnknown => 'End not seen';

  @override
  String get enumPlaceHome => 'At home';

  @override
  String get enumPlaceAway => 'Away from home';

  @override
  String get enumOriginOwn => 'My profile';

  @override
  String get enumOriginPatient => 'Patient';

  @override
  String get enumObservationTemperature => 'Temperature';

  @override
  String get enumObservationOxygenSaturation => 'Oxygen saturation';

  @override
  String get enumObservationPulse => 'Pulse';

  @override
  String get enumObservationWeight => 'Weight';

  @override
  String get enumObservationSymptom => 'Symptom or side effect';

  @override
  String get enumObservationSkillLost => 'Lost skill';

  @override
  String get enumObservationSkillGained => 'New skill';

  @override
  String get enumObservationProcedure => 'Procedure or anaesthesia';

  @override
  String get enumObservationEcg => 'ECG';

  @override
  String get enumObservationEeg => 'EEG';

  @override
  String get enumObservationVisit => 'Doctor\'s visit';

  @override
  String get enumObservationOther => 'Other';

  @override
  String get enumAttachmentVideo => 'Video';

  @override
  String get enumAttachmentPhoto => 'Photo';

  @override
  String get enumChangeOther => 'other change';

  @override
  String get setupTitle => 'Setup';

  @override
  String setupStep(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get setupProfileHint =>
      'Once you save it, the diary is ready. A few short steps follow and each can be skipped.';

  @override
  String get setupSaveContinue => 'Save and continue';

  @override
  String get setupSaveStart => 'Save and set up step by step';

  @override
  String get setupStart => 'Set up step by step';

  @override
  String get setupFinishTitle => 'Finish the setup';

  @override
  String get setupFinishHint => 'step by step';

  @override
  String setupFinishBody(String step) {
    return 'Next: $step. What you have entered so far is saved.';
  }

  @override
  String get setupResume => 'Continue';

  @override
  String get setupHide => 'Do not show again';

  @override
  String get setupHidden => 'It stays in “More”.';

  @override
  String get setupLater => 'Finish later';

  @override
  String get setupNext => 'Next';

  @override
  String get setupSkip => 'Skip';

  @override
  String get setupTreatment => 'Treatment taken regularly';

  @override
  String get setupTreatmentBody =>
      'Medicines, supplements, CBD oil, diet. Add them one by one, exactly as prescribed. Doses are then marked with one tap in “Today”.';

  @override
  String get setupAdd => 'Add';

  @override
  String get setupAddMore => 'Add another';

  @override
  String get setupTakesNothing => 'Takes nothing';

  @override
  String get setupTakesNothingMarked => 'Answered: takes nothing.';

  @override
  String get setupAnswerLater => 'Later';

  @override
  String get setupReminders => 'Dose reminders';

  @override
  String get setupRemindersBody =>
      'The reminder comes at the times you entered. The dose can be marked right from the notification.';

  @override
  String get setupAccessWhy => 'A reminder needs permission from the phone.';

  @override
  String get setupAccessHow =>
      'After you tap, the phone asks whether the app may show notifications. They are only for reminders; there are no ads.';

  @override
  String get setupNamesHidden =>
      'The name of the medicine is not shown in the notification unless you allow it in “Settings”.';

  @override
  String get setupEpisode => 'During an episode';

  @override
  String get setupEpisodeBody =>
      'Enter only what the doctor has prescribed for an episode. It appears as a button during the episode and on the emergency card. The app does not suggest a medicine, a dose or when to give it.';

  @override
  String get setupEpisodePlan => 'From the doctor\'s plan';

  @override
  String get setupPhones => 'Phone numbers for the emergency card';

  @override
  String get setupPhonesNone => 'No phone numbers entered yet.';

  @override
  String get setupPhonesEdit => 'Add or change a phone number';

  @override
  String get setupDetails => 'What else to track';

  @override
  String get setupDetailsBody =>
      'Episodes, the daily entry and the treatment are already tracked. This is optional. Turn on only what you need: fewer fields are easier to fill in.';

  @override
  String setupDetailsCount(int count, int total) {
    return '$count of $total';
  }

  @override
  String get setupDetailsChoose => 'Choose one by one';

  @override
  String get setupDetailsTreatment =>
      'The fields for the treatment are there too: dosage form, drops in 1 ml, expiry date, who gave the dose, a photo.';

  @override
  String get setupGroupEffects => 'Side effects and skills';

  @override
  String get setupGroupEffectsHint => 'what you noticed and since when';

  @override
  String get setupGroupWellbeing => 'Tiredness, pain and falls';

  @override
  String get setupGroupWellbeingHint => 'questions in the daily entry';

  @override
  String get setupGroupEating => 'Eating and digestion';

  @override
  String get setupGroupEatingHint => 'choking, vomiting and bowel movements';

  @override
  String get setupGroupMeasurements => 'Measurements with a device';

  @override
  String get setupGroupMeasurementsHint =>
      'temperature, saturation, pulse and weight';

  @override
  String get setupGroupVisits => 'Visits and tests';

  @override
  String get setupGroupVisitsHint => 'doctor visits, ECG and EEG, procedures';

  @override
  String get setupGroupEpisodes => 'More about episodes';

  @override
  String get setupGroupEpisodesHint =>
      'response, colour, breathing, where it happened and more';

  @override
  String get setupDailyBody =>
      'The daily entry takes under a minute. With it, reports show the calm days too, not only the episodes.';

  @override
  String get setupQuick => 'Quick entry from the lock screen';

  @override
  String get setupQuickBody =>
      'An episode is recorded with one tap, without looking for the app. Details are added later.';

  @override
  String get setupData => 'Keeping the data safe';

  @override
  String get setupDataBody =>
      'The records are only on this phone. There is no account and nothing is sent. If the phone breaks or is lost, they can only come back from a backup: it is made from “More”.';

  @override
  String get setupDone => 'Done';

  @override
  String get setupDoneBody =>
      'The diary is ready. Everything can be changed at any time.';

  @override
  String get setupToToday => 'Go to “Today”';

  @override
  String get setupNotSet => 'not set up';

  @override
  String setupEntered(int count) {
    return 'entered: $count';
  }

  @override
  String setupPhonesCount(int count) {
    return 'phone numbers: $count';
  }

  @override
  String setupOnCount(int count) {
    return 'turned on: $count';
  }

  @override
  String get setupTakesNothingAnswer => 'takes nothing, as you answered';

  @override
  String get setupOn => 'turned on';

  @override
  String get setupNoAccess => 'notifications are not allowed';

  @override
  String setupDailyAt(String time) {
    return 'every day at $time';
  }

  @override
  String get setupQuickCheck => 'check that it shows on the screen';

  @override
  String get setupLockOn => 'the lock is on';

  @override
  String get setupBackupOn => 'there is a backup reminder';

  @override
  String setupWhere(String place) {
    return 'Where: $place';
  }

  @override
  String get setupInTreatment => '“Treatment”';

  @override
  String get setupInSettings => '“More”, “Settings”';

  @override
  String get setupInEpisode => '“Treatment” and “Emergency card”';

  @override
  String get setupInDetails => '“More”, “Details”';

  @override
  String get setupInQuick => '“More”, “Lock screen”';

  @override
  String get setupInData => '“More”, “Settings” and “Backup”';

  @override
  String get detailsTemperatureHint =>
      'if you take it during illness or an episode';

  @override
  String get detailsPulseHint => 'if you have a device';

  @override
  String get detailsWeightHint => 'also shown on the emergency card';

  @override
  String get detailsFatigueHint => 'how strong it was during the day';

  @override
  String get detailsPainHint => 'how strong it was during the day';

  @override
  String get detailsFallsHint => 'number for the day';

  @override
  String get detailsBowelMovementHint => 'whether it happened during the day';

  @override
  String get detailsVomitingHint => 'whether it happened during the day';

  @override
  String get detailsFormHint => 'tablets, drops, solution and others';

  @override
  String get detailsExpiresHint => 'for each product in the treatment';

  @override
  String get detailsMissedReasonHint => 'the reason stays with the dose';

  @override
  String get detailsGivenByHint => 'if several people give the medicines';

  @override
  String get detailsEpisodeRespondsHint =>
      'whether there is a response during the episode';

  @override
  String get detailsEpisodeColourChangeHint => 'of the skin or lips';

  @override
  String get detailsEpisodeBreathingPauseHint => 'whether breathing stopped';

  @override
  String get detailsEpisodeStridorHint =>
      'noise on breathing in during the episode';

  @override
  String get detailsEpisodeSwallowingHint =>
      'separately from trouble breathing';

  @override
  String get detailsEpisodeOwnTypeHint =>
      'your own name, when the kinds are not enough';

  @override
  String get detailsEpisodeSeriesHint => 'one entry for many in a row';

  @override
  String get detailsEpisodeContinuationHint =>
      'when the episode returns after waking';

  @override
  String get detailsEpisodePlaceHint => 'at home or elsewhere';

  @override
  String get detailsEpisodeDoctorConfirmedHint =>
      'the doctor\'s answer, separate from your opinion';

  @override
  String get detailsEpisodeBackToUsualHint => 'and after how long';
}
