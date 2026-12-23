import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bg.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bg'),
    Locale('en'),
  ];

  /// Full name, only inside the app
  ///
  /// In en, this message translates to:
  /// **'AHC Diary'**
  String get appName;

  /// Name in the task switcher, the same as under the icon
  ///
  /// In en, this message translates to:
  /// **'AHC Diary'**
  String get appTaskName;

  /// Start of the names of shared files: no diagnosis
  ///
  /// In en, this message translates to:
  /// **'Diary'**
  String get appFileName;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get navTreatment;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonNotSure.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get commonNotSure;

  /// No description provided for @commonOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get commonOn;

  /// No description provided for @commonOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get commonOff;

  /// No description provided for @commonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get commonOther;

  /// No description provided for @commonNoData.
  ///
  /// In en, this message translates to:
  /// **'no data'**
  String get commonNoData;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get commonTime;

  /// No description provided for @commonDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease: {label}'**
  String commonDecrease(String label);

  /// No description provided for @commonIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase: {label}'**
  String commonIncrease(String label);

  /// No description provided for @commonSelected.
  ///
  /// In en, this message translates to:
  /// **'selected'**
  String get commonSelected;

  /// No description provided for @commonLoadError.
  ///
  /// In en, this message translates to:
  /// **'This could not be loaded. Your records are not deleted.'**
  String get commonLoadError;

  /// No description provided for @commonSaveError.
  ///
  /// In en, this message translates to:
  /// **'This could not be saved. Please try again.'**
  String get commonSaveError;

  /// No description provided for @commonComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This part is not ready yet.'**
  String get commonComingSoon;

  /// No description provided for @formatMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String formatMinutes(int minutes);

  /// No description provided for @formatHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String formatHours(int hours);

  /// No description provided for @formatHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String formatHoursMinutes(int hours, int minutes);

  /// An episode is still open
  ///
  /// In en, this message translates to:
  /// **'at least {duration}'**
  String formatAtLeast(String duration);

  /// No description provided for @formatCountOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String formatCountOf(int count, int total);

  /// No description provided for @formatAge.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =0{under 1 year} =1{1 year} other{{years} years}}'**
  String formatAge(int years);

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String todayTitle(String date);

  /// No description provided for @todayDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get todayDarkMode;

  /// No description provided for @todayEmergencyCard.
  ///
  /// In en, this message translates to:
  /// **'Emergency card'**
  String get todayEmergencyCard;

  /// No description provided for @todayEpisodeNow.
  ///
  /// In en, this message translates to:
  /// **'Episode now'**
  String get todayEpisodeNow;

  /// No description provided for @todayAddPast.
  ///
  /// In en, this message translates to:
  /// **'Add a past episode'**
  String get todayAddPast;

  /// No description provided for @todayDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily entry'**
  String get todayDailyTitle;

  /// No description provided for @todayDailyHint.
  ///
  /// In en, this message translates to:
  /// **'Takes under a minute.'**
  String get todayDailyHint;

  /// No description provided for @todayEpisodeRunning.
  ///
  /// In en, this message translates to:
  /// **'Episode in progress'**
  String get todayEpisodeRunning;

  /// No description provided for @todayTypeNotChosen.
  ///
  /// In en, this message translates to:
  /// **'type not chosen'**
  String get todayTypeNotChosen;

  /// No description provided for @todayAsleep.
  ///
  /// In en, this message translates to:
  /// **'{type}, asleep'**
  String todayAsleep(String type);

  /// No description provided for @todayStillGoing.
  ///
  /// In en, this message translates to:
  /// **'Is it still going?'**
  String get todayStillGoing;

  /// No description provided for @todayStillGoingYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, still going'**
  String get todayStillGoingYes;

  /// No description provided for @todayStillGoingNo.
  ///
  /// In en, this message translates to:
  /// **'No, it has ended'**
  String get todayStillGoingNo;

  /// No description provided for @todayDayTitle.
  ///
  /// In en, this message translates to:
  /// **'The day so far'**
  String get todayDayTitle;

  /// No description provided for @todayNoEpisodes.
  ///
  /// In en, this message translates to:
  /// **'No episodes recorded. That does not mean there were none: confirm in the daily entry.'**
  String get todayNoEpisodes;

  /// No description provided for @todayDailyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not filled in yet. Takes under a minute.'**
  String get todayDailyEmpty;

  /// No description provided for @todayDailyStarted.
  ///
  /// In en, this message translates to:
  /// **'Started. You have not said whether there were episodes.'**
  String get todayDailyStarted;

  /// No description provided for @todayDailyDone.
  ///
  /// In en, this message translates to:
  /// **'Complete. You can change it.'**
  String get todayDailyDone;

  /// No description provided for @todayDailyConflict.
  ///
  /// In en, this message translates to:
  /// **'It says there were no episodes, but one is recorded. Please check.'**
  String get todayDailyConflict;

  /// No description provided for @todayDailyView.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get todayDailyView;

  /// No description provided for @todayWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get todayWeekTitle;

  /// No description provided for @todayWeekEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Hours in episodes'**
  String get todayWeekEpisodes;

  /// No description provided for @todayWeekLegend.
  ///
  /// In en, this message translates to:
  /// **'≥ at least, ~ about, >0 end not known, ? not confirmed'**
  String get todayWeekLegend;

  /// No description provided for @todayWeekWeakness.
  ///
  /// In en, this message translates to:
  /// **'Weakness through the day, outside episodes: from 0 (none) to 3 (severe). Hatched: no data.'**
  String get todayWeekWeakness;

  /// No description provided for @todayWeekUnclear.
  ///
  /// In en, this message translates to:
  /// **'no episode recorded, not confirmed'**
  String get todayWeekUnclear;

  /// No description provided for @todayWeekUnknown.
  ///
  /// In en, this message translates to:
  /// **'episode of unknown duration'**
  String get todayWeekUnknown;

  /// No description provided for @todayDailyOpen.
  ///
  /// In en, this message translates to:
  /// **'Fill in'**
  String get todayDailyOpen;

  /// No description provided for @todayNoChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a profile to start'**
  String get todayNoChildTitle;

  /// No description provided for @todayNoChildBody.
  ///
  /// In en, this message translates to:
  /// **'A name and a date of birth are enough. Everything stays on this phone.'**
  String get todayNoChildBody;

  /// No description provided for @episodeLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'{name}: episode'**
  String episodeLiveTitle(String name);

  /// No description provided for @episodeDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Episode'**
  String get episodeDetailsTitle;

  /// No description provided for @episodeStartSaved.
  ///
  /// In en, this message translates to:
  /// **'Episode recorded.'**
  String get episodeStartSaved;

  /// No description provided for @episodeStartSavedHint.
  ///
  /// In en, this message translates to:
  /// **'The time is saved. Everything else can wait.'**
  String get episodeStartSavedHint;

  /// No description provided for @episodeStartedAt.
  ///
  /// In en, this message translates to:
  /// **'Started {time}'**
  String episodeStartedAt(String time);

  /// No description provided for @episodeStartedAbout.
  ///
  /// In en, this message translates to:
  /// **'Started about {time}'**
  String episodeStartedAbout(String time);

  /// No description provided for @episodeFoundAt.
  ///
  /// In en, this message translates to:
  /// **'Start unknown, found at {time}'**
  String episodeFoundAt(String time);

  /// No description provided for @episodeAbout.
  ///
  /// In en, this message translates to:
  /// **'about {time}'**
  String episodeAbout(String time);

  /// No description provided for @episodeEarlier.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min earlier'**
  String episodeEarlier(int minutes);

  /// No description provided for @episodeOtherStart.
  ///
  /// In en, this message translates to:
  /// **'Another time'**
  String get episodeOtherStart;

  /// No description provided for @episodeFound.
  ///
  /// In en, this message translates to:
  /// **'Found like this'**
  String get episodeFound;

  /// No description provided for @episodeWhatSee.
  ///
  /// In en, this message translates to:
  /// **'What do you see?'**
  String get episodeWhatSee;

  /// No description provided for @episodeWhatSeeHint.
  ///
  /// In en, this message translates to:
  /// **'A limb that is weak all day goes in the daily entry.'**
  String get episodeWhatSeeHint;

  /// No description provided for @episodeWhatSaw.
  ///
  /// In en, this message translates to:
  /// **'What did you see?'**
  String get episodeWhatSaw;

  /// No description provided for @episodeWhere.
  ///
  /// In en, this message translates to:
  /// **'Where?'**
  String get episodeWhere;

  /// No description provided for @episodeWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get episodeWhatHappened;

  /// No description provided for @episodeSwitchSides.
  ///
  /// In en, this message translates to:
  /// **'Switched sides'**
  String get episodeSwitchSides;

  /// No description provided for @episodeSideMissing.
  ///
  /// In en, this message translates to:
  /// **'First mark which side is affected.'**
  String get episodeSideMissing;

  /// No description provided for @episodeFellAsleep.
  ///
  /// In en, this message translates to:
  /// **'Fell asleep'**
  String get episodeFellAsleep;

  /// No description provided for @episodeWokeUp.
  ///
  /// In en, this message translates to:
  /// **'Woke up'**
  String get episodeWokeUp;

  /// No description provided for @episodeGave.
  ///
  /// In en, this message translates to:
  /// **'Gave something for it'**
  String get episodeGave;

  /// No description provided for @episodeVideo.
  ///
  /// In en, this message translates to:
  /// **'Record video'**
  String get episodeVideo;

  /// No description provided for @episodeLogPassed.
  ///
  /// In en, this message translates to:
  /// **'{sign}: passed'**
  String episodeLogPassed(String sign);

  /// No description provided for @episodeSignQuestion.
  ///
  /// In en, this message translates to:
  /// **'Has it passed, or was it a mistake?'**
  String get episodeSignQuestion;

  /// No description provided for @episodeSignPassed.
  ///
  /// In en, this message translates to:
  /// **'It passed'**
  String get episodeSignPassed;

  /// No description provided for @episodeSignMistake.
  ///
  /// In en, this message translates to:
  /// **'It was a mistake'**
  String get episodeSignMistake;

  /// No description provided for @episodeBothSides.
  ///
  /// In en, this message translates to:
  /// **'Both sides are already affected.'**
  String get episodeBothSides;

  /// No description provided for @episodeSecondTitle.
  ///
  /// In en, this message translates to:
  /// **'An episode is already in progress'**
  String get episodeSecondTitle;

  /// No description provided for @episodeSecondBody.
  ///
  /// In en, this message translates to:
  /// **'It started at {start}. Save a second one that is still going?'**
  String episodeSecondBody(String start);

  /// No description provided for @episodeSecondSave.
  ///
  /// In en, this message translates to:
  /// **'Save a second one'**
  String get episodeSecondSave;

  /// No description provided for @episodeReopened.
  ///
  /// In en, this message translates to:
  /// **'The episode is running again.'**
  String get episodeReopened;

  /// No description provided for @episodeReopenTitle.
  ///
  /// In en, this message translates to:
  /// **'Is it still going?'**
  String get episodeReopenTitle;

  /// No description provided for @episodeReopenBody.
  ///
  /// In en, this message translates to:
  /// **'The end at {end} will be removed, and all the time since then will count as part of the episode.'**
  String episodeReopenBody(String end);

  /// No description provided for @episodeLongTitle.
  ///
  /// In en, this message translates to:
  /// **'Longer than 24 hours?'**
  String get episodeLongTitle;

  /// No description provided for @episodeLongBody.
  ///
  /// In en, this message translates to:
  /// **'From {start} to {end}. Is that right?'**
  String episodeLongBody(String start, String end);

  /// No description provided for @episodeLongFix.
  ///
  /// In en, this message translates to:
  /// **'Correct it'**
  String get episodeLongFix;

  /// No description provided for @episodeAfterEnd.
  ///
  /// In en, this message translates to:
  /// **'Recorded after the end: {what}. Check the end time.'**
  String episodeAfterEnd(String what);

  /// No description provided for @episodeAidNotGiven.
  ///
  /// In en, this message translates to:
  /// **'I did not give it'**
  String get episodeAidNotGiven;

  /// No description provided for @episodeLogVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get episodeLogVideo;

  /// No description provided for @episodeLogResponds.
  ///
  /// In en, this message translates to:
  /// **'Responds: {answer}'**
  String episodeLogResponds(String answer);

  /// No description provided for @episodeBreathing.
  ///
  /// In en, this message translates to:
  /// **'Trouble breathing or swallowing'**
  String get episodeBreathing;

  /// No description provided for @episodeBreathingOnly.
  ///
  /// In en, this message translates to:
  /// **'Trouble breathing'**
  String get episodeBreathingOnly;

  /// No description provided for @episodeBreathingHint.
  ///
  /// In en, this message translates to:
  /// **'The emergency card is at the top right.'**
  String get episodeBreathingHint;

  /// No description provided for @episodePain.
  ///
  /// In en, this message translates to:
  /// **'In pain'**
  String get episodePain;

  /// No description provided for @episodeAfterSleep.
  ///
  /// In en, this message translates to:
  /// **'How is it after sleep?'**
  String get episodeAfterSleep;

  /// No description provided for @episodeAfterSleepGone.
  ///
  /// In en, this message translates to:
  /// **'Gone'**
  String get episodeAfterSleepGone;

  /// No description provided for @episodeAfterSleepMilder.
  ///
  /// In en, this message translates to:
  /// **'Milder'**
  String get episodeAfterSleepMilder;

  /// No description provided for @episodeAfterSleepSame.
  ///
  /// In en, this message translates to:
  /// **'The same'**
  String get episodeAfterSleepSame;

  /// No description provided for @episodeAfterSleepGoneHint.
  ///
  /// In en, this message translates to:
  /// **'If it has passed, tap “Episode ended”. If it returns within minutes, continue this record.'**
  String get episodeAfterSleepGoneHint;

  /// No description provided for @episodeSeizureAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask the doctor for a written plan and add it to the emergency card.'**
  String get episodeSeizureAsk;

  /// No description provided for @episodeSeizureTitle.
  ///
  /// In en, this message translates to:
  /// **'No doctor\'s plan for seizures has been added.'**
  String get episodeSeizureTitle;

  /// No description provided for @episodeSeizureBody.
  ///
  /// In en, this message translates to:
  /// **'If you are worried, call {number} without waiting.'**
  String episodeSeizureBody(String number);

  /// No description provided for @episodeDoctorPlan.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s plan:'**
  String get episodeDoctorPlan;

  /// No description provided for @episodeCourse.
  ///
  /// In en, this message translates to:
  /// **'Course of the episode'**
  String get episodeCourse;

  /// No description provided for @episodeLogStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get episodeLogStart;

  /// No description provided for @episodeLogEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get episodeLogEnd;

  /// No description provided for @episodeLogType.
  ///
  /// In en, this message translates to:
  /// **'Type: {type}'**
  String episodeLogType(String type);

  /// No description provided for @episodeLogChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed to: {type}'**
  String episodeLogChanged(String type);

  /// No description provided for @episodeLogParts.
  ///
  /// In en, this message translates to:
  /// **'Affected: {parts}'**
  String episodeLogParts(String parts);

  /// No description provided for @episodeLogSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched sides: {parts}'**
  String episodeLogSwitched(String parts);

  /// No description provided for @episodeLogAfterSleep.
  ///
  /// In en, this message translates to:
  /// **'After sleep: {state}'**
  String episodeLogAfterSleep(String state);

  /// No description provided for @episodeLogNoOxygen.
  ///
  /// In en, this message translates to:
  /// **'Oxygen not given. {reason}'**
  String episodeLogNoOxygen(String reason);

  /// No description provided for @episodeLogGiven.
  ///
  /// In en, this message translates to:
  /// **'Given: {what}'**
  String episodeLogGiven(String what);

  /// No description provided for @episodeLogTried.
  ///
  /// In en, this message translates to:
  /// **'Tried: {what}'**
  String episodeLogTried(String what);

  /// No description provided for @episodeLogOxygenOn.
  ///
  /// In en, this message translates to:
  /// **'Started: {what}'**
  String episodeLogOxygenOn(String what);

  /// No description provided for @episodeLogOxygenOff.
  ///
  /// In en, this message translates to:
  /// **'Oxygen stopped, after {duration}'**
  String episodeLogOxygenOff(String duration);

  /// No description provided for @episodeLogRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove: {text}'**
  String episodeLogRemove(String text);

  /// No description provided for @episodeLogRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed: {text}'**
  String episodeLogRemoved(String text);

  /// No description provided for @episodeEnded.
  ///
  /// In en, this message translates to:
  /// **'Episode ended'**
  String get episodeEnded;

  /// No description provided for @episodeStillGoing.
  ///
  /// In en, this message translates to:
  /// **'Still going, back to Today'**
  String get episodeStillGoing;

  /// No description provided for @episodeEndedEarlier.
  ///
  /// In en, this message translates to:
  /// **'It ended earlier, or I don\'t know when'**
  String get episodeEndedEarlier;

  /// No description provided for @episodeNoneOpen.
  ///
  /// In en, this message translates to:
  /// **'No episode in progress'**
  String get episodeNoneOpen;

  /// No description provided for @episodeOtherOpen.
  ///
  /// In en, this message translates to:
  /// **'Another episode is in progress'**
  String get episodeOtherOpen;

  /// No description provided for @episodeMissing.
  ///
  /// In en, this message translates to:
  /// **'This episode is not here'**
  String get episodeMissing;

  /// No description provided for @episodeMissingBody.
  ///
  /// In en, this message translates to:
  /// **'It may have been deleted.'**
  String get episodeMissingBody;

  /// No description provided for @episodeToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to Today'**
  String get episodeToToday;

  /// No description provided for @episodeMove.
  ///
  /// In en, this message translates to:
  /// **'Move to another profile'**
  String get episodeMove;

  /// No description provided for @episodeMoveBody.
  ///
  /// In en, this message translates to:
  /// **'Everything about the episode is moved: its course, affected parts, help given, observations and video. The daily entry and the factors for the day are not moved. The treatment plan stays in this profile too.'**
  String get episodeMoveBody;

  /// No description provided for @episodeMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved to {name}.'**
  String episodeMoved(String name);

  /// No description provided for @episodeMoveUnsavedVideo.
  ///
  /// In en, this message translates to:
  /// **'Save the video first, then move the episode.'**
  String get episodeMoveUnsavedVideo;

  /// No description provided for @episodeMoveUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'First confirm how much you gave: {what}. The plan stays in this profile.'**
  String episodeMoveUnconfirmed(String what);

  /// No description provided for @episodeNotSavedStay.
  ///
  /// In en, this message translates to:
  /// **'This could not be saved. Please try again, or leave with “Back”.'**
  String get episodeNotSavedStay;

  /// No description provided for @episodeBeforeBoth.
  ///
  /// In en, this message translates to:
  /// **'It says “{answer}”, and for this day there is also: {factors}. Both stay: the factor may have come after the episode.'**
  String episodeBeforeBoth(String answer, String factors);

  /// No description provided for @episodeSeriesHint.
  ///
  /// In en, this message translates to:
  /// **'One record for the whole series. It counts as one episode.'**
  String get episodeSeriesHint;

  /// No description provided for @episodeSeriesCount.
  ///
  /// In en, this message translates to:
  /// **'About how many'**
  String get episodeSeriesCount;

  /// No description provided for @episodeSeriesAbout.
  ///
  /// In en, this message translates to:
  /// **'series, about {count}'**
  String episodeSeriesAbout(int count);

  /// No description provided for @episodeContinuesHint.
  ///
  /// In en, this message translates to:
  /// **'If it is the same episode, both records count as one. The time between them is not counted.'**
  String get episodeContinuesHint;

  /// No description provided for @episodeContinuesSame.
  ///
  /// In en, this message translates to:
  /// **'One episode with: {type}, {range}'**
  String episodeContinuesSame(String type, String range);

  /// No description provided for @episodeContinuesNone.
  ///
  /// In en, this message translates to:
  /// **'No episode ended in the 24 hours before this one.'**
  String get episodeContinuesNone;

  /// No description provided for @episodeOwnTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'What do you call it?'**
  String get episodeOwnTypeLabel;

  /// No description provided for @episodeOwnTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Your own name is shown instead of “Other”.'**
  String get episodeOwnTypeHint;

  /// No description provided for @episodeDoctorConfirmedHint.
  ///
  /// In en, this message translates to:
  /// **'If there is no answer yet, leave it empty.'**
  String get episodeDoctorConfirmedHint;

  /// No description provided for @episodePastSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get episodePastSaved;

  /// No description provided for @episodeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete record'**
  String get episodeDelete;

  /// No description provided for @episodeDeleted.
  ///
  /// In en, this message translates to:
  /// **'The record was deleted.'**
  String get episodeDeleted;

  /// No description provided for @episodeAidTitle.
  ///
  /// In en, this message translates to:
  /// **'What did you give at {time}?'**
  String episodeAidTitle(String time);

  /// No description provided for @episodeAidTitlePast.
  ///
  /// In en, this message translates to:
  /// **'What did you give?'**
  String get episodeAidTitlePast;

  /// No description provided for @episodeAidNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been entered for episodes yet.'**
  String get episodeAidNone;

  /// No description provided for @episodeAidOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get episodeAidOther;

  /// No description provided for @episodeAidSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up medicines and doses'**
  String get episodeAidSetUp;

  /// No description provided for @episodeAidStartOxygen.
  ///
  /// In en, this message translates to:
  /// **'Start oxygen'**
  String get episodeAidStartOxygen;

  /// No description provided for @episodeAidNoOxygen.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t give oxygen? Why:'**
  String get episodeAidNoOxygen;

  /// No description provided for @episodeAidNotAtHand.
  ///
  /// In en, this message translates to:
  /// **'Not at hand'**
  String get episodeAidNotAtHand;

  /// No description provided for @episodeAidMaskRefused.
  ///
  /// In en, this message translates to:
  /// **'Won\'t tolerate the mask'**
  String get episodeAidMaskRefused;

  /// No description provided for @episodeAidEndedFirst.
  ///
  /// In en, this message translates to:
  /// **'Episode ended first'**
  String get episodeAidEndedFirst;

  /// No description provided for @episodeAidAgo.
  ///
  /// In en, this message translates to:
  /// **'At {time}, {duration} ago'**
  String episodeAidAgo(String time, String duration);

  /// No description provided for @episodeAidAfterStart.
  ///
  /// In en, this message translates to:
  /// **'At {time}, {duration} after the start'**
  String episodeAidAfterStart(String time, String duration);

  /// No description provided for @episodeAidRunning.
  ///
  /// In en, this message translates to:
  /// **'Started at {time}, running for {duration}'**
  String episodeAidRunning(String time, String duration);

  /// No description provided for @episodeAidStopped.
  ///
  /// In en, this message translates to:
  /// **'Started at {time}, stopped after {duration}'**
  String episodeAidStopped(String time, String duration);

  /// No description provided for @episodeAidNotStopped.
  ///
  /// In en, this message translates to:
  /// **'Started at {time}, stop time not recorded'**
  String episodeAidNotStopped(String time);

  /// No description provided for @episodeAidStop.
  ///
  /// In en, this message translates to:
  /// **'Oxygen stopped'**
  String get episodeAidStop;

  /// No description provided for @episodeAidTolerated.
  ///
  /// In en, this message translates to:
  /// **'Did they tolerate the mask?'**
  String get episodeAidTolerated;

  /// No description provided for @episodeAidPartly.
  ///
  /// In en, this message translates to:
  /// **'Partly'**
  String get episodeAidPartly;

  /// No description provided for @episodeAidPlan.
  ///
  /// In en, this message translates to:
  /// **'Per the plan: {text}'**
  String episodeAidPlan(String text);

  /// No description provided for @episodeAidConfirm.
  ///
  /// In en, this message translates to:
  /// **'Did you give exactly this much?'**
  String get episodeAidConfirm;

  /// No description provided for @episodeAidConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, {amount}'**
  String episodeAidConfirmYes(String amount);

  /// No description provided for @episodeAidDifferent.
  ///
  /// In en, this message translates to:
  /// **'I gave a different amount'**
  String get episodeAidDifferent;

  /// No description provided for @episodeAidUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'amount not confirmed'**
  String get episodeAidUnconfirmed;

  /// No description provided for @episodeAidActual.
  ///
  /// In en, this message translates to:
  /// **'What and how much you actually gave'**
  String get episodeAidActual;

  /// No description provided for @episodeAidName.
  ///
  /// In en, this message translates to:
  /// **'What you gave'**
  String get episodeAidName;

  /// No description provided for @episodeAidAmount.
  ///
  /// In en, this message translates to:
  /// **'How much you actually gave'**
  String get episodeAidAmount;

  /// No description provided for @episodeAidMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter what you gave.'**
  String get episodeAidMissing;

  /// No description provided for @episodeAidKept.
  ///
  /// In en, this message translates to:
  /// **'What you actually gave is recorded. The plan does not change.'**
  String get episodeAidKept;

  /// No description provided for @episodeAidGone.
  ///
  /// In en, this message translates to:
  /// **'Removed from the plan'**
  String get episodeAidGone;

  /// No description provided for @episodeAidEdit.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get episodeAidEdit;

  /// No description provided for @episodeAidDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get episodeAidDelete;

  /// No description provided for @episodeAidFlow.
  ///
  /// In en, this message translates to:
  /// **'{flow} L/min'**
  String episodeAidFlow(String flow);

  /// No description provided for @episodeAidGivenOn.
  ///
  /// In en, this message translates to:
  /// **'Date given'**
  String get episodeAidGivenOn;

  /// No description provided for @episodeAidGivenAt.
  ///
  /// In en, this message translates to:
  /// **'Time given'**
  String get episodeAidGivenAt;

  /// No description provided for @episodeAidStoppedOn.
  ///
  /// In en, this message translates to:
  /// **'Date stopped'**
  String get episodeAidStoppedOn;

  /// No description provided for @episodeAidStoppedAt.
  ///
  /// In en, this message translates to:
  /// **'Time stopped'**
  String get episodeAidStoppedAt;

  /// No description provided for @episodeQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'A few more questions'**
  String get episodeQuestionsTitle;

  /// No description provided for @episodeQuestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Already saved. Everything below can be skipped.'**
  String get episodeQuestionsHint;

  /// No description provided for @episodeShowAll.
  ///
  /// In en, this message translates to:
  /// **'Correct the time, type or place'**
  String get episodeShowAll;

  /// No description provided for @episodeRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String episodeRange(String start, String end);

  /// No description provided for @episodeOpenSince.
  ///
  /// In en, this message translates to:
  /// **'{start}, still going'**
  String episodeOpenSince(String start);

  /// No description provided for @episodeEndUnknown.
  ///
  /// In en, this message translates to:
  /// **'{start}, end not known'**
  String episodeEndUnknown(String start);

  /// No description provided for @episodeDurationUnknown.
  ///
  /// In en, this message translates to:
  /// **'end not known'**
  String get episodeDurationUnknown;

  /// No description provided for @episodeTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get episodeTypeTitle;

  /// No description provided for @episodeTypesSeen.
  ///
  /// In en, this message translates to:
  /// **'During the episode: {types}. If it was both plegia and dystonia, choose “Mixed”.'**
  String episodeTypesSeen(String types);

  /// No description provided for @episodeSeverityNow.
  ///
  /// In en, this message translates to:
  /// **'How severe is it now?'**
  String get episodeSeverityNow;

  /// No description provided for @episodeLogSeverityUnclear.
  ///
  /// In en, this message translates to:
  /// **'Severity: can\'t tell'**
  String get episodeLogSeverityUnclear;

  /// No description provided for @episodeSeverity.
  ///
  /// In en, this message translates to:
  /// **'How severe was it?'**
  String get episodeSeverity;

  /// No description provided for @episodeBefore.
  ///
  /// In en, this message translates to:
  /// **'Was there anything before it?'**
  String get episodeBefore;

  /// No description provided for @episodeBeforeHint.
  ///
  /// In en, this message translates to:
  /// **'Recorded for the whole day. You are only noting what was there, not what caused it.'**
  String get episodeBeforeHint;

  /// No description provided for @episodeAidEffect.
  ///
  /// In en, this message translates to:
  /// **'After the help, the episode'**
  String get episodeAidEffect;

  /// No description provided for @episodeAidEffectStopped.
  ///
  /// In en, this message translates to:
  /// **'stopped'**
  String get episodeAidEffectStopped;

  /// No description provided for @episodeAidEffectEased.
  ///
  /// In en, this message translates to:
  /// **'eased'**
  String get episodeAidEffectEased;

  /// No description provided for @episodeAidEffectUnchanged.
  ///
  /// In en, this message translates to:
  /// **'did not change'**
  String get episodeAidEffectUnchanged;

  /// No description provided for @episodeAidEffectCannotTell.
  ///
  /// In en, this message translates to:
  /// **'can\'t tell'**
  String get episodeAidEffectCannotTell;

  /// No description provided for @episodeHowEnded.
  ///
  /// In en, this message translates to:
  /// **'How did it end?'**
  String get episodeHowEnded;

  /// No description provided for @episodeEndingAwake.
  ///
  /// In en, this message translates to:
  /// **'While awake'**
  String get episodeEndingAwake;

  /// No description provided for @episodeEndingSleep.
  ///
  /// In en, this message translates to:
  /// **'With sleep'**
  String get episodeEndingSleep;

  /// No description provided for @episodeEndingNotSeen.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t see'**
  String get episodeEndingNotSeen;

  /// No description provided for @episodeSeizureOpinion.
  ///
  /// In en, this message translates to:
  /// **'Do you think it was a seizure?'**
  String get episodeSeizureOpinion;

  /// No description provided for @episodeNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get episodeNote;

  /// No description provided for @episodeNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional; keyboard dictation works too'**
  String get episodeNoteHint;

  /// No description provided for @episodeWhenStarted.
  ///
  /// In en, this message translates to:
  /// **'When did it start?'**
  String get episodeWhenStarted;

  /// No description provided for @episodeWhenEnded.
  ///
  /// In en, this message translates to:
  /// **'When did it end?'**
  String get episodeWhenEnded;

  /// No description provided for @episodeEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get episodeEndDate;

  /// No description provided for @episodeEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get episodeEndTime;

  /// No description provided for @episodeTimeExact.
  ///
  /// In en, this message translates to:
  /// **'Exact time'**
  String get episodeTimeExact;

  /// No description provided for @episodeTimeApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate time'**
  String get episodeTimeApproximate;

  /// No description provided for @episodeSaveEnd.
  ///
  /// In en, this message translates to:
  /// **'Save the end'**
  String get episodeSaveEnd;

  /// No description provided for @episodeEndNotKnown.
  ///
  /// In en, this message translates to:
  /// **'I don\'t know when it ended'**
  String get episodeEndNotKnown;

  /// No description provided for @episodeEndNotKnownHint.
  ///
  /// In en, this message translates to:
  /// **'It will be closed without a made-up end time.'**
  String get episodeEndNotKnownHint;

  /// No description provided for @episodeReopen.
  ///
  /// In en, this message translates to:
  /// **'It is still going'**
  String get episodeReopen;

  /// No description provided for @episodeErrorStartFuture.
  ///
  /// In en, this message translates to:
  /// **'The start is in the future. Check the time.'**
  String get episodeErrorStartFuture;

  /// No description provided for @episodeErrorEndFuture.
  ///
  /// In en, this message translates to:
  /// **'The end is in the future. Check the time.'**
  String get episodeErrorEndFuture;

  /// No description provided for @episodeErrorEndBefore.
  ///
  /// In en, this message translates to:
  /// **'The end is before the start. Check the time.'**
  String get episodeErrorEndBefore;

  /// No description provided for @episodeErrorTimeMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a time.'**
  String get episodeErrorTimeMissing;

  /// No description provided for @episodeErrorFuture.
  ///
  /// In en, this message translates to:
  /// **'This time is in the future.'**
  String get episodeErrorFuture;

  /// No description provided for @episodeErrorStopBefore.
  ///
  /// In en, this message translates to:
  /// **'Stopped before it was given.'**
  String get episodeErrorStopBefore;

  /// No description provided for @episodeNotSavedYet.
  ///
  /// In en, this message translates to:
  /// **'Not saved. The earlier time is kept until you correct this.'**
  String get episodeNotSavedYet;

  /// No description provided for @episodePastHour.
  ///
  /// In en, this message translates to:
  /// **'An hour ago'**
  String get episodePastHour;

  /// No description provided for @episodePastMorning.
  ///
  /// In en, this message translates to:
  /// **'This morning'**
  String get episodePastMorning;

  /// No description provided for @episodePastNight.
  ///
  /// In en, this message translates to:
  /// **'Last night'**
  String get episodePastNight;

  /// No description provided for @episodePastYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get episodePastYesterday;

  /// No description provided for @episodeHowLong.
  ///
  /// In en, this message translates to:
  /// **'How long did it last?'**
  String get episodeHowLong;

  /// No description provided for @episodeBandUnder5.
  ///
  /// In en, this message translates to:
  /// **'under 5 min'**
  String get episodeBandUnder5;

  /// No description provided for @episodeBand5.
  ///
  /// In en, this message translates to:
  /// **'5–30 min'**
  String get episodeBand5;

  /// No description provided for @episodeBand30.
  ///
  /// In en, this message translates to:
  /// **'30–60 min'**
  String get episodeBand30;

  /// No description provided for @episodeBand60.
  ///
  /// In en, this message translates to:
  /// **'1–6 h'**
  String get episodeBand60;

  /// No description provided for @episodeBand360.
  ///
  /// In en, this message translates to:
  /// **'6–12 h'**
  String get episodeBand360;

  /// No description provided for @episodeBand720.
  ///
  /// In en, this message translates to:
  /// **'12–24 h'**
  String get episodeBand720;

  /// No description provided for @episodeBandOngoing.
  ///
  /// In en, this message translates to:
  /// **'Still going'**
  String get episodeBandOngoing;

  /// No description provided for @episodeBandExact.
  ///
  /// In en, this message translates to:
  /// **'I know when it ended'**
  String get episodeBandExact;

  /// No description provided for @episodeLengthMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose how long it lasted.'**
  String get episodeLengthMissing;

  /// No description provided for @episodeLengthTooLong.
  ///
  /// In en, this message translates to:
  /// **'Less time than that has passed since the start.'**
  String get episodeLengthTooLong;

  /// No description provided for @episodePastKept.
  ///
  /// In en, this message translates to:
  /// **'Both when it happened and when you entered it are kept.'**
  String get episodePastKept;

  /// No description provided for @episodePastTitle.
  ///
  /// In en, this message translates to:
  /// **'Past episode'**
  String get episodePastTitle;

  /// No description provided for @dailyPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get dailyPreviousDay;

  /// No description provided for @dailyNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get dailyNextDay;

  /// No description provided for @dailyToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {date}'**
  String dailyToday(String date);

  /// No description provided for @dailySavedHint.
  ///
  /// In en, this message translates to:
  /// **'Every tap is saved at once. Tap an answer again to clear it.'**
  String get dailySavedHint;

  /// No description provided for @dailyEpisodesToday.
  ///
  /// In en, this message translates to:
  /// **'Episodes today'**
  String get dailyEpisodesToday;

  /// No description provided for @dailyEpisodesDay.
  ///
  /// In en, this message translates to:
  /// **'Episodes on this day'**
  String get dailyEpisodesDay;

  /// No description provided for @dailyRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded so far: {count}'**
  String dailyRecorded(int count);

  /// No description provided for @dailyStatusNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get dailyStatusNone;

  /// No description provided for @dailyStatusAll.
  ///
  /// In en, this message translates to:
  /// **'All are recorded'**
  String get dailyStatusAll;

  /// No description provided for @dailyStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'I may have missed some'**
  String get dailyStatusMissed;

  /// No description provided for @dailyConflict.
  ///
  /// In en, this message translates to:
  /// **'The two do not match.'**
  String get dailyConflict;

  /// No description provided for @dailyConflictBody.
  ///
  /// In en, this message translates to:
  /// **'You marked “None”, but an episode is recorded for this day. Nothing was changed: correct the answer or the episode.'**
  String get dailyConflictBody;

  /// No description provided for @dailyOverall.
  ///
  /// In en, this message translates to:
  /// **'How was the day compared with usual?'**
  String get dailyOverall;

  /// No description provided for @dailyStates.
  ///
  /// In en, this message translates to:
  /// **'State between episodes'**
  String get dailyStates;

  /// No description provided for @dailyStatesHint.
  ///
  /// In en, this message translates to:
  /// **'For a weak or stiff limb during the day with no clear start or end. Not counted as an episode.'**
  String get dailyStatesHint;

  /// No description provided for @dailyWeakness.
  ///
  /// In en, this message translates to:
  /// **'Weakness, floppy limb'**
  String get dailyWeakness;

  /// No description provided for @dailyWeaknessHint.
  ///
  /// In en, this message translates to:
  /// **'Hemiplegic state'**
  String get dailyWeaknessHint;

  /// No description provided for @dailyStiffness.
  ///
  /// In en, this message translates to:
  /// **'Stiffness, twisting'**
  String get dailyStiffness;

  /// No description provided for @dailyStiffnessHint.
  ///
  /// In en, this message translates to:
  /// **'Dystonic state'**
  String get dailyStiffnessHint;

  /// No description provided for @dailyWhere.
  ///
  /// In en, this message translates to:
  /// **'Where?'**
  String get dailyWhere;

  /// No description provided for @dailyWhen.
  ///
  /// In en, this message translates to:
  /// **'When?'**
  String get dailyWhen;

  /// No description provided for @dailyCleared.
  ///
  /// In en, this message translates to:
  /// **'The answer was cleared.'**
  String get dailyCleared;

  /// No description provided for @dailyManaged.
  ///
  /// In en, this message translates to:
  /// **'How did they manage?'**
  String get dailyManaged;

  /// No description provided for @dailyWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get dailyWalking;

  /// No description provided for @dailySpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get dailySpeech;

  /// No description provided for @dailyEating.
  ///
  /// In en, this message translates to:
  /// **'Eating and swallowing'**
  String get dailyEating;

  /// No description provided for @dailyMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get dailyMood;

  /// No description provided for @dailySleep.
  ///
  /// In en, this message translates to:
  /// **'Night sleep'**
  String get dailySleep;

  /// No description provided for @dailySleepHours.
  ///
  /// In en, this message translates to:
  /// **'Hours of sleep'**
  String get dailySleepHours;

  /// No description provided for @dailyAwakenings.
  ///
  /// In en, this message translates to:
  /// **'Wake-ups'**
  String get dailyAwakenings;

  /// No description provided for @dailyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear: {label}'**
  String dailyClear(String label);

  /// No description provided for @dailyFactorsToday.
  ///
  /// In en, this message translates to:
  /// **'What happened today?'**
  String get dailyFactorsToday;

  /// No description provided for @dailyFactorsDay.
  ///
  /// In en, this message translates to:
  /// **'What happened that day?'**
  String get dailyFactorsDay;

  /// No description provided for @dailyFactorsHint.
  ///
  /// In en, this message translates to:
  /// **'Tick these even when there was no episode. Otherwise the comparison is misleading.'**
  String get dailyFactorsHint;

  /// No description provided for @dailyNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get dailyNote;

  /// No description provided for @dailyNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Optional; keyboard dictation works too'**
  String get dailyNoteHint;

  /// No description provided for @dailySaved.
  ///
  /// In en, this message translates to:
  /// **'The day is saved.'**
  String get dailySaved;

  /// No description provided for @dailySavedUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Saved. You have not said whether there were episodes, so the day stays unconfirmed.'**
  String get dailySavedUnconfirmed;

  /// No description provided for @dailyTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily entry: {name}'**
  String dailyTitle(String name);

  /// No description provided for @treatmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Treatment: {name}'**
  String treatmentTitle(String name);

  /// No description provided for @treatmentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add treatment'**
  String get treatmentAdd;

  /// No description provided for @treatmentAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add treatment'**
  String get treatmentAddTitle;

  /// No description provided for @treatmentEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit treatment'**
  String get treatmentEditTitle;

  /// No description provided for @treatmentRowHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a row to change the dose, time or route.'**
  String get treatmentRowHint;

  /// No description provided for @treatmentDuring.
  ///
  /// In en, this message translates to:
  /// **'During an episode'**
  String get treatmentDuring;

  /// No description provided for @treatmentOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get treatmentOngoing;

  /// No description provided for @treatmentDuringEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing entered for episodes yet.'**
  String get treatmentDuringEmpty;

  /// No description provided for @treatmentOngoingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing entered yet.'**
  String get treatmentOngoingEmpty;

  /// No description provided for @treatmentAllDay.
  ///
  /// In en, this message translates to:
  /// **'during the day'**
  String get treatmentAllDay;

  /// No description provided for @treatmentNoRecords.
  ///
  /// In en, this message translates to:
  /// **'no doses recorded yet'**
  String get treatmentNoRecords;

  /// No description provided for @treatmentLastDays.
  ///
  /// In en, this message translates to:
  /// **'Counts are of single doses due in the last 30 days, up to yesterday.'**
  String get treatmentLastDays;

  /// No description provided for @treatmentReminderOn.
  ///
  /// In en, this message translates to:
  /// **'with a reminder'**
  String get treatmentReminderOn;

  /// No description provided for @treatmentPending.
  ///
  /// In en, this message translates to:
  /// **'from {date}: {value}'**
  String treatmentPending(String date, String value);

  /// No description provided for @treatmentPendingForm.
  ///
  /// In en, this message translates to:
  /// **'This is what applies from {date}. The current one is in the list.'**
  String treatmentPendingForm(String date);

  /// No description provided for @treatmentPendingDrop.
  ///
  /// In en, this message translates to:
  /// **'Remove the planned change'**
  String get treatmentPendingDrop;

  /// No description provided for @treatmentPendingDropBody.
  ///
  /// In en, this message translates to:
  /// **'The planned change disappears from the history. What applies today stays.'**
  String get treatmentPendingDropBody;

  /// No description provided for @treatmentStartsOn.
  ///
  /// In en, this message translates to:
  /// **'starts on {date}'**
  String treatmentStartsOn(String date);

  /// No description provided for @treatmentStopsOn.
  ///
  /// In en, this message translates to:
  /// **'stops on {date}'**
  String treatmentStopsOn(String date);

  /// No description provided for @treatmentStoppedTitle.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get treatmentStoppedTitle;

  /// No description provided for @treatmentStoppedOn.
  ///
  /// In en, this message translates to:
  /// **'stopped from {date}'**
  String treatmentStoppedOn(String date);

  /// No description provided for @treatmentHistory.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get treatmentHistory;

  /// No description provided for @treatmentHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No changes recorded yet.'**
  String get treatmentHistoryEmpty;

  /// No description provided for @treatmentDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the plan twice and both rows apply. Stop one of them.'**
  String treatmentDuplicate(String name);

  /// No description provided for @treatmentDuplicateStop.
  ///
  /// In en, this message translates to:
  /// **'Stop: {what}'**
  String treatmentDuplicateStop(String what);

  /// No description provided for @treatmentSince.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String treatmentSince(String date);

  /// No description provided for @treatmentHistoryAll.
  ///
  /// In en, this message translates to:
  /// **'Show all: {count}'**
  String treatmentHistoryAll(int count);

  /// No description provided for @treatmentHistoryChange.
  ///
  /// In en, this message translates to:
  /// **'was {before}, now {after}'**
  String treatmentHistoryChange(String before, String after);

  /// No description provided for @treatmentHistoryWas.
  ///
  /// In en, this message translates to:
  /// **'was {before}'**
  String treatmentHistoryWas(String before);

  /// No description provided for @treatmentHistoryReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String treatmentHistoryReason(String reason);

  /// No description provided for @treatmentNothing.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get treatmentNothing;

  /// No description provided for @treatmentExact.
  ///
  /// In en, this message translates to:
  /// **'Enter exactly what was prescribed or is printed on the pack. The app does not calculate or check doses.'**
  String get treatmentExact;

  /// No description provided for @treatmentWhen.
  ///
  /// In en, this message translates to:
  /// **'When is it given?'**
  String get treatmentWhen;

  /// No description provided for @treatmentWhat.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get treatmentWhat;

  /// No description provided for @treatmentName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get treatmentName;

  /// No description provided for @treatmentMeasureName.
  ///
  /// In en, this message translates to:
  /// **'What you do'**
  String get treatmentMeasureName;

  /// No description provided for @treatmentOxygenName.
  ///
  /// In en, this message translates to:
  /// **'Name, optional'**
  String get treatmentOxygenName;

  /// No description provided for @treatmentDose.
  ///
  /// In en, this message translates to:
  /// **'Amount per dose'**
  String get treatmentDose;

  /// No description provided for @treatmentAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount each time'**
  String get treatmentAmount;

  /// No description provided for @treatmentUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get treatmentUnit;

  /// No description provided for @treatmentUnitOther.
  ///
  /// In en, this message translates to:
  /// **'another unit'**
  String get treatmentUnitOther;

  /// No description provided for @treatmentUnitText.
  ///
  /// In en, this message translates to:
  /// **'The unit in your own words'**
  String get treatmentUnitText;

  /// No description provided for @treatmentStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get treatmentStrength;

  /// No description provided for @treatmentStrengthUnknown.
  ///
  /// In en, this message translates to:
  /// **'strength at that time was not recorded'**
  String get treatmentStrengthUnknown;

  /// No description provided for @treatmentStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'As printed on the pack.'**
  String get treatmentStrengthHint;

  /// No description provided for @treatmentCbdStrength.
  ///
  /// In en, this message translates to:
  /// **'CBD and THC per 1 ml'**
  String get treatmentCbdStrength;

  /// No description provided for @treatmentCbdStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'From the label.'**
  String get treatmentCbdStrengthHint;

  /// No description provided for @treatmentCbdType.
  ///
  /// In en, this message translates to:
  /// **'Type of oil'**
  String get treatmentCbdType;

  /// No description provided for @treatmentCbdPharmaceutical.
  ///
  /// In en, this message translates to:
  /// **'pharmaceutical CBD'**
  String get treatmentCbdPharmaceutical;

  /// No description provided for @treatmentCbdIsolate.
  ///
  /// In en, this message translates to:
  /// **'isolate'**
  String get treatmentCbdIsolate;

  /// No description provided for @treatmentCbdBroad.
  ///
  /// In en, this message translates to:
  /// **'no THC (broad-spectrum)'**
  String get treatmentCbdBroad;

  /// No description provided for @treatmentCbdFull.
  ///
  /// In en, this message translates to:
  /// **'with THC (full-spectrum)'**
  String get treatmentCbdFull;

  /// No description provided for @treatmentUnknown.
  ///
  /// In en, this message translates to:
  /// **'not sure'**
  String get treatmentUnknown;

  /// No description provided for @treatmentFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get treatmentFood;

  /// No description provided for @treatmentFoodWith.
  ///
  /// In en, this message translates to:
  /// **'always with food'**
  String get treatmentFoodWith;

  /// No description provided for @treatmentFoodWithout.
  ///
  /// In en, this message translates to:
  /// **'always without food'**
  String get treatmentFoodWithout;

  /// No description provided for @treatmentFoodVaries.
  ///
  /// In en, this message translates to:
  /// **'varies'**
  String get treatmentFoodVaries;

  /// No description provided for @treatmentBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand and batch'**
  String get treatmentBrand;

  /// No description provided for @treatmentRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get treatmentRoute;

  /// No description provided for @treatmentFlow.
  ///
  /// In en, this message translates to:
  /// **'Flow, L/min'**
  String get treatmentFlow;

  /// No description provided for @treatmentMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get treatmentMinutes;

  /// No description provided for @treatmentFlowValue.
  ///
  /// In en, this message translates to:
  /// **'{flow} L/min'**
  String treatmentFlowValue(String flow);

  /// Not shown. Exact lower-case forms people type for each unit, as unit=form|form. Forms are only added, never removed.
  ///
  /// In en, this message translates to:
  /// **'mg=mg|mg.|milligram|milligrams; ml=ml|ml.|milliliter|milliliters|millilitre|millilitres; mcg=µg|μg|ug|mcg|mcg.|microgram|micrograms; g=g|g.|gram|grams; iu=iu|iu.; drops=drop|drops; tablets=tablet|tablets|tab|tab.|tabs|tabs.; capsules=capsule|capsules|cap|cap.|caps|caps.'**
  String get treatmentWrittenUnits;

  /// No description provided for @treatmentMinutesValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String treatmentMinutesValue(String minutes);

  /// No description provided for @treatmentDevice.
  ///
  /// In en, this message translates to:
  /// **'Mask or cannula'**
  String get treatmentDevice;

  /// No description provided for @treatmentDeviceReservoir.
  ///
  /// In en, this message translates to:
  /// **'reservoir mask'**
  String get treatmentDeviceReservoir;

  /// No description provided for @treatmentDeviceSimple.
  ///
  /// In en, this message translates to:
  /// **'simple mask'**
  String get treatmentDeviceSimple;

  /// No description provided for @treatmentDeviceCannula.
  ///
  /// In en, this message translates to:
  /// **'nasal cannula'**
  String get treatmentDeviceCannula;

  /// No description provided for @treatmentSource.
  ///
  /// In en, this message translates to:
  /// **'Oxygen source'**
  String get treatmentSource;

  /// No description provided for @treatmentSourceLarge.
  ///
  /// In en, this message translates to:
  /// **'large cylinder'**
  String get treatmentSourceLarge;

  /// No description provided for @treatmentSourceSmall.
  ///
  /// In en, this message translates to:
  /// **'small cylinder'**
  String get treatmentSourceSmall;

  /// No description provided for @treatmentSourceConcentrator.
  ///
  /// In en, this message translates to:
  /// **'concentrator'**
  String get treatmentSourceConcentrator;

  /// No description provided for @treatmentOther.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get treatmentOther;

  /// No description provided for @treatmentNotSet.
  ///
  /// In en, this message translates to:
  /// **'not entered'**
  String get treatmentNotSet;

  /// No description provided for @treatmentOxygenNotice.
  ///
  /// In en, this message translates to:
  /// **'Oxygen is used only on prescription.'**
  String get treatmentOxygenNotice;

  /// No description provided for @treatmentWhenToGive.
  ///
  /// In en, this message translates to:
  /// **'When to give it'**
  String get treatmentWhenToGive;

  /// No description provided for @treatmentRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat dose'**
  String get treatmentRepeat;

  /// No description provided for @treatmentPerPlan.
  ///
  /// In en, this message translates to:
  /// **'Per the doctor\'s plan.'**
  String get treatmentPerPlan;

  /// No description provided for @treatmentTimes.
  ///
  /// In en, this message translates to:
  /// **'Dose times'**
  String get treatmentTimes;

  /// No description provided for @treatmentTimesHint.
  ///
  /// In en, this message translates to:
  /// **'Without a time it is marked once, during the day.'**
  String get treatmentTimesHint;

  /// No description provided for @treatmentTimesPerDay.
  ///
  /// In en, this message translates to:
  /// **'How many times a day?'**
  String get treatmentTimesPerDay;

  /// No description provided for @treatmentTimesMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get treatmentTimesMore;

  /// No description provided for @treatmentTimesOneMore.
  ///
  /// In en, this message translates to:
  /// **'{count} and one more'**
  String treatmentTimesOneMore(int count);

  /// No description provided for @treatmentTimesNone.
  ///
  /// In en, this message translates to:
  /// **'No set time'**
  String get treatmentTimesNone;

  /// No description provided for @treatmentTimesMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose how many times a day.'**
  String get treatmentTimesMissing;

  /// No description provided for @treatmentTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get treatmentTime;

  /// No description provided for @treatmentTimeOf.
  ///
  /// In en, this message translates to:
  /// **'Dose {number}, time'**
  String treatmentTimeOf(int number);

  /// No description provided for @treatmentTimeMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter a time for each dose.'**
  String get treatmentTimeMissing;

  /// No description provided for @treatmentTimeRepeated.
  ///
  /// In en, this message translates to:
  /// **'Two doses have the same time.'**
  String get treatmentTimeRepeated;

  /// No description provided for @treatmentSameAmount.
  ///
  /// In en, this message translates to:
  /// **'Is the amount the same each time?'**
  String get treatmentSameAmount;

  /// No description provided for @treatmentDifferentAmount.
  ///
  /// In en, this message translates to:
  /// **'No, it differs'**
  String get treatmentDifferentAmount;

  /// No description provided for @treatmentSameAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose whether the amount is the same each time.'**
  String get treatmentSameAmountMissing;

  /// No description provided for @treatmentAmountOf.
  ///
  /// In en, this message translates to:
  /// **'Amount {number}'**
  String treatmentAmountOf(int number);

  /// No description provided for @treatmentAmountEachMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount for each dose.'**
  String get treatmentAmountEachMissing;

  /// No description provided for @treatmentDays.
  ///
  /// In en, this message translates to:
  /// **'On which days?'**
  String get treatmentDays;

  /// No description provided for @treatmentDaysEvery.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get treatmentDaysEvery;

  /// No description provided for @treatmentDaysChosen.
  ///
  /// In en, this message translates to:
  /// **'On chosen days'**
  String get treatmentDaysChosen;

  /// No description provided for @treatmentDaysQuestion.
  ///
  /// In en, this message translates to:
  /// **'Choose every day or chosen days.'**
  String get treatmentDaysQuestion;

  /// No description provided for @treatmentDaysMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one day.'**
  String get treatmentDaysMissing;

  /// Monday first, separated by single spaces. The history is read back by these words.
  ///
  /// In en, this message translates to:
  /// **'Mon Tue Wed Thu Fri Sat Sun'**
  String get treatmentWeekdays;

  /// No description provided for @treatmentTimeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get treatmentTimeAdd;

  /// No description provided for @treatmentTimeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {time}'**
  String treatmentTimeRemove(String time);

  /// No description provided for @treatmentRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind at these times?'**
  String get treatmentRemind;

  /// No description provided for @treatmentPrescribedBy.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by and when'**
  String get treatmentPrescribedBy;

  /// No description provided for @treatmentKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'The doctor said not to stop it suddenly'**
  String get treatmentKeepGoing;

  /// No description provided for @treatmentDiscussed.
  ///
  /// In en, this message translates to:
  /// **'Discussed with a doctor, and when'**
  String get treatmentDiscussed;

  /// No description provided for @treatmentTellDoctor.
  ///
  /// In en, this message translates to:
  /// **'Tell the doctor about every oil and supplement: some affect medicines.'**
  String get treatmentTellDoctor;

  /// No description provided for @treatmentStartedOn.
  ///
  /// In en, this message translates to:
  /// **'Started on'**
  String get treatmentStartedOn;

  /// No description provided for @treatmentStartedHint.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t remember, leave it empty.'**
  String get treatmentStartedHint;

  /// No description provided for @treatmentChooseWhen.
  ///
  /// In en, this message translates to:
  /// **'Choose when it is given.'**
  String get treatmentChooseWhen;

  /// No description provided for @treatmentChooseWhat.
  ///
  /// In en, this message translates to:
  /// **'Choose what it is.'**
  String get treatmentChooseWhat;

  /// No description provided for @treatmentNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the name.'**
  String get treatmentNameMissing;

  /// No description provided for @treatmentAmountMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount.'**
  String get treatmentAmountMissing;

  /// No description provided for @treatmentUnitMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the unit.'**
  String get treatmentUnitMissing;

  /// No description provided for @treatmentFlowMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the flow.'**
  String get treatmentFlowMissing;

  /// No description provided for @treatmentMinutesMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the minutes.'**
  String get treatmentMinutesMissing;

  /// No description provided for @treatmentNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number. A decimal comma or point is fine.'**
  String get treatmentNumberInvalid;

  /// No description provided for @treatmentAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'“{number}” can be read in two ways. Which one is it?'**
  String treatmentAmbiguous(String number);

  /// No description provided for @treatmentChangeQuestion.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get treatmentChangeQuestion;

  /// No description provided for @treatmentChangeReal.
  ///
  /// In en, this message translates to:
  /// **'The treatment changed'**
  String get treatmentChangeReal;

  /// No description provided for @treatmentChangeRealHint.
  ///
  /// In en, this message translates to:
  /// **'kept in the history'**
  String get treatmentChangeRealHint;

  /// No description provided for @treatmentChangeFix.
  ///
  /// In en, this message translates to:
  /// **'I am fixing a typing mistake'**
  String get treatmentChangeFix;

  /// No description provided for @treatmentChangeFixHint.
  ///
  /// In en, this message translates to:
  /// **'it was never given like that'**
  String get treatmentChangeFixHint;

  /// No description provided for @treatmentChangeMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose whether the treatment changed or you are fixing a mistake.'**
  String get treatmentChangeMissing;

  /// No description provided for @treatmentFixSince.
  ///
  /// In en, this message translates to:
  /// **'The correction applies from {date}, the last change of the treatment. Earlier days stay as they are.'**
  String treatmentFixSince(String date);

  /// No description provided for @treatmentFixAll.
  ///
  /// In en, this message translates to:
  /// **'The correction applies from the start.'**
  String get treatmentFixAll;

  /// No description provided for @treatmentFixMarksTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 dose is marked with the old amount} other{{count} doses are marked with the old amount}}'**
  String treatmentFixMarksTitle(int count);

  /// No description provided for @treatmentFixMarksBody.
  ///
  /// In en, this message translates to:
  /// **'Correct what is recorded for them too?'**
  String get treatmentFixMarksBody;

  /// No description provided for @treatmentFixMarksYes.
  ///
  /// In en, this message translates to:
  /// **'Correct those too'**
  String get treatmentFixMarksYes;

  /// No description provided for @treatmentFixMarksNo.
  ///
  /// In en, this message translates to:
  /// **'Leave them as recorded'**
  String get treatmentFixMarksNo;

  /// No description provided for @treatmentPastTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{From {from} to {to} there is 1 dose marked with {old}} other{From {from} to {to} there are {count} doses marked with {old}}}'**
  String treatmentPastTitle(int count, String from, String to, String old);

  /// No description provided for @treatmentPastBody.
  ///
  /// In en, this message translates to:
  /// **'Were they given with {now}?'**
  String treatmentPastBody(String now);

  /// No description provided for @treatmentPastAll.
  ///
  /// In en, this message translates to:
  /// **'Yes, all with the new one'**
  String get treatmentPastAll;

  /// No description provided for @treatmentPastNone.
  ///
  /// In en, this message translates to:
  /// **'No, with the old one'**
  String get treatmentPastNone;

  /// No description provided for @treatmentPastSome.
  ///
  /// In en, this message translates to:
  /// **'Not all'**
  String get treatmentPastSome;

  /// No description provided for @treatmentPastAidTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{From {from} to {to} it was given once during an episode} other{From {from} to {to} it was given {count} times during an episode}}'**
  String treatmentPastAidTitle(int count, String from, String to);

  /// No description provided for @treatmentTodayAidTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{It was already given once during an episode today} other{It was already given {count} times during an episode today}}'**
  String treatmentTodayAidTitle(int count);

  /// No description provided for @treatmentPastAidRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded with: {old}.'**
  String treatmentPastAidRecorded(String old);

  /// No description provided for @treatmentPastAidKept.
  ///
  /// In en, this message translates to:
  /// **'The amount you entered does not change.'**
  String get treatmentPastAidKept;

  /// No description provided for @treatmentPastAidChoose.
  ///
  /// In en, this message translates to:
  /// **'Which were given with {now}?'**
  String treatmentPastAidChoose(String now);

  /// No description provided for @treatmentFixAidTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Aid during an episode is recorded once with the old dose or strength} other{Aid during an episode is recorded {count} times with the old dose or strength}}'**
  String treatmentFixAidTitle(int count);

  /// No description provided for @treatmentChangeFrom.
  ///
  /// In en, this message translates to:
  /// **'Change applies from'**
  String get treatmentChangeFrom;

  /// No description provided for @treatmentMarkedTitle.
  ///
  /// In en, this message translates to:
  /// **'A dose is already marked on {date}'**
  String treatmentMarkedTitle(String date);

  /// No description provided for @treatmentMarkedBody.
  ///
  /// In en, this message translates to:
  /// **'When does the change apply from? What is already marked keeps the amount it was marked with. If the time is new and you choose the earlier date, the marks move to the new time.'**
  String get treatmentMarkedBody;

  /// No description provided for @treatmentMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Marks at {time}'**
  String treatmentMoveTitle(String time);

  /// No description provided for @treatmentMoveBody.
  ///
  /// In en, this message translates to:
  /// **'Several times have changed. Which new time is the same dose?'**
  String get treatmentMoveBody;

  /// No description provided for @treatmentMoveTo.
  ///
  /// In en, this message translates to:
  /// **'It is now {time}'**
  String treatmentMoveTo(String time);

  /// No description provided for @treatmentMoveStay.
  ///
  /// In en, this message translates to:
  /// **'Leave them at {time}'**
  String treatmentMoveStay(String time);

  /// No description provided for @treatmentFromDay.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String treatmentFromDay(String date);

  /// No description provided for @treatmentReason.
  ///
  /// In en, this message translates to:
  /// **'Reason, optional'**
  String get treatmentReason;

  /// No description provided for @treatmentDateMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the date.'**
  String get treatmentDateMissing;

  /// No description provided for @treatmentSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get treatmentSaved;

  /// No description provided for @treatmentSavedDose.
  ///
  /// In en, this message translates to:
  /// **'Saved: {what}.'**
  String treatmentSavedDose(String what);

  /// No description provided for @treatmentDoseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 dose} other{{count} doses}}'**
  String treatmentDoseCount(int count);

  /// No description provided for @treatmentStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stopping'**
  String get treatmentStopTitle;

  /// No description provided for @treatmentStopNotice.
  ///
  /// In en, this message translates to:
  /// **'Before stopping,'**
  String get treatmentStopNotice;

  /// No description provided for @treatmentStopNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'talk to the doctor. Stopping some medicines suddenly is risky.'**
  String get treatmentStopNoticeBody;

  /// No description provided for @treatmentStopFrom.
  ///
  /// In en, this message translates to:
  /// **'First day without it'**
  String get treatmentStopFrom;

  /// No description provided for @treatmentStop.
  ///
  /// In en, this message translates to:
  /// **'Stopped from this date'**
  String get treatmentStop;

  /// No description provided for @treatmentStopSaved.
  ///
  /// In en, this message translates to:
  /// **'The stop is recorded.'**
  String get treatmentStopSaved;

  /// No description provided for @treatmentStopMistake.
  ///
  /// In en, this message translates to:
  /// **'It was not stopped'**
  String get treatmentStopMistake;

  /// No description provided for @treatmentResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Starting again'**
  String get treatmentResumeTitle;

  /// No description provided for @treatmentResumeHint.
  ///
  /// In en, this message translates to:
  /// **'The break stays in the records. It continues with what is filled in above.'**
  String get treatmentResumeHint;

  /// No description provided for @treatmentResumeFrom.
  ///
  /// In en, this message translates to:
  /// **'Starts again from'**
  String get treatmentResumeFrom;

  /// No description provided for @treatmentResume.
  ///
  /// In en, this message translates to:
  /// **'Start again from this date'**
  String get treatmentResume;

  /// No description provided for @treatmentContinuesFrom.
  ///
  /// In en, this message translates to:
  /// **'Started again from {date}.'**
  String treatmentContinuesFrom(String date);

  /// No description provided for @treatmentHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'The old dose stays in the history and the change appears on the timeline. Episodes already recorded keep the dose given at the time.'**
  String get treatmentHistoryHint;

  /// No description provided for @treatmentDelete.
  ///
  /// In en, this message translates to:
  /// **'Added by mistake, delete'**
  String get treatmentDelete;

  /// No description provided for @treatmentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String treatmentDeleteTitle(String name);

  /// No description provided for @treatmentDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will disappear together with its history. If it was really given, record a stop instead.'**
  String get treatmentDeleteBody;

  /// No description provided for @treatmentDeleteUsed.
  ///
  /// In en, this message translates to:
  /// **'There are doses, aid given or signs recorded for this, so it cannot be deleted. Record a stop instead.'**
  String get treatmentDeleteUsed;

  /// No description provided for @treatmentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted.'**
  String get treatmentDeleted;

  /// No description provided for @treatmentIntakes.
  ///
  /// In en, this message translates to:
  /// **'Medicines and supplements'**
  String get treatmentIntakes;

  /// No description provided for @treatmentIntakesToday.
  ///
  /// In en, this message translates to:
  /// **'Medicines and supplements today'**
  String get treatmentIntakesToday;

  /// No description provided for @treatmentHourGiven.
  ///
  /// In en, this message translates to:
  /// **'All given'**
  String get treatmentHourGiven;

  /// No description provided for @treatmentDoseOf.
  ///
  /// In en, this message translates to:
  /// **'dose {number} of {total}'**
  String treatmentDoseOf(int number, int total);

  /// No description provided for @treatmentIntakesOpen.
  ///
  /// In en, this message translates to:
  /// **'Doses by day'**
  String get treatmentIntakesOpen;

  /// No description provided for @treatmentIntakesTitle.
  ///
  /// In en, this message translates to:
  /// **'Doses: {name}'**
  String treatmentIntakesTitle(String name);

  /// No description provided for @treatmentIntakesEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is nothing in the plan for this day.'**
  String get treatmentIntakesEmpty;

  /// No description provided for @treatmentIntakesHint.
  ///
  /// In en, this message translates to:
  /// **'A dose without a mark stays “no record”, not “missed”.'**
  String get treatmentIntakesHint;

  /// No description provided for @treatmentNoRecord.
  ///
  /// In en, this message translates to:
  /// **'No record'**
  String get treatmentNoRecord;

  /// No description provided for @treatmentLateDoses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Yesterday evening: 1 dose without a mark} other{Yesterday evening: {count} doses without a mark}}'**
  String treatmentLateDoses(int count);

  /// No description provided for @treatmentMarkedByTwo.
  ///
  /// In en, this message translates to:
  /// **'marked by two people: {marks}'**
  String treatmentMarkedByTwo(String marks);

  /// No description provided for @treatmentOtherStatus.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get treatmentOtherStatus;

  /// No description provided for @treatmentAllGiven.
  ///
  /// In en, this message translates to:
  /// **'Everything was given'**
  String get treatmentAllGiven;

  /// No description provided for @treatmentAllGivenSoFar.
  ///
  /// In en, this message translates to:
  /// **'Everything so far was given'**
  String get treatmentAllGivenSoFar;

  /// No description provided for @treatmentPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get treatmentPreviousDay;

  /// No description provided for @treatmentNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get treatmentNextDay;

  /// No description provided for @treatmentPlanned.
  ///
  /// In en, this message translates to:
  /// **'Per the plan: {value}'**
  String treatmentPlanned(String value);

  /// No description provided for @treatmentStatusMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose what happened.'**
  String get treatmentStatusMissing;

  /// No description provided for @treatmentActualTime.
  ///
  /// In en, this message translates to:
  /// **'Actual time, optional'**
  String get treatmentActualTime;

  /// No description provided for @treatmentActualDay.
  ///
  /// In en, this message translates to:
  /// **'Day of the actual time'**
  String get treatmentActualDay;

  /// No description provided for @treatmentWhichDay.
  ///
  /// In en, this message translates to:
  /// **'Which day was {time}?'**
  String treatmentWhichDay(String time);

  /// No description provided for @treatmentSameDayAt.
  ///
  /// In en, this message translates to:
  /// **'Same day, {date}'**
  String treatmentSameDayAt(String date);

  /// No description provided for @treatmentNextDayAt.
  ///
  /// In en, this message translates to:
  /// **'Next day, {date}'**
  String treatmentNextDayAt(String date);

  /// No description provided for @treatmentActualAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount actually given, optional'**
  String get treatmentActualAmount;

  /// No description provided for @treatmentActualHint.
  ///
  /// In en, this message translates to:
  /// **'If you gave a different amount, what you actually gave is recorded and the plan stays the same.'**
  String get treatmentActualHint;

  /// No description provided for @treatmentActualAt.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String treatmentActualAt(String time);

  /// No description provided for @treatmentTimeAhead.
  ///
  /// In en, this message translates to:
  /// **'This time has not come yet.'**
  String get treatmentTimeAhead;

  /// No description provided for @treatmentAheadTitle.
  ///
  /// In en, this message translates to:
  /// **'{time} has not come yet'**
  String treatmentAheadTitle(String time);

  /// No description provided for @treatmentAheadBody.
  ///
  /// In en, this message translates to:
  /// **'Mark it now only if it has already been given or decided.'**
  String get treatmentAheadBody;

  /// No description provided for @treatmentAheadConfirm.
  ///
  /// In en, this message translates to:
  /// **'Mark it'**
  String get treatmentAheadConfirm;

  /// No description provided for @treatmentMarkedByOther.
  ///
  /// In en, this message translates to:
  /// **'Marked by {who}. That mark is removed on the phone where it was made; here you can record your own.'**
  String treatmentMarkedByOther(String who);

  /// No description provided for @treatmentOtherParent.
  ///
  /// In en, this message translates to:
  /// **'another phone'**
  String get treatmentOtherParent;

  /// No description provided for @treatmentThisPhone.
  ///
  /// In en, this message translates to:
  /// **'this phone'**
  String get treatmentThisPhone;

  /// No description provided for @treatmentOtherPhone.
  ///
  /// In en, this message translates to:
  /// **'another phone'**
  String get treatmentOtherPhone;

  /// No description provided for @treatmentClearMark.
  ///
  /// In en, this message translates to:
  /// **'Remove the mark'**
  String get treatmentClearMark;

  /// No description provided for @treatmentCleared.
  ///
  /// In en, this message translates to:
  /// **'The mark is removed. There is no record.'**
  String get treatmentCleared;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports: {name}'**
  String reportsTitle(String name);

  /// No description provided for @reportsTabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get reportsTabCalendar;

  /// No description provided for @reportsTabTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get reportsTabTimeline;

  /// No description provided for @reportsTabFactors.
  ///
  /// In en, this message translates to:
  /// **'Factors'**
  String get reportsTabFactors;

  /// No description provided for @reportsDoctorReport.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s report'**
  String get reportsDoctorReport;

  /// No description provided for @reportsModeLabel.
  ///
  /// In en, this message translates to:
  /// **'What to show'**
  String get reportsModeLabel;

  /// No description provided for @reportsModeEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get reportsModeEpisodes;

  /// No description provided for @reportsPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get reportsPreviousMonth;

  /// No description provided for @reportsNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get reportsNextMonth;

  /// No description provided for @reportsChooseMonth.
  ///
  /// In en, this message translates to:
  /// **'Choose a month, now {month}'**
  String reportsChooseMonth(String month);

  /// No description provided for @reportsCellHours.
  ///
  /// In en, this message translates to:
  /// **'{date}: {hours} in episodes'**
  String reportsCellHours(String date, String hours);

  /// No description provided for @reportsCellAtLeast.
  ///
  /// In en, this message translates to:
  /// **'{date}: at least {hours} in episodes'**
  String reportsCellAtLeast(String date, String hours);

  /// No description provided for @reportsCellNoEpisode.
  ///
  /// In en, this message translates to:
  /// **'{date}: no episodes, confirmed'**
  String reportsCellNoEpisode(String date);

  /// No description provided for @reportsCellUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'{date}: no recorded episode, not confirmed'**
  String reportsCellUnconfirmed(String date);

  /// No description provided for @reportsCellNoData.
  ///
  /// In en, this message translates to:
  /// **'{date}: no data'**
  String reportsCellNoData(String date);

  /// No description provided for @reportsLegendZero.
  ///
  /// In en, this message translates to:
  /// **'0 h'**
  String get reportsLegendZero;

  /// No description provided for @reportsLegendUnder1.
  ///
  /// In en, this message translates to:
  /// **'under 1 h'**
  String get reportsLegendUnder1;

  /// No description provided for @reportsLegend1to3.
  ///
  /// In en, this message translates to:
  /// **'1–3 h'**
  String get reportsLegend1to3;

  /// No description provided for @reportsLegend3to6.
  ///
  /// In en, this message translates to:
  /// **'3–6 h'**
  String get reportsLegend3to6;

  /// No description provided for @reportsLegendOver6.
  ///
  /// In en, this message translates to:
  /// **'over 6 h'**
  String get reportsLegendOver6;

  /// No description provided for @reportsFilledDays.
  ///
  /// In en, this message translates to:
  /// **'completed days'**
  String get reportsFilledDays;

  /// No description provided for @reportsDaysWithEpisode.
  ///
  /// In en, this message translates to:
  /// **'days with an episode'**
  String get reportsDaysWithEpisode;

  /// No description provided for @reportsDaysWithoutEpisode.
  ///
  /// In en, this message translates to:
  /// **'days without an episode'**
  String get reportsDaysWithoutEpisode;

  /// No description provided for @reportsEpisodesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{episode} other{episodes}}'**
  String reportsEpisodesCount(int count);

  /// No description provided for @reportsHoursTotal.
  ///
  /// In en, this message translates to:
  /// **'in episodes'**
  String get reportsHoursTotal;

  /// No description provided for @reportsHoursLongest.
  ///
  /// In en, this message translates to:
  /// **'longest known'**
  String get reportsHoursLongest;

  /// No description provided for @reportsEpisodesWithAid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{episode with help given} other{episodes with help given}}'**
  String reportsEpisodesWithAid(int count);

  /// No description provided for @reportsUnclearDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{On 1 more completed day no episode is recorded, but it is not confirmed that there was none.} other{On {count} more completed days no episode is recorded, but it is not confirmed that there was none.}}'**
  String reportsUnclearDays(int count);

  /// No description provided for @reportsStatesTitle.
  ///
  /// In en, this message translates to:
  /// **'State between episodes'**
  String get reportsStatesTitle;

  /// No description provided for @reportsStateDays.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} days'**
  String reportsStateDays(int count, int total);

  /// No description provided for @reportsStateWithoutEpisode.
  ///
  /// In en, this message translates to:
  /// **'{count} of them had no episode at all'**
  String reportsStateWithoutEpisode(int count);

  /// No description provided for @reportsChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Episodes and daily state'**
  String get reportsChartTitle;

  /// No description provided for @reportsChartHint.
  ///
  /// In en, this message translates to:
  /// **'Touch the chart to see a day.'**
  String get reportsChartHint;

  /// No description provided for @reportsChartDescription.
  ///
  /// In en, this message translates to:
  /// **'Hours of plegia and dystonia and the state between episodes for each day, {period}.'**
  String reportsChartDescription(String period);

  /// No description provided for @reportsChartNoDataDays.
  ///
  /// In en, this message translates to:
  /// **'No data for {count} of {total} days.'**
  String reportsChartNoDataDays(int count, int total);

  /// No description provided for @reportsChartEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier period'**
  String get reportsChartEarlier;

  /// No description provided for @reportsChartLater.
  ///
  /// In en, this message translates to:
  /// **'Later period'**
  String get reportsChartLater;

  /// No description provided for @reportsChartIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness'**
  String get reportsChartIllness;

  /// No description provided for @reportsChartTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get reportsChartTravel;

  /// No description provided for @reportsLegendSeizure.
  ///
  /// In en, this message translates to:
  /// **'seizure'**
  String get reportsLegendSeizure;

  /// No description provided for @reportsLegendOtherType.
  ///
  /// In en, this message translates to:
  /// **'other type'**
  String get reportsLegendOtherType;

  /// No description provided for @reportsLegendChange.
  ///
  /// In en, this message translates to:
  /// **'1, 2: treatment change'**
  String get reportsLegendChange;

  /// No description provided for @reportsOpenDay.
  ///
  /// In en, this message translates to:
  /// **'Open this day'**
  String get reportsOpenDay;

  /// No description provided for @reportsPeriodRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String reportsPeriodRange(String from, String to);

  /// No description provided for @reportsChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Treatment changes'**
  String get reportsChangesTitle;

  /// No description provided for @reportsChangesNone.
  ///
  /// In en, this message translates to:
  /// **'No treatment changes recorded in this period.'**
  String get reportsChangesNone;

  /// No description provided for @reportsChangeFromTo.
  ///
  /// In en, this message translates to:
  /// **'from {before} to {after}'**
  String reportsChangeFromTo(String before, String after);

  /// No description provided for @reportsChangeUnknownItem.
  ///
  /// In en, this message translates to:
  /// **'treatment'**
  String get reportsChangeUnknownItem;

  /// No description provided for @reportsComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Recorded before and after {date}'**
  String reportsComparisonTitle(String date);

  /// No description provided for @reportsBefore.
  ///
  /// In en, this message translates to:
  /// **'before'**
  String get reportsBefore;

  /// No description provided for @reportsAfter.
  ///
  /// In en, this message translates to:
  /// **'after'**
  String get reportsAfter;

  /// No description provided for @reportsRowDays.
  ///
  /// In en, this message translates to:
  /// **'Days in period'**
  String get reportsRowDays;

  /// No description provided for @reportsRowFilled.
  ///
  /// In en, this message translates to:
  /// **'Completed days'**
  String get reportsRowFilled;

  /// No description provided for @reportsRowWithEpisode.
  ///
  /// In en, this message translates to:
  /// **'Days with an episode'**
  String get reportsRowWithEpisode;

  /// No description provided for @reportsRowEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get reportsRowEpisodes;

  /// No description provided for @reportsRowWithAid.
  ///
  /// In en, this message translates to:
  /// **'Episodes with help given'**
  String get reportsRowWithAid;

  /// No description provided for @reportsRowMissed.
  ///
  /// In en, this message translates to:
  /// **'Days with a missed dose'**
  String get reportsRowMissed;

  /// No description provided for @reportsRowState.
  ///
  /// In en, this message translates to:
  /// **'{state}, days'**
  String reportsRowState(String state);

  /// No description provided for @reportsRowIllness.
  ///
  /// In en, this message translates to:
  /// **'Days with illness'**
  String get reportsRowIllness;

  /// No description provided for @reportsRowTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel days'**
  String get reportsRowTravel;

  /// No description provided for @reportsComparisonStates.
  ///
  /// In en, this message translates to:
  /// **'Weakness, stiffness and missed doses are out of the days for which something was recorded about them.'**
  String get reportsComparisonStates;

  /// No description provided for @reportsComparisonBeforeShort.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{No recorded days before the change.} =1{Only 1 day before the change, less than 4 weeks.} other{Only {days} days before the change, less than 4 weeks.}}'**
  String reportsComparisonBeforeShort(int days);

  /// No description provided for @reportsComparisonAfterShort.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Only 1 day since the change, less than 4 weeks.} other{Only {days} days since the change, less than 4 weeks.}}'**
  String reportsComparisonAfterShort(int days);

  /// No description provided for @reportsComparisonNoneAfter.
  ///
  /// In en, this message translates to:
  /// **'No full day has passed since the change yet.'**
  String get reportsComparisonNoneAfter;

  /// No description provided for @reportsComparisonNote.
  ///
  /// In en, this message translates to:
  /// **'Episodes also vary on their own. These numbers do not show whether the medicine helps. Discuss them with the doctor.'**
  String get reportsComparisonNote;

  /// No description provided for @reportsFactorsIntro.
  ///
  /// In en, this message translates to:
  /// **'What happened on the same days.'**
  String get reportsFactorsIntro;

  /// No description provided for @reportsFactorsNoCause.
  ///
  /// In en, this message translates to:
  /// **'This does not show cause.'**
  String get reportsFactorsNoCause;

  /// No description provided for @reportsOutcomeEpisode.
  ///
  /// In en, this message translates to:
  /// **'episode'**
  String get reportsOutcomeEpisode;

  /// No description provided for @reportsOutcomeWeakness.
  ///
  /// In en, this message translates to:
  /// **'weakness'**
  String get reportsOutcomeWeakness;

  /// No description provided for @reportsOutcomeStiffness.
  ///
  /// In en, this message translates to:
  /// **'stiffness'**
  String get reportsOutcomeStiffness;

  /// No description provided for @reportsFactorWith.
  ///
  /// In en, this message translates to:
  /// **'Days with this: {outcome} on {hits} of {days}'**
  String reportsFactorWith(String outcome, int hits, int days);

  /// No description provided for @reportsFactorWithout.
  ///
  /// In en, this message translates to:
  /// **'Other days: {outcome} on {hits} of {days}'**
  String reportsFactorWithout(String outcome, int hits, int days);

  /// No description provided for @reportsFactorsNote.
  ///
  /// In en, this message translates to:
  /// **'Only completed days are counted. Factors with fewer than {days} days are not shown.'**
  String reportsFactorsNote(int days);

  /// No description provided for @reportsFactorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No factor to show for this period'**
  String get reportsFactorsEmpty;

  /// No description provided for @reportsPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get reportsPeriodLabel;

  /// No description provided for @reportsPeriod4Weeks.
  ///
  /// In en, this message translates to:
  /// **'4 weeks'**
  String get reportsPeriod4Weeks;

  /// No description provided for @reportsPeriod12Weeks.
  ///
  /// In en, this message translates to:
  /// **'12 weeks'**
  String get reportsPeriod12Weeks;

  /// No description provided for @reportsPeriod6Months.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get reportsPeriod6Months;

  /// No description provided for @reportsPeriodYear.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get reportsPeriodYear;

  /// No description provided for @reportsFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get reportsFrom;

  /// No description provided for @reportsTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get reportsTo;

  /// No description provided for @reportsReportHeading.
  ///
  /// In en, this message translates to:
  /// **'{name}, {age}, AHC'**
  String reportsReportHeading(String name, String age);

  /// No description provided for @reportsReportPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period: {from} to {to}. Recorded at home.'**
  String reportsReportPeriod(String from, String to);

  /// No description provided for @reportsReportTitle.
  ///
  /// In en, this message translates to:
  /// **'AHC Diary: doctor\'s report'**
  String get reportsReportTitle;

  /// No description provided for @reportsReportFooter.
  ///
  /// In en, this message translates to:
  /// **'Home diary. Not a medical assessment. Created on {date}.'**
  String reportsReportFooter(String date);

  /// No description provided for @reportsReportPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String reportsReportPage(int page, int total);

  /// No description provided for @reportsReportEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is recorded in this period'**
  String get reportsReportEmpty;

  /// No description provided for @reportsColumnType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get reportsColumnType;

  /// No description provided for @reportsColumnCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get reportsColumnCount;

  /// No description provided for @reportsColumnMedian.
  ///
  /// In en, this message translates to:
  /// **'Median'**
  String get reportsColumnMedian;

  /// No description provided for @reportsColumnTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get reportsColumnTotal;

  /// No description provided for @reportsColumnTimes.
  ///
  /// In en, this message translates to:
  /// **'times'**
  String get reportsColumnTimes;

  /// No description provided for @reportsColumnMinutes.
  ///
  /// In en, this message translates to:
  /// **'time to giving, median'**
  String get reportsColumnMinutes;

  /// No description provided for @reportsTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Episodes by type'**
  String get reportsTypesTitle;

  /// No description provided for @reportsTypesNote.
  ///
  /// In en, this message translates to:
  /// **'An episode is counted on the day it started. The total time covers only this period, and overlapping minutes count once.'**
  String get reportsTypesNote;

  /// No description provided for @reportsBilateral.
  ///
  /// In en, this message translates to:
  /// **'Both sides: {count} of {total} with an arm or leg marked.'**
  String reportsBilateral(int count, int total);

  /// No description provided for @reportsEndUnknown.
  ///
  /// In en, this message translates to:
  /// **'With an unknown end: {count}. They are not part of the median or of “ended within 30 min”.'**
  String reportsEndUnknown(int count);

  /// No description provided for @reportsWithin30.
  ///
  /// In en, this message translates to:
  /// **'Ended within 30 min: {count} of {total} with a known end.'**
  String reportsWithin30(int count, int total);

  /// No description provided for @reportsLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest of known duration: {duration}.'**
  String reportsLongest(String duration);

  /// No description provided for @reportsWithAid.
  ///
  /// In en, this message translates to:
  /// **'With help given: {count} of {total}.'**
  String reportsWithAid(int count, int total);

  /// No description provided for @reportsStartNotSeen.
  ///
  /// In en, this message translates to:
  /// **'Start or end time approximate: {count} of {total}.'**
  String reportsStartNotSeen(int count, int total);

  /// No description provided for @reportsAidTitle.
  ///
  /// In en, this message translates to:
  /// **'Help during episodes'**
  String get reportsAidTitle;

  /// No description provided for @reportsAidNone.
  ///
  /// In en, this message translates to:
  /// **'No help recorded.'**
  String get reportsAidNone;

  /// No description provided for @reportsLegendUnclear.
  ///
  /// In en, this message translates to:
  /// **'no episode recorded, not confirmed'**
  String get reportsLegendUnclear;

  /// No description provided for @reportsDoses.
  ///
  /// In en, this message translates to:
  /// **'given {given}, missed {missed}, no record {unmarked} of {due} due'**
  String reportsDoses(int given, int missed, int unmarked, int due);

  /// No description provided for @reportsDosesOther.
  ///
  /// In en, this message translates to:
  /// **'partly, vomited or not sure: {count}'**
  String reportsDosesOther(int count);

  /// No description provided for @reportsDosesOffPlan.
  ///
  /// In en, this message translates to:
  /// **'outside the plan: {count}'**
  String reportsDosesOffPlan(int count);

  /// No description provided for @reportsDosesDiffer.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{for 1 dose two people recorded different answers; the newer one counts} other{for {count} doses two people recorded different answers; the newer ones count}}'**
  String reportsDosesDiffer(int count);

  /// No description provided for @reportsOtherMark.
  ///
  /// In en, this message translates to:
  /// **'the other record: {text}'**
  String reportsOtherMark(String text);

  /// No description provided for @reportsMarkedDetails.
  ///
  /// In en, this message translates to:
  /// **'recorded by two people, with a different dose, amount or time'**
  String get reportsMarkedDetails;

  /// No description provided for @reportsMarkedByTwo.
  ///
  /// In en, this message translates to:
  /// **'recorded by two people'**
  String get reportsMarkedByTwo;

  /// No description provided for @reportsMarkedDiffers.
  ///
  /// In en, this message translates to:
  /// **'two people recorded different answers, the newer one is shown'**
  String get reportsMarkedDiffers;

  /// No description provided for @reportsAnsweredDiffers.
  ///
  /// In en, this message translates to:
  /// **'two people answered differently'**
  String get reportsAnsweredDiffers;

  /// No description provided for @reportsComparisonOther.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In this period there is also another change: {list}.} other{In this period there are also other changes: {list}.}}'**
  String reportsComparisonOther(int count, String list);

  /// No description provided for @reportsComparisonFactors.
  ///
  /// In en, this message translates to:
  /// **'Illness and travel are counted only when recorded. No record does not mean there was none.'**
  String get reportsComparisonFactors;

  /// No description provided for @reportsFactorsMissing.
  ///
  /// In en, this message translates to:
  /// **'A completed day with no record for a factor is counted among the other days. No record does not mean the factor was not there.'**
  String get reportsFactorsMissing;

  /// No description provided for @reportsFactorsUnclear.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{On 1 of the completed days it is not confirmed that there was no episode. It is counted as a day without a recorded episode.} other{On {count} of the completed days it is not confirmed that there was no episode. They are counted as days without a recorded episode.}}'**
  String reportsFactorsUnclear(int count);

  /// No description provided for @reportsReportFooterPatient.
  ///
  /// In en, this message translates to:
  /// **'Home diary. Not a medical assessment. Data as of {archive}, printed on {date}.'**
  String reportsReportFooterPatient(String archive, String date);

  /// No description provided for @reportsTreatmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Ongoing treatment and supplements, as recorded in the diary'**
  String get reportsTreatmentTitle;

  /// No description provided for @reportsTreatmentNoRecord.
  ///
  /// In en, this message translates to:
  /// **'no doses recorded'**
  String get reportsTreatmentNoRecord;

  /// No description provided for @reportsDoseStrength.
  ///
  /// In en, this message translates to:
  /// **'strength {value}'**
  String reportsDoseStrength(String value);

  /// No description provided for @reportsTreatmentFrom.
  ///
  /// In en, this message translates to:
  /// **'from {date}'**
  String reportsTreatmentFrom(String date);

  /// No description provided for @reportsTreatmentAgain.
  ///
  /// In en, this message translates to:
  /// **'started again on {date}'**
  String reportsTreatmentAgain(String date);

  /// No description provided for @reportsSeries.
  ///
  /// In en, this message translates to:
  /// **'{records, plural, =1{Series of short episodes: 1 record, counted as one, with about {episodes} episodes in it.} other{Series of short episodes: {records} records, each counted as one, with about {episodes} episodes in all.}}'**
  String reportsSeries(int records, int episodes);

  /// No description provided for @reportsInParts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode is recorded in parts marked as one; its duration is the sum of the parts.} other{{count} episodes are recorded in parts marked as one; their duration is the sum of the parts.}}'**
  String reportsInParts(int count);

  /// No description provided for @reportsOwnTypes.
  ///
  /// In en, this message translates to:
  /// **'Under “Other”: {list}.'**
  String reportsOwnTypes(String list);

  /// No description provided for @reportsRecurrenceContinued.
  ///
  /// In en, this message translates to:
  /// **'Later parts of the same episode, not counted here: {count}.'**
  String reportsRecurrenceContinued(int count);

  /// No description provided for @reportsPart.
  ///
  /// In en, this message translates to:
  /// **'part {number} of {total} of the same episode'**
  String reportsPart(int number, int total);

  /// No description provided for @reportsMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More about the episodes'**
  String get reportsMoreTitle;

  /// No description provided for @reportsRecurrence.
  ///
  /// In en, this message translates to:
  /// **'Started within 2 hours after the previous one ended: {count} of {total} for which the end of the previous one is known.'**
  String reportsRecurrence(int count, int total);

  /// No description provided for @reportsRecurrenceOverlap.
  ///
  /// In en, this message translates to:
  /// **'Started while another one was still going on: {count}.'**
  String reportsRecurrenceOverlap(int count);

  /// No description provided for @reportsRecurrenceUnknown.
  ///
  /// In en, this message translates to:
  /// **'The end of the previous one is not known: {count}.'**
  String reportsRecurrenceUnknown(int count);

  /// No description provided for @reportsDurationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Episodes by duration: {count}'**
  String reportsDurationsTitle(int count);

  /// No description provided for @reportsColumnDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get reportsColumnDuration;

  /// No description provided for @reportsBandUpTo1.
  ///
  /// In en, this message translates to:
  /// **'up to 1 h'**
  String get reportsBandUpTo1;

  /// No description provided for @reportsBandUpTo6.
  ///
  /// In en, this message translates to:
  /// **'over 1 to 6 h'**
  String get reportsBandUpTo6;

  /// No description provided for @reportsBandUpTo12.
  ///
  /// In en, this message translates to:
  /// **'over 6 to 12 h'**
  String get reportsBandUpTo12;

  /// No description provided for @reportsBandUpTo24.
  ///
  /// In en, this message translates to:
  /// **'over 12 to 24 h'**
  String get reportsBandUpTo24;

  /// No description provided for @reportsBandOver24.
  ///
  /// In en, this message translates to:
  /// **'over 24 h'**
  String get reportsBandOver24;

  /// No description provided for @reportsBandOpen.
  ///
  /// In en, this message translates to:
  /// **'still going on'**
  String get reportsBandOpen;

  /// No description provided for @reportsSidesTitle.
  ///
  /// In en, this message translates to:
  /// **'Plegia and dystonia by side'**
  String get reportsSidesTitle;

  /// No description provided for @reportsColumnSide.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get reportsColumnSide;

  /// No description provided for @reportsSideUnmarked.
  ///
  /// In en, this message translates to:
  /// **'side not recorded'**
  String get reportsSideUnmarked;

  /// No description provided for @reportsSidesNote.
  ///
  /// In en, this message translates to:
  /// **'An episode that changed sides is in both rows. The hours cover only this period and include episodes that started before it.'**
  String get reportsSidesNote;

  /// No description provided for @reportsMeasures.
  ///
  /// In en, this message translates to:
  /// **'{kind}: {count} measurements'**
  String reportsMeasures(String kind, int count);

  /// No description provided for @reportsMeasuresRange.
  ///
  /// In en, this message translates to:
  /// **'from {low} to {high}; first {first}, last {last}'**
  String reportsMeasuresRange(
    String low,
    String high,
    String first,
    String last,
  );

  /// No description provided for @reportsMixedTypes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of the episodes in parts has parts of different types: it is counted under the type of the first part, and the hours of each part are under its own type.} other{{count} of the episodes in parts have parts of different types: they are counted under the type of the first part, and the hours of each part are under its own type.}}'**
  String reportsMixedTypes(int count);

  /// No description provided for @reportsNoDiaryYet.
  ///
  /// In en, this message translates to:
  /// **'There are no daily records yet.'**
  String get reportsNoDiaryYet;

  /// No description provided for @reportsCountedSince.
  ///
  /// In en, this message translates to:
  /// **'The diary starts on {date}. The days before it are not counted.'**
  String reportsCountedSince(String date);

  /// No description provided for @reportsStartedNoEnd.
  ///
  /// In en, this message translates to:
  /// **'started on {start}, no end recorded'**
  String reportsStartedNoEnd(String start);

  /// No description provided for @reportsAnswersDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Answers about the days'**
  String get reportsAnswersDayTitle;

  /// No description provided for @reportsAnswersEpisodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Answers about the episodes'**
  String get reportsAnswersEpisodeTitle;

  /// No description provided for @reportsAnswersDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{answered for 1 day} other{answered for {count} days}}'**
  String reportsAnswersDays(int count);

  /// No description provided for @reportsAnswersEpisodes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{answered for 1 episode} other{answered for {count} episodes}}'**
  String reportsAnswersEpisodes(int count);

  /// No description provided for @reportsAnswerTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} in total'**
  String reportsAnswerTotal(int count);

  /// No description provided for @reportsAnswerBefore.
  ///
  /// In en, this message translates to:
  /// **'Before the episode'**
  String get reportsAnswerBefore;

  /// No description provided for @reportsAnswerEnding.
  ///
  /// In en, this message translates to:
  /// **'How it ended'**
  String get reportsAnswerEnding;

  /// No description provided for @reportsAnswerSeizure.
  ///
  /// In en, this message translates to:
  /// **'Seizure, as judged at home'**
  String get reportsAnswerSeizure;

  /// No description provided for @reportsDetailsNoCause.
  ///
  /// In en, this message translates to:
  /// **'This does not show what caused it.'**
  String get reportsDetailsNoCause;

  /// No description provided for @reportsDetailsNote.
  ///
  /// In en, this message translates to:
  /// **'What was recorded in the diary and when. This does not show what caused it.'**
  String get reportsDetailsNote;

  /// No description provided for @reportsTreatmentCountedFrom.
  ///
  /// In en, this message translates to:
  /// **'start date not given; counted from the first recorded dose, {date}'**
  String reportsTreatmentCountedFrom(String date);

  /// No description provided for @reportsTreatmentNoStart.
  ///
  /// In en, this message translates to:
  /// **'start date not given'**
  String get reportsTreatmentNoStart;

  /// No description provided for @reportsUnprintable.
  ///
  /// In en, this message translates to:
  /// **'Characters that cannot be printed are shown as [?].'**
  String get reportsUnprintable;

  /// No description provided for @reportsTreatmentUntil.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String reportsTreatmentUntil(String date);

  /// No description provided for @reportsTreatmentNone.
  ///
  /// In en, this message translates to:
  /// **'No ongoing treatment recorded.'**
  String get reportsTreatmentNone;

  /// No description provided for @reportsPrint.
  ///
  /// In en, this message translates to:
  /// **'Print or save as PDF'**
  String get reportsPrint;

  /// No description provided for @reportsShare.
  ///
  /// In en, this message translates to:
  /// **'Share the PDF'**
  String get reportsShare;

  /// No description provided for @reportsPrintHint.
  ///
  /// In en, this message translates to:
  /// **'This opens the phone\'s print dialog, where you choose a printer or “Save as PDF”. The file is made on the phone itself, without internet.'**
  String get reportsPrintHint;

  /// No description provided for @reportsShareWarning.
  ///
  /// In en, this message translates to:
  /// **'The PDF has no password. Whoever receives it sees the name and the records.'**
  String get reportsShareWarning;

  /// No description provided for @reportsOutputError.
  ///
  /// In en, this message translates to:
  /// **'The report could not be created. Please try again.'**
  String get reportsOutputError;

  /// No description provided for @reportsOtherFormats.
  ///
  /// In en, this message translates to:
  /// **'Other formats'**
  String get reportsOtherFormats;

  /// No description provided for @reportsDayLanes.
  ///
  /// In en, this message translates to:
  /// **'The 24 hours'**
  String get reportsDayLanes;

  /// No description provided for @reportsDifferingTitle.
  ///
  /// In en, this message translates to:
  /// **'Days with different answers'**
  String get reportsDifferingTitle;

  /// No description provided for @reportsDifferingNote.
  ///
  /// In en, this message translates to:
  /// **'When answers differ, the first one is counted for the day.'**
  String get reportsDifferingNote;

  /// No description provided for @reportsDayStatus.
  ///
  /// In en, this message translates to:
  /// **'Answer about episodes'**
  String get reportsDayStatus;

  /// No description provided for @reportsDayStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get reportsDayStatusOpen;

  /// No description provided for @reportsDayNoneConfirmed.
  ///
  /// In en, this message translates to:
  /// **'No episodes, confirmed.'**
  String get reportsDayNoneConfirmed;

  /// No description provided for @reportsDayNoneRecorded.
  ///
  /// In en, this message translates to:
  /// **'No episodes recorded. That does not mean there were none.'**
  String get reportsDayNoneRecorded;

  /// No description provided for @reportsDayNoData.
  ///
  /// In en, this message translates to:
  /// **'No episode data for this day'**
  String get reportsDayNoData;

  /// No description provided for @reportsDayNoDataBody.
  ///
  /// In en, this message translates to:
  /// **'It counts neither as a day with an episode nor as a day without one.'**
  String get reportsDayNoDataBody;

  /// No description provided for @reportsDayRememberNone.
  ///
  /// In en, this message translates to:
  /// **'I remember: no episodes'**
  String get reportsDayRememberNone;

  /// No description provided for @reportsDayLeave.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t remember, leave it as it is.'**
  String get reportsDayLeave;

  /// No description provided for @reportsDayMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked: no episodes on this day.'**
  String get reportsDayMarked;

  /// No description provided for @reportsDayTitle.
  ///
  /// In en, this message translates to:
  /// **'The day'**
  String get reportsDayTitle;

  /// No description provided for @reportsDayOverall.
  ///
  /// In en, this message translates to:
  /// **'Compared with usual'**
  String get reportsDayOverall;

  /// No description provided for @reportsDayWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get reportsDayWalking;

  /// No description provided for @reportsDaySpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get reportsDaySpeech;

  /// No description provided for @reportsDayEating.
  ///
  /// In en, this message translates to:
  /// **'Eating'**
  String get reportsDayEating;

  /// No description provided for @reportsDayMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get reportsDayMood;

  /// No description provided for @reportsDaySleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get reportsDaySleep;

  /// No description provided for @reportsDaySleepHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String reportsDaySleepHours(String hours);

  /// No description provided for @reportsDayAwakenings.
  ///
  /// In en, this message translates to:
  /// **'Awakenings'**
  String get reportsDayAwakenings;

  /// No description provided for @reportsDayFactors.
  ///
  /// In en, this message translates to:
  /// **'Factors'**
  String get reportsDayFactors;

  /// No description provided for @reportsDayNothing.
  ///
  /// In en, this message translates to:
  /// **'nothing recorded'**
  String get reportsDayNothing;

  /// No description provided for @reportsDayNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get reportsDayNote;

  /// No description provided for @reportsDayIntakes.
  ///
  /// In en, this message translates to:
  /// **'Medicines and supplements'**
  String get reportsDayIntakes;

  /// No description provided for @reportsDayEdit.
  ///
  /// In en, this message translates to:
  /// **'Fill in or change the day'**
  String get reportsDayEdit;

  /// No description provided for @reportsEpisodeSince.
  ///
  /// In en, this message translates to:
  /// **'from {date}, {time}'**
  String reportsEpisodeSince(String date, String time);

  /// No description provided for @reportsEpisodeAbout.
  ///
  /// In en, this message translates to:
  /// **'about {time}'**
  String reportsEpisodeAbout(String time);

  /// No description provided for @reportsEpisodeFound.
  ///
  /// In en, this message translates to:
  /// **'found at {time}'**
  String reportsEpisodeFound(String time);

  /// No description provided for @videoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get videoTitle;

  /// No description provided for @videoListTitle.
  ///
  /// In en, this message translates to:
  /// **'Videos'**
  String get videoListTitle;

  /// No description provided for @videoRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Record video'**
  String get videoRecordTitle;

  /// No description provided for @videoStart.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get videoStart;

  /// No description provided for @videoStop.
  ///
  /// In en, this message translates to:
  /// **'Stop and save'**
  String get videoStop;

  /// No description provided for @videoRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording: {time} of up to {limit}'**
  String videoRecording(String time, String limit);

  /// No description provided for @videoGuideFirst.
  ///
  /// In en, this message translates to:
  /// **'Safety comes first. Film only if it is safe.'**
  String get videoGuideFirst;

  /// No description provided for @videoGuideFrame.
  ///
  /// In en, this message translates to:
  /// **'Step back a little so the whole body is in view. Talk while filming, so the video shows the response.'**
  String get videoGuideFrame;

  /// No description provided for @videoGuideStored.
  ///
  /// In en, this message translates to:
  /// **'The video is kept in the app, encrypted, and does not go to the gallery. It enters a backup only if you choose.'**
  String get videoGuideStored;

  /// No description provided for @videoPicture.
  ///
  /// In en, this message translates to:
  /// **'What the camera sees'**
  String get videoPicture;

  /// No description provided for @videoSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving the video'**
  String get videoSaving;

  /// No description provided for @videoSavingBody.
  ///
  /// In en, this message translates to:
  /// **'It is being encrypted. Please keep the app open for a moment.'**
  String get videoSavingBody;

  /// No description provided for @videoSaved.
  ///
  /// In en, this message translates to:
  /// **'Video saved, only in the app.'**
  String get videoSaved;

  /// No description provided for @videoSaveError.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be written on the phone.'**
  String get videoSaveError;

  /// No description provided for @videoLittleSpace.
  ///
  /// In en, this message translates to:
  /// **'Little free space: you can record up to {limit}.'**
  String videoLittleSpace(String limit);

  /// No description provided for @videoNoSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space for a video.'**
  String get videoNoSpace;

  /// No description provided for @videoNoSpaceBody.
  ///
  /// In en, this message translates to:
  /// **'Free up some space on the phone and try again. The episode is still being timed.'**
  String get videoNoSpaceBody;

  /// No description provided for @videoDenied.
  ///
  /// In en, this message translates to:
  /// **'The app may not use the camera.'**
  String get videoDenied;

  /// No description provided for @videoDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Allow it in the phone settings if you want to record video. Everything else works without it.'**
  String get videoDeniedBody;

  /// No description provided for @videoNoCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera did not start.'**
  String get videoNoCamera;

  /// No description provided for @videoNoCameraBody.
  ///
  /// In en, this message translates to:
  /// **'Another app may be using it. The episode is still being timed.'**
  String get videoNoCameraBody;

  /// No description provided for @videoTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get videoTryAgain;

  /// No description provided for @videoOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening the video…'**
  String get videoOpening;

  /// No description provided for @videoPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get videoPlay;

  /// No description provided for @videoPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get videoPause;

  /// No description provided for @videoMissing.
  ///
  /// In en, this message translates to:
  /// **'The file is not on this phone.'**
  String get videoMissing;

  /// No description provided for @videoNoKey.
  ///
  /// In en, this message translates to:
  /// **'The video cannot be unlocked on this phone.'**
  String get videoNoKey;

  /// No description provided for @videoDamaged.
  ///
  /// In en, this message translates to:
  /// **'The video cannot be played: the file is damaged or locked with a key that is no longer on this phone.'**
  String get videoDamaged;

  /// No description provided for @videoGone.
  ///
  /// In en, this message translates to:
  /// **'This video has been deleted.'**
  String get videoGone;

  /// No description provided for @videoMegabytes.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String videoMegabytes(String size);

  /// No description provided for @videoLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'length {time}'**
  String videoLengthLabel(String time);

  /// No description provided for @videoDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete video'**
  String get videoDelete;

  /// No description provided for @videoDeleteOne.
  ///
  /// In en, this message translates to:
  /// **'Delete the video from {time}'**
  String videoDeleteOne(String time);

  /// No description provided for @videoDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the video?'**
  String get videoDeleteTitle;

  /// No description provided for @videoDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be deleted from this phone for good. The episode stays. If another phone has the video, that copy is kept: when your backup is imported there, the app asks whether to delete it.'**
  String get videoDeleteBody;

  /// No description provided for @videoDeleted.
  ///
  /// In en, this message translates to:
  /// **'Video deleted.'**
  String get videoDeleted;

  /// No description provided for @videoInArchive.
  ///
  /// In en, this message translates to:
  /// **'Include the videos and photos'**
  String get videoInArchive;

  /// No description provided for @videoInArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video or photo} other{{count} videos and photos}}, {size}. The backup becomes larger and sending it may take longer.'**
  String videoInArchiveHint(int count, String size);

  /// No description provided for @videoFromArchive.
  ///
  /// In en, this message translates to:
  /// **'Import the videos and photos too'**
  String get videoFromArchive;

  /// No description provided for @videoFromArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video or photo} other{{count} videos and photos}}, {size} on this phone.'**
  String videoFromArchiveHint(int count, String size);

  /// No description provided for @videoFromArchiveFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video or photo was not imported} other{{count} videos and photos were not imported}}. Import the same file again to retry.'**
  String videoFromArchiveFailed(int count);

  /// No description provided for @videoFromArchiveSpace.
  ///
  /// In en, this message translates to:
  /// **'There is not enough free space for the videos and photos. The records can be imported without them.'**
  String get videoFromArchiveSpace;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsTitle;

  /// No description provided for @detailsTitleFor.
  ///
  /// In en, this message translates to:
  /// **'Details: {name}'**
  String detailsTitleFor(String name);

  /// No description provided for @detailsMoreHint.
  ///
  /// In en, this message translates to:
  /// **'side effects, measurements, visits'**
  String get detailsMoreHint;

  /// No description provided for @detailsForChild.
  ///
  /// In en, this message translates to:
  /// **'For {name}'**
  String detailsForChild(String name);

  /// No description provided for @detailsGroupRecords.
  ///
  /// In en, this message translates to:
  /// **'Signs and events'**
  String get detailsGroupRecords;

  /// No description provided for @detailsGroupMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get detailsGroupMeasurements;

  /// No description provided for @detailsGroupDaily.
  ///
  /// In en, this message translates to:
  /// **'In the daily entry'**
  String get detailsGroupDaily;

  /// No description provided for @detailsGroupEpisode.
  ///
  /// In en, this message translates to:
  /// **'During an episode'**
  String get detailsGroupEpisode;

  /// No description provided for @detailsEpisodeResponds.
  ///
  /// In en, this message translates to:
  /// **'Whether there is a response'**
  String get detailsEpisodeResponds;

  /// No description provided for @detailsEpisodeColourChange.
  ///
  /// In en, this message translates to:
  /// **'Change of colour'**
  String get detailsEpisodeColourChange;

  /// No description provided for @detailsEpisodeBreathingPause.
  ///
  /// In en, this message translates to:
  /// **'Pause in breathing'**
  String get detailsEpisodeBreathingPause;

  /// No description provided for @detailsEpisodeStridor.
  ///
  /// In en, this message translates to:
  /// **'Whistling breath (stridor)'**
  String get detailsEpisodeStridor;

  /// No description provided for @detailsEpisodeSwallowing.
  ///
  /// In en, this message translates to:
  /// **'Trouble swallowing'**
  String get detailsEpisodeSwallowing;

  /// No description provided for @detailsEpisodeOwnType.
  ///
  /// In en, this message translates to:
  /// **'My own type of episode'**
  String get detailsEpisodeOwnType;

  /// No description provided for @detailsEpisodeSeries.
  ///
  /// In en, this message translates to:
  /// **'Series of short episodes'**
  String get detailsEpisodeSeries;

  /// No description provided for @detailsEpisodeContinuation.
  ///
  /// In en, this message translates to:
  /// **'Continues after sleep'**
  String get detailsEpisodeContinuation;

  /// No description provided for @detailsEpisodePlace.
  ///
  /// In en, this message translates to:
  /// **'Where it happened'**
  String get detailsEpisodePlace;

  /// No description provided for @detailsEpisodeDoctorConfirmed.
  ///
  /// In en, this message translates to:
  /// **'According to a doctor or EEG, was it a seizure?'**
  String get detailsEpisodeDoctorConfirmed;

  /// No description provided for @detailsEpisodeBackToUsual.
  ///
  /// In en, this message translates to:
  /// **'Back to usual afterwards'**
  String get detailsEpisodeBackToUsual;

  /// No description provided for @detailsSymptom.
  ///
  /// In en, this message translates to:
  /// **'Signs and side effects'**
  String get detailsSymptom;

  /// No description provided for @detailsSymptomHint.
  ///
  /// In en, this message translates to:
  /// **'what, from when to when and how strong'**
  String get detailsSymptomHint;

  /// No description provided for @detailsSkill.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get detailsSkill;

  /// No description provided for @detailsSkillHint.
  ///
  /// In en, this message translates to:
  /// **'a new or lost skill, with a date'**
  String get detailsSkillHint;

  /// No description provided for @detailsProcedure.
  ///
  /// In en, this message translates to:
  /// **'Procedures and anaesthesia'**
  String get detailsProcedure;

  /// No description provided for @detailsProcedureHint.
  ///
  /// In en, this message translates to:
  /// **'with complications, if there were any'**
  String get detailsProcedureHint;

  /// No description provided for @detailsTest.
  ///
  /// In en, this message translates to:
  /// **'ECG and EEG'**
  String get detailsTest;

  /// No description provided for @detailsTestHint.
  ///
  /// In en, this message translates to:
  /// **'the date and what the doctor said'**
  String get detailsTestHint;

  /// No description provided for @detailsVisit.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s visits'**
  String get detailsVisit;

  /// No description provided for @detailsVisitHint.
  ///
  /// In en, this message translates to:
  /// **'who you saw and what was said'**
  String get detailsVisitHint;

  /// No description provided for @detailsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of the package or label'**
  String get detailsPhoto;

  /// No description provided for @detailsPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'for each product in the treatment'**
  String get detailsPhotoHint;

  /// No description provided for @detailsSaturationHint.
  ///
  /// In en, this message translates to:
  /// **'oxygen in the blood, if you have a device'**
  String get detailsSaturationHint;

  /// No description provided for @detailsFatigue.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get detailsFatigue;

  /// No description provided for @detailsPain.
  ///
  /// In en, this message translates to:
  /// **'Pain'**
  String get detailsPain;

  /// No description provided for @detailsFalls.
  ///
  /// In en, this message translates to:
  /// **'Falls'**
  String get detailsFalls;

  /// No description provided for @detailsFallsCount.
  ///
  /// In en, this message translates to:
  /// **'Falls, count'**
  String get detailsFallsCount;

  /// No description provided for @detailsChoking.
  ///
  /// In en, this message translates to:
  /// **'Choking'**
  String get detailsChoking;

  /// No description provided for @detailsChokingHint.
  ///
  /// In en, this message translates to:
  /// **'on food, drink or saliva'**
  String get detailsChokingHint;

  /// No description provided for @detailsChokingCount.
  ///
  /// In en, this message translates to:
  /// **'Choking, times'**
  String get detailsChokingCount;

  /// No description provided for @detailsBowelMovement.
  ///
  /// In en, this message translates to:
  /// **'Bowel movement'**
  String get detailsBowelMovement;

  /// No description provided for @detailsVomiting.
  ///
  /// In en, this message translates to:
  /// **'Vomiting'**
  String get detailsVomiting;

  /// No description provided for @detailsSettingsWhy.
  ///
  /// In en, this message translates to:
  /// **'Turn on only what you need or what the doctor asked for. The fewer fields there are, the easier it is to fill them in every day and the more accurate the records stay.'**
  String get detailsSettingsWhy;

  /// No description provided for @detailsSettingsKept.
  ///
  /// In en, this message translates to:
  /// **'The choice is separate for each profile. If you turn a field off, what you recorded in it stays.'**
  String get detailsSettingsKept;

  /// No description provided for @detailsSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Extra fields, separate for each profile. They are hidden by default so that recording stays short.'**
  String get detailsSettingsHint;

  /// No description provided for @detailsSettingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{none is on} =1{1 is on} other{{count} are on}}'**
  String detailsSettingsCount(int count);

  /// No description provided for @detailsGroupTreatment.
  ///
  /// In en, this message translates to:
  /// **'In the treatment'**
  String get detailsGroupTreatment;

  /// No description provided for @detailsForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get detailsForm;

  /// No description provided for @detailsFormOptions.
  ///
  /// In en, this message translates to:
  /// **'tablets; capsules; drops; solution; oil; powder'**
  String get detailsFormOptions;

  /// No description provided for @detailsDropsPerMl.
  ///
  /// In en, this message translates to:
  /// **'Drops in 1 ml, from the pack'**
  String get detailsDropsPerMl;

  /// No description provided for @detailsDropsPerMlHint.
  ///
  /// In en, this message translates to:
  /// **'This is only recorded. The app does not calculate a dose.'**
  String get detailsDropsPerMlHint;

  /// No description provided for @detailsDropsIn.
  ///
  /// In en, this message translates to:
  /// **'{count} drops in 1 ml'**
  String detailsDropsIn(String count);

  /// No description provided for @detailsDropsMarks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 dose has no drops in 1 ml recorded} other{{count} doses have no drops in 1 ml recorded}}'**
  String detailsDropsMarks(int count);

  /// No description provided for @detailsDropsAid.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Aid during an episode is recorded once with no drops in 1 ml} other{Aid during an episode is recorded {count} times with no drops in 1 ml}}'**
  String detailsDropsAid(int count);

  /// No description provided for @detailsDropsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Were they given with {drops}?'**
  String detailsDropsQuestion(String drops);

  /// No description provided for @detailsWasNow.
  ///
  /// In en, this message translates to:
  /// **'Was: {before}. Now: {after}.'**
  String detailsWasNow(String before, String after);

  /// No description provided for @detailsExpiresOn.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get detailsExpiresOn;

  /// No description provided for @detailsMissedReason.
  ///
  /// In en, this message translates to:
  /// **'Why it was not given or not given in full'**
  String get detailsMissedReason;

  /// No description provided for @detailsMissedReasonOptions.
  ///
  /// In en, this message translates to:
  /// **'we forgot; refused; was vomiting; was asleep; had an episode; ran out; doctor\'s advice'**
  String get detailsMissedReasonOptions;

  /// No description provided for @detailsGivenBy.
  ///
  /// In en, this message translates to:
  /// **'Who gave the dose'**
  String get detailsGivenBy;

  /// No description provided for @detailsGivenByShort.
  ///
  /// In en, this message translates to:
  /// **'given by {name}'**
  String detailsGivenByShort(String name);

  /// No description provided for @detailsOxygenStop.
  ///
  /// In en, this message translates to:
  /// **'Why was the oxygen stopped?'**
  String get detailsOxygenStop;

  /// No description provided for @detailsOxygenStopHint.
  ///
  /// In en, this message translates to:
  /// **'If it was stopped earlier than planned.'**
  String get detailsOxygenStopHint;

  /// Never shown and never edited. Old texts of detailsOxygenStopOptions, as number=text, so that existing records are still recognised.
  ///
  /// In en, this message translates to:
  /// **'1=the child could not bear the mask'**
  String get detailsOxygenStopFormer;

  /// No description provided for @detailsOxygenStopOptions.
  ///
  /// In en, this message translates to:
  /// **'the episode ended; the mask could not be tolerated; the oxygen ran out'**
  String get detailsOxygenStopOptions;

  /// No description provided for @detailsOxygenAfter.
  ///
  /// In en, this message translates to:
  /// **'What did you notice after the oxygen?'**
  String get detailsOxygenAfter;

  /// No description provided for @detailsOxygenAfterOptions.
  ///
  /// In en, this message translates to:
  /// **'dry mouth or nose; skin irritation; cough; blocked nose; nausea; change in breathing; sleepiness; I noticed nothing'**
  String get detailsOxygenAfterOptions;

  /// No description provided for @detailsOxygenDetail.
  ///
  /// In en, this message translates to:
  /// **'After oxygen'**
  String get detailsOxygenDetail;

  /// No description provided for @detailsOxygenDetailHint.
  ///
  /// In en, this message translates to:
  /// **'why it was stopped and what you noticed'**
  String get detailsOxygenDetailHint;

  /// No description provided for @detailsOxygenSafety.
  ///
  /// In en, this message translates to:
  /// **'Oxygen safety'**
  String get detailsOxygenSafety;

  /// No description provided for @detailsOxygenSafetySmoking.
  ///
  /// In en, this message translates to:
  /// **'Nobody smokes nearby. No open flames or sparks.'**
  String get detailsOxygenSafetySmoking;

  /// No description provided for @detailsOxygenSafetyDistance.
  ///
  /// In en, this message translates to:
  /// **'Away from open flames, electrical appliances and radiators, at the distance your supplier gives.'**
  String get detailsOxygenSafetyDistance;

  /// No description provided for @detailsOxygenSafetyGrease.
  ///
  /// In en, this message translates to:
  /// **'No greasy creams, oils or petroleum jelly on the face and hands.'**
  String get detailsOxygenSafetyGrease;

  /// No description provided for @detailsOxygenSafetyAlarm.
  ///
  /// In en, this message translates to:
  /// **'There are working smoke alarms at home.'**
  String get detailsOxygenSafetyAlarm;

  /// No description provided for @detailsOxygenSafetyCylinder.
  ///
  /// In en, this message translates to:
  /// **'The cylinder stands upright, is secured and protected from knocks.'**
  String get detailsOxygenSafetyCylinder;

  /// No description provided for @detailsOxygenSafetySource.
  ///
  /// In en, this message translates to:
  /// **'A reminder based on the NHS guidance on home oxygen, the medicinal oxygen product information (HPRA) and London Fire Brigade advice. The flow and the time come only from your doctor.'**
  String get detailsOxygenSafetySource;

  /// No description provided for @detailsWeightOn.
  ///
  /// In en, this message translates to:
  /// **'{weight}, measured on {date}'**
  String detailsWeightOn(String weight, String date);

  /// No description provided for @detailsCareSection.
  ///
  /// In en, this message translates to:
  /// **'General details'**
  String get detailsCareSection;

  /// No description provided for @detailsOxygenSafetyChildren.
  ///
  /// In en, this message translates to:
  /// **'Children cannot reach the equipment.'**
  String get detailsOxygenSafetyChildren;

  /// No description provided for @detailsExpiresOnHint.
  ///
  /// In en, this message translates to:
  /// **'If the pack shows only a month, choose its last day.'**
  String get detailsExpiresOnHint;

  /// No description provided for @detailsLoading.
  ///
  /// In en, this message translates to:
  /// **'loading…'**
  String get detailsLoading;

  /// No description provided for @detailsWeightAdd.
  ///
  /// In en, this message translates to:
  /// **'Record weight'**
  String get detailsWeightAdd;

  /// No description provided for @detailsUsualEpisode.
  ///
  /// In en, this message translates to:
  /// **'The usual episode'**
  String get detailsUsualEpisode;

  /// No description provided for @detailsUsualEpisodeHint.
  ///
  /// In en, this message translates to:
  /// **'How it starts, which side, how long it lasts and what is different in a seizure.'**
  String get detailsUsualEpisodeHint;

  /// No description provided for @detailsCalming.
  ///
  /// In en, this message translates to:
  /// **'What helps calm'**
  String get detailsCalming;

  /// No description provided for @detailsCalmingHint.
  ///
  /// In en, this message translates to:
  /// **'For example darkness, quiet, a familiar object, someone close nearby.'**
  String get detailsCalmingHint;

  /// No description provided for @detailsFeeding.
  ///
  /// In en, this message translates to:
  /// **'Feeding'**
  String get detailsFeeding;

  /// No description provided for @detailsFeedingHint.
  ///
  /// In en, this message translates to:
  /// **'By mouth or by tube, thickness, trouble swallowing.'**
  String get detailsFeedingHint;

  /// No description provided for @detailsNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing is turned on yet'**
  String get detailsNoneTitle;

  /// No description provided for @detailsNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Here you can record side effects, measurements, skills, procedures and visits. Most people do not need all of it.'**
  String get detailsNoneBody;

  /// No description provided for @detailsChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose what is shown'**
  String get detailsChoose;

  /// No description provided for @detailsAdd.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get detailsAdd;

  /// No description provided for @detailsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded so far'**
  String get detailsRecorded;

  /// No description provided for @detailsNothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet.'**
  String get detailsNothingRecorded;

  /// No description provided for @detailsShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get detailsShowMore;

  /// No description provided for @detailsGone.
  ///
  /// In en, this message translates to:
  /// **'This record is no longer here.'**
  String get detailsGone;

  /// No description provided for @detailsKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get detailsKind;

  /// No description provided for @detailsKindMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the kind.'**
  String get detailsKindMissing;

  /// No description provided for @detailsDayMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose the date.'**
  String get detailsDayMissing;

  /// No description provided for @detailsDayAhead.
  ///
  /// In en, this message translates to:
  /// **'This date has not come yet.'**
  String get detailsDayAhead;

  /// No description provided for @detailsTimeAhead.
  ///
  /// In en, this message translates to:
  /// **'This time has not come yet today.'**
  String get detailsTimeAhead;

  /// No description provided for @detailsEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end is before the start.'**
  String get detailsEndBeforeStart;

  /// No description provided for @detailsTextMissing.
  ///
  /// In en, this message translates to:
  /// **'Write what it was.'**
  String get detailsTextMissing;

  /// No description provided for @detailsNumberRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {min} to {max}.'**
  String detailsNumberRange(String min, String max);

  /// No description provided for @detailsOptional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get detailsOptional;

  /// No description provided for @detailsNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get detailsNote;

  /// No description provided for @detailsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get detailsToday;

  /// No description provided for @detailsYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get detailsYesterday;

  /// No description provided for @detailsNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get detailsNow;

  /// No description provided for @detailsTimeOptional.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t remember the time, leave it empty.'**
  String get detailsTimeOptional;

  /// No description provided for @detailsSince.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get detailsSince;

  /// No description provided for @detailsUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get detailsUntil;

  /// No description provided for @detailsUntilHint.
  ///
  /// In en, this message translates to:
  /// **'Leave it empty if it is still going on or you don\'t know.'**
  String get detailsUntilHint;

  /// No description provided for @detailsSymptomWhat.
  ///
  /// In en, this message translates to:
  /// **'What did you notice?'**
  String get detailsSymptomWhat;

  /// No description provided for @detailsSkillWhat.
  ///
  /// In en, this message translates to:
  /// **'Which skill?'**
  String get detailsSkillWhat;

  /// No description provided for @detailsProcedureWhat.
  ///
  /// In en, this message translates to:
  /// **'Which procedure?'**
  String get detailsProcedureWhat;

  /// No description provided for @detailsVisitWhat.
  ///
  /// In en, this message translates to:
  /// **'Who did you see and what were you told?'**
  String get detailsVisitWhat;

  /// No description provided for @detailsTestResult.
  ///
  /// In en, this message translates to:
  /// **'What did the doctor say?'**
  String get detailsTestResult;

  /// No description provided for @detailsHowStrongTitle.
  ///
  /// In en, this message translates to:
  /// **'How strong'**
  String get detailsHowStrongTitle;

  /// No description provided for @detailsHowStrong.
  ///
  /// In en, this message translates to:
  /// **'How strong: {grade}'**
  String detailsHowStrong(String grade);

  /// No description provided for @detailsProduct.
  ///
  /// In en, this message translates to:
  /// **'With which product?'**
  String get detailsProduct;

  /// No description provided for @detailsProductHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. This records what you noticed; it does not mean the product is the cause.'**
  String get detailsProductHint;

  /// No description provided for @detailsProductSince.
  ///
  /// In en, this message translates to:
  /// **'{name}, since {date}'**
  String detailsProductSince(String name, String date);

  /// No description provided for @detailsProductStopped.
  ///
  /// In en, this message translates to:
  /// **'{name} (stopped)'**
  String detailsProductStopped(String name);

  /// No description provided for @detailsWithProduct.
  ///
  /// In en, this message translates to:
  /// **'Recorded with: {product}'**
  String detailsWithProduct(String product);

  /// No description provided for @detailsAnaesthesia.
  ///
  /// In en, this message translates to:
  /// **'Anaesthesia or sedation'**
  String get detailsAnaesthesia;

  /// No description provided for @detailsComplications.
  ///
  /// In en, this message translates to:
  /// **'Complications'**
  String get detailsComplications;

  /// No description provided for @detailsComplicationsWhat.
  ///
  /// In en, this message translates to:
  /// **'What complications?'**
  String get detailsComplicationsWhat;

  /// No description provided for @detailsLine.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String detailsLine(String label, String value);

  /// No description provided for @detailsSinceNoEnd.
  ///
  /// In en, this message translates to:
  /// **'Since {start}, no end recorded'**
  String detailsSinceNoEnd(String start);

  /// No description provided for @detailsFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {start} to {end}'**
  String detailsFromTo(String start, String end);

  /// No description provided for @detailsUnitPulse.
  ///
  /// In en, this message translates to:
  /// **'beats per minute'**
  String get detailsUnitPulse;

  /// No description provided for @detailsUnitWeight.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get detailsUnitWeight;

  /// No description provided for @detailsValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get detailsValue;

  /// No description provided for @detailsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get detailsSaved;

  /// No description provided for @detailsDeleted.
  ///
  /// In en, this message translates to:
  /// **'The record is deleted.'**
  String get detailsDeleted;

  /// No description provided for @detailsDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'More about the day'**
  String get detailsDailyTitle;

  /// No description provided for @detailsDailyHint.
  ///
  /// In en, this message translates to:
  /// **'Fill in only what you noticed. What you leave empty stays “no data”.'**
  String get detailsDailyHint;

  /// No description provided for @detailsUnfilledTitle.
  ///
  /// In en, this message translates to:
  /// **'Days with no answer about episodes'**
  String get detailsUnfilledTitle;

  /// No description provided for @detailsUnfilledBody.
  ///
  /// In en, this message translates to:
  /// **'If you remember something, you can add it. If not, leave them as they are: in reports they stay without an answer, not as “no episodes”.'**
  String get detailsUnfilledBody;

  /// No description provided for @detailsUnfilledNone.
  ///
  /// In en, this message translates to:
  /// **'no record'**
  String get detailsUnfilledNone;

  /// No description provided for @detailsUnfilledPartly.
  ///
  /// In en, this message translates to:
  /// **'something else is recorded for the day'**
  String get detailsUnfilledPartly;

  /// No description provided for @detailsHistory.
  ///
  /// In en, this message translates to:
  /// **'Correction history'**
  String get detailsHistory;

  /// No description provided for @detailsHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'What was written before each correction. The latest is first.'**
  String get detailsHistoryHint;

  /// No description provided for @detailsHistoryImport.
  ///
  /// In en, this message translates to:
  /// **'Dropped during import ({who})'**
  String detailsHistoryImport(String who);

  /// No description provided for @detailsHistoryImportDeletion.
  ///
  /// In en, this message translates to:
  /// **'The deletion of this record.'**
  String get detailsHistoryImportDeletion;

  /// No description provided for @detailsHistoryImportLive.
  ///
  /// In en, this message translates to:
  /// **'The record as it was before it was deleted.'**
  String get detailsHistoryImportLive;

  /// No description provided for @detailsHistoryNone.
  ///
  /// In en, this message translates to:
  /// **'No corrections'**
  String get detailsHistoryNone;

  /// No description provided for @detailsHistoryNoneBody.
  ///
  /// In en, this message translates to:
  /// **'The record is as it was entered.'**
  String get detailsHistoryNoneBody;

  /// No description provided for @detailsHistoryParent.
  ///
  /// In en, this message translates to:
  /// **'Patient or family'**
  String get detailsHistoryParent;

  /// No description provided for @detailsHistoryBefore.
  ///
  /// In en, this message translates to:
  /// **'Before this it said:'**
  String get detailsHistoryBefore;

  /// No description provided for @detailsHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get detailsHistoryEmpty;

  /// No description provided for @detailsHistoryUnseen.
  ///
  /// In en, this message translates to:
  /// **'Something that is not shown on the screen was changed.'**
  String get detailsHistoryUnseen;

  /// No description provided for @detailsHistoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'The record was deleted.'**
  String get detailsHistoryDeleted;

  /// No description provided for @detailsHistoryRestored.
  ///
  /// In en, this message translates to:
  /// **'The record was restored.'**
  String get detailsHistoryRestored;

  /// No description provided for @detailsHistoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {what}'**
  String detailsHistoryAdded(String what);

  /// No description provided for @detailsHistoryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed: {what}'**
  String detailsHistoryRemoved(String what);

  /// No description provided for @detailsHistoryReturned.
  ///
  /// In en, this message translates to:
  /// **'Restored: {what}'**
  String detailsHistoryReturned(String what);

  /// No description provided for @detailsPhotoStored.
  ///
  /// In en, this message translates to:
  /// **'Photos stay only in the app, encrypted. They are not saved to the gallery.'**
  String get detailsPhotoStored;

  /// No description provided for @detailsPhotoTake.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get detailsPhotoTake;

  /// No description provided for @detailsPhotoSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get detailsPhotoSaving;

  /// No description provided for @detailsPhotoGuide.
  ///
  /// In en, this message translates to:
  /// **'Take it up close and in good light so the text can be read. You can cover the name on a pharmacy label.'**
  String get detailsPhotoGuide;

  /// No description provided for @detailsPhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'The photo is saved, only in the app.'**
  String get detailsPhotoSaved;

  /// No description provided for @detailsPhotoDeleted.
  ///
  /// In en, this message translates to:
  /// **'The photo is deleted.'**
  String get detailsPhotoDeleted;

  /// No description provided for @detailsPhotoNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The photo was not saved.'**
  String get detailsPhotoNotSaved;

  /// No description provided for @detailsPhotoUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The photo cannot be opened on this phone.'**
  String get detailsPhotoUnreadable;

  /// No description provided for @detailsPhotoCameraBusy.
  ///
  /// In en, this message translates to:
  /// **'Another app may be using it.'**
  String get detailsPhotoCameraBusy;

  /// No description provided for @doctorTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor mode'**
  String get doctorTitle;

  /// No description provided for @doctorMoreHint.
  ///
  /// In en, this message translates to:
  /// **'several patients, read-only'**
  String get doctorMoreHint;

  /// No description provided for @doctorIntro.
  ///
  /// In en, this message translates to:
  /// **'Patients whose backups have been sent to you. Their records are read-only.'**
  String get doctorIntro;

  /// No description provided for @doctorNone.
  ///
  /// In en, this message translates to:
  /// **'No patients yet'**
  String get doctorNone;

  /// No description provided for @doctorNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the patient or their family for a backup with a password. The password is best sent separately from the file.'**
  String get doctorNoneBody;

  /// No description provided for @doctorImport.
  ///
  /// In en, this message translates to:
  /// **'Import a patient\'s backup'**
  String get doctorImport;

  /// No description provided for @doctorArchiveWhoseHint.
  ///
  /// In en, this message translates to:
  /// **'If you are not a doctor, choose “My profile”, also when the backup is from another phone.'**
  String get doctorArchiveWhoseHint;

  /// No description provided for @doctorEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency card details'**
  String get doctorEmergency;

  /// No description provided for @doctorEmergencyFilled.
  ///
  /// In en, this message translates to:
  /// **'Fields not filled in in the diary are not shown.'**
  String get doctorEmergencyFilled;

  /// No description provided for @doctorResponsible.
  ///
  /// In en, this message translates to:
  /// **'The doctor is responsible for the data on this phone. A patient can be fully deleted in one action.'**
  String get doctorResponsible;

  /// No description provided for @doctorArchiveFrom.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}'**
  String doctorArchiveFrom(String date);

  /// No description provided for @doctorFilled.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {days} days filled in, {count, plural, =1{1 episode} other{{count} episodes}}'**
  String doctorFilled(int filled, int days, int count);

  /// No description provided for @doctorFilledHint.
  ///
  /// In en, this message translates to:
  /// **'The days are counted back from the date of the backup.'**
  String get doctorFilledHint;

  /// No description provided for @doctorPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient: {name}'**
  String doctorPatient(String name);

  /// No description provided for @doctorReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get doctorReadOnly;

  /// No description provided for @doctorConsentOn.
  ///
  /// In en, this message translates to:
  /// **'Consent confirmed on {date}'**
  String doctorConsentOn(String date);

  /// No description provided for @doctorAlsoOwn.
  ///
  /// In en, this message translates to:
  /// **'This person is also among your own profiles. The copy here is separate and does not change your diary.'**
  String get doctorAlsoOwn;

  /// No description provided for @doctorReportHint.
  ///
  /// In en, this message translates to:
  /// **'one page, for printing or PDF'**
  String get doctorReportHint;

  /// No description provided for @doctorCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar, timeline and factors'**
  String get doctorCalendar;

  /// No description provided for @doctorCalendarHint.
  ///
  /// In en, this message translates to:
  /// **'by day, with treatment changes'**
  String get doctorCalendarHint;

  /// No description provided for @doctorUpdate.
  ///
  /// In en, this message translates to:
  /// **'Import a newer backup'**
  String get doctorUpdate;

  /// No description provided for @doctorUpdateHint.
  ///
  /// In en, this message translates to:
  /// **'it updates the same patient'**
  String get doctorUpdateHint;

  /// No description provided for @doctorConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get doctorConsentTitle;

  /// No description provided for @doctorConsentBody.
  ///
  /// In en, this message translates to:
  /// **'You are importing a patient\'s health data. They stay only on this phone and you are responsible for them.'**
  String get doctorConsentBody;

  /// No description provided for @doctorConsentCheck.
  ///
  /// In en, this message translates to:
  /// **'The patient or their legal representative has agreed that I keep these records.'**
  String get doctorConsentCheck;

  /// No description provided for @doctorConsentMissing.
  ///
  /// In en, this message translates to:
  /// **'Confirm the consent first.'**
  String get doctorConsentMissing;

  /// No description provided for @doctorOlder.
  ///
  /// In en, this message translates to:
  /// **'This backup is older.'**
  String get doctorOlder;

  /// No description provided for @doctorOlderBody.
  ///
  /// In en, this message translates to:
  /// **'It is from {date}, and you already have {name} from {known}. Only what is missing will be added; newer records stay.'**
  String doctorOlderBody(String date, String name, String known);

  /// No description provided for @doctorImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import as patient'**
  String get doctorImportButton;

  /// No description provided for @doctorImported.
  ///
  /// In en, this message translates to:
  /// **'The patient has been imported'**
  String get doctorImported;

  /// No description provided for @doctorImportedBody.
  ///
  /// In en, this message translates to:
  /// **'The records are read-only and separate from your own profiles.'**
  String get doctorImportedBody;

  /// No description provided for @doctorDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete patient'**
  String get doctorDelete;

  /// No description provided for @doctorDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the patient for good?'**
  String get doctorDeleteTitle;

  /// No description provided for @doctorDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'All records and videos of this patient will be deleted from this phone. This cannot be undone. The patient\'s own diary does not change.'**
  String get doctorDeleteBody;

  /// No description provided for @doctorDeleted.
  ///
  /// In en, this message translates to:
  /// **'The patient has been deleted.'**
  String get doctorDeleted;

  /// No description provided for @doctorDeleteError.
  ///
  /// In en, this message translates to:
  /// **'The patient could not be deleted. Try again.'**
  String get doctorDeleteError;

  /// No description provided for @doctorGone.
  ///
  /// In en, this message translates to:
  /// **'This patient is no longer on the phone.'**
  String get doctorGone;

  /// No description provided for @videoSaveNoSpace.
  ///
  /// In en, this message translates to:
  /// **'There is no free space left on the phone.'**
  String get videoSaveNoSpace;

  /// No description provided for @videoNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The video is not saved yet.'**
  String get videoNotSaved;

  /// No description provided for @videoKept.
  ///
  /// In en, this message translates to:
  /// **'The recording waits here and on Today. Do not close the app until it is saved.'**
  String get videoKept;

  /// No description provided for @videoDiscard.
  ///
  /// In en, this message translates to:
  /// **'Give up on the video'**
  String get videoDiscard;

  /// No description provided for @videoDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Give up on the video?'**
  String get videoDiscardTitle;

  /// No description provided for @videoDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'The recording is not saved and will be deleted. The episode stays.'**
  String get videoDiscardBody;

  /// No description provided for @videoCameraStopped.
  ///
  /// In en, this message translates to:
  /// **'The camera stopped and the recording was lost. The episode is still being timed.'**
  String get videoCameraStopped;

  /// No description provided for @videoKeyLost.
  ///
  /// In en, this message translates to:
  /// **'The key for the videos and photos saved so far is missing.'**
  String get videoKeyLost;

  /// No description provided for @videoKeyLostBody.
  ///
  /// In en, this message translates to:
  /// **'They cannot be opened, but their files are not deleted. New ones will be locked with a new key.'**
  String get videoKeyLostBody;

  /// No description provided for @videoInUse.
  ///
  /// In en, this message translates to:
  /// **'There is already a video with this name. Nothing was changed.'**
  String get videoInUse;

  /// No description provided for @videoNoSound.
  ///
  /// In en, this message translates to:
  /// **'No sound: the microphone is not allowed.'**
  String get videoNoSound;

  /// No description provided for @videoPosition.
  ///
  /// In en, this message translates to:
  /// **'Position in the video'**
  String get videoPosition;

  /// No description provided for @videoSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 video or photo could not be opened and is not included.} other{{count} videos and photos could not be opened and are not included.}}'**
  String videoSkipped(int count);

  /// No description provided for @videoCountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Videos and photos to be deleted from this phone'**
  String get videoCountDeleted;

  /// No description provided for @backupPhotoConflict.
  ///
  /// In en, this message translates to:
  /// **'This photo has been deleted on the other phone, and its file is on this phone. If you delete it here too, it is gone for good.'**
  String get backupPhotoConflict;

  /// No description provided for @videoConflictBody.
  ///
  /// In en, this message translates to:
  /// **'This video has been deleted on the other phone, and its file is on this phone. If you delete it here too, it is gone for good.'**
  String get videoConflictBody;

  /// No description provided for @videoConflictEpisode.
  ///
  /// In en, this message translates to:
  /// **'It has a video on this phone. If the episode is deleted, the video is deleted too.'**
  String get videoConflictEpisode;

  /// No description provided for @doctorImportStart.
  ///
  /// In en, this message translates to:
  /// **'A backup sent by the patient or their family'**
  String get doctorImportStart;

  /// No description provided for @doctorCountUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changed since the last backup'**
  String get doctorCountUpdated;

  /// No description provided for @doctorCountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted since the last backup'**
  String get doctorCountDeleted;

  /// No description provided for @doctorImportUndoable.
  ///
  /// In en, this message translates to:
  /// **'If versions differ, the newer one is used. The import can be undone.'**
  String get doctorImportUndoable;

  /// No description provided for @doctorJoin.
  ///
  /// In en, this message translates to:
  /// **'It is the same patient'**
  String get doctorJoin;

  /// No description provided for @doctorJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge two patients?'**
  String get doctorJoinTitle;

  /// No description provided for @doctorJoinBody.
  ///
  /// In en, this message translates to:
  /// **'The records of “{theirs}” from the file will be added to “{mine}”. Do this only if you are sure it is the same patient.'**
  String doctorJoinBody(String theirs, String mine);

  /// No description provided for @videoUnlinkedToo.
  ///
  /// In en, this message translates to:
  /// **'Delete the videos with no record too'**
  String get videoUnlinkedToo;

  /// No description provided for @videoUnlinkedWhose.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{There is 1 video or photo on this phone with no record} other{There are {count} videos and photos on this phone with no record}}. It is not known which profile or patient they belong to. Deleted ones cannot be recovered; if you do not choose this, they stay.'**
  String videoUnlinkedWhose(int count);

  /// No description provided for @videoUnlinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Videos from the previous diary'**
  String get videoUnlinkedTitle;

  /// No description provided for @videoUnlinkedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{There is 1 video or photo on this phone with no record in this diary} other{There are {count} videos and photos on this phone with no record in this diary}}. If you import the backup of the previous diary, they return to their episodes, even if the backup has no videos.'**
  String videoUnlinkedBody(int count);

  /// No description provided for @videoUnlinkedLater.
  ///
  /// In en, this message translates to:
  /// **'Keep them for now'**
  String get videoUnlinkedLater;

  /// No description provided for @videoUnlinkedDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete them for good'**
  String get videoUnlinkedDelete;

  /// No description provided for @videoUnlinkedDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Delete 1 video or photo?} other{Delete {count} videos and photos?}}'**
  String videoUnlinkedDeleteTitle(int count);

  /// No description provided for @videoUnlinkedDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'They cannot be recovered. A backup without videos does not bring them back either.'**
  String get videoUnlinkedDeleteBody;

  /// No description provided for @videoUnlinkedKept.
  ///
  /// In en, this message translates to:
  /// **'They are also in “{page}”.'**
  String videoUnlinkedKept(String page);

  /// No description provided for @videoUnlinkedDeleted.
  ///
  /// In en, this message translates to:
  /// **'The videos have been deleted.'**
  String get videoUnlinkedDeleted;

  /// No description provided for @videoUnlinkedNotDeleted.
  ///
  /// In en, this message translates to:
  /// **'Not all videos were deleted. Please try again.'**
  String get videoUnlinkedNotDeleted;

  /// No description provided for @videoUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'There is an unsaved video'**
  String get videoUnsavedTitle;

  /// No description provided for @videoLostTitle.
  ///
  /// In en, this message translates to:
  /// **'A video was not saved'**
  String get videoLostTitle;

  /// No description provided for @videoLostBody.
  ///
  /// In en, this message translates to:
  /// **'The app was closed before the last video was saved, and the recording is gone. The episode itself is kept.'**
  String get videoLostBody;

  /// No description provided for @videoLostOk.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get videoLostOk;

  /// No description provided for @doctorCountDiffers.
  ///
  /// In en, this message translates to:
  /// **'Different answers'**
  String get doctorCountDiffers;

  /// No description provided for @doctorDoubts.
  ///
  /// In en, this message translates to:
  /// **'{episodes, plural, =0{} =1{1 possible duplicate episode. } other{{episodes} possible duplicate episodes. }}{answers, plural, =0{} =1{In 1 place the answers differ; the newer one is shown.} other{In {answers} places the answers differ; the newer one is shown.}}'**
  String doctorDoubts(int episodes, int answers);

  /// No description provided for @videoEpisodeDeleted.
  ///
  /// In en, this message translates to:
  /// **'The episode has been deleted, so the video has nowhere to go. If you undo the deletion, try again; otherwise the video is deleted too.'**
  String get videoEpisodeDeleted;

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency card'**
  String get emergencyTitle;

  /// No description provided for @emergencyCallFailed.
  ///
  /// In en, this message translates to:
  /// **'The phone app did not open. Dial {number} yourself.'**
  String emergencyCallFailed(String number);

  /// No description provided for @emergencyCall.
  ///
  /// In en, this message translates to:
  /// **'Call {number}'**
  String emergencyCall(String number);

  /// No description provided for @emergencyNumber.
  ///
  /// In en, this message translates to:
  /// **'Emergency number'**
  String get emergencyNumber;

  /// No description provided for @emergencyNumberHint.
  ///
  /// In en, this message translates to:
  /// **'It is dialled from the card. 112 works across the European Union.'**
  String get emergencyNumberHint;

  /// No description provided for @emergencyNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number.'**
  String get emergencyNumberInvalid;

  /// No description provided for @emergencyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Card language'**
  String get emergencyLanguage;

  /// No description provided for @emergencyChild.
  ///
  /// In en, this message translates to:
  /// **'Whose card'**
  String get emergencyChild;

  /// No description provided for @emergencyLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'What you typed yourself stays in the language you typed it in.'**
  String get emergencyLanguageHint;

  /// No description provided for @emergencyDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Alternating Hemiplegia of Childhood (AHC)'**
  String get emergencyDiagnosis;

  /// No description provided for @emergencySummary.
  ///
  /// In en, this message translates to:
  /// **'Alternating Hemiplegia of Childhood. Attacks of paralysis or dystonia; not every attack is an epileptic seizure.'**
  String get emergencySummary;

  /// No description provided for @emergencyBorn.
  ///
  /// In en, this message translates to:
  /// **'Date of birth: {date}'**
  String emergencyBorn(String date);

  /// No description provided for @emergencyVariant.
  ///
  /// In en, this message translates to:
  /// **'Genetic variant'**
  String get emergencyVariant;

  /// No description provided for @emergencyRisks.
  ///
  /// In en, this message translates to:
  /// **'Risks'**
  String get emergencyRisks;

  /// No description provided for @emergencyGeneral.
  ///
  /// In en, this message translates to:
  /// **'In general for AHC'**
  String get emergencyGeneral;

  /// No description provided for @emergencyDoNotGive.
  ///
  /// In en, this message translates to:
  /// **'Do not give (as the doctor said)'**
  String get emergencyDoNotGive;

  /// No description provided for @emergencyDoNotGiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Do not give'**
  String get emergencyDoNotGiveLabel;

  /// No description provided for @emergencyDoNotGiveHint.
  ///
  /// In en, this message translates to:
  /// **'Medicines or substances the doctor said not to give.'**
  String get emergencyDoNotGiveHint;

  /// No description provided for @emergencyKeepGoing.
  ///
  /// In en, this message translates to:
  /// **'Not to be stopped suddenly (as the doctor said)'**
  String get emergencyKeepGoing;

  /// No description provided for @emergencyEpilepsy.
  ///
  /// In en, this message translates to:
  /// **'Epilepsy'**
  String get emergencyEpilepsy;

  /// No description provided for @emergencyQtc.
  ///
  /// In en, this message translates to:
  /// **'Heart, QTc'**
  String get emergencyQtc;

  /// No description provided for @emergencyQtcValue.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms, {date}'**
  String emergencyQtcValue(int ms, String date);

  /// No description provided for @emergencyNoDate.
  ///
  /// In en, this message translates to:
  /// **'date not entered'**
  String get emergencyNoDate;

  /// No description provided for @emergencyNoResult.
  ///
  /// In en, this message translates to:
  /// **'no result entered'**
  String get emergencyNoResult;

  /// No description provided for @emergencyApnea.
  ///
  /// In en, this message translates to:
  /// **'Breathing pauses'**
  String get emergencyApnea;

  /// No description provided for @emergencyAnaesthesia.
  ///
  /// In en, this message translates to:
  /// **'Anaesthesia'**
  String get emergencyAnaesthesia;

  /// No description provided for @emergencyAnaesthesiaNote.
  ///
  /// In en, this message translates to:
  /// **'risk of complications; tell the anaesthetist'**
  String get emergencyAnaesthesiaNote;

  /// No description provided for @emergencyAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get emergencyAllergies;

  /// No description provided for @emergencyNoData.
  ///
  /// In en, this message translates to:
  /// **'nothing entered'**
  String get emergencyNoData;

  /// No description provided for @emergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get emergencyContacts;

  /// No description provided for @emergencyContactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get emergencyContactName;

  /// No description provided for @emergencyContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get emergencyContactPhone;

  /// No description provided for @emergencyContactAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a contact'**
  String get emergencyContactAdd;

  /// No description provided for @emergencyContactRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove contact {number}'**
  String emergencyContactRemove(int number);

  /// No description provided for @emergencyContactCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String emergencyContactCall(String name);

  /// No description provided for @emergencyContactsNote.
  ///
  /// In en, this message translates to:
  /// **'Contacts, note'**
  String get emergencyContactsNote;

  /// No description provided for @emergencyContactMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the name and the phone.'**
  String get emergencyContactMissing;

  /// No description provided for @emergencyContactExtension.
  ///
  /// In en, this message translates to:
  /// **'The phone cannot dial an extension. Write it in the note.'**
  String get emergencyContactExtension;

  /// No description provided for @emergencyDoctorPlan.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s plan'**
  String get emergencyDoctorPlan;

  /// No description provided for @emergencyPlanChanged.
  ///
  /// In en, this message translates to:
  /// **'Last changed: {date}'**
  String emergencyPlanChanged(String date);

  /// No description provided for @emergencyOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing treatment and supplements'**
  String get emergencyOngoing;

  /// No description provided for @emergencyDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the plan twice and both rows apply. It is not certain which one is given.'**
  String emergencyDuplicate(String name);

  /// No description provided for @emergencyStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped in the last 30 days'**
  String get emergencyStopped;

  /// No description provided for @emergencyDuring.
  ///
  /// In en, this message translates to:
  /// **'During an episode, per the doctor\'s plan'**
  String get emergencyDuring;

  /// No description provided for @emergencyPrescribedBy.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by: {name}'**
  String emergencyPrescribedBy(String name);

  /// No description provided for @emergencyChangePlan.
  ///
  /// In en, this message translates to:
  /// **'Change medicines and doses'**
  String get emergencyChangePlan;

  /// No description provided for @emergencyLastGiven.
  ///
  /// In en, this message translates to:
  /// **'Given during episodes: the last one and the last 24 hours'**
  String get emergencyLastGiven;

  /// No description provided for @emergencyIntakes.
  ///
  /// In en, this message translates to:
  /// **'Marked doses in the last 24 hours'**
  String get emergencyIntakes;

  /// No description provided for @emergencyDoseGiven.
  ///
  /// In en, this message translates to:
  /// **'given {amount}'**
  String emergencyDoseGiven(String amount);

  /// No description provided for @emergencyDosePlanTime.
  ///
  /// In en, this message translates to:
  /// **'planned time {time}, actual time not recorded'**
  String emergencyDosePlanTime(String time);

  /// No description provided for @emergencyDosePlanned.
  ///
  /// In en, this message translates to:
  /// **'planned for {time}'**
  String emergencyDosePlanned(String time);

  /// No description provided for @emergencyDoseLater.
  ///
  /// In en, this message translates to:
  /// **'given later, the time was not recorded'**
  String get emergencyDoseLater;

  /// No description provided for @emergencyDoseUnsure.
  ///
  /// In en, this message translates to:
  /// **'not certain whether it was given'**
  String get emergencyDoseUnsure;

  /// No description provided for @emergencyDoseDiffers.
  ///
  /// In en, this message translates to:
  /// **'two people marked it differently'**
  String get emergencyDoseDiffers;

  /// No description provided for @emergencyAmountOpen.
  ///
  /// In en, this message translates to:
  /// **'amount not confirmed'**
  String get emergencyAmountOpen;

  /// No description provided for @emergencyNoRecords.
  ///
  /// In en, this message translates to:
  /// **'no records'**
  String get emergencyNoRecords;

  /// No description provided for @emergencyGivenAt.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String emergencyGivenAt(String date, String time);

  /// No description provided for @emergencyEdit.
  ///
  /// In en, this message translates to:
  /// **'Fill in or change the card'**
  String get emergencyEdit;

  /// No description provided for @emergencyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency card details'**
  String get emergencyEditTitle;

  /// No description provided for @emergencyEditHint.
  ///
  /// In en, this message translates to:
  /// **'Write only what the doctor has told you. Anything left empty is shown on the card as not entered.'**
  String get emergencyEditHint;

  /// No description provided for @emergencyQtcMs.
  ///
  /// In en, this message translates to:
  /// **'QTc, in ms'**
  String get emergencyQtcMs;

  /// No description provided for @emergencyQtcInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number of milliseconds.'**
  String get emergencyQtcInvalid;

  /// No description provided for @emergencyQtcDate.
  ///
  /// In en, this message translates to:
  /// **'Date of the ECG'**
  String get emergencyQtcDate;

  /// No description provided for @emergencyAnaesthesiaHint.
  ///
  /// In en, this message translates to:
  /// **'What the doctors have said about anaesthesia and sedation.'**
  String get emergencyAnaesthesiaHint;

  /// No description provided for @emergencyAllergiesHint.
  ///
  /// In en, this message translates to:
  /// **'If there are none, write that. Empty means “not entered”.'**
  String get emergencyAllergiesHint;

  /// No description provided for @emergencyContactsHint.
  ///
  /// In en, this message translates to:
  /// **'Free text next to the contacts.'**
  String get emergencyContactsHint;

  /// No description provided for @emergencyDoctorPlanHint.
  ///
  /// In en, this message translates to:
  /// **'The plan as the doctor wrote it.'**
  String get emergencyDoctorPlanHint;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and export'**
  String get backupTitle;

  /// No description provided for @backupImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import a file'**
  String get backupImportTitle;

  /// No description provided for @backupFormatArchive.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup'**
  String get backupFormatArchive;

  /// No description provided for @backupFormatArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'everything, also deleted entries and old versions; with a password; can be imported back'**
  String get backupFormatArchiveHint;

  /// No description provided for @backupFormatXlsx.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get backupFormatXlsx;

  /// No description provided for @backupFormatXlsxHint.
  ///
  /// In en, this message translates to:
  /// **'a table for the doctor or for you'**
  String get backupFormatXlsxHint;

  /// No description provided for @backupFormatCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get backupFormatCsv;

  /// No description provided for @backupFormatCsvHint.
  ///
  /// In en, this message translates to:
  /// **'for other programs'**
  String get backupFormatCsvHint;

  /// No description provided for @backupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPasswordTitle;

  /// No description provided for @backupPasswordField.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPasswordField;

  /// No description provided for @backupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Suggested by the app. Write it down outside the phone and give it to the recipient by another channel.'**
  String get backupPasswordHint;

  /// No description provided for @backupPasswordAnother.
  ///
  /// In en, this message translates to:
  /// **'Suggest another'**
  String get backupPasswordAnother;

  /// No description provided for @backupPasswordMine.
  ///
  /// In en, this message translates to:
  /// **'Use my own password'**
  String get backupPasswordMine;

  /// No description provided for @backupPasswordSuggested.
  ///
  /// In en, this message translates to:
  /// **'Use a suggested password'**
  String get backupPasswordSuggested;

  /// No description provided for @backupPasswordOwn.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get backupPasswordOwn;

  /// No description provided for @backupPasswordOwnHint.
  ///
  /// In en, this message translates to:
  /// **'It is shown so that you can copy it exactly. Do not reuse a password you have elsewhere. The app does not keep it.'**
  String get backupPasswordOwnHint;

  /// No description provided for @backupPasswordLength.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters.'**
  String backupPasswordLength(int count);

  /// No description provided for @backupPasswordWritten.
  ///
  /// In en, this message translates to:
  /// **'I have written the password down'**
  String get backupPasswordWritten;

  /// No description provided for @backupPasswordWrittenMissing.
  ///
  /// In en, this message translates to:
  /// **'Write the password down first and tick here.'**
  String get backupPasswordWrittenMissing;

  /// No description provided for @backupPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show the password'**
  String get backupPasswordShow;

  /// No description provided for @backupPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the password'**
  String get backupPasswordHide;

  /// No description provided for @backupForgottenTitle.
  ///
  /// In en, this message translates to:
  /// **'A forgotten password cannot be recovered.'**
  String get backupForgottenTitle;

  /// No description provided for @backupForgottenBody.
  ///
  /// In en, this message translates to:
  /// **'Without it nobody can open the file.'**
  String get backupForgottenBody;

  /// No description provided for @backupAuthor.
  ///
  /// In en, this message translates to:
  /// **'Who is making the backup'**
  String get backupAuthor;

  /// No description provided for @backupAuthorHint.
  ///
  /// In en, this message translates to:
  /// **'For example your name, or Mum. It appears only inside the backup and next to new records from this phone.'**
  String get backupAuthorHint;

  /// No description provided for @backupSheetPreview.
  ///
  /// In en, this message translates to:
  /// **'“{name}” sheet'**
  String backupSheetPreview(String name);

  /// No description provided for @backupXlsxSheets.
  ///
  /// In en, this message translates to:
  /// **'More sheets: Days (with weakness and stiffness between episodes), Plan, Doses, Episode aid, Episode course, Observations, Changes, Summary and Description.'**
  String get backupXlsxSheets;

  /// No description provided for @backupCsvFiles.
  ///
  /// In en, this message translates to:
  /// **'One file for each chosen table.'**
  String get backupCsvFiles;

  /// No description provided for @backupCsvWhich.
  ///
  /// In en, this message translates to:
  /// **'Which tables'**
  String get backupCsvWhich;

  /// No description provided for @backupCsvNone.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one table.'**
  String get backupCsvNone;

  /// No description provided for @backupNoEpisodes.
  ///
  /// In en, this message translates to:
  /// **'No recorded episodes for this period.'**
  String get backupNoEpisodes;

  /// No description provided for @backupUnprotectedTitle.
  ///
  /// In en, this message translates to:
  /// **'The file is not protected.'**
  String get backupUnprotectedTitle;

  /// No description provided for @backupUnprotectedBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone who receives it can read it. It contains the name and the records.'**
  String get backupUnprotectedBody;

  /// No description provided for @backupDelimiter.
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get backupDelimiter;

  /// No description provided for @backupDelimiterHint.
  ///
  /// In en, this message translates to:
  /// **'If everything opens in one column, choose the other one.'**
  String get backupDelimiterHint;

  /// No description provided for @backupDelimiterSemicolon.
  ///
  /// In en, this message translates to:
  /// **'semicolon'**
  String get backupDelimiterSemicolon;

  /// No description provided for @backupDelimiterComma.
  ///
  /// In en, this message translates to:
  /// **'comma'**
  String get backupDelimiterComma;

  /// No description provided for @backupForWhom.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get backupForWhom;

  /// No description provided for @backupAllChildren.
  ///
  /// In en, this message translates to:
  /// **'All profiles'**
  String get backupAllChildren;

  /// No description provided for @backupPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get backupPeriod;

  /// No description provided for @backupPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get backupPeriodAll;

  /// No description provided for @backupPeriodMonths.
  ///
  /// In en, this message translates to:
  /// **'Last {count} months'**
  String backupPeriodMonths(int count);

  /// No description provided for @backupPeriodVisit.
  ///
  /// In en, this message translates to:
  /// **'Since the last visit'**
  String get backupPeriodVisit;

  /// No description provided for @backupVisitDate.
  ///
  /// In en, this message translates to:
  /// **'Date of the last visit'**
  String get backupVisitDate;

  /// No description provided for @backupDateMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose a date.'**
  String get backupDateMissing;

  /// No description provided for @backupWorking.
  ///
  /// In en, this message translates to:
  /// **'Creating. This may take a few seconds.'**
  String get backupWorking;

  /// No description provided for @backupCreateShare.
  ///
  /// In en, this message translates to:
  /// **'Create and share'**
  String get backupCreateShare;

  /// No description provided for @backupCreateSave.
  ///
  /// In en, this message translates to:
  /// **'Save as a file'**
  String get backupCreateSave;

  /// No description provided for @backupDone.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get backupDone;

  /// No description provided for @backupCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. The temporary files have been deleted.'**
  String get backupCancelled;

  /// No description provided for @backupLast.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last backup: today.} =1{Last backup: 1 day ago.} other{Last backup: {days} days ago.}} Without a backup, a broken or lost phone means lost data.'**
  String backupLast(int days);

  /// No description provided for @backupLastNone.
  ///
  /// In en, this message translates to:
  /// **'No backup yet. Without a backup, a broken or lost phone means lost data.'**
  String get backupLastNone;

  /// No description provided for @backupImportStart.
  ///
  /// In en, this message translates to:
  /// **'A backup from another phone, for example a family member\'s, or from an old phone'**
  String get backupImportStart;

  /// No description provided for @backupImportStartBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the file the app made with “Encrypted backup”. Excel and CSV files cannot be imported.'**
  String get backupImportStartBody;

  /// No description provided for @backupImportPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get backupImportPick;

  /// No description provided for @backupImportSafe.
  ///
  /// In en, this message translates to:
  /// **'You see what is in the file before anything is added.'**
  String get backupImportSafe;

  /// No description provided for @backupImportFile.
  ///
  /// In en, this message translates to:
  /// **'File: {name}'**
  String backupImportFile(String name);

  /// No description provided for @backupImportPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupImportPassword;

  /// No description provided for @backupImportPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Exactly as written down: with the small letters and the hyphens.'**
  String get backupImportPasswordHint;

  /// No description provided for @backupImportOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get backupImportOpen;

  /// No description provided for @backupImportOther.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get backupImportOther;

  /// No description provided for @backupImportRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 record} other{Import {count} records}}'**
  String backupImportRecords(int count);

  /// No description provided for @backupImportUndoable.
  ///
  /// In en, this message translates to:
  /// **'Nothing is overwritten silently. The import can be undone.'**
  String get backupImportUndoable;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record imported} other{{count} records imported}}'**
  String backupImported(int count);

  /// No description provided for @backupFrom.
  ///
  /// In en, this message translates to:
  /// **'Backup from {date}'**
  String backupFrom(String date);

  /// No description provided for @backupFromAuthor.
  ///
  /// In en, this message translates to:
  /// **'Backup from “{author}”, {date}'**
  String backupFromAuthor(String author, String date);

  /// No description provided for @backupInFile.
  ///
  /// In en, this message translates to:
  /// **'In the file'**
  String get backupInFile;

  /// No description provided for @backupSideMine.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get backupSideMine;

  /// No description provided for @backupCountNew.
  ///
  /// In en, this message translates to:
  /// **'New records'**
  String get backupCountNew;

  /// No description provided for @backupCountSame.
  ///
  /// In en, this message translates to:
  /// **'Already here'**
  String get backupCountSame;

  /// No description provided for @backupCountUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changed on the other phone'**
  String get backupCountUpdated;

  /// No description provided for @backupCountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted on the other phone'**
  String get backupCountDeleted;

  /// No description provided for @backupCountConflicts.
  ///
  /// In en, this message translates to:
  /// **'Changed in both places'**
  String get backupCountConflicts;

  /// No description provided for @backupCountDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicates'**
  String get backupCountDuplicates;

  /// No description provided for @backupNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new. Everything in this file is already here.'**
  String get backupNothingNew;

  /// No description provided for @backupAnswerFirst.
  ///
  /// In en, this message translates to:
  /// **'Answer the question about the profile first.'**
  String get backupAnswerFirst;

  /// No description provided for @backupChildKnown.
  ///
  /// In en, this message translates to:
  /// **'{name}, recognised'**
  String backupChildKnown(String name);

  /// No description provided for @backupChildQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which profile is “{name}”?'**
  String backupChildQuestion(String name);

  /// No description provided for @backupChildQuestionBody.
  ///
  /// In en, this message translates to:
  /// **'In the file the profile was added separately. If it is for the same person, the records are put together.'**
  String get backupChildQuestionBody;

  /// No description provided for @backupChildSame.
  ///
  /// In en, this message translates to:
  /// **'The same person: {name}'**
  String backupChildSame(String name);

  /// No description provided for @backupChildOther.
  ///
  /// In en, this message translates to:
  /// **'Another profile, add it'**
  String get backupChildOther;

  /// No description provided for @backupChildPlanTwice.
  ///
  /// In en, this message translates to:
  /// **'Treatments may appear twice if you both entered them. Check the plan after importing.'**
  String get backupChildPlanTwice;

  /// No description provided for @backupConflictBody.
  ///
  /// In en, this message translates to:
  /// **'It was changed in both places. Which one should stay?'**
  String get backupConflictBody;

  /// No description provided for @backupKeptWithAdded.
  ///
  /// In en, this message translates to:
  /// **'kept, with everything added to it'**
  String get backupKeptWithAdded;

  /// No description provided for @backupConflictDeleted.
  ///
  /// In en, this message translates to:
  /// **'One of you deleted it, and the other changed it or added to it, for example a medicine given. What should stay?'**
  String get backupConflictDeleted;

  /// No description provided for @backupConflictChild.
  ///
  /// In en, this message translates to:
  /// **'The profile was deleted in one place. If it comes back, its records from the file come back too.'**
  String get backupConflictChild;

  /// No description provided for @backupConflictSameDay.
  ///
  /// In en, this message translates to:
  /// **'You both filled this in, but differently. Which answer should stay?'**
  String get backupConflictSameDay;

  /// No description provided for @backupDeletedVersion.
  ///
  /// In en, this message translates to:
  /// **'deleted'**
  String get backupDeletedVersion;

  /// No description provided for @backupKeptVersion.
  ///
  /// In en, this message translates to:
  /// **'kept'**
  String get backupKeptVersion;

  /// No description provided for @backupEmptyValue.
  ///
  /// In en, this message translates to:
  /// **'empty'**
  String get backupEmptyValue;

  /// No description provided for @backupDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this the same episode?'**
  String get backupDuplicateTitle;

  /// No description provided for @backupDuplicateYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, the same'**
  String get backupDuplicateYes;

  /// No description provided for @backupDuplicateNo.
  ///
  /// In en, this message translates to:
  /// **'No, two episodes'**
  String get backupDuplicateNo;

  /// No description provided for @backupDuplicateKept.
  ///
  /// In en, this message translates to:
  /// **'One record stays, with everything both of you entered. If the same aid is recorded twice, delete the repeated one.'**
  String get backupDuplicateKept;

  /// No description provided for @backupDuplicateFields.
  ///
  /// In en, this message translates to:
  /// **'You answered differently. Choose which answer stays for each field; the other one stays in the history of the episode. The body parts, the course and the aid stay from both of you.'**
  String get backupDuplicateFields;

  /// No description provided for @backupDuplicateAid.
  ///
  /// In en, this message translates to:
  /// **'If the same aid is recorded twice, delete the repeated one.'**
  String get backupDuplicateAid;

  /// No description provided for @backupDuplicateFirst.
  ///
  /// In en, this message translates to:
  /// **'First answer the possible duplicate.'**
  String get backupDuplicateFirst;

  /// No description provided for @backupUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'What changes'**
  String get backupUpdatedTitle;

  /// No description provided for @backupUpdatedInside.
  ///
  /// In en, this message translates to:
  /// **'a change in the course, body parts or aid'**
  String get backupUpdatedInside;

  /// No description provided for @backupDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'What is deleted'**
  String get backupDeletedTitle;

  /// No description provided for @backupFuture.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record is} other{{count} records are}} dated in the future. Check the clock of the phone the backup came from.'**
  String backupFuture(int count);

  /// No description provided for @backupInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Some records cannot go into the backup'**
  String get backupInvalidTitle;

  /// No description provided for @backupInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'They contain a value that is not valid. Correct them or make a backup without them. Nothing is deleted from the phone.'**
  String get backupInvalidBody;

  /// No description provided for @backupInvalidSkip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Create without 1 record} other{Create without {count} records}}'**
  String backupInvalidSkip(int count);

  /// No description provided for @backupInvalidHistory.
  ///
  /// In en, this message translates to:
  /// **'History of corrections'**
  String get backupInvalidHistory;

  /// No description provided for @backupSavedPartly.
  ///
  /// In en, this message translates to:
  /// **'{saved} of {count} files were saved.'**
  String backupSavedPartly(int saved, int count);

  /// No description provided for @backupLastFor.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Last backup for {name}: today.} =1{Last backup for {name}: 1 day ago.} other{Last backup for {name}: {days} days ago.}} Without a backup, a broken or lost phone means lost data.'**
  String backupLastFor(String name, int days);

  /// No description provided for @backupLastNoneFor.
  ///
  /// In en, this message translates to:
  /// **'No backup yet for {name}. Without a backup, a broken or lost phone means lost data.'**
  String backupLastNoneFor(String name);

  /// No description provided for @backupConflictFields.
  ///
  /// In en, this message translates to:
  /// **'You both changed the same thing. Choose for each field. The other changes are already combined.'**
  String get backupConflictFields;

  /// No description provided for @backupSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings from the other phone'**
  String get backupSettingsTitle;

  /// No description provided for @backupSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'What is ticked will change here too. The PIN and the lock are not carried over.'**
  String get backupSettingsBody;

  /// No description provided for @backupSettingNumber.
  ///
  /// In en, this message translates to:
  /// **'Emergency number: {number}'**
  String backupSettingNumber(String number);

  /// No description provided for @backupSettingReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder at {time}'**
  String backupSettingReminder(String time);

  /// No description provided for @backupSettingReminderOff.
  ///
  /// In en, this message translates to:
  /// **'No daily reminder'**
  String get backupSettingReminderOff;

  /// No description provided for @backupSettingHere.
  ///
  /// In en, this message translates to:
  /// **'Now here: {value}'**
  String backupSettingHere(String value);

  /// No description provided for @backupTroubleUndo.
  ///
  /// In en, this message translates to:
  /// **'The records were imported, but the import cannot be undone.'**
  String get backupTroubleUndo;

  /// No description provided for @backupTroubleSettings.
  ///
  /// In en, this message translates to:
  /// **'The records were imported, but the settings could not be saved.'**
  String get backupTroubleSettings;

  /// No description provided for @backupTroubleVideos.
  ///
  /// In en, this message translates to:
  /// **'The records were imported, but the videos and photos could not be added.'**
  String get backupTroubleVideos;

  /// No description provided for @backupTroubleDeletion.
  ///
  /// In en, this message translates to:
  /// **'The records were imported, but the profile could not be deleted. Delete it from “Profiles”.'**
  String get backupTroubleDeletion;

  /// No description provided for @backupImportedFinal.
  ///
  /// In en, this message translates to:
  /// **'Deleting a profile is permanent, so this import cannot be undone.'**
  String get backupImportedFinal;

  /// No description provided for @backupMovedAway.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode was moved to another profile and will not be in this backup.} other{{count} episodes were moved to another profile and will not be in this backup.}} Choose “All profiles” to include them.'**
  String backupMovedAway(int count);

  /// No description provided for @backupUndoneInPart.
  ///
  /// In en, this message translates to:
  /// **'The import was undone, but the settings could not be restored. Check the emergency number and the reminder.'**
  String get backupUndoneInPart;

  /// No description provided for @backupMoreChanges.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String backupMoreChanges(int count);

  /// No description provided for @backupSharedDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day was} other{{count} days were}} filled in by both of you. Both records are kept, and empty answers are filled in from the other one.'**
  String backupSharedDays(int count);

  /// No description provided for @backupUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Last import'**
  String get backupUndoTitle;

  /// No description provided for @backupUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo the import'**
  String get backupUndo;

  /// No description provided for @backupUndoQuestion.
  ///
  /// In en, this message translates to:
  /// **'Undo the import?'**
  String get backupUndoQuestion;

  /// No description provided for @backupUndoBody.
  ///
  /// In en, this message translates to:
  /// **'The diary goes back to how it was before it. Anything changed since then stays.'**
  String get backupUndoBody;

  /// No description provided for @backupUndone.
  ///
  /// In en, this message translates to:
  /// **'The import has been undone.'**
  String get backupUndone;

  /// No description provided for @backupUndoneKept.
  ///
  /// In en, this message translates to:
  /// **'The import has been undone. {count} rows changed since then were kept.'**
  String backupUndoneKept(int count);

  /// No description provided for @backupErrorNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This is not a backup made by the app.'**
  String get backupErrorNotBackup;

  /// No description provided for @backupErrorNewer.
  ///
  /// In en, this message translates to:
  /// **'The backup is from a newer version. Update the app and try again.'**
  String get backupErrorNewer;

  /// No description provided for @backupErrorCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'The file cannot be opened. The password is wrong or the file is damaged. Nothing was changed.'**
  String get backupErrorCannotOpen;

  /// No description provided for @backupErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large.'**
  String get backupErrorTooLarge;

  /// No description provided for @backupErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'The records in the file are not valid and cannot be imported. Nothing was changed.'**
  String get backupErrorInvalid;

  /// No description provided for @backupErrorChanged.
  ///
  /// In en, this message translates to:
  /// **'The diary changed in the meantime. Review again and confirm.'**
  String get backupErrorChanged;

  /// No description provided for @backupErrorNoUndo.
  ///
  /// In en, this message translates to:
  /// **'The copy needed to undo could not be saved, so nothing was imported. Try again.'**
  String get backupErrorNoUndo;

  /// No description provided for @backupErrorCreate.
  ///
  /// In en, this message translates to:
  /// **'The file could not be created. Try again.'**
  String get backupErrorCreate;

  /// No description provided for @backupErrorImport.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Your records were not changed.'**
  String get backupErrorImport;

  /// No description provided for @backupSheetEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get backupSheetEpisodes;

  /// No description provided for @backupSheetDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get backupSheetDays;

  /// No description provided for @backupSheetPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get backupSheetPlan;

  /// No description provided for @backupSheetIntakes.
  ///
  /// In en, this message translates to:
  /// **'Doses'**
  String get backupSheetIntakes;

  /// No description provided for @backupSheetAid.
  ///
  /// In en, this message translates to:
  /// **'Episode aid'**
  String get backupSheetAid;

  /// No description provided for @backupSheetCourse.
  ///
  /// In en, this message translates to:
  /// **'Episode course'**
  String get backupSheetCourse;

  /// No description provided for @backupSheetChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get backupSheetChanges;

  /// No description provided for @backupSheetSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get backupSheetSummary;

  /// No description provided for @backupSheetFields.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get backupSheetFields;

  /// No description provided for @backupColChild.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get backupColChild;

  /// No description provided for @backupColChildInfo.
  ///
  /// In en, this message translates to:
  /// **'The name as entered.'**
  String get backupColChildInfo;

  /// No description provided for @backupColDateInfo.
  ///
  /// In en, this message translates to:
  /// **'In local time when recorded.'**
  String get backupColDateInfo;

  /// No description provided for @backupColStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get backupColStart;

  /// No description provided for @backupColStartInfo.
  ///
  /// In en, this message translates to:
  /// **'Local time of the start.'**
  String get backupColStartInfo;

  /// No description provided for @backupColPrecision.
  ///
  /// In en, this message translates to:
  /// **'Start accuracy'**
  String get backupColPrecision;

  /// No description provided for @backupColPrecisionInfo.
  ///
  /// In en, this message translates to:
  /// **'Whether the time is exact or approximate, or the episode was already under way when found.'**
  String get backupColPrecisionInfo;

  /// No description provided for @backupColEndDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get backupColEndDate;

  /// No description provided for @backupColEndDateInfo.
  ///
  /// In en, this message translates to:
  /// **'Empty if the episode is still going or the end is not known.'**
  String get backupColEndDateInfo;

  /// No description provided for @backupColEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get backupColEnd;

  /// No description provided for @backupColEndInfo.
  ///
  /// In en, this message translates to:
  /// **'Local time of the end. Empty if not known.'**
  String get backupColEndInfo;

  /// No description provided for @backupColMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get backupColMinutes;

  /// No description provided for @backupColMinutesInfo.
  ///
  /// In en, this message translates to:
  /// **'From start to end. Empty if there is no known end.'**
  String get backupColMinutesInfo;

  /// No description provided for @backupColType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get backupColType;

  /// No description provided for @backupColTypeInfo.
  ///
  /// In en, this message translates to:
  /// **'The type chosen when recording.'**
  String get backupColTypeInfo;

  /// No description provided for @backupColWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get backupColWhere;

  /// No description provided for @backupColWhereInfo.
  ///
  /// In en, this message translates to:
  /// **'The body parts marked. Empty if none were marked.'**
  String get backupColWhereInfo;

  /// No description provided for @backupColSeverity.
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get backupColSeverity;

  /// No description provided for @backupColSeverityInfo.
  ///
  /// In en, this message translates to:
  /// **'The most severe marked for the episode: mild, moderate or severe.'**
  String get backupColSeverityInfo;

  /// No description provided for @backupColPain.
  ///
  /// In en, this message translates to:
  /// **'Pain'**
  String get backupColPain;

  /// No description provided for @backupColBreathing.
  ///
  /// In en, this message translates to:
  /// **'Trouble breathing or swallowing'**
  String get backupColBreathing;

  /// No description provided for @backupColAnswerInfo.
  ///
  /// In en, this message translates to:
  /// **'Yes or no. Empty if not answered.'**
  String get backupColAnswerInfo;

  /// No description provided for @backupColSeizure.
  ///
  /// In en, this message translates to:
  /// **'Was it a seizure'**
  String get backupColSeizure;

  /// No description provided for @backupColSeizureInfo.
  ///
  /// In en, this message translates to:
  /// **'An opinion recorded at home, not a diagnosis.'**
  String get backupColSeizureInfo;

  /// No description provided for @backupColEnding.
  ///
  /// In en, this message translates to:
  /// **'How it ended'**
  String get backupColEnding;

  /// No description provided for @backupColEndingInfo.
  ///
  /// In en, this message translates to:
  /// **'While awake, with sleep, or not seen.'**
  String get backupColEndingInfo;

  /// No description provided for @backupColAid.
  ///
  /// In en, this message translates to:
  /// **'Aid'**
  String get backupColAid;

  /// No description provided for @backupColAidInfo.
  ///
  /// In en, this message translates to:
  /// **'What was given and the actual amount, if recorded.'**
  String get backupColAidInfo;

  /// No description provided for @backupColAidEffect.
  ///
  /// In en, this message translates to:
  /// **'After the aid'**
  String get backupColAidEffect;

  /// No description provided for @backupColAidEffectInfo.
  ///
  /// In en, this message translates to:
  /// **'What was noticed. It does not show whether the aid was the cause.'**
  String get backupColAidEffectInfo;

  /// No description provided for @backupColNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get backupColNote;

  /// No description provided for @backupColNoteInfo.
  ///
  /// In en, this message translates to:
  /// **'Free text from the diary.'**
  String get backupColNoteInfo;

  /// No description provided for @backupColAuthor.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get backupColAuthor;

  /// No description provided for @backupColAuthorInfo.
  ///
  /// In en, this message translates to:
  /// **'Who last changed the record, if stated.'**
  String get backupColAuthorInfo;

  /// No description provided for @backupColDayInfo.
  ///
  /// In en, this message translates to:
  /// **'Only days with some record. A missing day means there is no data.'**
  String get backupColDayInfo;

  /// No description provided for @backupColStatus.
  ///
  /// In en, this message translates to:
  /// **'Episodes that day'**
  String get backupColStatus;

  /// No description provided for @backupColStatusInfo.
  ///
  /// In en, this message translates to:
  /// **'The answer for the day. Empty if not answered.'**
  String get backupColStatusInfo;

  /// No description provided for @backupColStarted.
  ///
  /// In en, this message translates to:
  /// **'Episodes started'**
  String get backupColStarted;

  /// No description provided for @backupColStartedInfo.
  ///
  /// In en, this message translates to:
  /// **'Those that started that day. Zero when it was marked that there were none, or when there is only an episode continuing from the day before. Empty when not known.'**
  String get backupColStartedInfo;

  /// No description provided for @backupColDayMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes in episodes'**
  String get backupColDayMinutes;

  /// No description provided for @backupColDayMinutesInfo.
  ///
  /// In en, this message translates to:
  /// **'Overlapping minutes are counted once. An episode still going is counted until the file was made, and one without a known end until the last certain time.'**
  String get backupColDayMinutesInfo;

  /// No description provided for @backupColOverall.
  ///
  /// In en, this message translates to:
  /// **'Day overall'**
  String get backupColOverall;

  /// No description provided for @backupColWalking.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get backupColWalking;

  /// No description provided for @backupColSpeech.
  ///
  /// In en, this message translates to:
  /// **'Speech'**
  String get backupColSpeech;

  /// No description provided for @backupColEating.
  ///
  /// In en, this message translates to:
  /// **'Eating and swallowing'**
  String get backupColEating;

  /// No description provided for @backupColMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get backupColMood;

  /// No description provided for @backupColUsualInfo.
  ///
  /// In en, this message translates to:
  /// **'Compared with what is usual. With two records for a day, the last changed one.'**
  String get backupColUsualInfo;

  /// No description provided for @backupColSleep.
  ///
  /// In en, this message translates to:
  /// **'Hours of sleep'**
  String get backupColSleep;

  /// No description provided for @backupColSleepInfo.
  ///
  /// In en, this message translates to:
  /// **'During the night. Empty if not answered.'**
  String get backupColSleepInfo;

  /// No description provided for @backupColAwakenings.
  ///
  /// In en, this message translates to:
  /// **'Awakenings'**
  String get backupColAwakenings;

  /// No description provided for @backupColAwakeningsInfo.
  ///
  /// In en, this message translates to:
  /// **'Number during the night. Empty if not answered.'**
  String get backupColAwakeningsInfo;

  /// No description provided for @backupColStateInfo.
  ///
  /// In en, this message translates to:
  /// **'State between episodes. “None” is an answer, empty means no answer.'**
  String get backupColStateInfo;

  /// No description provided for @backupColStateWhere.
  ///
  /// In en, this message translates to:
  /// **'{state}: where'**
  String backupColStateWhere(String state);

  /// No description provided for @backupColStateWhen.
  ///
  /// In en, this message translates to:
  /// **'{state}: when'**
  String backupColStateWhen(String state);

  /// No description provided for @backupColStateWhenInfo.
  ///
  /// In en, this message translates to:
  /// **'The parts of the day marked.'**
  String get backupColStateWhenInfo;

  /// No description provided for @backupColFactors.
  ///
  /// In en, this message translates to:
  /// **'What happened that day'**
  String get backupColFactors;

  /// No description provided for @backupColFactorsInfo.
  ///
  /// In en, this message translates to:
  /// **'The factors marked. They are not the cause of an episode.'**
  String get backupColFactorsInfo;

  /// No description provided for @backupColProduct.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get backupColProduct;

  /// No description provided for @backupColProductInfo.
  ///
  /// In en, this message translates to:
  /// **'The name as entered.'**
  String get backupColProductInfo;

  /// No description provided for @backupColRole.
  ///
  /// In en, this message translates to:
  /// **'When it is used'**
  String get backupColRole;

  /// No description provided for @backupColRoleInfo.
  ///
  /// In en, this message translates to:
  /// **'Ongoing or only during an episode.'**
  String get backupColRoleInfo;

  /// No description provided for @backupColCategory.
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get backupColCategory;

  /// No description provided for @backupColCategoryInfo.
  ///
  /// In en, this message translates to:
  /// **'Medicine, supplement, oxygen or other.'**
  String get backupColCategoryInfo;

  /// No description provided for @backupColDose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get backupColDose;

  /// No description provided for @backupColDoseInfo.
  ///
  /// In en, this message translates to:
  /// **'For one dose, as entered. The app does not check it.'**
  String get backupColDoseInfo;

  /// No description provided for @backupColStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get backupColStrength;

  /// No description provided for @backupColStrengthInfo.
  ///
  /// In en, this message translates to:
  /// **'As entered from the package.'**
  String get backupColStrengthInfo;

  /// No description provided for @backupColRoute.
  ///
  /// In en, this message translates to:
  /// **'How it is given'**
  String get backupColRoute;

  /// No description provided for @backupColRouteInfo.
  ///
  /// In en, this message translates to:
  /// **'The way it is given.'**
  String get backupColRouteInfo;

  /// No description provided for @backupColTimes.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get backupColTimes;

  /// No description provided for @backupColTimesInfo.
  ///
  /// In en, this message translates to:
  /// **'The planned times. Empty if given during the day.'**
  String get backupColTimesInfo;

  /// No description provided for @backupColWhen.
  ///
  /// In en, this message translates to:
  /// **'When to give it'**
  String get backupColWhen;

  /// No description provided for @backupColWhenInfo.
  ///
  /// In en, this message translates to:
  /// **'The instruction from the doctor\'s plan, as entered.'**
  String get backupColWhenInfo;

  /// No description provided for @backupColRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat dose'**
  String get backupColRepeat;

  /// No description provided for @backupColRepeatInfo.
  ///
  /// In en, this message translates to:
  /// **'As entered from the doctor\'s plan.'**
  String get backupColRepeatInfo;

  /// No description provided for @backupColDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get backupColDetails;

  /// No description provided for @backupColDetailsInfo.
  ///
  /// In en, this message translates to:
  /// **'Brand, type of oil, food, mask and oxygen source.'**
  String get backupColDetailsInfo;

  /// No description provided for @backupColPrescribed.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by'**
  String get backupColPrescribed;

  /// No description provided for @backupColPrescribedInfo.
  ///
  /// In en, this message translates to:
  /// **'Who and when, as entered.'**
  String get backupColPrescribedInfo;

  /// No description provided for @backupColFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get backupColFrom;

  /// No description provided for @backupColFromInfo.
  ///
  /// In en, this message translates to:
  /// **'First day. Empty if not stated.'**
  String get backupColFromInfo;

  /// No description provided for @backupColUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get backupColUntil;

  /// No description provided for @backupColUntilInfo.
  ///
  /// In en, this message translates to:
  /// **'The first day it is no longer given. Empty if ongoing.'**
  String get backupColUntilInfo;

  /// No description provided for @backupColReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get backupColReminder;

  /// No description provided for @backupColIntakeDayInfo.
  ///
  /// In en, this message translates to:
  /// **'The day of the dose. A day without a row has no record and is not a missed dose.'**
  String get backupColIntakeDayInfo;

  /// No description provided for @backupColPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned time'**
  String get backupColPlanned;

  /// No description provided for @backupColPlannedInfo.
  ///
  /// In en, this message translates to:
  /// **'Empty if there is no set time.'**
  String get backupColPlannedInfo;

  /// No description provided for @backupColIntake.
  ///
  /// In en, this message translates to:
  /// **'Dose taken'**
  String get backupColIntake;

  /// No description provided for @backupColIntakeInfo.
  ///
  /// In en, this message translates to:
  /// **'What was marked.'**
  String get backupColIntakeInfo;

  /// No description provided for @backupColTaken.
  ///
  /// In en, this message translates to:
  /// **'Actual time'**
  String get backupColTaken;

  /// No description provided for @backupColTakenInfo.
  ///
  /// In en, this message translates to:
  /// **'Empty if not recorded. With a date if given on another day.'**
  String get backupColTakenInfo;

  /// No description provided for @backupColAmount.
  ///
  /// In en, this message translates to:
  /// **'Actual amount'**
  String get backupColAmount;

  /// No description provided for @backupColAmountInfo.
  ///
  /// In en, this message translates to:
  /// **'As recorded. Empty if not confirmed.'**
  String get backupColAmountInfo;

  /// No description provided for @backupRecordGone.
  ///
  /// In en, this message translates to:
  /// **'no longer there'**
  String get backupRecordGone;

  /// No description provided for @backupColMarkedDose.
  ///
  /// In en, this message translates to:
  /// **'Dose when marked'**
  String get backupColMarkedDose;

  /// No description provided for @backupColMarkedDoseInfo.
  ///
  /// In en, this message translates to:
  /// **'By the plan at the moment of marking. It does not change if the plan is corrected.'**
  String get backupColMarkedDoseInfo;

  /// No description provided for @backupColGivenInfo.
  ///
  /// In en, this message translates to:
  /// **'Local time it was given.'**
  String get backupColGivenInfo;

  /// No description provided for @backupColEpisodeStart.
  ///
  /// In en, this message translates to:
  /// **'Episode from'**
  String get backupColEpisodeStart;

  /// No description provided for @backupColEpisodeStartInfo.
  ///
  /// In en, this message translates to:
  /// **'The start of the episode, to find it in the “Episodes” sheet.'**
  String get backupColEpisodeStartInfo;

  /// No description provided for @backupColAidEndInfo.
  ///
  /// In en, this message translates to:
  /// **'For oxygen: when it was stopped.'**
  String get backupColAidEndInfo;

  /// No description provided for @backupColTolerance.
  ///
  /// In en, this message translates to:
  /// **'Tolerated'**
  String get backupColTolerance;

  /// No description provided for @backupColToleranceInfo.
  ///
  /// In en, this message translates to:
  /// **'Whether the mask was tolerated.'**
  String get backupColToleranceInfo;

  /// No description provided for @backupColEventTimeInfo.
  ///
  /// In en, this message translates to:
  /// **'Local time of the change.'**
  String get backupColEventTimeInfo;

  /// No description provided for @backupColEvent.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get backupColEvent;

  /// No description provided for @backupColEventInfo.
  ///
  /// In en, this message translates to:
  /// **'The changes during the episode, in order.'**
  String get backupColEventInfo;

  /// No description provided for @backupColChangeDayInfo.
  ///
  /// In en, this message translates to:
  /// **'The day the change takes effect.'**
  String get backupColChangeDayInfo;

  /// No description provided for @backupColChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get backupColChange;

  /// No description provided for @backupColChangeInfo.
  ///
  /// In en, this message translates to:
  /// **'Started, stopped, new dose or other.'**
  String get backupColChangeInfo;

  /// No description provided for @backupColBefore.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get backupColBefore;

  /// No description provided for @backupColBeforeInfo.
  ///
  /// In en, this message translates to:
  /// **'Before the change, as entered.'**
  String get backupColBeforeInfo;

  /// No description provided for @backupColAfter.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get backupColAfter;

  /// No description provided for @backupColAfterInfo.
  ///
  /// In en, this message translates to:
  /// **'After the change, as entered.'**
  String get backupColAfterInfo;

  /// No description provided for @backupColReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get backupColReason;

  /// No description provided for @backupColReasonInfo.
  ///
  /// In en, this message translates to:
  /// **'As written in the diary.'**
  String get backupColReasonInfo;

  /// No description provided for @backupColPeriodInfo.
  ///
  /// In en, this message translates to:
  /// **'The limits of the period in the file.'**
  String get backupColPeriodInfo;

  /// No description provided for @backupColDays.
  ///
  /// In en, this message translates to:
  /// **'Days in the period'**
  String get backupColDays;

  /// No description provided for @backupColDaysInfo.
  ///
  /// In en, this message translates to:
  /// **'All days, including those without data.'**
  String get backupColDaysInfo;

  /// No description provided for @backupColFilled.
  ///
  /// In en, this message translates to:
  /// **'Days with data'**
  String get backupColFilled;

  /// No description provided for @backupColFilledInfo.
  ///
  /// In en, this message translates to:
  /// **'With an answer about episodes or at least one episode.'**
  String get backupColFilledInfo;

  /// No description provided for @backupColWith.
  ///
  /// In en, this message translates to:
  /// **'Days with an episode'**
  String get backupColWith;

  /// No description provided for @backupColWithInfo.
  ///
  /// In en, this message translates to:
  /// **'Days touched by at least one episode.'**
  String get backupColWithInfo;

  /// No description provided for @backupColWithout.
  ///
  /// In en, this message translates to:
  /// **'Days without an episode'**
  String get backupColWithout;

  /// No description provided for @backupColWithoutInfo.
  ///
  /// In en, this message translates to:
  /// **'Only days explicitly marked as having none.'**
  String get backupColWithoutInfo;

  /// No description provided for @backupColCount.
  ///
  /// In en, this message translates to:
  /// **'Number of episodes'**
  String get backupColCount;

  /// No description provided for @backupColCountInfo.
  ///
  /// In en, this message translates to:
  /// **'Started in the period.'**
  String get backupColCountInfo;

  /// No description provided for @backupColTotalInfo.
  ///
  /// In en, this message translates to:
  /// **'For the whole period, overlapping minutes once.'**
  String get backupColTotalInfo;

  /// No description provided for @backupColPlegia.
  ///
  /// In en, this message translates to:
  /// **'Plegia minutes'**
  String get backupColPlegia;

  /// No description provided for @backupColDystonia.
  ///
  /// In en, this message translates to:
  /// **'Dystonia minutes'**
  String get backupColDystonia;

  /// No description provided for @backupColMixedInfo.
  ///
  /// In en, this message translates to:
  /// **'A mixed episode counts in both.'**
  String get backupColMixedInfo;

  /// No description provided for @backupColSheet.
  ///
  /// In en, this message translates to:
  /// **'Sheet'**
  String get backupColSheet;

  /// No description provided for @backupColColumn.
  ///
  /// In en, this message translates to:
  /// **'Column'**
  String get backupColColumn;

  /// No description provided for @backupColMeaning.
  ///
  /// In en, this message translates to:
  /// **'What it means'**
  String get backupColMeaning;

  /// No description provided for @backupChildVariant.
  ///
  /// In en, this message translates to:
  /// **'Genetic variant'**
  String get backupChildVariant;

  /// No description provided for @backupChildEpilepsy.
  ///
  /// In en, this message translates to:
  /// **'Epilepsy'**
  String get backupChildEpilepsy;

  /// No description provided for @backupChildQtc.
  ///
  /// In en, this message translates to:
  /// **'QTc, milliseconds'**
  String get backupChildQtc;

  /// No description provided for @backupChildQtcDate.
  ///
  /// In en, this message translates to:
  /// **'QTc date'**
  String get backupChildQtcDate;

  /// No description provided for @backupChildApnea.
  ///
  /// In en, this message translates to:
  /// **'Breathing pauses'**
  String get backupChildApnea;

  /// No description provided for @backupChildAnaesthesia.
  ///
  /// In en, this message translates to:
  /// **'Anaesthesia'**
  String get backupChildAnaesthesia;

  /// No description provided for @backupChildAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get backupChildAllergies;

  /// No description provided for @backupChildPlanChanged.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s plan, last change'**
  String get backupChildPlanChanged;

  /// No description provided for @backupColNoStopInfo.
  ///
  /// In en, this message translates to:
  /// **'“Yes” if the doctor said so. Empty means not marked, not that it is safe.'**
  String get backupColNoStopInfo;

  /// No description provided for @backupChildPlan.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s plan'**
  String get backupChildPlan;

  /// No description provided for @backupChildFactors.
  ///
  /// In en, this message translates to:
  /// **'Chosen factors'**
  String get backupChildFactors;

  /// No description provided for @backupErasedHere.
  ///
  /// In en, this message translates to:
  /// **'This profile was deleted from this phone. Bring it back?'**
  String get backupErasedHere;

  /// No description provided for @backupErasedReturn.
  ///
  /// In en, this message translates to:
  /// **'Yes, bring it back from the file'**
  String get backupErasedReturn;

  /// No description provided for @backupErasedKeep.
  ///
  /// In en, this message translates to:
  /// **'No, keep it deleted'**
  String get backupErasedKeep;

  /// No description provided for @backupErasedThere.
  ///
  /// In en, this message translates to:
  /// **'This profile was deleted from the other phone. Delete it here too?'**
  String get backupErasedThere;

  /// No description provided for @backupErasedDelete.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete for good'**
  String get backupErasedDelete;

  /// No description provided for @backupErasedStay.
  ///
  /// In en, this message translates to:
  /// **'No, keep it here'**
  String get backupErasedStay;

  /// No description provided for @backupErasedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete for good?'**
  String get backupErasedQuestion;

  /// No description provided for @backupErasedBody.
  ///
  /// In en, this message translates to:
  /// **'All of this profile\'s records on this phone will disappear. This and the whole import cannot be undone.'**
  String get backupErasedBody;

  /// No description provided for @backupSheetObservations.
  ///
  /// In en, this message translates to:
  /// **'Observations'**
  String get backupSheetObservations;

  /// No description provided for @backupColEndPrecision.
  ///
  /// In en, this message translates to:
  /// **'End accuracy'**
  String get backupColEndPrecision;

  /// No description provided for @backupColEndPrecisionInfo.
  ///
  /// In en, this message translates to:
  /// **'Exact, approximate or unknown end. Empty if not marked.'**
  String get backupColEndPrecisionInfo;

  /// No description provided for @backupColSeries.
  ///
  /// In en, this message translates to:
  /// **'Approximate count'**
  String get backupColSeries;

  /// No description provided for @backupColSeriesInfo.
  ///
  /// In en, this message translates to:
  /// **'When one record stands for several episodes in a row.'**
  String get backupColSeriesInfo;

  /// No description provided for @backupColSwallowing.
  ///
  /// In en, this message translates to:
  /// **'Trouble swallowing'**
  String get backupColSwallowing;

  /// No description provided for @backupColResponds.
  ///
  /// In en, this message translates to:
  /// **'Responds'**
  String get backupColResponds;

  /// No description provided for @backupColColour.
  ///
  /// In en, this message translates to:
  /// **'Change of colour'**
  String get backupColColour;

  /// No description provided for @backupColPause.
  ///
  /// In en, this message translates to:
  /// **'Breathing pause'**
  String get backupColPause;

  /// No description provided for @backupColStridor.
  ///
  /// In en, this message translates to:
  /// **'Noisy breathing in'**
  String get backupColStridor;

  /// No description provided for @backupColDoctorInfo.
  ///
  /// In en, this message translates to:
  /// **'Whether it was a seizure according to a doctor or EEG, as entered in the diary.'**
  String get backupColDoctorInfo;

  /// No description provided for @backupColBeforeIt.
  ///
  /// In en, this message translates to:
  /// **'Before the episode'**
  String get backupColBeforeIt;

  /// No description provided for @backupColBeforeItInfo.
  ///
  /// In en, this message translates to:
  /// **'“Nothing special” or “not sure”. The factors marked are in the “Days” sheet.'**
  String get backupColBeforeItInfo;

  /// No description provided for @backupColPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get backupColPlace;

  /// No description provided for @backupColPlaceInfo.
  ///
  /// In en, this message translates to:
  /// **'At home or away.'**
  String get backupColPlaceInfo;

  /// No description provided for @backupColUsual.
  ///
  /// In en, this message translates to:
  /// **'Back to usual'**
  String get backupColUsual;

  /// No description provided for @backupColContinues.
  ///
  /// In en, this message translates to:
  /// **'Continues'**
  String get backupColContinues;

  /// No description provided for @backupColContinuesInfo.
  ///
  /// In en, this message translates to:
  /// **'The start of the episode that this record continues.'**
  String get backupColContinuesInfo;

  /// No description provided for @backupColFatigue.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get backupColFatigue;

  /// No description provided for @backupColDayPain.
  ///
  /// In en, this message translates to:
  /// **'Pain during the day'**
  String get backupColDayPain;

  /// No description provided for @backupColGradeInfo.
  ///
  /// In en, this message translates to:
  /// **'Graded when recording. “None” is an answer, empty means no answer.'**
  String get backupColGradeInfo;

  /// No description provided for @backupColFalls.
  ///
  /// In en, this message translates to:
  /// **'Falls'**
  String get backupColFalls;

  /// No description provided for @backupColChoking.
  ///
  /// In en, this message translates to:
  /// **'Choking'**
  String get backupColChoking;

  /// No description provided for @backupColNumberInfo.
  ///
  /// In en, this message translates to:
  /// **'Number that day. Zero is an answer, empty means no answer.'**
  String get backupColNumberInfo;

  /// No description provided for @backupColBowel.
  ///
  /// In en, this message translates to:
  /// **'Bowel movement'**
  String get backupColBowel;

  /// No description provided for @backupColVomiting.
  ///
  /// In en, this message translates to:
  /// **'Vomiting'**
  String get backupColVomiting;

  /// No description provided for @backupColWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Days of the week'**
  String get backupColWeekdays;

  /// No description provided for @backupColWeekdaysInfo.
  ///
  /// In en, this message translates to:
  /// **'Empty if it is for every day.'**
  String get backupColWeekdaysInfo;

  /// No description provided for @backupColAhead.
  ///
  /// In en, this message translates to:
  /// **'Coming change'**
  String get backupColAhead;

  /// No description provided for @backupColAheadInfo.
  ///
  /// In en, this message translates to:
  /// **'From which date and what the schedule will be. The dose, times and days on the left are before it.'**
  String get backupColAheadInfo;

  /// No description provided for @backupColForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get backupColForm;

  /// No description provided for @backupColFormInfo.
  ///
  /// In en, this message translates to:
  /// **'Tablet, syrup or other, as entered.'**
  String get backupColFormInfo;

  /// No description provided for @backupColDrops.
  ///
  /// In en, this message translates to:
  /// **'Drops in 1 ml'**
  String get backupColDrops;

  /// No description provided for @backupColDropsInfo.
  ///
  /// In en, this message translates to:
  /// **'As entered from the package.'**
  String get backupColDropsInfo;

  /// No description provided for @backupColExpires.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get backupColExpires;

  /// No description provided for @backupColExpiresInfo.
  ///
  /// In en, this message translates to:
  /// **'As entered from the package.'**
  String get backupColExpiresInfo;

  /// No description provided for @backupColPlannedAmount.
  ///
  /// In en, this message translates to:
  /// **'Planned amount'**
  String get backupColPlannedAmount;

  /// No description provided for @backupColPlannedAmountInfo.
  ///
  /// In en, this message translates to:
  /// **'For this time, by the plan in force that day.'**
  String get backupColPlannedAmountInfo;

  /// No description provided for @backupColMissed.
  ///
  /// In en, this message translates to:
  /// **'Why it was not given'**
  String get backupColMissed;

  /// No description provided for @backupColGivenBy.
  ///
  /// In en, this message translates to:
  /// **'Given by'**
  String get backupColGivenBy;

  /// No description provided for @backupColGivenByInfo.
  ///
  /// In en, this message translates to:
  /// **'Who gave it, as entered.'**
  String get backupColGivenByInfo;

  /// No description provided for @backupColByTwo.
  ///
  /// In en, this message translates to:
  /// **'Two authors'**
  String get backupColByTwo;

  /// No description provided for @backupColByTwoInfo.
  ///
  /// In en, this message translates to:
  /// **'Marked when two people recorded this dose. Whatever the other person recorded differently, or only they recorded, is here with their name.'**
  String get backupColByTwoInfo;

  /// No description provided for @backupColDayByTwoInfo.
  ///
  /// In en, this message translates to:
  /// **'The different answers for the day, with the name of who recorded each. The first one is counted. Empty when they are the same.'**
  String get backupColDayByTwoInfo;

  /// No description provided for @backupShownBy.
  ///
  /// In en, this message translates to:
  /// **'the record of {who} is shown'**
  String backupShownBy(String who);

  /// No description provided for @backupColStopReason.
  ///
  /// In en, this message translates to:
  /// **'Why it was stopped'**
  String get backupColStopReason;

  /// No description provided for @backupColAfterEffects.
  ///
  /// In en, this message translates to:
  /// **'Afterwards'**
  String get backupColAfterEffects;

  /// No description provided for @backupColObservedInfo.
  ///
  /// In en, this message translates to:
  /// **'Local time. Empty if not recorded.'**
  String get backupColObservedInfo;

  /// No description provided for @backupColKind.
  ///
  /// In en, this message translates to:
  /// **'What was observed'**
  String get backupColKind;

  /// No description provided for @backupColKindInfo.
  ///
  /// In en, this message translates to:
  /// **'A measurement, symptom, skill, test or visit.'**
  String get backupColKindInfo;

  /// No description provided for @backupColValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get backupColValue;

  /// No description provided for @backupColValueInfo.
  ///
  /// In en, this message translates to:
  /// **'The number measured. The app does not judge it.'**
  String get backupColValueInfo;

  /// No description provided for @backupColUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get backupColUnit;

  /// No description provided for @backupColUnitInfo.
  ///
  /// In en, this message translates to:
  /// **'The unit of the value.'**
  String get backupColUnitInfo;

  /// No description provided for @backupColGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get backupColGrade;

  /// No description provided for @backupColLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get backupColLastDay;

  /// No description provided for @backupColLastDayInfo.
  ///
  /// In en, this message translates to:
  /// **'If it lasted several days.'**
  String get backupColLastDayInfo;

  /// No description provided for @backupColAnaesthesia.
  ///
  /// In en, this message translates to:
  /// **'Anaesthesia or sedation'**
  String get backupColAnaesthesia;

  /// No description provided for @backupColHadComplications.
  ///
  /// In en, this message translates to:
  /// **'Were there complications'**
  String get backupColHadComplications;

  /// No description provided for @backupColComplications.
  ///
  /// In en, this message translates to:
  /// **'Complications'**
  String get backupColComplications;

  /// No description provided for @backupColText.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get backupColText;

  /// No description provided for @backupUnitPerMinute.
  ///
  /// In en, this message translates to:
  /// **'beats per minute'**
  String get backupUnitPerMinute;

  /// No description provided for @backupUnitKilogram.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get backupUnitKilogram;

  /// No description provided for @backupChildUsual.
  ///
  /// In en, this message translates to:
  /// **'Usual episode'**
  String get backupChildUsual;

  /// No description provided for @backupChildCalming.
  ///
  /// In en, this message translates to:
  /// **'What calms'**
  String get backupChildCalming;

  /// No description provided for @backupChildFeeding.
  ///
  /// In en, this message translates to:
  /// **'Feeding'**
  String get backupChildFeeding;

  /// No description provided for @backupChildNoStop.
  ///
  /// In en, this message translates to:
  /// **'Not to be stopped suddenly'**
  String get backupChildNoStop;

  /// No description provided for @quickRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get quickRecordTitle;

  /// No description provided for @quickRecordMoreHint.
  ///
  /// In en, this message translates to:
  /// **'quick entry without opening the app'**
  String get quickRecordMoreHint;

  /// No description provided for @quickRecordUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Quick entry is not available in this version of the app.'**
  String get quickRecordUnavailable;

  /// No description provided for @quickRecordIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'One tap when an episode starts'**
  String get quickRecordIntroTitle;

  /// No description provided for @quickRecordIntro.
  ///
  /// In en, this message translates to:
  /// **'The start time is saved at once. You add the details later in the app. “Daily entry” is only in the large widget and opens the app.'**
  String get quickRecordIntro;

  /// No description provided for @quickRecordPreviewLabel.
  ///
  /// In en, this message translates to:
  /// **'How it looks: a button for an episode and a button for the daily entry'**
  String get quickRecordPreviewLabel;

  /// No description provided for @quickRecordChildNumber.
  ///
  /// In en, this message translates to:
  /// **'{number}'**
  String quickRecordChildNumber(int number);

  /// No description provided for @quickRecordCheckHint.
  ///
  /// In en, this message translates to:
  /// **'After a tap, look: the button lights up and says “Saved” with the start time of this episode, and the widget starts counting. If not, tap again. A locked phone sometimes ignores a tap, and a second tap does not make a second entry.'**
  String get quickRecordCheckHint;

  /// No description provided for @quickRecordUndoHint.
  ///
  /// In en, this message translates to:
  /// **'Tapped by mistake? The widget has “Undo” for 5 minutes, and in the app you can delete the episode at any time. A second tap never undoes: it only shows that the entry is saved.'**
  String get quickRecordUndoHint;

  /// No description provided for @quickRecordPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Apart from the name of the app, no diagnosis, type of episode or number of records is shown there. While an episode is running, its start time is visible.'**
  String get quickRecordPrivacy;

  /// No description provided for @quickRecordShowNames.
  ///
  /// In en, this message translates to:
  /// **'Show names'**
  String get quickRecordShowNames;

  /// No description provided for @quickRecordShowNamesHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone holding the phone will see them, also when the diary is locked. When off, it shows only “1” and “2”.'**
  String get quickRecordShowNamesHint;

  /// No description provided for @quickRecordTileTitle.
  ///
  /// In en, this message translates to:
  /// **'Button on the lock screen'**
  String get quickRecordTileTitle;

  /// No description provided for @quickRecordTileSteps.
  ///
  /// In en, this message translates to:
  /// **'Swipe down from the top of the screen twice.\nTap the pencil or “Edit”.\nDrag “Episode now” up to the other buttons.'**
  String get quickRecordTileSteps;

  /// No description provided for @quickRecordTileHint.
  ///
  /// In en, this message translates to:
  /// **'Also records while the phone is locked, if the phone allows these buttons then: swipe down and tap. “Saved” is lit for a few seconds, then the button is ready again.'**
  String get quickRecordTileHint;

  /// No description provided for @quickRecordTileLate.
  ///
  /// In en, this message translates to:
  /// **'If the app was force-stopped, the time may be up to half a minute late. You can correct it in the episode.'**
  String get quickRecordTileLate;

  /// No description provided for @quickRecordTileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the button'**
  String get quickRecordTileAdd;

  /// No description provided for @quickRecordWidgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Widget on the home screen'**
  String get quickRecordWidgetTitle;

  /// No description provided for @quickRecordWidgetSteps.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold an empty place on the home screen.\nTap “Widgets” and find “AHC Diary”.\nDrag the widget where you want it.'**
  String get quickRecordWidgetSteps;

  /// No description provided for @quickRecordWidgetHint.
  ///
  /// In en, this message translates to:
  /// **'A wide widget has a button for each profile. On some tablets and phones with a newer Android it can also be added to the lock screen, from the phone settings.'**
  String get quickRecordWidgetHint;

  /// No description provided for @quickRecordWidgetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the widget'**
  String get quickRecordWidgetAdd;

  /// No description provided for @quickRecordAppleControlTitle.
  ///
  /// In en, this message translates to:
  /// **'Button on the lock screen'**
  String get quickRecordAppleControlTitle;

  /// No description provided for @quickRecordAppleControlSteps.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold the lock screen, then tap “Customise” and “Lock Screen”.\nRemove one of the two buttons at the bottom.\nTap the plus and choose “Episode now” from “AHC Diary”.'**
  String get quickRecordAppleControlSteps;

  /// No description provided for @quickRecordAppleControlHint.
  ///
  /// In en, this message translates to:
  /// **'Needs iOS 18 or later. It can also be added to Control Centre. The iPhone may ask to be unlocked first.'**
  String get quickRecordAppleControlHint;

  /// No description provided for @quickRecordAppleWidgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Widget'**
  String get quickRecordAppleWidgetTitle;

  /// No description provided for @quickRecordAppleWidgetSteps.
  ///
  /// In en, this message translates to:
  /// **'Lock screen: touch and hold it, tap “Customise” and then the place under the clock.\nHome screen: touch and hold an empty place, tap “Edit” and “Add Widget”.\nChoose “AHC Diary”.'**
  String get quickRecordAppleWidgetSteps;

  /// No description provided for @quickRecordAppleWidgetHint.
  ///
  /// In en, this message translates to:
  /// **'From iOS 17 it records once the iPhone is unlocked. On iOS 16 it opens the app and starts the entry. On iOS 15 there is no quick entry.'**
  String get quickRecordAppleWidgetHint;

  /// No description provided for @quickRecordAgainHint.
  ///
  /// In en, this message translates to:
  /// **'If an episode has been running for more than an hour, a new tap is kept separately and the app asks whether it is a new one.'**
  String get quickRecordAgainHint;

  /// No description provided for @quickRecordRestartHint.
  ///
  /// In en, this message translates to:
  /// **'After the phone restarts, unlock it once: until then the buttons do not record.'**
  String get quickRecordRestartHint;

  /// No description provided for @quickRecordButtonChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is the button for?'**
  String get quickRecordButtonChildTitle;

  /// No description provided for @quickRecordButtonChildHint.
  ///
  /// In en, this message translates to:
  /// **'The lock screen button and the small widget record for the one chosen here. Reminders and the choice on other screens do not change it.'**
  String get quickRecordButtonChildHint;

  /// No description provided for @quickRecordButtonChildMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose who the button is for. Until then a tap is saved and the app asks whose it is.'**
  String get quickRecordButtonChildMissing;

  /// No description provided for @quickRecordButtonChildItem.
  ///
  /// In en, this message translates to:
  /// **'{label}: {name}'**
  String quickRecordButtonChildItem(String label, String name);

  /// No description provided for @quickRecordWhen.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String quickRecordWhen(String day, String time);

  /// No description provided for @quickRecordDamagedTitle.
  ///
  /// In en, this message translates to:
  /// **'Damaged quick entry'**
  String get quickRecordDamagedTitle;

  /// No description provided for @quickRecordDamagedBody.
  ///
  /// In en, this message translates to:
  /// **'The entry from {when} is damaged. The time is kept, but not whose it is.'**
  String quickRecordDamagedBody(String when);

  /// No description provided for @quickRecordFutureTitle.
  ///
  /// In en, this message translates to:
  /// **'Is the time right?'**
  String get quickRecordFutureTitle;

  /// No description provided for @quickRecordFutureBody.
  ///
  /// In en, this message translates to:
  /// **'A quick entry has the time {when}, but it may be wrong: the phone clock seems to have been changed.'**
  String quickRecordFutureBody(String when);

  /// No description provided for @quickRecordFutureKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this time'**
  String get quickRecordFutureKeep;

  /// No description provided for @quickRecordCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Undone quick entry from {when}. Bring it back?'**
  String quickRecordCancelledTitle(String when);

  /// No description provided for @quickRecordCancelledRestore.
  ///
  /// In en, this message translates to:
  /// **'Bring it back'**
  String get quickRecordCancelledRestore;

  /// No description provided for @quickRecordCancelledDelete.
  ///
  /// In en, this message translates to:
  /// **'No, delete it'**
  String get quickRecordCancelledDelete;

  /// No description provided for @quickRecordRunningTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this a new episode?'**
  String get quickRecordRunningTitle;

  /// No description provided for @quickRecordRunningBody.
  ///
  /// In en, this message translates to:
  /// **'The episode from {since} is still open, and at {when} you tapped “Episode now”.'**
  String quickRecordRunningBody(String since, String when);

  /// No description provided for @quickRecordRunningNew.
  ///
  /// In en, this message translates to:
  /// **'New, the old one has ended'**
  String get quickRecordRunningNew;

  /// No description provided for @quickRecordRunningSame.
  ///
  /// In en, this message translates to:
  /// **'Still the same one'**
  String get quickRecordRunningSame;

  /// No description provided for @quickRecordRunningHint.
  ///
  /// In en, this message translates to:
  /// **'If it is new, the end of the old one stays unknown. You can correct it in its details.'**
  String get quickRecordRunningHint;

  /// No description provided for @quickRecordSameTitle.
  ///
  /// In en, this message translates to:
  /// **'Is it the same episode?'**
  String get quickRecordSameTitle;

  /// No description provided for @quickRecordSameBody.
  ///
  /// In en, this message translates to:
  /// **'You tapped “Episode now” at {when}, and there is an episode recorded from {since}.'**
  String quickRecordSameBody(String since, String when);

  /// No description provided for @quickRecordSameHint.
  ///
  /// In en, this message translates to:
  /// **'If it is the same one, its start becomes {when}.'**
  String quickRecordSameHint(String when);

  /// No description provided for @quickRecordSameYes.
  ///
  /// In en, this message translates to:
  /// **'The same one'**
  String get quickRecordSameYes;

  /// No description provided for @quickRecordSameNo.
  ///
  /// In en, this message translates to:
  /// **'Different episodes'**
  String get quickRecordSameNo;

  /// No description provided for @quickRecordPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quick entry from {when} is waiting} other{{count} quick entries are waiting, the first from {when}}}'**
  String quickRecordPendingTitle(int count, String when);

  /// No description provided for @quickRecordPendingBody.
  ///
  /// In en, this message translates to:
  /// **'It is saved on the phone, but not in the diary yet.'**
  String get quickRecordPendingBody;

  /// No description provided for @quickRecordPendingUnknown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quick entry is waiting} other{{count} quick entries are waiting}}'**
  String quickRecordPendingUnknown(int count);

  /// No description provided for @quickRecordQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 quick entry is waiting for an answer} other{{count} quick entries are waiting for an answer}}'**
  String quickRecordQuestionsTitle(int count);

  /// No description provided for @quickRecordQuestionsBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You tapped at {when}.} other{The first tap was at {when}.}}'**
  String quickRecordQuestionsBody(int count, String when);

  /// No description provided for @quickRecordQuestionsOpen.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get quickRecordQuestionsOpen;

  /// No description provided for @quickRecordUnassignedBody.
  ///
  /// In en, this message translates to:
  /// **'You tapped at {when}, before it was chosen who the button is for.'**
  String quickRecordUnassignedBody(String when);

  /// No description provided for @quickRecordFutureCorrected.
  ///
  /// In en, this message translates to:
  /// **'It started at {when}'**
  String quickRecordFutureCorrected(String when);

  /// No description provided for @quickRecordFutureChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose the time'**
  String get quickRecordFutureChoose;

  /// No description provided for @quickRecordFutureChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'When did it start?'**
  String get quickRecordFutureChooseTitle;

  /// No description provided for @quickRecordFutureDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get quickRecordFutureDay;

  /// No description provided for @quickRecordFutureHour.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get quickRecordFutureHour;

  /// No description provided for @quickRecordWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Whose episode is this?'**
  String get quickRecordWaitingTitle;

  /// No description provided for @quickRecordWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'There is a quick entry from {when} whose profile is not in the diary.'**
  String quickRecordWaitingBody(String when);

  /// No description provided for @quickRecordWaitingUnreadable.
  ///
  /// In en, this message translates to:
  /// **'One quick entry is damaged and its time cannot be read.'**
  String get quickRecordWaitingUnreadable;

  /// No description provided for @quickRecordWaitingAssign.
  ///
  /// In en, this message translates to:
  /// **'Add to {name}'**
  String quickRecordWaitingAssign(String name);

  /// No description provided for @quickRecordDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this quick entry?'**
  String get quickRecordDeleteTitle;

  /// No description provided for @quickRecordDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It cannot be brought back.'**
  String get quickRecordDeleteBody;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @moreEmergencyHint.
  ///
  /// In en, this message translates to:
  /// **'for the 112 crew and the anaesthetist'**
  String get moreEmergencyHint;

  /// No description provided for @moreReportHint.
  ///
  /// In en, this message translates to:
  /// **'one page, to print or save as PDF'**
  String get moreReportHint;

  /// No description provided for @moreBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup, Excel and CSV'**
  String get moreBackup;

  /// No description provided for @moreBackupHint.
  ///
  /// In en, this message translates to:
  /// **'save and share'**
  String get moreBackupHint;

  /// No description provided for @moreImportHint.
  ///
  /// In en, this message translates to:
  /// **'from another phone or an old one'**
  String get moreImportHint;

  /// No description provided for @moreChildren.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get moreChildren;

  /// No description provided for @moreChildrenHint.
  ///
  /// In en, this message translates to:
  /// **'name and date of birth'**
  String get moreChildrenHint;

  /// No description provided for @moreSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'reminder, lock, language'**
  String get moreSettingsHint;

  /// No description provided for @moreLicenses.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get moreLicenses;

  /// No description provided for @moreLicensesHint.
  ///
  /// In en, this message translates to:
  /// **'fonts and open-source software'**
  String get moreLicensesHint;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackMoreHint.
  ///
  /// In en, this message translates to:
  /// **'a problem, an idea or a question'**
  String get feedbackMoreHint;

  /// No description provided for @feedbackStopped.
  ///
  /// In en, this message translates to:
  /// **'The app stopped unexpectedly on {date}.'**
  String feedbackStopped(String date);

  /// No description provided for @feedbackScreenFailed.
  ///
  /// In en, this message translates to:
  /// **'A screen was not shown properly on {date}.'**
  String feedbackScreenFailed(String date);

  /// No description provided for @feedbackReviewQuestion.
  ///
  /// In en, this message translates to:
  /// **'Shall we look at the details?'**
  String get feedbackReviewQuestion;

  /// No description provided for @feedbackDecline.
  ///
  /// In en, this message translates to:
  /// **'No, delete them'**
  String get feedbackDecline;

  /// No description provided for @feedbackClearMessage.
  ///
  /// In en, this message translates to:
  /// **'Clear the message'**
  String get feedbackClearMessage;

  /// No description provided for @feedbackMessageCleared.
  ///
  /// In en, this message translates to:
  /// **'The message has been cleared.'**
  String get feedbackMessageCleared;

  /// No description provided for @feedbackLongConfirm.
  ///
  /// In en, this message translates to:
  /// **'Copy and open email'**
  String get feedbackLongConfirm;

  /// No description provided for @feedbackCopyDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy the details'**
  String get feedbackCopyDetails;

  /// No description provided for @feedbackStartupTitle.
  ///
  /// In en, this message translates to:
  /// **'The app could not open'**
  String get feedbackStartupTitle;

  /// No description provided for @feedbackStartupKept.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been deleted.'**
  String get feedbackStartupKept;

  /// No description provided for @feedbackStartupAdvice.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it does not help, do not uninstall the app: that would delete the diary. Copy the details and send them to us.'**
  String get feedbackStartupAdvice;

  /// No description provided for @feedbackStartupAdviceAddress.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it does not help, do not uninstall the app: that would delete the diary. Copy the details and send them to {address}.'**
  String feedbackStartupAdviceAddress(String address);

  /// No description provided for @feedbackBrokenPart.
  ///
  /// In en, this message translates to:
  /// **'This part was not shown. Open another screen or restart the app.'**
  String get feedbackBrokenPart;

  /// No description provided for @feedbackDatabase.
  ///
  /// In en, this message translates to:
  /// **'The diary could not be opened on {date}.'**
  String feedbackDatabase(String date);

  /// No description provided for @feedbackErrorContinued.
  ///
  /// In en, this message translates to:
  /// **'There was an error in the app, but it kept working.'**
  String get feedbackErrorContinued;

  /// No description provided for @feedbackRecordsSafe.
  ///
  /// In en, this message translates to:
  /// **'What was already saved has not been deleted. Check your last entry.'**
  String get feedbackRecordsSafe;

  /// No description provided for @feedbackDetailsLocal.
  ///
  /// In en, this message translates to:
  /// **'The error details stay on this phone unless you choose to send them.'**
  String get feedbackDetailsLocal;

  /// No description provided for @feedbackReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get feedbackReview;

  /// No description provided for @feedbackAbout.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get feedbackAbout;

  /// No description provided for @feedbackKindBug.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get feedbackKindBug;

  /// No description provided for @feedbackKindIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackKindIdea;

  /// No description provided for @feedbackKindQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get feedbackKindQuestion;

  /// No description provided for @feedbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get feedbackMessage;

  /// No description provided for @feedbackHintBug.
  ///
  /// In en, this message translates to:
  /// **'What did you do, and what happened?'**
  String get feedbackHintBug;

  /// No description provided for @feedbackHintIdea.
  ///
  /// In en, this message translates to:
  /// **'What is missing or in your way?'**
  String get feedbackHintIdea;

  /// No description provided for @feedbackHintQuestion.
  ///
  /// In en, this message translates to:
  /// **'What would you like to ask?'**
  String get feedbackHintQuestion;

  /// No description provided for @feedbackNoHealthData.
  ///
  /// In en, this message translates to:
  /// **'Do not include names or health details, or attach a backup or screenshots of the diary.'**
  String get feedbackNoHealthData;

  /// No description provided for @feedbackNoHealthDataWhy.
  ///
  /// In en, this message translates to:
  /// **'We do not need them to help you.'**
  String get feedbackNoHealthDataWhy;

  /// No description provided for @feedbackTechnical.
  ///
  /// In en, this message translates to:
  /// **'Technical details'**
  String get feedbackTechnical;

  /// No description provided for @feedbackTechnicalHint.
  ///
  /// In en, this message translates to:
  /// **'They help us find the problem. They contain nothing from the diary.'**
  String get feedbackTechnicalHint;

  /// No description provided for @feedbackTechnicalAdd.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get feedbackTechnicalAdd;

  /// No description provided for @feedbackTechnicalSkip.
  ///
  /// In en, this message translates to:
  /// **'Leave out'**
  String get feedbackTechnicalSkip;

  /// No description provided for @feedbackHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get feedbackHide;

  /// No description provided for @feedbackPreview.
  ///
  /// In en, this message translates to:
  /// **'See exactly what is sent'**
  String get feedbackPreview;

  /// Technical details in the letter
  ///
  /// In en, this message translates to:
  /// **'{language}, text size {percent} %'**
  String feedbackLanguageAndText(String language, int percent);

  /// Subject of the letter; no health details here
  ///
  /// In en, this message translates to:
  /// **'AHC Diary: {kind}'**
  String feedbackSubject(String kind);

  /// No description provided for @feedbackOpenMail.
  ///
  /// In en, this message translates to:
  /// **'Open in email'**
  String get feedbackOpenMail;

  /// No description provided for @feedbackCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy the text'**
  String get feedbackCopy;

  /// No description provided for @feedbackCopied.
  ///
  /// In en, this message translates to:
  /// **'The text has been copied.'**
  String get feedbackCopied;

  /// No description provided for @feedbackNothingSent.
  ///
  /// In en, this message translates to:
  /// **'The app does not connect to the internet and never sends anything by itself. Your email app opens and you decide whether to send.'**
  String get feedbackNothingSent;

  /// No description provided for @feedbackAddressHint.
  ///
  /// In en, this message translates to:
  /// **'our address, tap to copy'**
  String get feedbackAddressHint;

  /// No description provided for @feedbackAddressCopied.
  ///
  /// In en, this message translates to:
  /// **'The address has been copied.'**
  String get feedbackAddressCopied;

  /// No description provided for @feedbackNoAddress.
  ///
  /// In en, this message translates to:
  /// **'There is no feedback address yet. Choose the recipient yourself in your email app.'**
  String get feedbackNoAddress;

  /// No description provided for @feedbackDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the error details'**
  String get feedbackDelete;

  /// No description provided for @feedbackDeleted.
  ///
  /// In en, this message translates to:
  /// **'The error details have been deleted.'**
  String get feedbackDeleted;

  /// No description provided for @feedbackWriteMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message.'**
  String get feedbackWriteMessage;

  /// No description provided for @feedbackLongTitle.
  ///
  /// In en, this message translates to:
  /// **'The text is long'**
  String get feedbackLongTitle;

  /// No description provided for @feedbackLongBody.
  ///
  /// In en, this message translates to:
  /// **'It may not fit in the email. The whole text will be copied: paste it into the empty email that opens.'**
  String get feedbackLongBody;

  /// No description provided for @feedbackNoMailTitle.
  ///
  /// In en, this message translates to:
  /// **'No email app was found'**
  String get feedbackNoMailTitle;

  /// No description provided for @feedbackNoMailBody.
  ///
  /// In en, this message translates to:
  /// **'You can copy the text and send it another way.'**
  String get feedbackNoMailBody;

  /// No description provided for @feedbackNoMailBodyAddress.
  ///
  /// In en, this message translates to:
  /// **'You can copy the text and send it to {address} another way, for example from a web page or a computer.'**
  String feedbackNoMailBodyAddress(String address);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Always in its own language
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// Always in its own language
  ///
  /// In en, this message translates to:
  /// **'Български'**
  String get settingsLanguageBulgarian;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'As the phone'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily entry reminder'**
  String get settingsDaily;

  /// No description provided for @settingsDailyTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get settingsDailyTime;

  /// No description provided for @settingsDailyRepeat.
  ///
  /// In en, this message translates to:
  /// **'If the entry is still empty, remind once more after an hour?'**
  String get settingsDailyRepeat;

  /// No description provided for @settingsDailyHint.
  ///
  /// In en, this message translates to:
  /// **'Skipped if the day is already complete for all profiles. The lock screen shows the name of the app, but not who the diary is for.'**
  String get settingsDailyHint;

  /// No description provided for @settingsPreview.
  ///
  /// In en, this message translates to:
  /// **'It will look like this:'**
  String get settingsPreview;

  /// No description provided for @settingsDoses.
  ///
  /// In en, this message translates to:
  /// **'Medicine reminders'**
  String get settingsDoses;

  /// No description provided for @settingsDosesFrom.
  ///
  /// In en, this message translates to:
  /// **'Times come from Treatment, where each one can be turned on or off.'**
  String get settingsDosesFrom;

  /// No description provided for @settingsDosesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No medicines with a dose time.'**
  String get settingsDosesEmpty;

  /// No description provided for @settingsDosesChange.
  ///
  /// In en, this message translates to:
  /// **'Change times'**
  String get settingsDosesChange;

  /// No description provided for @settingsDosesRepeat.
  ///
  /// In en, this message translates to:
  /// **'If not ticked, remind once more after 30 minutes?'**
  String get settingsDosesRepeat;

  /// No description provided for @settingsDoseNames.
  ///
  /// In en, this message translates to:
  /// **'Medicine name in the notification'**
  String get settingsDoseNames;

  /// No description provided for @settingsDoseNamesHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get settingsDoseNamesHidden;

  /// No description provided for @settingsDoseNamesShown.
  ///
  /// In en, this message translates to:
  /// **'Shown'**
  String get settingsDoseNamesShown;

  /// No description provided for @settingsDoseNamesHint.
  ///
  /// In en, this message translates to:
  /// **'Anyone who sees the phone can read the medicine name. The name in the profile is never shown.'**
  String get settingsDoseNamesHint;

  /// No description provided for @settingsDosesHint.
  ///
  /// In en, this message translates to:
  /// **'Medicines due at the same time share one notification. It goes away when the next dose of the same medicine comes. None is sent for doses already ticked. An unticked dose stays “no record”, not “missed”.'**
  String get settingsDosesHint;

  /// No description provided for @settingsNoticeDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'How was the day?'**
  String get settingsNoticeDailyTitle;

  /// No description provided for @settingsNoticeDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Takes under a minute.'**
  String get settingsNoticeDailyBody;

  /// No description provided for @settingsNoticeFill.
  ///
  /// In en, this message translates to:
  /// **'Fill in'**
  String get settingsNoticeFill;

  /// No description provided for @settingsNoticeInHour.
  ///
  /// In en, this message translates to:
  /// **'In 1 hour'**
  String get settingsNoticeInHour;

  /// No description provided for @settingsNoticeDosesTitle.
  ///
  /// In en, this message translates to:
  /// **'{time}: time for a dose'**
  String settingsNoticeDosesTitle(String time);

  /// No description provided for @settingsNoticeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {time}'**
  String settingsNoticeYesterday(String time);

  /// No description provided for @settingsNoticeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product.} other{{count} products.}}'**
  String settingsNoticeCount(int count);

  /// No description provided for @settingsNoticeFamily.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product} other{{count} products}} for {children, plural, =2{two} other{{children}}}.'**
  String settingsNoticeFamily(int count, int children);

  /// No description provided for @settingsNoticeAllGiven.
  ///
  /// In en, this message translates to:
  /// **'All given'**
  String get settingsNoticeAllGiven;

  /// No description provided for @settingsNoticeMissedTitle.
  ///
  /// In en, this message translates to:
  /// **'The {time} dose is not ticked'**
  String settingsNoticeMissedTitle(String time);

  /// No description provided for @settingsNoticeMissedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday\'s {time} dose is not ticked'**
  String settingsNoticeMissedYesterday(String time);

  /// No description provided for @settingsNoticeMissedBody.
  ///
  /// In en, this message translates to:
  /// **'Open to check.'**
  String get settingsNoticeMissedBody;

  /// No description provided for @settingsHourTitle.
  ///
  /// In en, this message translates to:
  /// **'Doses at {time}'**
  String settingsHourTitle(String time);

  /// No description provided for @settingsRemindersFailedToday.
  ///
  /// In en, this message translates to:
  /// **'Do not rely on them until this is fixed.'**
  String get settingsRemindersFailedToday;

  /// No description provided for @settingsAlarmsWarning.
  ///
  /// In en, this message translates to:
  /// **'A phone setting opens. If you turn it off later, the phone closes the app and removes the waiting reminders. Open the app again to set them.'**
  String get settingsAlarmsWarning;

  /// No description provided for @settingsZoneApple.
  ///
  /// In en, this message translates to:
  /// **'On iPhone, open the app after you change the time zone, so that the reminders move to the new local time.'**
  String get settingsZoneApple;

  /// No description provided for @settingsScreenshotsRefused.
  ///
  /// In en, this message translates to:
  /// **'The phone did not accept this choice. Screenshots may still be possible. Open the app again and check here.'**
  String get settingsScreenshotsRefused;

  /// No description provided for @settingsPinForgotten.
  ///
  /// In en, this message translates to:
  /// **'I forgot the PIN'**
  String get settingsPinForgotten;

  /// No description provided for @settingsPinForgottenTitle.
  ///
  /// In en, this message translates to:
  /// **'If you forgot the PIN'**
  String get settingsPinForgottenTitle;

  /// No description provided for @settingsPinForgottenIntact.
  ///
  /// In en, this message translates to:
  /// **'The records are intact and nothing is deleted, but without the PIN they cannot be opened, not even by us. Take your time and try again.'**
  String get settingsPinForgottenIntact;

  /// No description provided for @settingsPinForgottenBackup.
  ///
  /// In en, this message translates to:
  /// **'If you have a backup: first make sure that you have the file outside this phone and its password. Records added after the backup will be lost.'**
  String get settingsPinForgottenBackup;

  /// No description provided for @settingsPinForgottenReinstall.
  ///
  /// In en, this message translates to:
  /// **'Then uninstall the app, install it again and choose “I have a backup from another phone”.'**
  String get settingsPinForgottenReinstall;

  /// No description provided for @settingsPinForgottenNoBackup.
  ///
  /// In en, this message translates to:
  /// **'If you have no backup, do not uninstall the app: that would delete the records for good.'**
  String get settingsPinForgottenNoBackup;

  /// No description provided for @settingsNoticeWeekdays.
  ///
  /// In en, this message translates to:
  /// **'Monday Tuesday Wednesday Thursday Friday Saturday Sunday'**
  String get settingsNoticeWeekdays;

  /// No description provided for @settingsNoticeOnDay.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}'**
  String settingsNoticeOnDay(String day, String time);

  /// No description provided for @settingsNoticeMissedOn.
  ///
  /// In en, this message translates to:
  /// **'Not ticked: {when}'**
  String settingsNoticeMissedOn(String when);

  /// No description provided for @settingsNoticeUnclearTitle.
  ///
  /// In en, this message translates to:
  /// **'Not recorded: {when}'**
  String settingsNoticeUnclearTitle(String when);

  /// No description provided for @settingsNoticeUnclearBody.
  ///
  /// In en, this message translates to:
  /// **'You tapped “Given” after the next dose was due. Open and tick the right one.'**
  String get settingsNoticeUnclearBody;

  /// No description provided for @settingsNoticeDosesBody.
  ///
  /// In en, this message translates to:
  /// **'Open to see the details.'**
  String get settingsNoticeDosesBody;

  /// No description provided for @settingsNoticeGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get settingsNoticeGiven;

  /// No description provided for @settingsNoticeInMinutes.
  ///
  /// In en, this message translates to:
  /// **'In 15 min'**
  String get settingsNoticeInMinutes;

  /// No description provided for @settingsNoticeResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders are about to stop'**
  String get settingsNoticeResumeTitle;

  /// No description provided for @settingsNoticeResumeBody.
  ///
  /// In en, this message translates to:
  /// **'Open the app so that they continue.'**
  String get settingsNoticeResumeBody;

  /// No description provided for @settingsChannelDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily entry'**
  String get settingsChannelDaily;

  /// No description provided for @settingsChannelDoses.
  ///
  /// In en, this message translates to:
  /// **'Doses'**
  String get settingsChannelDoses;

  /// No description provided for @settingsAccessOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed.'**
  String get settingsAccessOff;

  /// No description provided for @settingsAccessOffBody.
  ///
  /// In en, this message translates to:
  /// **'No reminder will arrive until you allow them.'**
  String get settingsAccessOffBody;

  /// No description provided for @settingsAccessAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsAccessAllow;

  /// No description provided for @settingsAccessPartly.
  ///
  /// In en, this message translates to:
  /// **'Some notifications are turned off in the phone settings.'**
  String get settingsAccessPartly;

  /// No description provided for @settingsAccessPartlyBody.
  ///
  /// In en, this message translates to:
  /// **'Those reminders will not arrive.'**
  String get settingsAccessPartlyBody;

  /// No description provided for @settingsAccessOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get settingsAccessOpen;

  /// No description provided for @settingsAlarmsOff.
  ///
  /// In en, this message translates to:
  /// **'Medicine reminders may be late.'**
  String get settingsAlarmsOff;

  /// No description provided for @settingsAlarmsOffBody.
  ///
  /// In en, this message translates to:
  /// **'To save battery, the phone may delay them, sometimes by an hour or more. Allow exact alarms if the time matters.'**
  String get settingsAlarmsOffBody;

  /// No description provided for @settingsAlarmsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow exact alarms'**
  String get settingsAlarmsAllow;

  /// No description provided for @settingsRemindersFailed.
  ///
  /// In en, this message translates to:
  /// **'The reminders could not be set.'**
  String get settingsRemindersFailed;

  /// No description provided for @settingsRemindersFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Close the app, open it again and check here.'**
  String get settingsRemindersFailedBody;

  /// No description provided for @settingsDoseUnsaved.
  ///
  /// In en, this message translates to:
  /// **'A dose you marked from a notification is not saved yet. Check the doses for the day.'**
  String get settingsDoseUnsaved;

  /// No description provided for @settingsArchiveUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The other app did not hand over the file. Save it on the phone and pick it from “Import”.'**
  String get settingsArchiveUnreadable;

  /// No description provided for @settingsArchiveWhose.
  ///
  /// In en, this message translates to:
  /// **'Whose diary is in this backup?'**
  String get settingsArchiveWhose;

  /// No description provided for @settingsArchiveOwn.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get settingsArchiveOwn;

  /// No description provided for @settingsArchivePatient.
  ///
  /// In en, this message translates to:
  /// **'A patient\'s, I am a doctor'**
  String get settingsArchivePatient;

  /// No description provided for @settingsArchiveWaiting.
  ///
  /// In en, this message translates to:
  /// **'A backup is waiting'**
  String get settingsArchiveWaiting;

  /// No description provided for @settingsArchiveWaitingBody.
  ///
  /// In en, this message translates to:
  /// **'You opened it from another app. Nothing is imported until you review it.'**
  String get settingsArchiveWaitingBody;

  /// No description provided for @settingsArchiveReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get settingsArchiveReview;

  /// No description provided for @settingsArchiveDiscard.
  ///
  /// In en, this message translates to:
  /// **'Do not import'**
  String get settingsArchiveDiscard;

  /// No description provided for @settingsArchiveCopying.
  ///
  /// In en, this message translates to:
  /// **'Opening the file…'**
  String get settingsArchiveCopying;

  /// No description provided for @settingsArchiveLater.
  ///
  /// In en, this message translates to:
  /// **'The backup is waiting in Today.'**
  String get settingsArchiveLater;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup reminder'**
  String get settingsBackup;

  /// No description provided for @settingsBackupHint.
  ///
  /// In en, this message translates to:
  /// **'At most one notification per period, and none if every profile has a recent backup. Without a backup the records are only on this phone.'**
  String get settingsBackupHint;

  /// No description provided for @settingsBackupWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String settingsBackupWeeks(int count);

  /// No description provided for @settingsBackupEvery.
  ///
  /// In en, this message translates to:
  /// **'How many weeks after the last backup?'**
  String get settingsBackupEvery;

  /// No description provided for @settingsNoticeBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'A good time for a backup'**
  String get settingsNoticeBackupTitle;

  /// No description provided for @settingsNoticeBackupBody.
  ///
  /// In en, this message translates to:
  /// **'It keeps the diary if the phone is lost.'**
  String get settingsNoticeBackupBody;

  /// No description provided for @settingsChannelBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsChannelBackup;

  /// No description provided for @settingsLock.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face unlock'**
  String get settingsLock;

  /// No description provided for @settingsLockHint.
  ///
  /// In en, this message translates to:
  /// **'The diary asks for your fingerprint, face or phone code when you open it and when you come back to it.'**
  String get settingsLockHint;

  /// No description provided for @settingsLockPinHint.
  ///
  /// In en, this message translates to:
  /// **'The diary asks for your own PIN when you open it and when you come back to it.'**
  String get settingsLockPinHint;

  /// No description provided for @settingsLockNone.
  ///
  /// In en, this message translates to:
  /// **'This phone has no screen lock.'**
  String get settingsLockNone;

  /// No description provided for @settingsLockNoneBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone who picks it up can open the diary. The best protection is to set a lock in the phone settings. You can also choose a PIN just for the diary.'**
  String get settingsLockNoneBody;

  /// No description provided for @settingsLockEmergency.
  ///
  /// In en, this message translates to:
  /// **'Open the emergency card without unlocking?'**
  String get settingsLockEmergency;

  /// No description provided for @settingsLockEmergencyHint.
  ///
  /// In en, this message translates to:
  /// **'Without unlocking, anyone holding the phone will see the whole card of every profile: name, date of birth, weight, diagnosis and genetic variant, allergies, risks, contact phones, treatment, recently given medicines and whatever you wrote in it.'**
  String get settingsLockEmergencyHint;

  /// No description provided for @settingsLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'The diary is locked'**
  String get settingsLockedTitle;

  /// No description provided for @settingsLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Unlock it to continue.'**
  String get settingsLockedBody;

  /// No description provided for @settingsLockRefused.
  ///
  /// In en, this message translates to:
  /// **'The phone did not confirm that it is you. Try again, or lock and unlock the phone first.'**
  String get settingsLockRefused;

  /// No description provided for @settingsLockStorage.
  ///
  /// In en, this message translates to:
  /// **'The secure storage of this phone did not respond. Your records are not deleted.'**
  String get settingsLockStorage;

  /// No description provided for @settingsUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get settingsUnlock;

  /// No description provided for @settingsUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'AHC Diary'**
  String get settingsUnlockTitle;

  /// No description provided for @settingsUnlockReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm that it is you'**
  String get settingsUnlockReason;

  /// No description provided for @settingsPinTitle.
  ///
  /// In en, this message translates to:
  /// **'PIN for the diary'**
  String get settingsPinTitle;

  /// No description provided for @settingsPinChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN'**
  String get settingsPinChoose;

  /// No description provided for @settingsPinChange.
  ///
  /// In en, this message translates to:
  /// **'Change the PIN'**
  String get settingsPinChange;

  /// No description provided for @settingsPinRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the PIN'**
  String get settingsPinRemove;

  /// No description provided for @settingsPinToDevice.
  ///
  /// In en, this message translates to:
  /// **'Use the phone lock instead'**
  String get settingsPinToDevice;

  /// No description provided for @settingsPinEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN.'**
  String get settingsPinEnter;

  /// No description provided for @settingsPinCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get settingsPinCurrent;

  /// No description provided for @settingsPinNew.
  ///
  /// In en, this message translates to:
  /// **'Choose 6 digits'**
  String get settingsPinNew;

  /// No description provided for @settingsPinRepeat.
  ///
  /// In en, this message translates to:
  /// **'Enter them once more'**
  String get settingsPinRepeat;

  /// No description provided for @settingsPinDifferent.
  ///
  /// In en, this message translates to:
  /// **'The two PINs are different. Start again.'**
  String get settingsPinDifferent;

  /// No description provided for @settingsPinSaved.
  ///
  /// In en, this message translates to:
  /// **'The PIN is set.'**
  String get settingsPinSaved;

  /// No description provided for @settingsPinErase.
  ///
  /// In en, this message translates to:
  /// **'Delete the last digit'**
  String get settingsPinErase;

  /// No description provided for @settingsPinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get settingsPinWrong;

  /// No description provided for @settingsPinForgot.
  ///
  /// In en, this message translates to:
  /// **'A forgotten PIN cannot be recovered.'**
  String get settingsPinForgot;

  /// No description provided for @settingsPinForgotBody.
  ///
  /// In en, this message translates to:
  /// **'The records stay on the phone and nothing is deleted, but you will not be able to open the diary. You would have to start again from a backup, so make one now and write the PIN down somewhere safe.'**
  String get settingsPinForgotBody;

  /// No description provided for @settingsPinBetter.
  ///
  /// In en, this message translates to:
  /// **'A screen lock set in the phone settings protects everything on the phone and needs no separate PIN.'**
  String get settingsPinBetter;

  /// No description provided for @settingsPinBackup.
  ///
  /// In en, this message translates to:
  /// **'Make a backup'**
  String get settingsPinBackup;

  /// No description provided for @settingsPinContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get settingsPinContinue;

  /// No description provided for @settingsScreenshots.
  ///
  /// In en, this message translates to:
  /// **'Allow screenshots'**
  String get settingsScreenshots;

  /// No description provided for @settingsScreenshotsHint.
  ///
  /// In en, this message translates to:
  /// **'When they are off, the phone does not let the diary be photographed or recorded from the screen. In the list of open apps the content is always covered.'**
  String get settingsScreenshotsHint;

  /// No description provided for @settingsFactors.
  ///
  /// In en, this message translates to:
  /// **'Factors shown'**
  String get settingsFactors;

  /// No description provided for @settingsFactorsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick only the factors that matter and add your own. That keeps the daily entry short.'**
  String get settingsFactorsHint;

  /// No description provided for @settingsFactorsPageHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to show or hide a factor in the daily entry.'**
  String get settingsFactorsPageHint;

  /// No description provided for @settingsFactorsOwn.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get settingsFactorsOwn;

  /// No description provided for @settingsFactorName.
  ///
  /// In en, this message translates to:
  /// **'New factor'**
  String get settingsFactorName;

  /// No description provided for @settingsFactorAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get settingsFactorAdd;

  /// No description provided for @settingsFactorsKept.
  ///
  /// In en, this message translates to:
  /// **'A hidden factor stays in the days where you marked it and in the reports.'**
  String get settingsFactorsKept;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get settingsAbout;

  /// No description provided for @settingsAboutHint.
  ///
  /// In en, this message translates to:
  /// **'what it is not, author, license'**
  String get settingsAboutHint;

  /// No description provided for @settingsAboutWhat.
  ///
  /// In en, this message translates to:
  /// **'An offline diary for people with alternating hemiplegia and their families. You write down what happens and show it to the doctor.'**
  String get settingsAboutWhat;

  /// No description provided for @settingsAboutNotDevice.
  ///
  /// In en, this message translates to:
  /// **'Not a medical device'**
  String get settingsAboutNotDevice;

  /// No description provided for @settingsAboutNotDeviceBody.
  ///
  /// In en, this message translates to:
  /// **'This app is not a medical device and does not diagnose, treat, cure, or prevent any medical condition. It does not judge whether a treatment works and does not calculate doses.'**
  String get settingsAboutNotDeviceBody;

  /// No description provided for @settingsAboutDoctor.
  ///
  /// In en, this message translates to:
  /// **'It does not replace the doctor. Discuss every change in treatment with the doctor. In an emergency, follow the doctor\'s plan and call 112 or your local emergency number.'**
  String get settingsAboutDoctor;

  /// No description provided for @settingsAboutData.
  ///
  /// In en, this message translates to:
  /// **'The data stay on this phone'**
  String get settingsAboutData;

  /// No description provided for @settingsAboutDataBody.
  ///
  /// In en, this message translates to:
  /// **'There is no account and no server. If the phone is lost, only a backup you have made brings the records back.'**
  String get settingsAboutDataBody;

  /// No description provided for @settingsAboutQuestions.
  ///
  /// In en, this message translates to:
  /// **'When you write to us with a question'**
  String get settingsAboutQuestions;

  /// No description provided for @settingsAboutQuestionsBody.
  ///
  /// In en, this message translates to:
  /// **'Do not send names, photos, videos, reports, backups or passwords. Describe what you tapped and what the screen said. A screenshot can show health data: check it first.'**
  String get settingsAboutQuestionsBody;

  /// No description provided for @settingsAboutAuthor.
  ///
  /// In en, this message translates to:
  /// **'Author and license'**
  String get settingsAboutAuthor;

  /// No description provided for @settingsAboutSource.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get settingsAboutSource;

  /// No description provided for @settingsAboutSourceHint.
  ///
  /// In en, this message translates to:
  /// **'On GitHub. Opens the phone’s browser.'**
  String get settingsAboutSourceHint;

  /// No description provided for @settingsNoBrowserTitle.
  ///
  /// In en, this message translates to:
  /// **'No browser was found'**
  String get settingsNoBrowserTitle;

  /// No description provided for @settingsNoBrowserBody.
  ///
  /// In en, this message translates to:
  /// **'The source code is at {address}. You can copy the address and open it on another device.'**
  String settingsNoBrowserBody(String address);

  /// No description provided for @settingsCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy the address'**
  String get settingsCopyAddress;

  /// No description provided for @settingsAboutAuthorName.
  ///
  /// In en, this message translates to:
  /// **'Anton Katsarov and the other authors of AHC Diary, 2026.'**
  String get settingsAboutAuthorName;

  /// No description provided for @settingsAboutLicense.
  ///
  /// In en, this message translates to:
  /// **'Free software under the GNU General Public License, version 3 or later, with an additional permission for application stores. You may use, study, share and change it.'**
  String get settingsAboutLicense;

  /// No description provided for @settingsAboutWarranty.
  ///
  /// In en, this message translates to:
  /// **'It comes with absolutely no warranty. The full text is under Licenses.'**
  String get settingsAboutWarranty;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyHint.
  ///
  /// In en, this message translates to:
  /// **'where the data are and who sees them'**
  String get settingsPrivacyHint;

  /// No description provided for @settingsPrivacyShort.
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get settingsPrivacyShort;

  /// No description provided for @settingsPrivacyShortBody.
  ///
  /// In en, this message translates to:
  /// **'We collect nothing. The app has no server, account, advertising or analytics and sends nothing by itself. The released Android version has no internet permission.'**
  String get settingsPrivacyShortBody;

  /// No description provided for @settingsPrivacyWhat.
  ///
  /// In en, this message translates to:
  /// **'What you enter'**
  String get settingsPrivacyWhat;

  /// No description provided for @settingsPrivacyWhatBody.
  ///
  /// In en, this message translates to:
  /// **'In the profile: name, date of birth, genetic variant and an emergency card with allergies, risks and contact phone numbers. Health records: episodes with what was given and videos, daily entries and factors, treatment, doses and photos of medicine packages, measurements, symptoms and side effects, skills, tests, procedures and doctor visits. The history of corrections is kept too: what the record said, when it was changed and by whom. If you import a backup from someone else, their records are here as well; in doctor mode these are the patients\' records. Enter only what you need.'**
  String get settingsPrivacyWhatBody;

  /// No description provided for @settingsPrivacyWhere.
  ///
  /// In en, this message translates to:
  /// **'Where it is kept'**
  String get settingsPrivacyWhere;

  /// No description provided for @settingsPrivacyWhereBody.
  ///
  /// In en, this message translates to:
  /// **'In an encrypted database on this phone. The key is in the secure storage of the phone. The unlock only hides the screens; it does not change the encryption.'**
  String get settingsPrivacyWhereBody;

  /// No description provided for @settingsPrivacySettingsFile.
  ///
  /// In en, this message translates to:
  /// **'Some things are outside the database, in files that are not encrypted. The settings hold the language, appearance, reminders and their times, the lock, the choices for screenshots and the quick record, the emergency number, the name of the person making backups (and names used before on this phone), internal numbers of this phone and of the profiles, when the last backup was made, and up to when records from other phones were imported. Kept separately are taps on a notification or on the quick record button and snoozed reminders, with only the day, the time and internal numbers, until they are processed; for two days, the dose times you were already told are not ticked; and what that button shows: when a running episode started, the profiles\' internal numbers and colours and, only if you allow it, their names. There are no other health records in these files.'**
  String get settingsPrivacySettingsFile;

  /// No description provided for @settingsPrivacyTemporary.
  ///
  /// In en, this message translates to:
  /// **'Some copies are for a short time in the app\'s private temporary folder and are not encrypted: a video while it is recorded, waiting to be saved or watched; a photo while it is taken or viewed; and the PDF, Excel and CSV files you share or save. Shared files are deleted about 10 minutes later, the others right after use. If the app stops before that, they are deleted the next time it opens.'**
  String get settingsPrivacyTemporary;

  /// No description provided for @settingsPrivacyCloud.
  ///
  /// In en, this message translates to:
  /// **'The app is excluded from the phone\'s cloud backup. On iPhone the system treats this as a request, but without the key a copy cannot be read.'**
  String get settingsPrivacyCloud;

  /// No description provided for @settingsPrivacyLeaves.
  ///
  /// In en, this message translates to:
  /// **'When data leave the phone'**
  String get settingsPrivacyLeaves;

  /// No description provided for @settingsPrivacyLeavesBody.
  ///
  /// In en, this message translates to:
  /// **'Only when you save, print or share a backup, report or table. From then on, whoever receives the file and the app you send it with are responsible for it.'**
  String get settingsPrivacyLeavesBody;

  /// No description provided for @settingsPrivacyPlainFiles.
  ///
  /// In en, this message translates to:
  /// **'Backups are encrypted with your password. PDF, Excel and CSV files are not encrypted.'**
  String get settingsPrivacyPlainFiles;

  /// No description provided for @settingsPrivacyErrors.
  ///
  /// In en, this message translates to:
  /// **'Error descriptions'**
  String get settingsPrivacyErrors;

  /// No description provided for @settingsPrivacyErrorsBody.
  ///
  /// In en, this message translates to:
  /// **'The last three error descriptions are kept only on this phone, in an unencrypted file: the date, the type and place of the error in the code, the app version, the phone model and system, the language and the text size. There is nothing from the diary in them, and they do not enter backups. They leave the phone only if you send them from Feedback, and you can delete them there.'**
  String get settingsPrivacyErrorsBody;

  /// No description provided for @settingsPrivacyFeedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback opens a letter in your own mail app, and only you can send it. We receive only what you send, together with your email address, and use it only to reply and fix the problem.'**
  String get settingsPrivacyFeedback;

  /// No description provided for @settingsPrivacyUndo.
  ///
  /// In en, this message translates to:
  /// **'After an import, the app keeps an encrypted copy of what the import changed, so that you can undo it. A backup opened from another app is copied for a short time to an internal folder, and the copy is deleted once the file is read or you decline. Nothing is imported that way until you review the file and confirm.'**
  String get settingsPrivacyUndo;

  /// No description provided for @settingsPrivacyPin.
  ///
  /// In en, this message translates to:
  /// **'If you choose your own PIN, the PIN itself is not kept: the phone\'s secure storage holds only a value used to check it and the number of wrong attempts.'**
  String get settingsPrivacyPin;

  /// No description provided for @settingsPrivacyAccessVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration (Android): for the notifications.'**
  String get settingsPrivacyAccessVibration;

  /// No description provided for @settingsPrivacyVideo.
  ///
  /// In en, this message translates to:
  /// **'Videos of episodes and photos of medicine packages are kept in encrypted files in the app, not in the phone\'s gallery. They enter a backup only if you choose.'**
  String get settingsPrivacyVideo;

  /// No description provided for @settingsPrivacyAccessCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera: when you record a video of an episode or photograph a medicine package. Microphone: only for the video. Optional.'**
  String get settingsPrivacyAccessCamera;

  /// No description provided for @settingsPrivacyNotices.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsPrivacyNotices;

  /// No description provided for @settingsPrivacyNoticesBody.
  ///
  /// In en, this message translates to:
  /// **'They never contain a person\'s name, and the condition shows only in the name of the app, “AHC Diary”. The phone keeps the waiting notifications outside the encrypted database: with the times and internal numbers. The medicine name is in them only if you allow it.'**
  String get settingsPrivacyNoticesBody;

  /// No description provided for @settingsPrivacyAccess.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get settingsPrivacyAccess;

  /// No description provided for @settingsPrivacyAccessNotices.
  ///
  /// In en, this message translates to:
  /// **'Notifications: for the reminders. Everything else works without them.'**
  String get settingsPrivacyAccessNotices;

  /// No description provided for @settingsPrivacyAccessAlarms.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms (Android): so that medicine reminders come on time. Optional. Without them a reminder may be late, sometimes by an hour or more.'**
  String get settingsPrivacyAccessAlarms;

  /// No description provided for @settingsPrivacyAccessRestart.
  ///
  /// In en, this message translates to:
  /// **'Start after a restart (Android): to set the reminders again.'**
  String get settingsPrivacyAccessRestart;

  /// No description provided for @settingsPrivacyAccessUnlock.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint, face or phone code: the phone does the check and tells the app only yes or no.'**
  String get settingsPrivacyAccessUnlock;

  /// No description provided for @settingsPrivacyDelete.
  ///
  /// In en, this message translates to:
  /// **'Deleting'**
  String get settingsPrivacyDelete;

  /// No description provided for @settingsPrivacyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“Delete profile” removes the profile and all its records from this phone for good. Only a mark with an internal number and the time stays, so that an old backup does not bring the profile back. A single deleted entry disappears from the screens, but stays in full, marked as deleted, on this phone and in encrypted backups. So do the earlier versions of corrected entries. Whoever has a backup and its password gets them too, for example a family member or a doctor. Only an episode moved to another profile leaves nothing behind. Uninstalling the app removes the diary from this phone. On iPhone the database key and the PIN may stay in the phone\'s secure storage; without the diary the key opens nothing, and the PIN is erased when a new diary starts. Files you have already saved or shared, and copies on other phones, are not affected.'**
  String get settingsPrivacyDeleteBody;

  /// No description provided for @settingsPrivacyLimits.
  ///
  /// In en, this message translates to:
  /// **'What it cannot protect'**
  String get settingsPrivacyLimits;

  /// No description provided for @settingsPrivacyLimitsBody.
  ///
  /// In en, this message translates to:
  /// **'A phone with malicious software, an unlocked phone in someone else\'s hands when the diary lock is off, and a backup whose password someone knows. The print preview is a window of Android and can stay visible from the recent apps until you close it. Close it before you hand the phone to someone.'**
  String get settingsPrivacyLimitsBody;

  /// No description provided for @settingsPrintOpen.
  ///
  /// In en, this message translates to:
  /// **'Close the print preview before you hand the phone to someone: the diary lock does not cover it.'**
  String get settingsPrintOpen;

  /// No description provided for @settingsPrivacyDate.
  ///
  /// In en, this message translates to:
  /// **'Last changed: 23 December 2026.'**
  String get settingsPrivacyDate;

  /// No description provided for @settingsFactorsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{none is shown} =1{1 is shown} other{{count} are shown}}'**
  String settingsFactorsCount(int count);

  /// No description provided for @settingsFactorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Factors: {name}'**
  String settingsFactorsTitle(String name);

  /// No description provided for @settingsFactorAdded.
  ///
  /// In en, this message translates to:
  /// **'Added: {name}.'**
  String settingsFactorAdded(String name);

  /// No description provided for @settingsPinEntered.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} digits entered'**
  String settingsPinEntered(int count, int total);

  /// No description provided for @settingsPinWait.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong attempts. Nothing is deleted. You can try again at {time}.'**
  String settingsPinWait(String time);

  /// No description provided for @settingsAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsAboutVersion(String version);

  /// No description provided for @childWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get childWelcomeTitle;

  /// No description provided for @childWelcomeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a profile to get started'**
  String get childWelcomeAdd;

  /// No description provided for @childWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A name and date of birth are enough. Everything stays on this phone, with no account and no internet.'**
  String get childWelcomeBody;

  /// No description provided for @childHaveArchive.
  ///
  /// In en, this message translates to:
  /// **'I have a backup from another phone'**
  String get childHaveArchive;

  /// No description provided for @childWelcomeNotice.
  ///
  /// In en, this message translates to:
  /// **'The diary records and shows what you enter. It does not diagnose and does not replace your doctor.'**
  String get childWelcomeNotice;

  /// No description provided for @childEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get childEdit;

  /// No description provided for @childListHint.
  ///
  /// In en, this message translates to:
  /// **'With one profile, Today shows no selector at the top. It appears when you add a second one.'**
  String get childListHint;

  /// No description provided for @childVariant.
  ///
  /// In en, this message translates to:
  /// **'Genetic variant'**
  String get childVariant;

  /// No description provided for @childVariantOptional.
  ///
  /// In en, this message translates to:
  /// **'optional'**
  String get childVariantOptional;

  /// No description provided for @childFormHint.
  ///
  /// In en, this message translates to:
  /// **'A name and date of birth are enough. Risks, allergies and contacts go in the emergency card when you have time.'**
  String get childFormHint;

  /// No description provided for @childDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get childDelete;

  /// No description provided for @childDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this profile and all its records from this phone?'**
  String get childDeleteTitle;

  /// No description provided for @childDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Make a backup first.'**
  String get childDeleteBody;

  /// No description provided for @childDeleteRunning.
  ///
  /// In en, this message translates to:
  /// **'An episode is running in this profile. It will be deleted too.'**
  String get childDeleteRunning;

  /// No description provided for @childDeleteBackup.
  ///
  /// In en, this message translates to:
  /// **'Make a backup'**
  String get childDeleteBackup;

  /// No description provided for @childDeleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get childDeleteForever;

  /// No description provided for @childDeleted.
  ///
  /// In en, this message translates to:
  /// **'The profile and its records have been deleted.'**
  String get childDeleted;

  /// No description provided for @childDeleteError.
  ///
  /// In en, this message translates to:
  /// **'The profile was not deleted. Please try again.'**
  String get childDeleteError;

  /// No description provided for @childAdded.
  ///
  /// In en, this message translates to:
  /// **'The profile has been added.'**
  String get childAdded;

  /// No description provided for @childUndoHasRecords.
  ///
  /// In en, this message translates to:
  /// **'The profile already has records or changes and was kept. To remove it, use “Profiles”.'**
  String get childUndoHasRecords;

  /// No description provided for @childSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get childSaved;

  /// No description provided for @childVariantExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. ATP1A3, D801N'**
  String get childVariantExample;

  /// No description provided for @childListTitle.
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get childListTitle;

  /// No description provided for @childAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a profile'**
  String get childAdd;

  /// No description provided for @childAddTitle.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get childAddTitle;

  /// No description provided for @childEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile details'**
  String get childEditTitle;

  /// No description provided for @childName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get childName;

  /// No description provided for @childBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get childBirthDate;

  /// No description provided for @childNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the name.'**
  String get childNameMissing;

  /// No description provided for @childBirthDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get childBirthDay;

  /// No description provided for @childBirthMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get childBirthMonth;

  /// No description provided for @childBirthYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get childBirthYear;

  /// No description provided for @childBirthDateHint.
  ///
  /// In en, this message translates to:
  /// **'In numbers, the year with four digits.'**
  String get childBirthDateHint;

  /// No description provided for @childBirthDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'There is no such date, it is in the future, or it is more than 120 years ago.'**
  String get childBirthDateInvalid;

  /// No description provided for @childBirthDateMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the day, month and year of birth.'**
  String get childBirthDateMissing;

  /// No description provided for @childPrivacy.
  ///
  /// In en, this message translates to:
  /// **'The name stays on this phone. It is never shown in notifications.'**
  String get childPrivacy;

  /// No description provided for @childNone.
  ///
  /// In en, this message translates to:
  /// **'No profiles added yet.'**
  String get childNone;

  /// No description provided for @childSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get childSwitcher;

  /// No description provided for @childDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get childDiscardTitle;

  /// No description provided for @childDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'What you changed here will be lost.'**
  String get childDiscardBody;

  /// No description provided for @childDiscardLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get childDiscardLeave;

  /// No description provided for @childDiscardStay.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get childDiscardStay;

  /// No description provided for @databaseMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'The diary was not found'**
  String get databaseMissingTitle;

  /// No description provided for @databaseMissingBody.
  ///
  /// In en, this message translates to:
  /// **'A diary has been kept on this phone, but its file is not here now. The app has not deleted it.'**
  String get databaseMissingBody;

  /// No description provided for @databaseMissingAdvice.
  ///
  /// In en, this message translates to:
  /// **'Restart the phone and try again. If you have a backup, import it. A new diary starts empty.'**
  String get databaseMissingAdvice;

  /// No description provided for @databaseMissingImport.
  ///
  /// In en, this message translates to:
  /// **'Import a backup'**
  String get databaseMissingImport;

  /// No description provided for @databaseMissingNew.
  ///
  /// In en, this message translates to:
  /// **'Start a new diary'**
  String get databaseMissingNew;

  /// No description provided for @databaseMissingNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Start an empty diary?'**
  String get databaseMissingNewTitle;

  /// No description provided for @databaseMissingNewBody.
  ///
  /// In en, this message translates to:
  /// **'If the old file turns up later, the app will no longer use it.'**
  String get databaseMissingNewBody;

  /// No description provided for @databaseErrorFull.
  ///
  /// In en, this message translates to:
  /// **'There is no free space on the phone. Free up some space and try again.'**
  String get databaseErrorFull;

  /// No description provided for @databaseErrorRead.
  ///
  /// In en, this message translates to:
  /// **'The phone could not read or write the diary file.'**
  String get databaseErrorRead;

  /// No description provided for @databaseErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The diary could not be opened'**
  String get databaseErrorTitle;

  /// No description provided for @databaseErrorKept.
  ///
  /// In en, this message translates to:
  /// **'The app has not deleted or overwritten anything. The diary file is still on this phone.'**
  String get databaseErrorKept;

  /// No description provided for @databaseErrorFeedback.
  ///
  /// In en, this message translates to:
  /// **'Write to us about this'**
  String get databaseErrorFeedback;

  /// No description provided for @databaseErrorKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'The key that unlocks the diary is missing from the secure storage of this phone.'**
  String get databaseErrorKeyMissing;

  /// No description provided for @databaseErrorKeyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The secure storage of this phone did not respond. Unlock the phone and try again.'**
  String get databaseErrorKeyUnavailable;

  /// No description provided for @databaseErrorCannotRead.
  ///
  /// In en, this message translates to:
  /// **'The diary file cannot be read with the saved key.'**
  String get databaseErrorCannotRead;

  /// No description provided for @databaseErrorNoEncryption.
  ///
  /// In en, this message translates to:
  /// **'Encryption is not available in this version of the app, so the diary was not opened.'**
  String get databaseErrorNoEncryption;

  /// No description provided for @databaseErrorOther.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred while opening the diary.'**
  String get databaseErrorOther;

  /// No description provided for @databaseErrorAdvice.
  ///
  /// In en, this message translates to:
  /// **'Do not uninstall the app: that would delete the records. Restart the phone and try again.'**
  String get databaseErrorAdvice;

  /// No description provided for @childEpisodeRunning.
  ///
  /// In en, this message translates to:
  /// **'episode in progress'**
  String get childEpisodeRunning;

  /// No description provided for @dayStatusDiffers.
  ///
  /// In en, this message translates to:
  /// **'The answers differ'**
  String get dayStatusDiffers;

  /// No description provided for @dayStatusWho.
  ///
  /// In en, this message translates to:
  /// **'{who}: {answer}'**
  String dayStatusWho(String who, String answer);

  /// No description provided for @dayStatusYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get dayStatusYou;

  /// No description provided for @dayStatusOther.
  ///
  /// In en, this message translates to:
  /// **'Another phone'**
  String get dayStatusOther;

  /// No description provided for @dayStatusChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose which one stays. The other answer is kept in its own entry.'**
  String get dayStatusChoose;

  /// No description provided for @dayStatusDecided.
  ///
  /// In en, this message translates to:
  /// **'You have chosen: {answer}.'**
  String dayStatusDecided(String answer);

  /// No description provided for @dayStatusKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep “{answer}”'**
  String dayStatusKeep(String answer);

  /// No description provided for @dayLaneOther.
  ///
  /// In en, this message translates to:
  /// **'Seizure, other'**
  String get dayLaneOther;

  /// No description provided for @dayLanesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recorded episodes'**
  String get dayLanesEmpty;

  /// No description provided for @dayLanesAbout.
  ///
  /// In en, this message translates to:
  /// **'about {value}'**
  String dayLanesAbout(String value);

  /// No description provided for @dayLanesUnknownEnd.
  ///
  /// In en, this message translates to:
  /// **'end time unknown'**
  String get dayLanesUnknownEnd;

  /// For screen readers: type, start time, duration
  ///
  /// In en, this message translates to:
  /// **'{type}, {time}, {duration}'**
  String dayLanesItem(String type, String time, String duration);

  /// No description provided for @bodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Affected body parts'**
  String get bodyLabel;

  /// No description provided for @bodyLeftMark.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get bodyLeftMark;

  /// No description provided for @bodyRightMark.
  ///
  /// In en, this message translates to:
  /// **'right'**
  String get bodyRightMark;

  /// No description provided for @bodyFrontHint.
  ///
  /// In en, this message translates to:
  /// **'The figure faces you: left and right are the person\'s own, not yours.'**
  String get bodyFrontHint;

  /// No description provided for @bodyLeftSide.
  ///
  /// In en, this message translates to:
  /// **'Left side'**
  String get bodyLeftSide;

  /// No description provided for @bodyRightSide.
  ///
  /// In en, this message translates to:
  /// **'Right side'**
  String get bodyRightSide;

  /// No description provided for @bodyBothSides.
  ///
  /// In en, this message translates to:
  /// **'Both sides'**
  String get bodyBothSides;

  /// No description provided for @bodyNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'body part not recorded'**
  String get bodyNotRecorded;

  /// No description provided for @enumEpisodePlegia.
  ///
  /// In en, this message translates to:
  /// **'Plegia'**
  String get enumEpisodePlegia;

  /// No description provided for @enumEpisodeDystonia.
  ///
  /// In en, this message translates to:
  /// **'Dystonia'**
  String get enumEpisodeDystonia;

  /// No description provided for @enumEpisodeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get enumEpisodeMixed;

  /// No description provided for @enumEpisodeSeizure.
  ///
  /// In en, this message translates to:
  /// **'Seizure'**
  String get enumEpisodeSeizure;

  /// No description provided for @enumEpisodeEyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes'**
  String get enumEpisodeEyes;

  /// No description provided for @enumEpisodeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get enumEpisodeUnknown;

  /// No description provided for @enumEpisodeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get enumEpisodeOther;

  /// No description provided for @enumEpisodePlegiaHint.
  ///
  /// In en, this message translates to:
  /// **'floppy, weak'**
  String get enumEpisodePlegiaHint;

  /// No description provided for @enumEpisodeDystoniaHint.
  ///
  /// In en, this message translates to:
  /// **'stiff, twisted'**
  String get enumEpisodeDystoniaHint;

  /// No description provided for @enumEpisodeMixedHint.
  ///
  /// In en, this message translates to:
  /// **'both'**
  String get enumEpisodeMixedHint;

  /// No description provided for @enumEpisodeSeizureHint.
  ///
  /// In en, this message translates to:
  /// **'jerking, unresponsive'**
  String get enumEpisodeSeizureHint;

  /// No description provided for @enumEpisodeEyesHint.
  ///
  /// In en, this message translates to:
  /// **'flickering, darting'**
  String get enumEpisodeEyesHint;

  /// No description provided for @enumEpisodeUnknownHint.
  ///
  /// In en, this message translates to:
  /// **'decide later'**
  String get enumEpisodeUnknownHint;

  /// No description provided for @enumSeverityMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get enumSeverityMild;

  /// No description provided for @enumSeverityModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get enumSeverityModerate;

  /// No description provided for @enumSeveritySevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get enumSeveritySevere;

  /// No description provided for @enumSeverityCannotTell.
  ///
  /// In en, this message translates to:
  /// **'Can\'t tell'**
  String get enumSeverityCannotTell;

  /// No description provided for @enumSeverityMildHint.
  ///
  /// In en, this message translates to:
  /// **'can do some usual things'**
  String get enumSeverityMildHint;

  /// No description provided for @enumSeverityModerateHint.
  ///
  /// In en, this message translates to:
  /// **'stops, but swallows and can be calmed'**
  String get enumSeverityModerateHint;

  /// No description provided for @enumSeveritySevereHint.
  ///
  /// In en, this message translates to:
  /// **'can\'t swallow or speak, or severe pain'**
  String get enumSeveritySevereHint;

  /// No description provided for @enumBodyFace.
  ///
  /// In en, this message translates to:
  /// **'face'**
  String get enumBodyFace;

  /// No description provided for @enumBodyRightArm.
  ///
  /// In en, this message translates to:
  /// **'right arm'**
  String get enumBodyRightArm;

  /// No description provided for @enumBodyLeftArm.
  ///
  /// In en, this message translates to:
  /// **'left arm'**
  String get enumBodyLeftArm;

  /// No description provided for @enumBodyTrunk.
  ///
  /// In en, this message translates to:
  /// **'trunk'**
  String get enumBodyTrunk;

  /// No description provided for @enumBodyRightLeg.
  ///
  /// In en, this message translates to:
  /// **'right leg'**
  String get enumBodyRightLeg;

  /// No description provided for @enumBodyLeftLeg.
  ///
  /// In en, this message translates to:
  /// **'left leg'**
  String get enumBodyLeftLeg;

  /// No description provided for @enumStateWeakness.
  ///
  /// In en, this message translates to:
  /// **'Weakness through the day'**
  String get enumStateWeakness;

  /// No description provided for @enumStateStiffness.
  ///
  /// In en, this message translates to:
  /// **'Stiffness through the day'**
  String get enumStateStiffness;

  /// No description provided for @enumGradeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get enumGradeNone;

  /// No description provided for @enumGradeMild.
  ///
  /// In en, this message translates to:
  /// **'Mild'**
  String get enumGradeMild;

  /// No description provided for @enumGradeModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate'**
  String get enumGradeModerate;

  /// No description provided for @enumGradeSevere.
  ///
  /// In en, this message translates to:
  /// **'Severe'**
  String get enumGradeSevere;

  /// No description provided for @enumGradeMildHint.
  ///
  /// In en, this message translates to:
  /// **'moves, but weaker'**
  String get enumGradeMildHint;

  /// No description provided for @enumGradeModerateHint.
  ///
  /// In en, this message translates to:
  /// **'hard to use it'**
  String get enumGradeModerateHint;

  /// No description provided for @enumGradeSevereHint.
  ///
  /// In en, this message translates to:
  /// **'can\'t use it'**
  String get enumGradeSevereHint;

  /// No description provided for @enumDayPartMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get enumDayPartMorning;

  /// No description provided for @enumDayPartAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get enumDayPartAfternoon;

  /// No description provided for @enumDayPartEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get enumDayPartEvening;

  /// No description provided for @enumDayPartAll.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get enumDayPartAll;

  /// No description provided for @enumOverallMuchWorse.
  ///
  /// In en, this message translates to:
  /// **'Much worse'**
  String get enumOverallMuchWorse;

  /// No description provided for @enumOverallWorse.
  ///
  /// In en, this message translates to:
  /// **'Worse'**
  String get enumOverallWorse;

  /// No description provided for @enumOverallSlightlyWorse.
  ///
  /// In en, this message translates to:
  /// **'A little worse'**
  String get enumOverallSlightlyWorse;

  /// No description provided for @enumOverallUsual.
  ///
  /// In en, this message translates to:
  /// **'Usual'**
  String get enumOverallUsual;

  /// No description provided for @enumOverallSlightlyBetter.
  ///
  /// In en, this message translates to:
  /// **'A little better'**
  String get enumOverallSlightlyBetter;

  /// No description provided for @enumOverallBetter.
  ///
  /// In en, this message translates to:
  /// **'Better'**
  String get enumOverallBetter;

  /// No description provided for @enumOverallMuchBetter.
  ///
  /// In en, this message translates to:
  /// **'Much better'**
  String get enumOverallMuchBetter;

  /// No description provided for @enumLevelWorse.
  ///
  /// In en, this message translates to:
  /// **'Worse'**
  String get enumLevelWorse;

  /// No description provided for @enumLevelUsual.
  ///
  /// In en, this message translates to:
  /// **'Usual'**
  String get enumLevelUsual;

  /// No description provided for @enumLevelBetter.
  ///
  /// In en, this message translates to:
  /// **'Better'**
  String get enumLevelBetter;

  /// No description provided for @enumFactorWater.
  ///
  /// In en, this message translates to:
  /// **'Bath, water'**
  String get enumFactorWater;

  /// No description provided for @enumFactorEmotion.
  ///
  /// In en, this message translates to:
  /// **'Excitement, stress'**
  String get enumFactorEmotion;

  /// No description provided for @enumFactorTemperature.
  ///
  /// In en, this message translates to:
  /// **'Hot or cold'**
  String get enumFactorTemperature;

  /// No description provided for @enumFactorExertion.
  ///
  /// In en, this message translates to:
  /// **'Exertion'**
  String get enumFactorExertion;

  /// No description provided for @enumFactorTiredness.
  ///
  /// In en, this message translates to:
  /// **'Tired, little sleep'**
  String get enumFactorTiredness;

  /// No description provided for @enumFactorLight.
  ///
  /// In en, this message translates to:
  /// **'Bright light'**
  String get enumFactorLight;

  /// No description provided for @enumFactorIllness.
  ///
  /// In en, this message translates to:
  /// **'Illness, fever'**
  String get enumFactorIllness;

  /// No description provided for @enumFactorTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel, change'**
  String get enumFactorTravel;

  /// No description provided for @enumFactorFood.
  ///
  /// In en, this message translates to:
  /// **'Food, missed meal'**
  String get enumFactorFood;

  /// No description provided for @enumFactorNoise.
  ///
  /// In en, this message translates to:
  /// **'Noise, crowds'**
  String get enumFactorNoise;

  /// No description provided for @enumFactorMedicineOrProcedure.
  ///
  /// In en, this message translates to:
  /// **'New medicine or procedure'**
  String get enumFactorMedicineOrProcedure;

  /// No description provided for @enumFactorPainOrConstipation.
  ///
  /// In en, this message translates to:
  /// **'Pain or constipation'**
  String get enumFactorPainOrConstipation;

  /// No description provided for @enumFactorRoutineChange.
  ///
  /// In en, this message translates to:
  /// **'Change of routine'**
  String get enumFactorRoutineChange;

  /// No description provided for @enumFactorMenstruation.
  ///
  /// In en, this message translates to:
  /// **'Menstruation'**
  String get enumFactorMenstruation;

  /// No description provided for @enumFactorAlcohol.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get enumFactorAlcohol;

  /// No description provided for @enumIntakeGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get enumIntakeGiven;

  /// No description provided for @enumIntakePartly.
  ///
  /// In en, this message translates to:
  /// **'Partly'**
  String get enumIntakePartly;

  /// No description provided for @enumIntakeMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get enumIntakeMissed;

  /// No description provided for @enumIntakeVomited.
  ///
  /// In en, this message translates to:
  /// **'Vomited'**
  String get enumIntakeVomited;

  /// No description provided for @enumIntakeLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get enumIntakeLater;

  /// No description provided for @enumIntakeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get enumIntakeUnknown;

  /// No description provided for @enumCategoryMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get enumCategoryMedicine;

  /// No description provided for @enumCategorySupplement.
  ///
  /// In en, this message translates to:
  /// **'Supplement'**
  String get enumCategorySupplement;

  /// No description provided for @enumCategoryCbd.
  ///
  /// In en, this message translates to:
  /// **'CBD, oil'**
  String get enumCategoryCbd;

  /// No description provided for @enumCategoryDiet.
  ///
  /// In en, this message translates to:
  /// **'Diet, food'**
  String get enumCategoryDiet;

  /// No description provided for @enumCategoryOxygen.
  ///
  /// In en, this message translates to:
  /// **'Oxygen'**
  String get enumCategoryOxygen;

  /// No description provided for @enumCategoryMeasure.
  ///
  /// In en, this message translates to:
  /// **'Other measure'**
  String get enumCategoryMeasure;

  /// No description provided for @enumCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get enumCategoryOther;

  /// No description provided for @enumUnitMg.
  ///
  /// In en, this message translates to:
  /// **'mg'**
  String get enumUnitMg;

  /// No description provided for @enumUnitMl.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get enumUnitMl;

  /// No description provided for @enumUnitMcg.
  ///
  /// In en, this message translates to:
  /// **'µg'**
  String get enumUnitMcg;

  /// No description provided for @enumUnitG.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get enumUnitG;

  /// No description provided for @enumUnitIu.
  ///
  /// In en, this message translates to:
  /// **'IU'**
  String get enumUnitIu;

  /// No description provided for @enumUnitDrops.
  ///
  /// In en, this message translates to:
  /// **'drops'**
  String get enumUnitDrops;

  /// No description provided for @enumUnitTablets.
  ///
  /// In en, this message translates to:
  /// **'tabs.'**
  String get enumUnitTablets;

  /// No description provided for @enumUnitCapsules.
  ///
  /// In en, this message translates to:
  /// **'caps.'**
  String get enumUnitCapsules;

  /// No description provided for @enumRouteMouth.
  ///
  /// In en, this message translates to:
  /// **'by mouth'**
  String get enumRouteMouth;

  /// No description provided for @enumRouteCheek.
  ///
  /// In en, this message translates to:
  /// **'in the cheek (buccal)'**
  String get enumRouteCheek;

  /// No description provided for @enumRouteNose.
  ///
  /// In en, this message translates to:
  /// **'in the nose (nasal)'**
  String get enumRouteNose;

  /// No description provided for @enumRouteRectal.
  ///
  /// In en, this message translates to:
  /// **'rectal'**
  String get enumRouteRectal;

  /// No description provided for @enumRouteTube.
  ///
  /// In en, this message translates to:
  /// **'by feeding tube'**
  String get enumRouteTube;

  /// No description provided for @enumRouteInhaled.
  ///
  /// In en, this message translates to:
  /// **'inhaled'**
  String get enumRouteInhaled;

  /// No description provided for @enumRouteOther.
  ///
  /// In en, this message translates to:
  /// **'other'**
  String get enumRouteOther;

  /// No description provided for @enumChangeStarted.
  ///
  /// In en, this message translates to:
  /// **'started'**
  String get enumChangeStarted;

  /// No description provided for @enumChangeStopped.
  ///
  /// In en, this message translates to:
  /// **'stopped'**
  String get enumChangeStopped;

  /// No description provided for @enumChangeDose.
  ///
  /// In en, this message translates to:
  /// **'new dose'**
  String get enumChangeDose;

  /// No description provided for @enumChangeTime.
  ///
  /// In en, this message translates to:
  /// **'new time'**
  String get enumChangeTime;

  /// No description provided for @enumChangeDays.
  ///
  /// In en, this message translates to:
  /// **'new days'**
  String get enumChangeDays;

  /// No description provided for @enumBeforeNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing special'**
  String get enumBeforeNothing;

  /// No description provided for @enumBeforeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure'**
  String get enumBeforeUnknown;

  /// No description provided for @enumEndExact.
  ///
  /// In en, this message translates to:
  /// **'Exact end'**
  String get enumEndExact;

  /// No description provided for @enumEndApproximate.
  ///
  /// In en, this message translates to:
  /// **'Approximate end'**
  String get enumEndApproximate;

  /// No description provided for @enumEndUnknown.
  ///
  /// In en, this message translates to:
  /// **'End not seen'**
  String get enumEndUnknown;

  /// No description provided for @enumPlaceHome.
  ///
  /// In en, this message translates to:
  /// **'At home'**
  String get enumPlaceHome;

  /// No description provided for @enumPlaceAway.
  ///
  /// In en, this message translates to:
  /// **'Away from home'**
  String get enumPlaceAway;

  /// No description provided for @enumOriginOwn.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get enumOriginOwn;

  /// No description provided for @enumOriginPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get enumOriginPatient;

  /// No description provided for @enumObservationTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get enumObservationTemperature;

  /// No description provided for @enumObservationOxygenSaturation.
  ///
  /// In en, this message translates to:
  /// **'Oxygen saturation'**
  String get enumObservationOxygenSaturation;

  /// No description provided for @enumObservationPulse.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get enumObservationPulse;

  /// No description provided for @enumObservationWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get enumObservationWeight;

  /// No description provided for @enumObservationSymptom.
  ///
  /// In en, this message translates to:
  /// **'Symptom or side effect'**
  String get enumObservationSymptom;

  /// No description provided for @enumObservationSkillLost.
  ///
  /// In en, this message translates to:
  /// **'Lost skill'**
  String get enumObservationSkillLost;

  /// No description provided for @enumObservationSkillGained.
  ///
  /// In en, this message translates to:
  /// **'New skill'**
  String get enumObservationSkillGained;

  /// No description provided for @enumObservationProcedure.
  ///
  /// In en, this message translates to:
  /// **'Procedure or anaesthesia'**
  String get enumObservationProcedure;

  /// No description provided for @enumObservationEcg.
  ///
  /// In en, this message translates to:
  /// **'ECG'**
  String get enumObservationEcg;

  /// No description provided for @enumObservationEeg.
  ///
  /// In en, this message translates to:
  /// **'EEG'**
  String get enumObservationEeg;

  /// No description provided for @enumObservationVisit.
  ///
  /// In en, this message translates to:
  /// **'Doctor\'s visit'**
  String get enumObservationVisit;

  /// No description provided for @enumObservationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get enumObservationOther;

  /// No description provided for @enumAttachmentVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get enumAttachmentVideo;

  /// No description provided for @enumAttachmentPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get enumAttachmentPhoto;

  /// No description provided for @enumChangeOther.
  ///
  /// In en, this message translates to:
  /// **'other change'**
  String get enumChangeOther;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Setup'**
  String get setupTitle;

  /// No description provided for @setupStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String setupStep(int step, int total);

  /// No description provided for @setupProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Once you save it, the diary is ready. A few short steps follow and each can be skipped.'**
  String get setupProfileHint;

  /// No description provided for @setupSaveContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get setupSaveContinue;

  /// No description provided for @setupSaveStart.
  ///
  /// In en, this message translates to:
  /// **'Save and set up step by step'**
  String get setupSaveStart;

  /// No description provided for @setupStart.
  ///
  /// In en, this message translates to:
  /// **'Set up step by step'**
  String get setupStart;

  /// No description provided for @setupFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish the setup'**
  String get setupFinishTitle;

  /// No description provided for @setupFinishHint.
  ///
  /// In en, this message translates to:
  /// **'step by step'**
  String get setupFinishHint;

  /// No description provided for @setupFinishBody.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}. What you have entered so far is saved.'**
  String setupFinishBody(String step);

  /// No description provided for @setupResume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get setupResume;

  /// No description provided for @setupHide.
  ///
  /// In en, this message translates to:
  /// **'Do not show again'**
  String get setupHide;

  /// No description provided for @setupHidden.
  ///
  /// In en, this message translates to:
  /// **'It stays in “More”.'**
  String get setupHidden;

  /// No description provided for @setupLater.
  ///
  /// In en, this message translates to:
  /// **'Finish later'**
  String get setupLater;

  /// No description provided for @setupNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get setupNext;

  /// No description provided for @setupSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get setupSkip;

  /// No description provided for @setupTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment taken regularly'**
  String get setupTreatment;

  /// No description provided for @setupTreatmentBody.
  ///
  /// In en, this message translates to:
  /// **'Medicines, supplements, CBD oil, diet. Add them one by one, exactly as prescribed. Doses are then marked with one tap in “Today”.'**
  String get setupTreatmentBody;

  /// No description provided for @setupAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get setupAdd;

  /// No description provided for @setupAddMore.
  ///
  /// In en, this message translates to:
  /// **'Add another'**
  String get setupAddMore;

  /// No description provided for @setupTakesNothing.
  ///
  /// In en, this message translates to:
  /// **'Takes nothing'**
  String get setupTakesNothing;

  /// No description provided for @setupTakesNothingMarked.
  ///
  /// In en, this message translates to:
  /// **'Answered: takes nothing.'**
  String get setupTakesNothingMarked;

  /// No description provided for @setupAnswerLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get setupAnswerLater;

  /// No description provided for @setupReminders.
  ///
  /// In en, this message translates to:
  /// **'Dose reminders'**
  String get setupReminders;

  /// No description provided for @setupRemindersBody.
  ///
  /// In en, this message translates to:
  /// **'The reminder comes at the times you entered. The dose can be marked right from the notification.'**
  String get setupRemindersBody;

  /// No description provided for @setupAccessWhy.
  ///
  /// In en, this message translates to:
  /// **'A reminder needs permission from the phone.'**
  String get setupAccessWhy;

  /// No description provided for @setupAccessHow.
  ///
  /// In en, this message translates to:
  /// **'After you tap, the phone asks whether the app may show notifications. They are only for reminders; there are no ads.'**
  String get setupAccessHow;

  /// No description provided for @setupNamesHidden.
  ///
  /// In en, this message translates to:
  /// **'The name of the medicine is not shown in the notification unless you allow it in “Settings”.'**
  String get setupNamesHidden;

  /// No description provided for @setupEpisode.
  ///
  /// In en, this message translates to:
  /// **'During an episode'**
  String get setupEpisode;

  /// No description provided for @setupEpisodeBody.
  ///
  /// In en, this message translates to:
  /// **'Enter only what the doctor has prescribed for an episode. It appears as a button during the episode and on the emergency card. The app does not suggest a medicine, a dose or when to give it.'**
  String get setupEpisodeBody;

  /// No description provided for @setupEpisodePlan.
  ///
  /// In en, this message translates to:
  /// **'From the doctor\'s plan'**
  String get setupEpisodePlan;

  /// No description provided for @setupPhones.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers for the emergency card'**
  String get setupPhones;

  /// No description provided for @setupPhonesNone.
  ///
  /// In en, this message translates to:
  /// **'No phone numbers entered yet.'**
  String get setupPhonesNone;

  /// No description provided for @setupPhonesEdit.
  ///
  /// In en, this message translates to:
  /// **'Add or change a phone number'**
  String get setupPhonesEdit;

  /// No description provided for @setupDetails.
  ///
  /// In en, this message translates to:
  /// **'What else to track'**
  String get setupDetails;

  /// No description provided for @setupDetailsBody.
  ///
  /// In en, this message translates to:
  /// **'Episodes, the daily entry and the treatment are already tracked. This is optional. Turn on only what you need: fewer fields are easier to fill in.'**
  String get setupDetailsBody;

  /// No description provided for @setupDetailsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String setupDetailsCount(int count, int total);

  /// No description provided for @setupDetailsChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose one by one'**
  String get setupDetailsChoose;

  /// No description provided for @setupDetailsTreatment.
  ///
  /// In en, this message translates to:
  /// **'The fields for the treatment are there too: dosage form, drops in 1 ml, expiry date, who gave the dose, a photo.'**
  String get setupDetailsTreatment;

  /// No description provided for @setupGroupEffects.
  ///
  /// In en, this message translates to:
  /// **'Side effects and skills'**
  String get setupGroupEffects;

  /// No description provided for @setupGroupEffectsHint.
  ///
  /// In en, this message translates to:
  /// **'what you noticed and since when'**
  String get setupGroupEffectsHint;

  /// No description provided for @setupGroupWellbeing.
  ///
  /// In en, this message translates to:
  /// **'Tiredness, pain and falls'**
  String get setupGroupWellbeing;

  /// No description provided for @setupGroupWellbeingHint.
  ///
  /// In en, this message translates to:
  /// **'questions in the daily entry'**
  String get setupGroupWellbeingHint;

  /// No description provided for @setupGroupEating.
  ///
  /// In en, this message translates to:
  /// **'Eating and digestion'**
  String get setupGroupEating;

  /// No description provided for @setupGroupEatingHint.
  ///
  /// In en, this message translates to:
  /// **'choking, vomiting and bowel movements'**
  String get setupGroupEatingHint;

  /// No description provided for @setupGroupMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements with a device'**
  String get setupGroupMeasurements;

  /// No description provided for @setupGroupMeasurementsHint.
  ///
  /// In en, this message translates to:
  /// **'temperature, saturation, pulse and weight'**
  String get setupGroupMeasurementsHint;

  /// No description provided for @setupGroupVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits and tests'**
  String get setupGroupVisits;

  /// No description provided for @setupGroupVisitsHint.
  ///
  /// In en, this message translates to:
  /// **'doctor visits, ECG and EEG, procedures'**
  String get setupGroupVisitsHint;

  /// No description provided for @setupGroupEpisodes.
  ///
  /// In en, this message translates to:
  /// **'More about episodes'**
  String get setupGroupEpisodes;

  /// No description provided for @setupGroupEpisodesHint.
  ///
  /// In en, this message translates to:
  /// **'response, colour, breathing, where it happened and more'**
  String get setupGroupEpisodesHint;

  /// No description provided for @setupDailyBody.
  ///
  /// In en, this message translates to:
  /// **'The daily entry takes under a minute. With it, reports show the calm days too, not only the episodes.'**
  String get setupDailyBody;

  /// No description provided for @setupQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick entry from the lock screen'**
  String get setupQuick;

  /// No description provided for @setupQuickBody.
  ///
  /// In en, this message translates to:
  /// **'An episode is recorded with one tap, without looking for the app. Details are added later.'**
  String get setupQuickBody;

  /// No description provided for @setupData.
  ///
  /// In en, this message translates to:
  /// **'Keeping the data safe'**
  String get setupData;

  /// No description provided for @setupDataBody.
  ///
  /// In en, this message translates to:
  /// **'The records are only on this phone. There is no account and nothing is sent. If the phone breaks or is lost, they can only come back from a backup: it is made from “More”.'**
  String get setupDataBody;

  /// No description provided for @setupDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get setupDone;

  /// No description provided for @setupDoneBody.
  ///
  /// In en, this message translates to:
  /// **'The diary is ready. Everything can be changed at any time.'**
  String get setupDoneBody;

  /// No description provided for @setupToToday.
  ///
  /// In en, this message translates to:
  /// **'Go to “Today”'**
  String get setupToToday;

  /// No description provided for @setupNotSet.
  ///
  /// In en, this message translates to:
  /// **'not set up'**
  String get setupNotSet;

  /// No description provided for @setupEntered.
  ///
  /// In en, this message translates to:
  /// **'entered: {count}'**
  String setupEntered(int count);

  /// No description provided for @setupPhonesCount.
  ///
  /// In en, this message translates to:
  /// **'phone numbers: {count}'**
  String setupPhonesCount(int count);

  /// No description provided for @setupOnCount.
  ///
  /// In en, this message translates to:
  /// **'turned on: {count}'**
  String setupOnCount(int count);

  /// No description provided for @setupTakesNothingAnswer.
  ///
  /// In en, this message translates to:
  /// **'takes nothing, as you answered'**
  String get setupTakesNothingAnswer;

  /// No description provided for @setupOn.
  ///
  /// In en, this message translates to:
  /// **'turned on'**
  String get setupOn;

  /// No description provided for @setupNoAccess.
  ///
  /// In en, this message translates to:
  /// **'notifications are not allowed'**
  String get setupNoAccess;

  /// No description provided for @setupDailyAt.
  ///
  /// In en, this message translates to:
  /// **'every day at {time}'**
  String setupDailyAt(String time);

  /// No description provided for @setupQuickCheck.
  ///
  /// In en, this message translates to:
  /// **'check that it shows on the screen'**
  String get setupQuickCheck;

  /// No description provided for @setupLockOn.
  ///
  /// In en, this message translates to:
  /// **'the lock is on'**
  String get setupLockOn;

  /// No description provided for @setupBackupOn.
  ///
  /// In en, this message translates to:
  /// **'there is a backup reminder'**
  String get setupBackupOn;

  /// No description provided for @setupWhere.
  ///
  /// In en, this message translates to:
  /// **'Where: {place}'**
  String setupWhere(String place);

  /// No description provided for @setupInTreatment.
  ///
  /// In en, this message translates to:
  /// **'“Treatment”'**
  String get setupInTreatment;

  /// No description provided for @setupInSettings.
  ///
  /// In en, this message translates to:
  /// **'“More”, “Settings”'**
  String get setupInSettings;

  /// No description provided for @setupInEpisode.
  ///
  /// In en, this message translates to:
  /// **'“Treatment” and “Emergency card”'**
  String get setupInEpisode;

  /// No description provided for @setupInDetails.
  ///
  /// In en, this message translates to:
  /// **'“More”, “Details”'**
  String get setupInDetails;

  /// No description provided for @setupInQuick.
  ///
  /// In en, this message translates to:
  /// **'“More”, “Lock screen”'**
  String get setupInQuick;

  /// No description provided for @setupInData.
  ///
  /// In en, this message translates to:
  /// **'“More”, “Settings” and “Backup”'**
  String get setupInData;

  /// No description provided for @detailsTemperatureHint.
  ///
  /// In en, this message translates to:
  /// **'if you take it during illness or an episode'**
  String get detailsTemperatureHint;

  /// No description provided for @detailsPulseHint.
  ///
  /// In en, this message translates to:
  /// **'if you have a device'**
  String get detailsPulseHint;

  /// No description provided for @detailsWeightHint.
  ///
  /// In en, this message translates to:
  /// **'also shown on the emergency card'**
  String get detailsWeightHint;

  /// No description provided for @detailsFatigueHint.
  ///
  /// In en, this message translates to:
  /// **'how strong it was during the day'**
  String get detailsFatigueHint;

  /// No description provided for @detailsPainHint.
  ///
  /// In en, this message translates to:
  /// **'how strong it was during the day'**
  String get detailsPainHint;

  /// No description provided for @detailsFallsHint.
  ///
  /// In en, this message translates to:
  /// **'number for the day'**
  String get detailsFallsHint;

  /// No description provided for @detailsBowelMovementHint.
  ///
  /// In en, this message translates to:
  /// **'whether it happened during the day'**
  String get detailsBowelMovementHint;

  /// No description provided for @detailsVomitingHint.
  ///
  /// In en, this message translates to:
  /// **'whether it happened during the day'**
  String get detailsVomitingHint;

  /// No description provided for @detailsFormHint.
  ///
  /// In en, this message translates to:
  /// **'tablets, drops, solution and others'**
  String get detailsFormHint;

  /// No description provided for @detailsExpiresHint.
  ///
  /// In en, this message translates to:
  /// **'for each product in the treatment'**
  String get detailsExpiresHint;

  /// No description provided for @detailsMissedReasonHint.
  ///
  /// In en, this message translates to:
  /// **'the reason stays with the dose'**
  String get detailsMissedReasonHint;

  /// No description provided for @detailsGivenByHint.
  ///
  /// In en, this message translates to:
  /// **'if several people give the medicines'**
  String get detailsGivenByHint;

  /// No description provided for @detailsEpisodeRespondsHint.
  ///
  /// In en, this message translates to:
  /// **'whether there is a response during the episode'**
  String get detailsEpisodeRespondsHint;

  /// No description provided for @detailsEpisodeColourChangeHint.
  ///
  /// In en, this message translates to:
  /// **'of the skin or lips'**
  String get detailsEpisodeColourChangeHint;

  /// No description provided for @detailsEpisodeBreathingPauseHint.
  ///
  /// In en, this message translates to:
  /// **'whether breathing stopped'**
  String get detailsEpisodeBreathingPauseHint;

  /// No description provided for @detailsEpisodeStridorHint.
  ///
  /// In en, this message translates to:
  /// **'noise on breathing in during the episode'**
  String get detailsEpisodeStridorHint;

  /// No description provided for @detailsEpisodeSwallowingHint.
  ///
  /// In en, this message translates to:
  /// **'separately from trouble breathing'**
  String get detailsEpisodeSwallowingHint;

  /// No description provided for @detailsEpisodeOwnTypeHint.
  ///
  /// In en, this message translates to:
  /// **'your own name, when the kinds are not enough'**
  String get detailsEpisodeOwnTypeHint;

  /// No description provided for @detailsEpisodeSeriesHint.
  ///
  /// In en, this message translates to:
  /// **'one entry for many in a row'**
  String get detailsEpisodeSeriesHint;

  /// No description provided for @detailsEpisodeContinuationHint.
  ///
  /// In en, this message translates to:
  /// **'when the episode returns after waking'**
  String get detailsEpisodeContinuationHint;

  /// No description provided for @detailsEpisodePlaceHint.
  ///
  /// In en, this message translates to:
  /// **'at home or elsewhere'**
  String get detailsEpisodePlaceHint;

  /// No description provided for @detailsEpisodeDoctorConfirmedHint.
  ///
  /// In en, this message translates to:
  /// **'the doctor\'s answer, separate from your opinion'**
  String get detailsEpisodeDoctorConfirmedHint;

  /// No description provided for @detailsEpisodeBackToUsualHint.
  ///
  /// In en, this message translates to:
  /// **'and after how long'**
  String get detailsEpisodeBackToUsualHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bg', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bg':
      return AppLocalizationsBg();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
