// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get appName => 'AHC дневник';

  @override
  String get appTaskName => 'AHC дневник';

  @override
  String get appFileName => 'Дневник';

  @override
  String get navToday => 'Днес';

  @override
  String get navReports => 'Справки';

  @override
  String get navTreatment => 'Лечение';

  @override
  String get navMore => 'Още';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonSave => 'Запази';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonCancel => 'Откажи';

  @override
  String get commonClose => 'Затвори';

  @override
  String get commonUndo => 'Отмени';

  @override
  String get commonDelete => 'Изтрий';

  @override
  String get commonRetry => 'Опитай пак';

  @override
  String get commonYes => 'Да';

  @override
  String get commonNo => 'Не';

  @override
  String get commonNotSure => 'Не знам';

  @override
  String get commonOn => 'Включено';

  @override
  String get commonOff => 'Изключено';

  @override
  String get commonOther => 'Друго';

  @override
  String get commonNoData => 'няма данни';

  @override
  String get commonDate => 'Дата';

  @override
  String get commonTime => 'Час';

  @override
  String commonDecrease(String label) {
    return 'Намали: $label';
  }

  @override
  String commonIncrease(String label) {
    return 'Увеличи: $label';
  }

  @override
  String get commonSelected => 'избрано';

  @override
  String get commonLoadError =>
      'Това не можа да се зареди. Записите Ви не са изтрити.';

  @override
  String get commonSaveError => 'Записът не стана. Опитайте пак.';

  @override
  String get commonComingSoon => 'Тази част още не е готова.';

  @override
  String formatMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String formatHours(int hours) {
    return '$hours ч';
  }

  @override
  String formatHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String formatAtLeast(String duration) {
    return 'поне $duration';
  }

  @override
  String formatCountOf(int count, int total) {
    return '$count от $total';
  }

  @override
  String formatAge(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years г.',
      zero: 'под 1 г.',
    );
    return '$_temp0';
  }

  @override
  String todayTitle(String date) {
    return 'Днес, $date';
  }

  @override
  String get todayDarkMode => 'Нощен режим';

  @override
  String get todayEmergencyCard => 'Спешна карта';

  @override
  String get todayEpisodeNow => 'Пристъп сега';

  @override
  String get todayAddPast => 'Добави минал пристъп';

  @override
  String get todayDailyTitle => 'Дневен запис';

  @override
  String get todayDailyHint => 'Отнема под минута.';

  @override
  String get todayEpisodeRunning => 'Тече пристъп';

  @override
  String get todayTypeNotChosen => 'видът не е избран';

  @override
  String todayAsleep(String type) {
    return '$type, спи';
  }

  @override
  String get todayStillGoing => 'Още ли трае?';

  @override
  String get todayStillGoingYes => 'Да, още трае';

  @override
  String get todayStillGoingNo => 'Не, свършил е';

  @override
  String get todayDayTitle => 'Денят дотук';

  @override
  String get todayNoEpisodes =>
      'Няма записани пристъпи. Това не значи, че не е имало: потвърдете в дневния запис.';

  @override
  String get todayDailyEmpty => 'Още не е попълнен. Отнема под минута.';

  @override
  String get todayDailyStarted =>
      'Започнат е. Не сте отбелязали дали е имало пристъпи.';

  @override
  String get todayDailyDone => 'Попълнен. Може да го промените.';

  @override
  String get todayDailyConflict =>
      'Отбелязано е „нямаше“, а има записан пристъп. Проверете.';

  @override
  String get todayDailyView => 'Отвори';

  @override
  String get todayWeekTitle => 'Последните 7 дни';

  @override
  String get todayWeekEpisodes => 'Часове в пристъп';

  @override
  String get todayWeekLegend =>
      '≥ поне, ~ около, >0 с неизвестен край, ? не е потвърдено';

  @override
  String get todayWeekWeakness =>
      'Слабост през деня, извън пристъпите: от 0 (няма) до 3 (силна). Защриховано: няма данни.';

  @override
  String get todayWeekUnclear => 'няма записан пристъп, не е потвърдено';

  @override
  String get todayWeekUnknown => 'пристъп с неизвестна продължителност';

  @override
  String get todayDailyOpen => 'Попълни';

  @override
  String get todayNoChildTitle => 'Добавете профил, за да започнете';

  @override
  String get todayNoChildBody =>
      'Стигат име и рождена дата. Всичко остава на този телефон.';

  @override
  String episodeLiveTitle(String name) {
    return '$name: пристъп';
  }

  @override
  String get episodeDetailsTitle => 'Пристъп';

  @override
  String get episodeStartSaved => 'Пристъпът е записан.';

  @override
  String get episodeStartSavedHint =>
      'Часът е запазен. Всичко друго може да почака.';

  @override
  String episodeStartedAt(String time) {
    return 'Начало $time';
  }

  @override
  String episodeStartedAbout(String time) {
    return 'Начало около $time';
  }

  @override
  String episodeFoundAt(String time) {
    return 'Начало неизвестно, заварен в $time';
  }

  @override
  String episodeAbout(String time) {
    return 'около $time';
  }

  @override
  String episodeEarlier(int minutes) {
    return '$minutes мин по-рано';
  }

  @override
  String get episodeOtherStart => 'Друг час';

  @override
  String get episodeFound => 'Заварих така';

  @override
  String get episodeWhatSee => 'Какво виждате?';

  @override
  String get episodeWhatSeeHint =>
      'Крайник, който е слаб през целия ден, се отбелязва в дневния запис.';

  @override
  String get episodeWhatSaw => 'Какво видяхте?';

  @override
  String get episodeWhere => 'Къде?';

  @override
  String get episodeWhatHappened => 'Какво се случи?';

  @override
  String get episodeSwitchSides => 'Смени страната';

  @override
  String get episodeSideMissing => 'Първо отбележете коя страна е засегната.';

  @override
  String get episodeFellAsleep => 'Заспа';

  @override
  String get episodeWokeUp => 'Събуди се';

  @override
  String get episodeGave => 'Дадох нещо за пристъпа';

  @override
  String get episodeVideo => 'Заснеми видео';

  @override
  String episodeLogPassed(String sign) {
    return '$sign: мина';
  }

  @override
  String get episodeSignQuestion => 'Мина ли, или беше грешка?';

  @override
  String get episodeSignPassed => 'Мина';

  @override
  String get episodeSignMistake => 'Грешка беше';

  @override
  String get episodeBothSides => 'Засегнати са и двете страни.';

  @override
  String get episodeSecondTitle => 'Вече тече пристъп';

  @override
  String episodeSecondBody(String start) {
    return 'Започнал е в $start. Да се запише ли и втори, който още трае?';
  }

  @override
  String get episodeSecondSave => 'Запиши и втори';

  @override
  String get episodeReopened => 'Пристъпът пак тече.';

  @override
  String get episodeReopenTitle => 'Още ли продължава?';

  @override
  String episodeReopenBody(String end) {
    return 'Краят в $end ще отпадне и цялото време оттогава ще се брои за пристъпа.';
  }

  @override
  String get episodeLongTitle => 'Повече от 24 часа?';

  @override
  String episodeLongBody(String start, String end) {
    return 'От $start до $end. Така ли е?';
  }

  @override
  String get episodeLongFix => 'Ще го поправя';

  @override
  String episodeAfterEnd(String what) {
    return 'Записано е след края: $what. Проверете часа на края.';
  }

  @override
  String get episodeAidNotGiven => 'Не съм го дал';

  @override
  String get episodeLogVideo => 'Видео';

  @override
  String episodeLogResponds(String answer) {
    return 'Реагира: $answer';
  }

  @override
  String get episodeBreathing => 'Трудно диша или гълта';

  @override
  String get episodeBreathingOnly => 'Трудно диша';

  @override
  String get episodeBreathingHint => 'Спешната карта е горе вдясно.';

  @override
  String get episodePain => 'Боли';

  @override
  String get episodeAfterSleep => 'Как е след съня?';

  @override
  String get episodeAfterSleepGone => 'Мина';

  @override
  String get episodeAfterSleepMilder => 'По-леко е';

  @override
  String get episodeAfterSleepSame => 'Същото';

  @override
  String get episodeAfterSleepGoneHint =>
      'Ако е минал, натиснете „Пристъпът свърши“. Ако се върне след няколко минути, продължете този запис.';

  @override
  String get episodeSeizureAsk =>
      'Помолете лекаря за писмен план и го въведете в спешната карта.';

  @override
  String get episodeSeizureTitle => 'Няма въведен план от лекаря за гърч.';

  @override
  String episodeSeizureBody(String number) {
    return 'Ако се притеснявате, звънете на $number, без да чакате.';
  }

  @override
  String get episodeDoctorPlan => 'План от лекаря:';

  @override
  String get episodeCourse => 'Ход на пристъпа';

  @override
  String get episodeLogStart => 'Начало';

  @override
  String get episodeLogEnd => 'Край';

  @override
  String episodeLogType(String type) {
    return 'Вид: $type';
  }

  @override
  String episodeLogChanged(String type) {
    return 'Премина в: $type';
  }

  @override
  String episodeLogParts(String parts) {
    return 'Засегнато: $parts';
  }

  @override
  String episodeLogSwitched(String parts) {
    return 'Смени страната: $parts';
  }

  @override
  String episodeLogAfterSleep(String state) {
    return 'След съня: $state';
  }

  @override
  String episodeLogNoOxygen(String reason) {
    return 'Кислород не е даден. $reason';
  }

  @override
  String episodeLogGiven(String what) {
    return 'Дадено: $what';
  }

  @override
  String episodeLogTried(String what) {
    return 'Опитано: $what';
  }

  @override
  String episodeLogOxygenOn(String what) {
    return 'Пуснат: $what';
  }

  @override
  String episodeLogOxygenOff(String duration) {
    return 'Спрян кислород, след $duration';
  }

  @override
  String episodeLogRemove(String text) {
    return 'Премахни: $text';
  }

  @override
  String episodeLogRemoved(String text) {
    return 'Премахнато: $text';
  }

  @override
  String get episodeEnded => 'Пристъпът свърши';

  @override
  String get episodeStillGoing => 'Продължава, към „Днес“';

  @override
  String get episodeEndedEarlier => 'Свърши по-рано или не знам кога';

  @override
  String get episodeNoneOpen => 'Няма текущ пристъп';

  @override
  String get episodeOtherOpen => 'Тече и друг пристъп';

  @override
  String get episodeMissing => 'Този пристъп го няма';

  @override
  String get episodeMissingBody => 'Може да е бил изтрит.';

  @override
  String get episodeToToday => 'Към „Днес“';

  @override
  String get episodeMove => 'Премести в друг профил';

  @override
  String get episodeMoveBody =>
      'Мести се всичко към пристъпа: ходът, засегнатите части, дадената помощ, наблюденията и видеото. Дневният запис и факторите за деня не се местят. И планът за лечение остава в този профил.';

  @override
  String episodeMoved(String name) {
    return 'Преместен при $name.';
  }

  @override
  String get episodeMoveUnsavedVideo =>
      'Първо запишете видеото, после преместете пристъпа.';

  @override
  String episodeMoveUnconfirmed(String what) {
    return 'Първо потвърдете колко сте дали: $what. Планът остава в този профил.';
  }

  @override
  String get episodeNotSavedStay =>
      'Записът не стана. Опитайте пак или излезте с „Назад“.';

  @override
  String episodeBeforeBoth(String answer, String factors) {
    return 'Отбелязано е „$answer“, а за деня има и: $factors. Двете остават: факторът може да е бил след пристъпа.';
  }

  @override
  String get episodeSeriesHint =>
      'Един запис за цялата серия. Брои се за един пристъп.';

  @override
  String get episodeSeriesCount => 'Колко приблизително';

  @override
  String episodeSeriesAbout(int count) {
    return 'серия, около $count';
  }

  @override
  String get episodeContinuesHint =>
      'Ако е един и същ пристъп, двата записа се броят за един. Времето между тях не се брои.';

  @override
  String episodeContinuesSame(String type, String range) {
    return 'Един пристъп с: $type, $range';
  }

  @override
  String get episodeContinuesNone =>
      'В 24-те часа преди този няма свършил пристъп.';

  @override
  String get episodeOwnTypeLabel => 'Как го наричате?';

  @override
  String get episodeOwnTypeHint =>
      'По желание. Вашето име се показва вместо „Друго“.';

  @override
  String get episodeDoctorConfirmedHint =>
      'Ако още няма отговор, оставете празно.';

  @override
  String get episodePastSaved => 'Записано.';

  @override
  String get episodeDelete => 'Изтрий записа';

  @override
  String get episodeDeleted => 'Записът е изтрит.';

  @override
  String episodeAidTitle(String time) {
    return 'Какво дадохте в $time?';
  }

  @override
  String get episodeAidTitlePast => 'Какво дадохте?';

  @override
  String get episodeAidNone => 'Още няма въведено нищо за пристъп.';

  @override
  String get episodeAidOther => 'Нещо друго';

  @override
  String get episodeAidSetUp => 'Настрой лекарствата и дозите';

  @override
  String get episodeAidStartOxygen => 'Пусни кислород';

  @override
  String get episodeAidNoOxygen => 'Не дадохте кислород? Защо:';

  @override
  String get episodeAidNotAtHand => 'Не е под ръка';

  @override
  String get episodeAidMaskRefused => 'Не търпи маската';

  @override
  String get episodeAidEndedFirst => 'Пристъпът свърши преди това';

  @override
  String episodeAidAgo(String time, String duration) {
    return 'В $time, преди $duration';
  }

  @override
  String episodeAidAfterStart(String time, String duration) {
    return 'В $time, $duration след началото';
  }

  @override
  String episodeAidRunning(String time, String duration) {
    return 'Пуснат в $time, тече от $duration';
  }

  @override
  String episodeAidStopped(String time, String duration) {
    return 'Пуснат в $time, спрян след $duration';
  }

  @override
  String episodeAidNotStopped(String time) {
    return 'Пуснат в $time, спирането не е записано';
  }

  @override
  String get episodeAidStop => 'Спрях кислорода';

  @override
  String get episodeAidTolerated => 'Търпеше ли маската?';

  @override
  String get episodeAidPartly => 'Отчасти';

  @override
  String episodeAidPlan(String text) {
    return 'По плана: $text';
  }

  @override
  String get episodeAidConfirm => 'Точно толкова ли дадохте?';

  @override
  String episodeAidConfirmYes(String amount) {
    return 'Да, $amount';
  }

  @override
  String get episodeAidDifferent => 'Дадох различно количество';

  @override
  String get episodeAidUnconfirmed => 'количеството не е потвърдено';

  @override
  String get episodeAidActual => 'Какво и колко реално дадохте';

  @override
  String get episodeAidName => 'Какво дадохте';

  @override
  String get episodeAidAmount => 'Колко реално дадохте';

  @override
  String get episodeAidMissing => 'Въведете какво сте дали.';

  @override
  String get episodeAidKept =>
      'Записва се реално даденото. Планът не се променя.';

  @override
  String get episodeAidGone => 'Премахнато от плана';

  @override
  String get episodeAidEdit => 'Промени';

  @override
  String get episodeAidDelete => 'Изтрий';

  @override
  String episodeAidFlow(String flow) {
    return '$flow л/мин';
  }

  @override
  String get episodeAidGivenOn => 'Дата на даване';

  @override
  String get episodeAidGivenAt => 'Час на даване';

  @override
  String get episodeAidStoppedOn => 'Дата на спиране';

  @override
  String get episodeAidStoppedAt => 'Час на спиране';

  @override
  String get episodeQuestionsTitle => 'Още няколко въпроса';

  @override
  String get episodeQuestionsHint =>
      'Вече е записан. Всичко отдолу може да се пропусне.';

  @override
  String get episodeShowAll => 'Поправи часа, вида или мястото';

  @override
  String episodeRange(String start, String end) {
    return '$start до $end';
  }

  @override
  String episodeOpenSince(String start) {
    return '$start, още тече';
  }

  @override
  String episodeEndUnknown(String start) {
    return '$start, краят не е известен';
  }

  @override
  String get episodeDurationUnknown => 'с неизвестен край';

  @override
  String get episodeTypeTitle => 'Вид';

  @override
  String episodeTypesSeen(String types) {
    return 'По време на пристъпа: $types. Ако е имало и плегия, и дистония, изберете „Смесен“.';
  }

  @override
  String get episodeSeverityNow => 'Колко е тежък сега?';

  @override
  String get episodeLogSeverityUnclear => 'Тежест: не мога да преценя';

  @override
  String get episodeSeverity => 'Колко тежък беше?';

  @override
  String get episodeBefore => 'Имаше ли нещо преди него?';

  @override
  String get episodeBeforeHint =>
      'Отбелязва се за целия ден. Записвате само какво е имало, не каква е причината.';

  @override
  String get episodeAidEffect => 'След помощта пристъпът';

  @override
  String get episodeAidEffectStopped => 'спря';

  @override
  String get episodeAidEffectEased => 'отслабна';

  @override
  String get episodeAidEffectUnchanged => 'не се промени';

  @override
  String get episodeAidEffectCannotTell => 'не мога да преценя';

  @override
  String get episodeHowEnded => 'Как свърши?';

  @override
  String get episodeEndingAwake => 'Докато беше буден';

  @override
  String get episodeEndingSleep => 'Със съня';

  @override
  String get episodeEndingNotSeen => 'Не видях';

  @override
  String get episodeSeizureOpinion => 'Според Вас гърч ли беше?';

  @override
  String get episodeNote => 'Бележка';

  @override
  String get episodeNoteHint => 'По желание, може и с диктуване';

  @override
  String get episodeWhenStarted => 'Кога започна?';

  @override
  String get episodeWhenEnded => 'Кога свърши?';

  @override
  String get episodeEndDate => 'Дата на края';

  @override
  String get episodeEndTime => 'Час на края';

  @override
  String get episodeTimeExact => 'Часът е точен';

  @override
  String get episodeTimeApproximate => 'Часът е приблизителен';

  @override
  String get episodeSaveEnd => 'Запази края';

  @override
  String get episodeEndNotKnown => 'Не знам кога свърши';

  @override
  String get episodeEndNotKnownHint =>
      'Записът се затваря, без да се измисля час за край.';

  @override
  String get episodeReopen => 'Още продължава';

  @override
  String get episodeErrorStartFuture =>
      'Началото е в бъдещето. Проверете часа.';

  @override
  String get episodeErrorEndFuture => 'Краят е в бъдещето. Проверете часа.';

  @override
  String get episodeErrorEndBefore => 'Краят е преди началото. Проверете часа.';

  @override
  String get episodeErrorTimeMissing => 'Изберете час.';

  @override
  String get episodeErrorFuture => 'Този час е в бъдещето.';

  @override
  String get episodeErrorStopBefore => 'Спирането е преди даването.';

  @override
  String get episodeNotSavedYet =>
      'Не е запазено. Остава предишният час, докато не го поправите.';

  @override
  String get episodePastHour => 'Преди час';

  @override
  String get episodePastMorning => 'Днес сутринта';

  @override
  String get episodePastNight => 'Тази нощ';

  @override
  String get episodePastYesterday => 'Вчера';

  @override
  String get episodeHowLong => 'Колко продължи?';

  @override
  String get episodeBandUnder5 => 'под 5 мин';

  @override
  String get episodeBand5 => '5–30 мин';

  @override
  String get episodeBand30 => '30–60 мин';

  @override
  String get episodeBand60 => '1–6 ч';

  @override
  String get episodeBand360 => '6–12 ч';

  @override
  String get episodeBand720 => '12–24 ч';

  @override
  String get episodeBandOngoing => 'Още трае';

  @override
  String get episodeBandExact => 'Знам кога свърши';

  @override
  String get episodeLengthMissing => 'Изберете колко е продължил.';

  @override
  String get episodeLengthTooLong =>
      'От началото досега е минало по-малко време.';

  @override
  String get episodePastKept =>
      'Пази се и кога е станало, и кога сте го въвели.';

  @override
  String get episodePastTitle => 'Минал пристъп';

  @override
  String get dailyPreviousDay => 'Предишен ден';

  @override
  String get dailyNextDay => 'Следващ ден';

  @override
  String dailyToday(String date) {
    return 'Днес, $date';
  }

  @override
  String get dailySavedHint =>
      'Всяко докосване се пази веднага. Докоснете отговора още веднъж, за да го изчистите.';

  @override
  String get dailyEpisodesToday => 'Пристъпи днес';

  @override
  String get dailyEpisodesDay => 'Пристъпи през този ден';

  @override
  String dailyRecorded(int count) {
    return 'Записани досега: $count';
  }

  @override
  String get dailyStatusNone => 'Нямаше';

  @override
  String get dailyStatusAll => 'Всички са записани';

  @override
  String get dailyStatusMissed => 'Може да съм пропуснал';

  @override
  String get dailyConflict => 'Двете не съвпадат.';

  @override
  String get dailyConflictBody =>
      'Отбелязано е „Нямаше“, а за деня има записан пристъп. Нищо не е променено: поправете отговора или пристъпа.';

  @override
  String get dailyOverall => 'Как беше денят спрямо обичайното?';

  @override
  String get dailyStates => 'Състояние извън пристъпите';

  @override
  String get dailyStatesHint =>
      'За слаб или скован крайник през деня, без ясно начало и край. Не се брои за пристъп.';

  @override
  String get dailyWeakness => 'Слабост, отпуснат крайник';

  @override
  String get dailyWeaknessHint => 'Хемиплегично състояние';

  @override
  String get dailyStiffness => 'Скованост, усукване';

  @override
  String get dailyStiffnessHint => 'Дистонично състояние';

  @override
  String get dailyWhere => 'Къде?';

  @override
  String get dailyWhen => 'Кога?';

  @override
  String get dailyCleared => 'Отговорът е изчистен.';

  @override
  String get dailyManaged => 'Как се справяше?';

  @override
  String get dailyWalking => 'Ходене';

  @override
  String get dailySpeech => 'Говор';

  @override
  String get dailyEating => 'Хранене и гълтане';

  @override
  String get dailyMood => 'Настроение';

  @override
  String get dailySleep => 'Сън през нощта';

  @override
  String get dailySleepHours => 'Часове сън';

  @override
  String get dailyAwakenings => 'Събуждания';

  @override
  String dailyClear(String label) {
    return 'Изчисти: $label';
  }

  @override
  String get dailyFactorsToday => 'Какво имаше днес?';

  @override
  String get dailyFactorsDay => 'Какво имаше през деня?';

  @override
  String get dailyFactorsHint =>
      'Отбелязвайте и когато не е имало пристъп. Иначе сравнението е подвеждащо.';

  @override
  String get dailyNote => 'Бележка';

  @override
  String get dailyNoteHint => 'По желание, може и с диктуване';

  @override
  String get dailySaved => 'Денят е записан.';

  @override
  String get dailySavedUnconfirmed =>
      'Запазено. Не сте отбелязали дали е имало пристъпи, затова денят остава непотвърден.';

  @override
  String dailyTitle(String name) {
    return 'Дневен запис: $name';
  }

  @override
  String treatmentTitle(String name) {
    return 'Лечение: $name';
  }

  @override
  String get treatmentAdd => 'Добави лечение';

  @override
  String get treatmentAddTitle => 'Добавяне';

  @override
  String get treatmentEditTitle => 'Промяна на лечението';

  @override
  String get treatmentRowHint =>
      'Докоснете ред, за да промените дозата, часа или начина на даване.';

  @override
  String get treatmentDuring => 'При пристъп';

  @override
  String get treatmentOngoing => 'Постоянно';

  @override
  String get treatmentDuringEmpty => 'Още няма въведено нищо за пристъп.';

  @override
  String get treatmentOngoingEmpty => 'Още няма въведено нищо.';

  @override
  String get treatmentAllDay => 'през деня';

  @override
  String get treatmentNoRecords => 'още няма приеми';

  @override
  String get treatmentLastDays =>
      'Броят се отделните приеми, дължими през последните 30 дни до вчера.';

  @override
  String get treatmentReminderOn => 'с напомняне';

  @override
  String treatmentPending(String date, String value) {
    return 'от $date: $value';
  }

  @override
  String treatmentPendingForm(String date) {
    return 'Това важи от $date. Сегашното е в списъка.';
  }

  @override
  String get treatmentPendingDrop => 'Махни насрочената промяна';

  @override
  String get treatmentPendingDropBody =>
      'Насрочената промяна изчезва от историята. Остава каквото важи днес.';

  @override
  String treatmentStartsOn(String date) {
    return 'започва на $date';
  }

  @override
  String treatmentStopsOn(String date) {
    return 'спира на $date';
  }

  @override
  String get treatmentStoppedTitle => 'Спрени';

  @override
  String treatmentStoppedOn(String date) {
    return 'спряно от $date';
  }

  @override
  String get treatmentHistory => 'История на промените';

  @override
  String get treatmentHistoryEmpty => 'Още няма записани промени.';

  @override
  String treatmentDuplicate(String name) {
    return '$name е в плана два пъти и двата реда важат. Спрете единия.';
  }

  @override
  String treatmentDuplicateStop(String what) {
    return 'Спри: $what';
  }

  @override
  String treatmentSince(String date) {
    return 'от $date';
  }

  @override
  String treatmentHistoryAll(int count) {
    return 'Покажи всички: $count';
  }

  @override
  String treatmentHistoryChange(String before, String after) {
    return 'беше $before, става $after';
  }

  @override
  String treatmentHistoryWas(String before) {
    return 'беше $before';
  }

  @override
  String treatmentHistoryReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get treatmentNothing => 'няма';

  @override
  String get treatmentExact =>
      'Въведете точно каквото е предписано или пише на опаковката. Приложението не изчислява и не проверява дози.';

  @override
  String get treatmentWhen => 'Кога се дава?';

  @override
  String get treatmentWhat => 'Какво е?';

  @override
  String get treatmentName => 'Име';

  @override
  String get treatmentMeasureName => 'Какво правите';

  @override
  String get treatmentOxygenName => 'Име, по желание';

  @override
  String get treatmentDose => 'Доза за едно даване';

  @override
  String get treatmentAmount => 'Количество за едно даване';

  @override
  String get treatmentUnit => 'Мярка';

  @override
  String get treatmentUnitOther => 'друга мярка';

  @override
  String get treatmentUnitText => 'Мярката с Ваши думи';

  @override
  String get treatmentStrength => 'Концентрация или сила';

  @override
  String get treatmentStrengthUnknown => 'концентрацията тогава не е записана';

  @override
  String get treatmentStrengthHint => 'Както е на опаковката.';

  @override
  String get treatmentCbdStrength => 'CBD и THC в 1 ml';

  @override
  String get treatmentCbdStrengthHint => 'Както е на етикета.';

  @override
  String get treatmentCbdType => 'Вид на маслото';

  @override
  String get treatmentCbdPharmaceutical => 'лекарствен CBD';

  @override
  String get treatmentCbdIsolate => 'изолат';

  @override
  String get treatmentCbdBroad => 'без THC (broad-spectrum)';

  @override
  String get treatmentCbdFull => 'с THC (full-spectrum)';

  @override
  String get treatmentUnknown => 'не знам';

  @override
  String get treatmentFood => 'Храна';

  @override
  String get treatmentFoodWith => 'винаги с храна';

  @override
  String get treatmentFoodWithout => 'винаги на гладно';

  @override
  String get treatmentFoodVaries => 'различно';

  @override
  String get treatmentBrand => 'Марка и партида';

  @override
  String get treatmentRoute => 'Как се дава';

  @override
  String get treatmentFlow => 'Дебит, л/мин';

  @override
  String get treatmentMinutes => 'За колко минути';

  @override
  String treatmentFlowValue(String flow) {
    return '$flow л/мин';
  }

  @override
  String get treatmentWrittenUnits =>
      'mg=мг|мг.|милиграм|милиграма|милиграми; ml=мл|мл.|милилитър|милилитра|милилитри; mcg=мкг|мкг.|микрограм|микрограма|микрограми; g=г|г.|гр|гр.|грам|грама|грамове; iu=ме|ме.; drops=капка|капки|кап|кап.; tablets=таблетка|таблетки|таб|таб.|табл|табл.; capsules=капсула|капсули|капс|капс.';

  @override
  String treatmentMinutesValue(String minutes) {
    return '$minutes мин';
  }

  @override
  String get treatmentDevice => 'Маска или канюли';

  @override
  String get treatmentDeviceReservoir => 'маска с резервоар';

  @override
  String get treatmentDeviceSimple => 'обикновена маска';

  @override
  String get treatmentDeviceCannula => 'назални канюли';

  @override
  String get treatmentSource => 'Откъде е кислородът';

  @override
  String get treatmentSourceLarge => 'голяма бутилка';

  @override
  String get treatmentSourceSmall => 'малка бутилка';

  @override
  String get treatmentSourceConcentrator => 'концентратор';

  @override
  String get treatmentOther => 'друго';

  @override
  String get treatmentNotSet => 'не е въведено';

  @override
  String get treatmentOxygenNotice =>
      'Кислородът се ползва само по предписание.';

  @override
  String get treatmentWhenToGive => 'Кога се дава';

  @override
  String get treatmentRepeat => 'Повторно даване';

  @override
  String get treatmentPerPlan => 'По плана на лекаря.';

  @override
  String get treatmentTimes => 'Часове на прием';

  @override
  String get treatmentTimesHint =>
      'Без час приемът се отбелязва веднъж, през деня.';

  @override
  String get treatmentTimesPerDay => 'Колко пъти на ден?';

  @override
  String get treatmentTimesMore => 'Повече';

  @override
  String treatmentTimesOneMore(int count) {
    return '$count и още един';
  }

  @override
  String get treatmentTimesNone => 'Без час';

  @override
  String get treatmentTimesMissing => 'Изберете колко пъти на ден.';

  @override
  String get treatmentTime => 'Час';

  @override
  String treatmentTimeOf(int number) {
    return 'Прием $number, час';
  }

  @override
  String get treatmentTimeMissing => 'Попълнете часа на всеки прием.';

  @override
  String get treatmentTimeRepeated => 'Два приема са в един и същи час.';

  @override
  String get treatmentSameAmount => 'Количеството еднакво ли е всеки път?';

  @override
  String get treatmentDifferentAmount => 'Не, различно';

  @override
  String get treatmentSameAmountMissing =>
      'Изберете дали количеството е еднакво всеки път.';

  @override
  String treatmentAmountOf(int number) {
    return 'Количество $number';
  }

  @override
  String get treatmentAmountEachMissing =>
      'Попълнете количеството за всеки прием.';

  @override
  String get treatmentDays => 'В кои дни?';

  @override
  String get treatmentDaysEvery => 'Всеки ден';

  @override
  String get treatmentDaysChosen => 'В избрани дни';

  @override
  String get treatmentDaysQuestion => 'Изберете всеки ден или избрани дни.';

  @override
  String get treatmentDaysMissing => 'Изберете поне един ден.';

  @override
  String get treatmentWeekdays => 'пн вт ср чт пт сб нд';

  @override
  String get treatmentTimeAdd => 'Добави час';

  @override
  String treatmentTimeRemove(String time) {
    return 'Махни $time';
  }

  @override
  String get treatmentRemind => 'Да напомня ли в тези часове?';

  @override
  String get treatmentPrescribedBy => 'Кой го е предписал и кога';

  @override
  String get treatmentKeepGoing => 'Лекарят каза да не се спира внезапно';

  @override
  String get treatmentDiscussed => 'Обсъдено ли е с лекар и кога';

  @override
  String get treatmentTellDoctor =>
      'Кажете на лекаря за всяко масло и добавка: някои влияят на лекарствата.';

  @override
  String get treatmentStartedOn => 'Започнато на';

  @override
  String get treatmentStartedHint => 'Ако не помните, оставете празно.';

  @override
  String get treatmentChooseWhen => 'Изберете кога се дава.';

  @override
  String get treatmentChooseWhat => 'Изберете какво е.';

  @override
  String get treatmentNameMissing => 'Попълнете името.';

  @override
  String get treatmentAmountMissing => 'Попълнете количеството.';

  @override
  String get treatmentUnitMissing => 'Изберете мярката.';

  @override
  String get treatmentFlowMissing => 'Попълнете дебита.';

  @override
  String get treatmentMinutesMissing => 'Попълнете минутите.';

  @override
  String get treatmentNumberInvalid =>
      'Напишете число. Може с десетична запетая или точка.';

  @override
  String treatmentAmbiguous(String number) {
    return '„$number“ се чете по два начина. Кое е вярното?';
  }

  @override
  String get treatmentChangeQuestion => 'Какво се случи?';

  @override
  String get treatmentChangeReal => 'Лечението се промени';

  @override
  String get treatmentChangeRealHint => 'остава в историята';

  @override
  String get treatmentChangeFix => 'Поправям грешка';

  @override
  String get treatmentChangeFixHint => 'никога не е било така';

  @override
  String get treatmentChangeMissing =>
      'Изберете дали лечението се е променило, или поправяте грешка.';

  @override
  String treatmentFixSince(String date) {
    return 'Поправката важи от $date, последната промяна на режима. По-ранните дни остават, както са.';
  }

  @override
  String get treatmentFixAll => 'Поправката важи от самото начало.';

  @override
  String treatmentFixMarksTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count приема са отбелязани със старото количество',
      one: '1 прием е отбелязан със старото количество',
    );
    return '$_temp0';
  }

  @override
  String get treatmentFixMarksBody => 'Да се поправи ли и записаното за тях?';

  @override
  String get treatmentFixMarksYes => 'Поправи и тях';

  @override
  String get treatmentFixMarksNo => 'Остави ги, както са записани';

  @override
  String treatmentPastTitle(int count, String from, String to, String old) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'От $from до $to има $count приема, отбелязани с $old',
      one: 'От $from до $to има 1 прием, отбелязан с $old',
    );
    return '$_temp0';
  }

  @override
  String treatmentPastBody(String now) {
    return 'С $now ли са дадени?';
  }

  @override
  String get treatmentPastAll => 'Да, всички с новата';

  @override
  String get treatmentPastNone => 'Не, със старата';

  @override
  String get treatmentPastSome => 'Не всички';

  @override
  String treatmentPastAidTitle(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'От $from до $to при пристъп е дадено $count пъти',
      one: 'От $from до $to при пристъп е дадено веднъж',
    );
    return '$_temp0';
  }

  @override
  String treatmentTodayAidTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Днес при пристъп вече е дадено $count пъти',
      one: 'Днес при пристъп вече е дадено веднъж',
    );
    return '$_temp0';
  }

  @override
  String treatmentPastAidRecorded(String old) {
    return 'Записано е с: $old.';
  }

  @override
  String get treatmentPastAidKept =>
      'Въведеното от Вас количество не се променя.';

  @override
  String treatmentPastAidChoose(String now) {
    return 'Кое е дадено с $now?';
  }

  @override
  String treatmentFixAidTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Помощ при пристъп е записана $count пъти със старата доза или концентрация',
      one: 'Помощ при пристъп е записана веднъж със старата доза или концентрация',
    );
    return '$_temp0';
  }

  @override
  String get treatmentChangeFrom => 'Промяната важи от';

  @override
  String treatmentMarkedTitle(String date) {
    return 'На $date вече има отбелязан прием';
  }

  @override
  String get treatmentMarkedBody =>
      'От кога важи промяната? Вече отбелязаното пази количеството, с което е отбелязано. Ако часът е нов и изберете по-ранната дата, отметките се местят в него.';

  @override
  String treatmentMoveTitle(String time) {
    return 'Отметките от $time';
  }

  @override
  String get treatmentMoveBody =>
      'Сменени са няколко часа. Кой нов час е същият прием?';

  @override
  String treatmentMoveTo(String time) {
    return 'Сега е $time';
  }

  @override
  String treatmentMoveStay(String time) {
    return 'Да останат в $time';
  }

  @override
  String treatmentFromDay(String date) {
    return 'От $date';
  }

  @override
  String get treatmentReason => 'Причина, по желание';

  @override
  String get treatmentDateMissing => 'Изберете дата.';

  @override
  String get treatmentSaved => 'Записано.';

  @override
  String treatmentSavedDose(String what) {
    return 'Записано: $what.';
  }

  @override
  String treatmentDoseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count приема',
      one: '1 прием',
    );
    return '$_temp0';
  }

  @override
  String get treatmentStopTitle => 'Спиране';

  @override
  String get treatmentStopNotice => 'Преди спиране';

  @override
  String get treatmentStopNoticeBody =>
      'говорете с лекаря. При някои лекарства внезапното спиране е рисково.';

  @override
  String get treatmentStopFrom => 'Първи ден без него';

  @override
  String get treatmentStop => 'Спряно е от тази дата';

  @override
  String get treatmentStopSaved => 'Спирането е записано.';

  @override
  String get treatmentStopMistake => 'Не е спирано, беше грешка';

  @override
  String get treatmentResumeTitle => 'Започва отново';

  @override
  String get treatmentResumeHint =>
      'Прекъсването остава в записите. Продължава с попълненото по-горе.';

  @override
  String get treatmentResumeFrom => 'Започва отново от';

  @override
  String get treatmentResume => 'Започва отново от тази дата';

  @override
  String treatmentContinuesFrom(String date) {
    return 'Започнато отново от $date.';
  }

  @override
  String get treatmentHistoryHint =>
      'Старата доза остава в историята, а промяната се вижда на времевата линия. Вече записаните пристъпи пазят дозата, която е била дадена тогава.';

  @override
  String get treatmentDelete => 'Добавено е по грешка, изтрий';

  @override
  String treatmentDeleteTitle(String name) {
    return 'Изтриване на $name?';
  }

  @override
  String get treatmentDeleteBody =>
      'Ще изчезне заедно с историята си. Ако наистина е давано, вместо това отбележете спиране.';

  @override
  String get treatmentDeleteUsed =>
      'За това има записани приеми, помощ при пристъп или прояви и не може да се изтрие. Отбележете спиране.';

  @override
  String get treatmentDeleted => 'Изтрито.';

  @override
  String get treatmentIntakes => 'Лекарства и добавки';

  @override
  String get treatmentIntakesToday => 'Лекарства и добавки днес';

  @override
  String get treatmentHourGiven => 'Всички дадени';

  @override
  String treatmentDoseOf(int number, int total) {
    return 'прием $number от $total';
  }

  @override
  String get treatmentIntakesOpen => 'Приеми по дни';

  @override
  String treatmentIntakesTitle(String name) {
    return 'Приеми: $name';
  }

  @override
  String get treatmentIntakesEmpty => 'За този ден няма нищо в плана.';

  @override
  String get treatmentIntakesHint =>
      'Прием без отметка остава „няма запис“, а не „пропуснат“.';

  @override
  String get treatmentNoRecord => 'Няма запис';

  @override
  String treatmentLateDoses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Снощи: $count приема без отметка',
      one: 'Снощи: 1 прием без отметка',
    );
    return '$_temp0';
  }

  @override
  String treatmentMarkedByTwo(String marks) {
    return 'отбелязано от двама: $marks';
  }

  @override
  String get treatmentOtherStatus => 'Друго';

  @override
  String get treatmentAllGiven => 'Всичко е дадено';

  @override
  String get treatmentAllGivenSoFar => 'Всичко дотук е дадено';

  @override
  String get treatmentPreviousDay => 'Предишен ден';

  @override
  String get treatmentNextDay => 'Следващ ден';

  @override
  String treatmentPlanned(String value) {
    return 'По плана: $value';
  }

  @override
  String get treatmentStatusMissing => 'Изберете какво стана.';

  @override
  String get treatmentActualTime => 'Реален час, по желание';

  @override
  String get treatmentActualDay => 'Ден на реалния час';

  @override
  String treatmentWhichDay(String time) {
    return '$time в кой ден е било?';
  }

  @override
  String treatmentSameDayAt(String date) {
    return 'Същия ден, $date';
  }

  @override
  String treatmentNextDayAt(String date) {
    return 'На следващия ден, $date';
  }

  @override
  String get treatmentActualAmount => 'Реално количество, по желание';

  @override
  String get treatmentActualHint =>
      'Ако сте дали различно количество, записва се реално даденото, а планът остава.';

  @override
  String treatmentActualAt(String time) {
    return 'в $time';
  }

  @override
  String get treatmentTimeAhead => 'Този час още не е дошъл.';

  @override
  String treatmentAheadTitle(String time) {
    return '$time още не е дошъл';
  }

  @override
  String get treatmentAheadBody =>
      'Отбележете сега само ако вече е дадено или решено.';

  @override
  String get treatmentAheadConfirm => 'Отбележи';

  @override
  String treatmentMarkedByOther(String who) {
    return 'Отбелязано от $who. Тази отметка се маха от телефона, на който е направена; тук можете да запишете своя.';
  }

  @override
  String get treatmentOtherParent => 'друг телефон';

  @override
  String get treatmentThisPhone => 'този телефон';

  @override
  String get treatmentOtherPhone => 'друг телефон';

  @override
  String get treatmentClearMark => 'Махни отметката';

  @override
  String get treatmentCleared => 'Отметката е махната. Няма запис.';

  @override
  String reportsTitle(String name) {
    return 'Справки: $name';
  }

  @override
  String get reportsTabCalendar => 'Календар';

  @override
  String get reportsTabTimeline => 'Времева линия';

  @override
  String get reportsTabFactors => 'Фактори';

  @override
  String get reportsDoctorReport => 'Отчет за лекаря';

  @override
  String get reportsModeLabel => 'Какво да се покаже';

  @override
  String get reportsModeEpisodes => 'Пристъпи';

  @override
  String get reportsPreviousMonth => 'Предишен месец';

  @override
  String get reportsNextMonth => 'Следващ месец';

  @override
  String reportsChooseMonth(String month) {
    return 'Избор на месец, сега $month';
  }

  @override
  String reportsCellHours(String date, String hours) {
    return '$date: $hours в пристъп';
  }

  @override
  String reportsCellAtLeast(String date, String hours) {
    return '$date: поне $hours в пристъп';
  }

  @override
  String reportsCellNoEpisode(String date) {
    return '$date: без пристъп, отбелязано изрично';
  }

  @override
  String reportsCellUnconfirmed(String date) {
    return '$date: няма записан пристъп, но не е потвърдено';
  }

  @override
  String reportsCellNoData(String date) {
    return '$date: няма данни';
  }

  @override
  String get reportsLegendZero => '0 ч';

  @override
  String get reportsLegendUnder1 => 'под 1 ч';

  @override
  String get reportsLegend1to3 => '1–3 ч';

  @override
  String get reportsLegend3to6 => '3–6 ч';

  @override
  String get reportsLegendOver6 => 'над 6 ч';

  @override
  String get reportsFilledDays => 'попълнени дни';

  @override
  String get reportsDaysWithEpisode => 'дни с пристъп';

  @override
  String get reportsDaysWithoutEpisode => 'дни без пристъп';

  @override
  String reportsEpisodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'пристъпа',
      one: 'пристъп',
    );
    return '$_temp0';
  }

  @override
  String get reportsHoursTotal => 'в пристъп';

  @override
  String get reportsHoursLongest => 'най-дълъг известен';

  @override
  String reportsEpisodesWithAid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'пристъпа с дадена помощ',
      one: 'пристъп с дадена помощ',
    );
    return '$_temp0';
  }

  @override
  String reportsUnclearDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'В още $count попълнени дни няма записан пристъп, но не е потвърдено, че е нямало.',
      one: 'В още 1 попълнен ден няма записан пристъп, но не е потвърдено, че е нямало.',
    );
    return '$_temp0';
  }

  @override
  String get reportsStatesTitle => 'Състояние извън пристъпите';

  @override
  String reportsStateDays(int count, int total) {
    return '$count от $total дни';
  }

  @override
  String reportsStateWithoutEpisode(int count) {
    return 'в $count от тях не е имало нито един пристъп';
  }

  @override
  String get reportsChartTitle => 'Пристъпи и състояние по дни';

  @override
  String get reportsChartHint => 'Докоснете графиката, за да видите ден.';

  @override
  String reportsChartDescription(String period) {
    return 'Часове плегия и дистония и състоянието извън пристъпите за всеки ден, $period.';
  }

  @override
  String reportsChartNoDataDays(int count, int total) {
    return 'Няма данни за $count от $total дни.';
  }

  @override
  String get reportsChartEarlier => 'По-ранен период';

  @override
  String get reportsChartLater => 'По-късен период';

  @override
  String get reportsChartIllness => 'Болест';

  @override
  String get reportsChartTravel => 'Пътуване';

  @override
  String get reportsLegendSeizure => 'гърч';

  @override
  String get reportsLegendOtherType => 'друг вид';

  @override
  String get reportsLegendChange => '1, 2: промяна в лечението';

  @override
  String get reportsOpenDay => 'Отвори деня';

  @override
  String reportsPeriodRange(String from, String to) {
    return 'от $from до $to';
  }

  @override
  String get reportsChangesTitle => 'Промени в лечението';

  @override
  String get reportsChangesNone =>
      'За този период няма записани промени в лечението.';

  @override
  String reportsChangeFromTo(String before, String after) {
    return 'от $before на $after';
  }

  @override
  String get reportsChangeUnknownItem => 'лечение';

  @override
  String reportsComparisonTitle(String date) {
    return 'Записано преди и след $date';
  }

  @override
  String get reportsBefore => 'преди';

  @override
  String get reportsAfter => 'след';

  @override
  String get reportsRowDays => 'Дни в периода';

  @override
  String get reportsRowFilled => 'Попълнени дни';

  @override
  String get reportsRowWithEpisode => 'Дни с пристъп';

  @override
  String get reportsRowEpisodes => 'Брой пристъпи';

  @override
  String get reportsRowWithAid => 'Пристъпи с дадена помощ';

  @override
  String get reportsRowMissed => 'Дни с пропуснат прием';

  @override
  String reportsRowState(String state) {
    return '$state, дни';
  }

  @override
  String get reportsRowIllness => 'Дни с болест';

  @override
  String get reportsRowTravel => 'Дни с пътуване';

  @override
  String get reportsComparisonStates =>
      'Слабостта, сковаността и пропуснатите приеми са от дните, за които има отговор за тях.';

  @override
  String reportsComparisonBeforeShort(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Преди промяната има само $days дни, по-малко от 4 седмици.',
      one: 'Преди промяната има само 1 ден, по-малко от 4 седмици.',
      zero: 'Преди промяната няма записани дни.',
    );
    return '$_temp0';
  }

  @override
  String reportsComparisonAfterShort(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'След промяната има само $days дни, по-малко от 4 седмици.',
      one: 'След промяната има само 1 ден, по-малко от 4 седмици.',
    );
    return '$_temp0';
  }

  @override
  String get reportsComparisonNoneAfter =>
      'След промяната още няма изминал цял ден.';

  @override
  String get reportsComparisonNote =>
      'Пристъпите се колебаят и сами. Тези числа не показват дали лекарството помага. Обсъдете ги с лекаря.';

  @override
  String get reportsFactorsIntro => 'Какво се е случвало в едни и същи дни.';

  @override
  String get reportsFactorsNoCause => 'Това не показва причина.';

  @override
  String get reportsOutcomeEpisode => 'пристъп';

  @override
  String get reportsOutcomeWeakness => 'слабост';

  @override
  String get reportsOutcomeStiffness => 'скованост';

  @override
  String reportsFactorWith(String outcome, int hits, int days) {
    return 'В дните с това: $outcome в $hits от $days';
  }

  @override
  String reportsFactorWithout(String outcome, int hits, int days) {
    return 'В останалите дни: $outcome в $hits от $days';
  }

  @override
  String reportsFactorsNote(int days) {
    return 'Броят се само попълнените дни. Фактори с по-малко от $days дни не се показват.';
  }

  @override
  String get reportsFactorsEmpty => 'Няма фактор за показване в този период';

  @override
  String get reportsPeriodLabel => 'Период';

  @override
  String get reportsPeriod4Weeks => '4 седмици';

  @override
  String get reportsPeriod12Weeks => '12 седмици';

  @override
  String get reportsPeriod6Months => '6 месеца';

  @override
  String get reportsPeriodYear => '1 година';

  @override
  String get reportsFrom => 'От';

  @override
  String get reportsTo => 'До';

  @override
  String reportsReportHeading(String name, String age) {
    return '$name, $age, алтернираща хемиплегия (AHC)';
  }

  @override
  String reportsReportPeriod(String from, String to) {
    return 'Период: от $from до $to. Записано у дома.';
  }

  @override
  String get reportsReportTitle => 'AHC дневник: отчет за лекаря';

  @override
  String reportsReportFooter(String date) {
    return 'Домашен дневник. Не е медицинска оценка. Създадено на $date.';
  }

  @override
  String reportsReportPage(int page, int total) {
    return 'Страница $page от $total';
  }

  @override
  String get reportsReportEmpty => 'За този период няма записи';

  @override
  String get reportsColumnType => 'Вид';

  @override
  String get reportsColumnCount => 'Брой';

  @override
  String get reportsColumnMedian => 'Медиана';

  @override
  String get reportsColumnTotal => 'Общо';

  @override
  String get reportsColumnTimes => 'пъти';

  @override
  String get reportsColumnMinutes => 'време до даване, медиана';

  @override
  String get reportsTypesTitle => 'Пристъпи по вид';

  @override
  String get reportsTypesNote =>
      'Пристъпът се брои в деня на началото. Общото време е само за периода, а застъпените минути се броят веднъж.';

  @override
  String reportsBilateral(int count, int total) {
    return 'Двустранни: $count от $total с отбелязана ръка или крак.';
  }

  @override
  String reportsEndUnknown(int count) {
    return 'С неизвестен край: $count. Не влизат в медианата и в „до 30 мин“.';
  }

  @override
  String reportsWithin30(int count, int total) {
    return 'Свършили до 30 мин: $count от $total с известен край.';
  }

  @override
  String reportsLongest(String duration) {
    return 'Най-дълъг с известна продължителност: $duration.';
  }

  @override
  String reportsWithAid(int count, int total) {
    return 'С дадена помощ: $count от $total.';
  }

  @override
  String reportsStartNotSeen(int count, int total) {
    return 'С приблизителен час на началото или края: $count от $total.';
  }

  @override
  String get reportsAidTitle => 'Помощ при пристъп';

  @override
  String get reportsAidNone => 'Няма записана помощ.';

  @override
  String get reportsLegendUnclear => 'няма записан пристъп, не е потвърдено';

  @override
  String reportsDoses(int given, int missed, int unmarked, int due) {
    return 'дадени $given, пропуснати $missed, без запис $unmarked от $due дължими';
  }

  @override
  String reportsDosesOther(int count) {
    return 'частично, повърнати или неясни: $count';
  }

  @override
  String reportsDosesOffPlan(int count) {
    return 'извън плана: $count';
  }

  @override
  String reportsDosesDiffer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'за $count приема двамата са отбелязали различно, брои се по-новото',
      one: 'за 1 прием двамата са отбелязали различно, брои се по-новото',
    );
    return '$_temp0';
  }

  @override
  String reportsOtherMark(String text) {
    return 'другият запис: $text';
  }

  @override
  String get reportsMarkedDetails =>
      'отбелязано от двамата, с различна доза, количество или час';

  @override
  String get reportsMarkedByTwo => 'отбелязано от двамата';

  @override
  String get reportsMarkedDiffers =>
      'двамата са отбелязали различно, показано е по-новото';

  @override
  String get reportsAnsweredDiffers => 'двамата са отговорили различно';

  @override
  String reportsComparisonOther(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В този период има и други промени: $list.',
      one: 'В този период има и друга промяна: $list.',
    );
    return '$_temp0';
  }

  @override
  String get reportsComparisonFactors =>
      'Болестта и пътуването се броят само когато са отбелязани. Без отметка не значи, че не е имало.';

  @override
  String get reportsFactorsMissing =>
      'Попълнен ден без отметка за фактора се брои в останалите дни. Без отметка не значи, че го е нямало.';

  @override
  String reportsFactorsUnclear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'За $count от попълнените дни не е потвърдено, че е нямало пристъп. Броят се като дни без записан пристъп.',
      one: 'За 1 от попълнените дни не е потвърдено, че е нямало пристъп. Брои се като ден без записан пристъп.',
    );
    return '$_temp0';
  }

  @override
  String reportsReportFooterPatient(String archive, String date) {
    return 'Домашен дневник. Не е медицинска оценка. Данни към $archive, отпечатано на $date.';
  }

  @override
  String get reportsTreatmentTitle =>
      'Постоянно лечение и добавки, по записите в дневника';

  @override
  String get reportsTreatmentNoRecord => 'няма отбелязани приеми';

  @override
  String reportsDoseStrength(String value) {
    return 'концентрация $value';
  }

  @override
  String reportsTreatmentFrom(String date) {
    return 'от $date';
  }

  @override
  String reportsTreatmentAgain(String date) {
    return 'започнато отново на $date';
  }

  @override
  String reportsSeries(int records, int episodes) {
    String _temp0 = intl.Intl.pluralLogic(
      records,
      locale: localeName,
      other:
          'Серии от кратки пристъпи: $records записа, всеки се брои за един, а в тях са общо около $episodes пристъпа.',
      one:
          'Серия от кратки пристъпи: 1 запис, брои се за един, а в него са около $episodes пристъпа.',
    );
    return '$_temp0';
  }

  @override
  String reportsInParts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count пристъпа са записани на части, отбелязани като един; траят, колкото частите им заедно.',
      one: '1 пристъп е записан на части, отбелязани като един; трае, колкото частите му заедно.',
    );
    return '$_temp0';
  }

  @override
  String reportsOwnTypes(String list) {
    return 'В „Друго“: $list.';
  }

  @override
  String reportsRecurrenceContinued(int count) {
    return 'Следващи части на същия пристъп, които тук не се броят: $count.';
  }

  @override
  String reportsPart(int number, int total) {
    return 'част $number от $total на същия пристъп';
  }

  @override
  String get reportsMoreTitle => 'Още за пристъпите';

  @override
  String reportsRecurrence(int count, int total) {
    return 'Започнали до 2 часа след края на предишния: $count от $total, за които краят на предишния се знае.';
  }

  @override
  String reportsRecurrenceOverlap(int count) {
    return 'Започнали, докато друг още е траел: $count.';
  }

  @override
  String reportsRecurrenceUnknown(int count) {
    return 'Краят на предишния не се знае: $count.';
  }

  @override
  String reportsDurationsTitle(int count) {
    return 'Пристъпи по времетраене: $count';
  }

  @override
  String get reportsColumnDuration => 'Продължителност';

  @override
  String get reportsBandUpTo1 => 'до 1 ч';

  @override
  String get reportsBandUpTo6 => 'над 1 до 6 ч';

  @override
  String get reportsBandUpTo12 => 'над 6 до 12 ч';

  @override
  String get reportsBandUpTo24 => 'над 12 до 24 ч';

  @override
  String get reportsBandOver24 => 'над 24 ч';

  @override
  String get reportsBandOpen => 'още трае';

  @override
  String get reportsSidesTitle => 'Плегия и дистония по страна';

  @override
  String get reportsColumnSide => 'Страна';

  @override
  String get reportsSideUnmarked => 'страната не е отбелязана';

  @override
  String get reportsSidesNote =>
      'Пристъп със смяна на страната е и в двата реда. Часовете са само за периода и включват и пристъпи, започнали преди него.';

  @override
  String reportsMeasures(String kind, int count) {
    return '$kind: $count измервания';
  }

  @override
  String reportsMeasuresRange(
    String low,
    String high,
    String first,
    String last,
  ) {
    return 'от $low до $high; първо $first, последно $last';
  }

  @override
  String reportsMixedTypes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count от пристъпите на части са с части от различен вид: броят се при вида на първата, а часовете на всяка част са при нейния вид.',
      one: '1 от пристъпите на части е с части от различен вид: брои се при вида на първата, а часовете на всяка част са при нейния вид.',
    );
    return '$_temp0';
  }

  @override
  String get reportsNoDiaryYet => 'Още няма дневни записи.';

  @override
  String reportsCountedSince(String date) {
    return 'Дневникът започва на $date. Дните преди това не се броят.';
  }

  @override
  String reportsStartedNoEnd(String start) {
    return 'започнала на $start, край не е записан';
  }

  @override
  String get reportsAnswersDayTitle => 'Отговори за дните';

  @override
  String get reportsAnswersEpisodeTitle => 'Отговори за пристъпите';

  @override
  String reportsAnswersDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'отговорено за $count дни',
      one: 'отговорено за 1 ден',
    );
    return '$_temp0';
  }

  @override
  String reportsAnswersEpisodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'отговорено за $count пристъпа',
      one: 'отговорено за 1 пристъп',
    );
    return '$_temp0';
  }

  @override
  String reportsAnswerTotal(int count) {
    return 'общо $count';
  }

  @override
  String get reportsAnswerBefore => 'Преди пристъпа';

  @override
  String get reportsAnswerEnding => 'Как е свършил';

  @override
  String get reportsAnswerSeizure => 'Гърч, по преценка у дома';

  @override
  String get reportsDetailsNoCause => 'Това не показва от какво е.';

  @override
  String get reportsDetailsNote =>
      'Какво е записано в дневника и кога. Това не показва от какво е.';

  @override
  String reportsTreatmentCountedFrom(String date) {
    return 'начална дата не е посочена; брои се от първата отметка, $date';
  }

  @override
  String get reportsTreatmentNoStart => 'начална дата не е посочена';

  @override
  String get reportsUnprintable =>
      'Знаци, които не могат да се отпечатат, са показани като [?].';

  @override
  String reportsTreatmentUntil(String date) {
    return 'до $date';
  }

  @override
  String get reportsTreatmentNone => 'Няма записано постоянно лечение.';

  @override
  String get reportsPrint => 'Печат или запазване като PDF';

  @override
  String get reportsShare => 'Сподели PDF файла';

  @override
  String get reportsPrintHint =>
      'Отваря се прозорецът за печат на телефона. Оттам се избира принтер или „Запази като PDF“. Файлът се създава на самия телефон, без интернет.';

  @override
  String get reportsShareWarning =>
      'PDF файлът е без парола. Който го получи, вижда името и записите.';

  @override
  String get reportsOutputError =>
      'Отчетът не можа да се създаде. Опитайте пак.';

  @override
  String get reportsOtherFormats => 'Други формати';

  @override
  String get reportsDayLanes => 'Денонощието';

  @override
  String get reportsDifferingTitle => 'Дни с различни отговори';

  @override
  String get reportsDifferingNote =>
      'При различни отговори в броя за деня влиза първият.';

  @override
  String get reportsDayStatus => 'Отговор за пристъпите';

  @override
  String get reportsDayStatusOpen => 'Няма отговор';

  @override
  String get reportsDayNoneConfirmed => 'Нямаше пристъпи, отбелязано изрично.';

  @override
  String get reportsDayNoneRecorded =>
      'Няма записани пристъпи. Това не значи, че не е имало.';

  @override
  String get reportsDayNoData => 'Няма данни за пристъпи в този ден';

  @override
  String get reportsDayNoDataBody =>
      'Не се брои нито като ден с пристъп, нито като ден без пристъп.';

  @override
  String get reportsDayRememberNone => 'Помня: нямаше пристъпи';

  @override
  String get reportsDayLeave => 'Ако не помните, оставете го така.';

  @override
  String get reportsDayMarked => 'Отбелязано: в този ден нямаше пристъпи.';

  @override
  String get reportsDayTitle => 'Денят';

  @override
  String get reportsDayOverall => 'Спрямо обичайното';

  @override
  String get reportsDayWalking => 'Ходене';

  @override
  String get reportsDaySpeech => 'Говор';

  @override
  String get reportsDayEating => 'Хранене';

  @override
  String get reportsDayMood => 'Настроение';

  @override
  String get reportsDaySleep => 'Сън';

  @override
  String reportsDaySleepHours(String hours) {
    return '$hours ч';
  }

  @override
  String get reportsDayAwakenings => 'Събуждания';

  @override
  String get reportsDayFactors => 'Фактори';

  @override
  String get reportsDayNothing => 'нищо отбелязано';

  @override
  String get reportsDayNote => 'Бележка';

  @override
  String get reportsDayIntakes => 'Лекарства и добавки';

  @override
  String get reportsDayEdit => 'Попълни или промени деня';

  @override
  String reportsEpisodeSince(String date, String time) {
    return 'от $date, $time';
  }

  @override
  String reportsEpisodeAbout(String time) {
    return 'около $time';
  }

  @override
  String reportsEpisodeFound(String time) {
    return 'заварен в $time';
  }

  @override
  String get videoTitle => 'Видео';

  @override
  String get videoListTitle => 'Видеа';

  @override
  String get videoRecordTitle => 'Видео';

  @override
  String get videoStart => 'Започни снимането';

  @override
  String get videoStop => 'Спри и запази';

  @override
  String videoRecording(String time, String limit) {
    return 'Снима се: $time от най-много $limit';
  }

  @override
  String get videoGuideFirst =>
      'Първо е безопасността. Снимайте само ако е безопасно.';

  @override
  String get videoGuideFrame =>
      'Отдръпнете се малко, за да се вижда цялото тяло. Говорете по време на записа, за да личи реакцията.';

  @override
  String get videoGuideStored =>
      'Видеото се пази в приложението, шифровано, и не влиза в галерията. В архив влиза само ако изберете.';

  @override
  String get videoPicture => 'Какво вижда камерата';

  @override
  String get videoSaving => 'Видеото се записва';

  @override
  String get videoSavingBody =>
      'Шифрова се. Не затваряйте приложението за момент.';

  @override
  String get videoSaved => 'Видеото е запазено, само в приложението.';

  @override
  String get videoSaveError => 'Заснетото не можа да се запише на телефона.';

  @override
  String videoLittleSpace(String limit) {
    return 'Малко свободно място: може да снимате най-много $limit.';
  }

  @override
  String get videoNoSpace => 'Няма достатъчно свободно място за видео.';

  @override
  String get videoNoSpaceBody =>
      'Освободете място на телефона и опитайте пак. Часовникът на пристъпа продължава.';

  @override
  String get videoDenied => 'Приложението няма достъп до камерата.';

  @override
  String get videoDeniedBody =>
      'Разрешете го от настройките на телефона, ако искате да снимате. Всичко останало работи и без това.';

  @override
  String get videoNoCamera => 'Камерата не тръгна.';

  @override
  String get videoNoCameraBody =>
      'Може да я ползва друго приложение. Часовникът на пристъпа продължава.';

  @override
  String get videoTryAgain => 'Опитай пак';

  @override
  String get videoOpening => 'Видеото се отваря…';

  @override
  String get videoPlay => 'Пусни';

  @override
  String get videoPause => 'Пауза';

  @override
  String get videoMissing => 'Файлът не е на този телефон.';

  @override
  String get videoNoKey => 'Видеото не може да се отключи на този телефон.';

  @override
  String get videoDamaged =>
      'Видеото не може да се пусне: файлът е повреден или е заключен с ключ, който вече не е на този телефон.';

  @override
  String get videoGone => 'Това видео е изтрито.';

  @override
  String videoMegabytes(String size) {
    return '$size МБ';
  }

  @override
  String videoLengthLabel(String time) {
    return 'дължина $time';
  }

  @override
  String get videoDelete => 'Изтрий видеото';

  @override
  String videoDeleteOne(String time) {
    return 'Изтрий видеото от $time';
  }

  @override
  String get videoDeleteTitle => 'Да се изтрие ли видеото?';

  @override
  String get videoDeleteBody =>
      'Ще се изтрие завинаги от този телефон. Пристъпът остава. Ако видеото е и на друг телефон, копието там се пази: когато там се внесе Ваш архив, приложението пита дали да го изтрие.';

  @override
  String get videoDeleted => 'Видеото е изтрито.';

  @override
  String get videoInArchive => 'Включи видеата и снимките';

  @override
  String videoInArchiveHint(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count видеа и снимки',
      one: '1 видео или снимка',
    );
    return '$_temp0, $size. Архивът става по-голям и изпращането може да се забави.';
  }

  @override
  String get videoFromArchive => 'Внеси видеата и снимките';

  @override
  String videoFromArchiveHint(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count видеа и снимки',
      one: '1 видео или снимка',
    );
    return '$_temp0, $size на този телефон.';
  }

  @override
  String videoFromArchiveFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count видеа и снимки не са внесени',
      one: '1 видео или снимка не е внесено',
    );
    return '$_temp0. Внесете същия файл пак, за да опитате отново.';
  }

  @override
  String get videoFromArchiveSpace =>
      'Няма достатъчно свободно място за видеата и снимките. Записите може да се внесат и без тях.';

  @override
  String get detailsTitle => 'Подробности';

  @override
  String detailsTitleFor(String name) {
    return 'Подробности: $name';
  }

  @override
  String get detailsMoreHint => 'странични ефекти, измервания, прегледи';

  @override
  String detailsForChild(String name) {
    return 'За $name';
  }

  @override
  String get detailsGroupRecords => 'Прояви и събития';

  @override
  String get detailsGroupMeasurements => 'Измервания';

  @override
  String get detailsGroupDaily => 'В дневния запис';

  @override
  String get detailsGroupEpisode => 'При пристъп';

  @override
  String get detailsEpisodeResponds => 'Реагира ли';

  @override
  String get detailsEpisodeColourChange => 'Промяна в цвета';

  @override
  String get detailsEpisodeBreathingPause => 'Пауза в дишането';

  @override
  String get detailsEpisodeStridor => 'Свистене при вдишване (стридор)';

  @override
  String get detailsEpisodeSwallowing => 'Трудно гълтане';

  @override
  String get detailsEpisodeOwnType => 'Свой вид пристъп';

  @override
  String get detailsEpisodeSeries => 'Серия от кратки пристъпи';

  @override
  String get detailsEpisodeContinuation => 'Продължение след сън';

  @override
  String get detailsEpisodePlace => 'Къде се случи';

  @override
  String get detailsEpisodeDoctorConfirmed =>
      'Според лекар или ЕЕГ гърч ли беше?';

  @override
  String get detailsEpisodeBackToUsual => 'Върна ли се към обичайното';

  @override
  String get detailsSymptom => 'Прояви и странични ефекти';

  @override
  String get detailsSymptomHint => 'какво, от кога до кога и колко силно';

  @override
  String get detailsSkill => 'Умения';

  @override
  String get detailsSkillHint => 'ново или загубено умение, с дата';

  @override
  String get detailsProcedure => 'Процедури и анестезия';

  @override
  String get detailsProcedureHint => 'с усложненията, ако е имало';

  @override
  String get detailsTest => 'ЕКГ и ЕЕГ';

  @override
  String get detailsTestHint => 'дата и какво е казал лекарят';

  @override
  String get detailsVisit => 'Посещения при лекар';

  @override
  String get detailsVisitHint => 'при кого и какво е казано';

  @override
  String get detailsPhoto => 'Снимка на опаковката или етикета';

  @override
  String get detailsPhotoHint => 'към всеки продукт от лечението';

  @override
  String get detailsSaturationHint => 'кислород в кръвта, ако имате уред';

  @override
  String get detailsFatigue => 'Умора';

  @override
  String get detailsPain => 'Болка';

  @override
  String get detailsFalls => 'Падания';

  @override
  String get detailsFallsCount => 'Падания, брой';

  @override
  String get detailsChoking => 'Задавяне';

  @override
  String get detailsChokingHint => 'при хранене, пиене или със слюнка';

  @override
  String get detailsChokingCount => 'Задавяне, брой пъти';

  @override
  String get detailsBowelMovement => 'Ходене по голяма нужда';

  @override
  String get detailsVomiting => 'Повръщане';

  @override
  String get detailsSettingsWhy =>
      'Включете само това, което Ви трябва или което лекарят е поискал. Колкото по-малко полета има, толкова по-лесно е да се попълва всеки ден и толкова по-точни остават записите.';

  @override
  String get detailsSettingsKept =>
      'Изборът е отделен за всеки профил. Ако изключите поле, записаното в него остава.';

  @override
  String get detailsSettingsHint =>
      'Допълнителни полета, отделно за всеки профил. По подразбиране са скрити, за да остане записването кратко.';

  @override
  String detailsSettingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'включени са $count',
      one: 'включено е 1',
      zero: 'нищо не е включено',
    );
    return '$_temp0';
  }

  @override
  String get detailsGroupTreatment => 'При лечението';

  @override
  String get detailsForm => 'Лекарствена форма';

  @override
  String get detailsFormOptions =>
      'таблетки; капсули; капки; разтвор; масло; прах';

  @override
  String get detailsDropsPerMl => 'Капки в 1 ml, от опаковката';

  @override
  String get detailsDropsPerMlHint =>
      'Само се записва. Приложението не изчислява доза.';

  @override
  String detailsDropsIn(String count) {
    return '$count капки в 1 ml';
  }

  @override
  String detailsDropsMarks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count приема са без записани капки в 1 ml',
      one: '1 прием е без записани капки в 1 ml',
    );
    return '$_temp0';
  }

  @override
  String detailsDropsAid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Помощ при пристъп е записана $count пъти без капки в 1 ml',
      one: 'Помощ при пристъп е записана веднъж без капки в 1 ml',
    );
    return '$_temp0';
  }

  @override
  String detailsDropsQuestion(String drops) {
    return 'С $drops ли са дадени?';
  }

  @override
  String detailsWasNow(String before, String after) {
    return 'Беше: $before. Става: $after.';
  }

  @override
  String get detailsExpiresOn => 'Срок на годност';

  @override
  String get detailsMissedReason => 'Защо не е даден или не е даден цял';

  @override
  String get detailsMissedReasonOptions =>
      'забравихме; отказа; повръщаше; спеше; имаше пристъп; свърши; лекарят каза';

  @override
  String get detailsGivenBy => 'Кой даде дозата';

  @override
  String detailsGivenByShort(String name) {
    return 'даде $name';
  }

  @override
  String get detailsOxygenStop => 'Защо спря кислородът?';

  @override
  String get detailsOxygenStopHint => 'Ако е спрян по-рано от плана.';

  @override
  String get detailsOxygenStopFormer => '1=детето не търпеше маската';

  @override
  String get detailsOxygenStopOptions =>
      'пристъпът свърши; маската не се търпеше; кислородът свърши';

  @override
  String get detailsOxygenAfter => 'Какво забелязахте след кислорода?';

  @override
  String get detailsOxygenAfterOptions =>
      'суха уста или нос; дразнене на кожата; кашлица; запушен нос; гадене; промяна в дишането; сънливост; нищо не забелязах';

  @override
  String get detailsOxygenDetail => 'След кислорода';

  @override
  String get detailsOxygenDetailHint => 'защо е спрян и какво сте забелязали';

  @override
  String get detailsOxygenSafety => 'За безопасност с кислорода';

  @override
  String get detailsOxygenSafetySmoking =>
      'Никой не пуши наблизо. Без открит пламък и искри.';

  @override
  String get detailsOxygenSafetyDistance =>
      'Далеч от открит пламък, електроуреди и радиатори, на разстоянието, посочено от доставчика.';

  @override
  String get detailsOxygenSafetyGrease =>
      'Без мазни кремове, масла и вазелин по лицето и ръцете.';

  @override
  String get detailsOxygenSafetyAlarm => 'Вкъщи има работещи датчици за дим.';

  @override
  String get detailsOxygenSafetyCylinder =>
      'Бутилката е изправена, закрепена и пазена от удар.';

  @override
  String get detailsOxygenSafetySource =>
      'Напомняне по указанията на NHS за кислород вкъщи, листовката на медицинския кислород (HPRA) и указанията на London Fire Brigade. Дебитът и времето са само от Вашия лекар.';

  @override
  String detailsWeightOn(String weight, String date) {
    return '$weight, измерено на $date';
  }

  @override
  String get detailsCareSection => 'Общи данни';

  @override
  String get detailsOxygenSafetyChildren =>
      'Децата нямат достъп до оборудването.';

  @override
  String get detailsExpiresOnHint =>
      'Ако на опаковката е само месец, изберете последния му ден.';

  @override
  String get detailsLoading => 'зарежда се…';

  @override
  String get detailsWeightAdd => 'Запиши тегло';

  @override
  String get detailsUsualEpisode => 'Обичайният пристъп';

  @override
  String get detailsUsualEpisodeHint =>
      'Как започва, коя страна, колко трае и какво е различно при гърч.';

  @override
  String get detailsCalming => 'Какво успокоява';

  @override
  String get detailsCalmingHint =>
      'Например тъмнина, тишина, позната вещ, близък човек наблизо.';

  @override
  String get detailsFeeding => 'Хранене';

  @override
  String get detailsFeedingHint =>
      'През устата или със сонда, гъстота, трудно гълтане.';

  @override
  String get detailsNoneTitle => 'Още нищо не е включено';

  @override
  String get detailsNoneBody =>
      'Тук може да записвате странични ефекти, измервания, умения, процедури и прегледи. Повечето хора нямат нужда от всичко.';

  @override
  String get detailsChoose => 'Изберете какво да се показва';

  @override
  String get detailsAdd => 'Ново записване';

  @override
  String get detailsRecorded => 'Записано досега';

  @override
  String get detailsNothingRecorded => 'Още няма записано.';

  @override
  String get detailsShowMore => 'Покажи още';

  @override
  String get detailsGone => 'Този запис вече го няма.';

  @override
  String get detailsKind => 'Вид';

  @override
  String get detailsKindMissing => 'Изберете вид.';

  @override
  String get detailsDayMissing => 'Изберете дата.';

  @override
  String get detailsDayAhead => 'Тази дата още не е дошла.';

  @override
  String get detailsTimeAhead => 'Този час днес още не е дошъл.';

  @override
  String get detailsEndBeforeStart => 'Краят е преди началото.';

  @override
  String get detailsTextMissing => 'Напишете какво.';

  @override
  String detailsNumberRange(String min, String max) {
    return 'Напишете число от $min до $max.';
  }

  @override
  String get detailsOptional => 'по желание';

  @override
  String get detailsNote => 'Бележка';

  @override
  String get detailsToday => 'Днес';

  @override
  String get detailsYesterday => 'Вчера';

  @override
  String get detailsNow => 'Сега';

  @override
  String get detailsTimeOptional => 'Ако не помните часа, оставете го празен.';

  @override
  String get detailsSince => 'От кога';

  @override
  String get detailsUntil => 'До кога';

  @override
  String get detailsUntilHint =>
      'Оставете празно, ако още продължава или не знаете.';

  @override
  String get detailsSymptomWhat => 'Какво забелязахте?';

  @override
  String get detailsSkillWhat => 'Кое умение?';

  @override
  String get detailsProcedureWhat => 'Каква процедура?';

  @override
  String get detailsVisitWhat => 'При кого бяхте и какво Ви казаха?';

  @override
  String get detailsTestResult => 'Какво каза лекарят?';

  @override
  String get detailsHowStrongTitle => 'Колко силно';

  @override
  String detailsHowStrong(String grade) {
    return 'Колко силно: $grade';
  }

  @override
  String get detailsProduct => 'Към кой продукт?';

  @override
  String get detailsProductHint =>
      'По желание. Записва се Вашето наблюдение; то не значи, че продуктът е причината.';

  @override
  String detailsProductSince(String name, String date) {
    return '$name, от $date';
  }

  @override
  String detailsProductStopped(String name) {
    return '$name (спрян)';
  }

  @override
  String detailsWithProduct(String product) {
    return 'Отбелязано към: $product';
  }

  @override
  String get detailsAnaesthesia => 'Упойка или седация';

  @override
  String get detailsComplications => 'Усложнения';

  @override
  String get detailsComplicationsWhat => 'Какви усложнения?';

  @override
  String detailsLine(String label, String value) {
    return '$label: $value';
  }

  @override
  String detailsSinceNoEnd(String start) {
    return 'От $start, краят не е записан';
  }

  @override
  String detailsFromTo(String start, String end) {
    return 'От $start до $end';
  }

  @override
  String get detailsUnitPulse => 'удара в минута';

  @override
  String get detailsUnitWeight => 'кг';

  @override
  String get detailsValue => 'Стойност';

  @override
  String get detailsSaved => 'Записано.';

  @override
  String get detailsDeleted => 'Записът е изтрит.';

  @override
  String get detailsDailyTitle => 'Още за деня';

  @override
  String get detailsDailyHint =>
      'Попълнете само това, което сте забелязали. Празното остава „няма данни“.';

  @override
  String get detailsUnfilledTitle => 'Дни без отговор за пристъпите';

  @override
  String get detailsUnfilledBody =>
      'Ако си спомняте нещо, може да го добавите. Ако не, оставете ги така: в справките остават без отговор, а не „нямаше“.';

  @override
  String get detailsUnfilledNone => 'няма запис';

  @override
  String get detailsUnfilledPartly => 'има друг запис за деня';

  @override
  String get detailsHistory => 'История на поправките';

  @override
  String get detailsHistoryHint =>
      'Какво е пишело преди всяка поправка. Последната е първа.';

  @override
  String detailsHistoryImport(String who) {
    return 'При внасяне е отпаднало ($who)';
  }

  @override
  String get detailsHistoryImportDeletion => 'Изтриването на записа.';

  @override
  String get detailsHistoryImportLive =>
      'Записът, какъвто е бил преди изтриването.';

  @override
  String get detailsHistoryNone => 'Няма поправки';

  @override
  String get detailsHistoryNoneBody => 'Записът е такъв, какъвто е въведен.';

  @override
  String get detailsHistoryParent => 'Пациентът или близък';

  @override
  String get detailsHistoryBefore => 'Преди това пишеше:';

  @override
  String get detailsHistoryEmpty => 'празно';

  @override
  String get detailsHistoryUnseen =>
      'Сменено е нещо, което не се вижда на екрана.';

  @override
  String get detailsHistoryDeleted => 'Записът е изтрит.';

  @override
  String get detailsHistoryRestored => 'Записът е върнат.';

  @override
  String detailsHistoryAdded(String what) {
    return 'Добавено: $what';
  }

  @override
  String detailsHistoryRemoved(String what) {
    return 'Махнато: $what';
  }

  @override
  String detailsHistoryReturned(String what) {
    return 'Върнато: $what';
  }

  @override
  String get detailsPhotoStored =>
      'Снимките остават само в приложението, шифровани. Не влизат в галерията.';

  @override
  String get detailsPhotoTake => 'Снимай';

  @override
  String get detailsPhotoSaving => 'Записва се…';

  @override
  String get detailsPhotoGuide =>
      'Снимайте отблизо и на светло, за да се чете надписът. Името на аптечния етикет може да закриете.';

  @override
  String get detailsPhotoSaved => 'Снимката е запазена, само в приложението.';

  @override
  String get detailsPhotoDeleted => 'Снимката е изтрита.';

  @override
  String get detailsPhotoNotSaved => 'Снимката не е записана.';

  @override
  String get detailsPhotoUnreadable =>
      'Снимката не може да се отвори на този телефон.';

  @override
  String get detailsPhotoCameraBusy => 'Може да я ползва друго приложение.';

  @override
  String get doctorTitle => 'Режим за лекар';

  @override
  String get doctorMoreHint => 'няколко пациенти, само за четене';

  @override
  String get doctorIntro =>
      'Пациенти, чиито архиви са Ви изпратени. Записите им са само за четене.';

  @override
  String get doctorNone => 'Още няма пациенти';

  @override
  String get doctorNoneBody =>
      'Поискайте архив с парола от пациента или от близките му. Паролата е най-добре да дойде отделно от файла.';

  @override
  String get doctorImport => 'Внеси архив на пациент';

  @override
  String get doctorArchiveWhoseHint =>
      'Ако не сте лекар, изберете „Мой профил“, и когато архивът е от друг телефон.';

  @override
  String get doctorEmergency => 'Данни от спешната карта';

  @override
  String get doctorEmergencyFilled => 'Непопълненото в дневника не се показва.';

  @override
  String get doctorResponsible =>
      'За данните на този телефон отговаря лекарят. Пациент се изтрива изцяло с едно действие.';

  @override
  String doctorArchiveFrom(String date) {
    return 'Архив от $date';
  }

  @override
  String doctorFilled(int filled, int days, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пристъпа',
      one: '1 пристъп',
    );
    return 'Попълнени $filled от $days дни, $_temp0';
  }

  @override
  String get doctorFilledHint => 'Дните се броят назад от датата на архива.';

  @override
  String doctorPatient(String name) {
    return 'Пациент: $name';
  }

  @override
  String get doctorReadOnly => 'Само за четене';

  @override
  String doctorConsentOn(String date) {
    return 'Съгласието е потвърдено на $date';
  }

  @override
  String get doctorAlsoOwn =>
      'Този човек е и сред Вашите профили. Копието тук е отделно и не променя Вашия дневник.';

  @override
  String get doctorReportHint => 'една страница, за печат или PDF';

  @override
  String get doctorCalendar => 'Календар, времева линия и фактори';

  @override
  String get doctorCalendarHint => 'по дни, с промените в лечението';

  @override
  String get doctorUpdate => 'Внеси по-нов архив';

  @override
  String get doctorUpdateHint => 'обновява същия пациент';

  @override
  String get doctorConsentTitle => 'Съгласие';

  @override
  String get doctorConsentBody =>
      'Внасяте здравни данни за пациент. Те остават само на този телефон и за тях отговаряте Вие.';

  @override
  String get doctorConsentCheck =>
      'Пациентът или законният му представител е съгласен да пазя тези записи.';

  @override
  String get doctorConsentMissing => 'Първо потвърдете съгласието.';

  @override
  String get doctorOlder => 'Този архив е по-стар.';

  @override
  String doctorOlderBody(String date, String name, String known) {
    return 'Той е от $date, а за $name вече имате архив от $known. Ще се добави само липсващото, по-новите записи остават.';
  }

  @override
  String get doctorImportButton => 'Внеси като пациент';

  @override
  String get doctorImported => 'Пациентът е внесен';

  @override
  String get doctorImportedBody =>
      'Записите са само за четене и отделно от Вашите профили.';

  @override
  String get doctorDelete => 'Изтрий пациента';

  @override
  String get doctorDeleteTitle => 'Да се изтрие ли пациентът завинаги?';

  @override
  String get doctorDeleteBody =>
      'Всички записи и видеа на този пациент ще се изтрият от този телефон. Това не може да се отмени. Дневникът на пациента не се променя.';

  @override
  String get doctorDeleted => 'Пациентът е изтрит.';

  @override
  String get doctorDeleteError =>
      'Пациентът не можа да се изтрие. Опитайте пак.';

  @override
  String get doctorGone => 'Този пациент вече не е на телефона.';

  @override
  String get videoSaveNoSpace => 'На телефона няма свободно място.';

  @override
  String get videoNotSaved => 'Видеото още не е записано.';

  @override
  String get videoKept =>
      'Заснетото чака тук и в „Днес“. Не затваряйте приложението, докато не се запише.';

  @override
  String get videoDiscard => 'Откажи се от видеото';

  @override
  String get videoDiscardTitle => 'Да се откажем ли от видеото?';

  @override
  String get videoDiscardBody =>
      'Заснетото не е записано и ще се изтрие. Пристъпът остава.';

  @override
  String get videoCameraStopped =>
      'Камерата спря и заснетото е изгубено. Часовникът на пристъпа продължава.';

  @override
  String get videoKeyLost => 'Ключът за досегашните видеа и снимки го няма.';

  @override
  String get videoKeyLostBody =>
      'Те не могат да се отворят, но файловете им не се трият. Новите ще се заключват с нов ключ.';

  @override
  String get videoInUse => 'Вече има видео с това име. Нищо не е променено.';

  @override
  String get videoNoSound => 'Без звук: микрофонът не е разрешен.';

  @override
  String get videoPosition => 'Място във видеото';

  @override
  String videoSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count видеа и снимки не се отварят и не са включени.',
      one: '1 видео или снимка не се отваря и не е включено.',
    );
    return '$_temp0';
  }

  @override
  String get videoCountDeleted =>
      'Видеа и снимки, които ще се изтрият от този телефон';

  @override
  String get backupPhotoConflict =>
      'На другия телефон тази снимка е изтрита, а файлът ѝ е на този телефон. Ако я изтриете и тук, тя изчезва завинаги.';

  @override
  String get videoConflictBody =>
      'На другия телефон това видео е изтрито, а файлът му е на този телефон. Ако го изтриете и тук, то изчезва завинаги.';

  @override
  String get videoConflictEpisode =>
      'Към него има видео на този телефон. Ако пристъпът се изтрие, изтрива се и видеото.';

  @override
  String get doctorImportStart => 'Архив, изпратен от пациента или близките му';

  @override
  String get doctorCountUpdated => 'Променени след предишния архив';

  @override
  String get doctorCountDeleted => 'Изтрити след предишния архив';

  @override
  String get doctorImportUndoable =>
      'При разлика важи по-новата версия. Внасянето може да се отмени.';

  @override
  String get doctorJoin => 'Същият пациент е';

  @override
  String get doctorJoinTitle => 'Да се съберат ли двама пациенти?';

  @override
  String doctorJoinBody(String theirs, String mine) {
    return 'Записите на „$theirs“ от файла ще се добавят към „$mine“. Направете го само ако сте сигурни, че е един и същ пациент.';
  }

  @override
  String get videoUnlinkedToo => 'Изтрий и видеата без запис';

  @override
  String videoUnlinkedWhose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На телефона има $count видеа и снимки без запис',
      one: 'На телефона има 1 видео или снимка без запис',
    );
    return '$_temp0. Не се знае на кой профил или пациент са. Изтритото не може да се върне; без избор остават.';
  }

  @override
  String get videoUnlinkedTitle => 'Видеа от предишния дневник';

  @override
  String videoUnlinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На телефона има $count видеа и снимки без запис в този дневник',
      one: 'На телефона има 1 видео или снимка без запис в този дневник',
    );
    return '$_temp0. Ако внесете архива от предишния, те пак ще са при пристъпите си, дори архивът да е без видеата.';
  }

  @override
  String get videoUnlinkedLater => 'Остави ги засега';

  @override
  String get videoUnlinkedDelete => 'Изтрий ги завинаги';

  @override
  String videoUnlinkedDeleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Да се изтрият ли $count видеа и снимки?',
      one: 'Да се изтрие ли 1 видео или снимка?',
    );
    return '$_temp0';
  }

  @override
  String get videoUnlinkedDeleteBody =>
      'Не могат да се върнат. Архив без видеа също не ги връща.';

  @override
  String videoUnlinkedKept(String page) {
    return 'Остават и в „$page“.';
  }

  @override
  String get videoUnlinkedDeleted => 'Видеата са изтрити.';

  @override
  String get videoUnlinkedNotDeleted =>
      'Не всички видеа се изтриха. Опитайте пак.';

  @override
  String get videoUnsavedTitle => 'Има незаписано видео';

  @override
  String get videoLostTitle => 'Едно видео не е записано';

  @override
  String get videoLostBody =>
      'Приложението е затворено, преди последното видео да се запише, и заснетото го няма. Самият пристъп е запазен.';

  @override
  String get videoLostOk => 'Разбрах';

  @override
  String get doctorCountDiffers => 'Различни отговори';

  @override
  String doctorDoubts(int episodes, int answers) {
    String _temp0 = intl.Intl.pluralLogic(
      episodes,
      locale: localeName,
      other: '$episodes възможни повторения на пристъпи. ',
      one: '1 възможно повторение на пристъп. ',
      zero: '',
    );
    String _temp1 = intl.Intl.pluralLogic(
      answers,
      locale: localeName,
      other: 'На $answers места отговорите са различни, показва се по-новият.',
      one: 'На 1 място отговорите са различни, показва се по-новият.',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get videoEpisodeDeleted =>
      'Пристъпът е изтрит и няма към какво да се запише. Ако върнете пристъпа с „Отмени“, опитайте пак; иначе се изтрива и видеото.';

  @override
  String get emergencyTitle => 'Спешна карта';

  @override
  String emergencyCallFailed(String number) {
    return 'Телефонът не се отвори. Наберете $number ръчно.';
  }

  @override
  String emergencyCall(String number) {
    return 'Звънни на $number';
  }

  @override
  String get emergencyNumber => 'Номер за спешна помощ';

  @override
  String get emergencyNumberHint =>
      'Набира се от картата. 112 работи в целия Европейски съюз.';

  @override
  String get emergencyNumberInvalid => 'Напишете телефонен номер.';

  @override
  String get emergencyLanguage => 'Език на картата';

  @override
  String get emergencyChild => 'Чия е картата';

  @override
  String get emergencyLanguageHint =>
      'Въведеното от Вас остава на езика, на който сте го написали.';

  @override
  String get emergencyDiagnosis => 'Алтернираща хемиплегия (AHC)';

  @override
  String get emergencySummary =>
      'Алтернираща хемиплегия. Пристъпи на парализа или дистония; не всеки пристъп е епилептичен гърч.';

  @override
  String emergencyBorn(String date) {
    return 'Рождена дата: $date';
  }

  @override
  String get emergencyVariant => 'Генетичен вариант';

  @override
  String get emergencyRisks => 'Рискове';

  @override
  String get emergencyGeneral => 'Общо за AHC';

  @override
  String get emergencyDoNotGive => 'Да не се дава (по думите на лекаря)';

  @override
  String get emergencyDoNotGiveLabel => 'Да не се дава';

  @override
  String get emergencyDoNotGiveHint =>
      'Лекарства или вещества, които лекарят е казал да не се дават.';

  @override
  String get emergencyKeepGoing =>
      'Да не се спира внезапно (по думите на лекаря)';

  @override
  String get emergencyEpilepsy => 'Епилепсия';

  @override
  String get emergencyQtc => 'Сърце, QTc';

  @override
  String emergencyQtcValue(int ms, String date) {
    return '$ms ms, дата: $date';
  }

  @override
  String get emergencyNoDate => 'не е въведена';

  @override
  String get emergencyNoResult => 'няма въведен резултат';

  @override
  String get emergencyApnea => 'Спиране на дишането';

  @override
  String get emergencyAnaesthesia => 'Анестезия';

  @override
  String get emergencyAnaesthesiaNote =>
      'риск от усложнения; уведомете анестезиолога';

  @override
  String get emergencyAllergies => 'Алергии';

  @override
  String get emergencyNoData => 'няма въведени данни';

  @override
  String get emergencyContacts => 'Контакти';

  @override
  String get emergencyContactName => 'Име';

  @override
  String get emergencyContactPhone => 'Телефон';

  @override
  String get emergencyContactAdd => 'Добави контакт';

  @override
  String emergencyContactRemove(int number) {
    return 'Махни контакт $number';
  }

  @override
  String emergencyContactCall(String name) {
    return 'Обади се на $name';
  }

  @override
  String get emergencyContactsNote => 'Контакти, бележка';

  @override
  String get emergencyContactMissing => 'Попълнете името и телефона.';

  @override
  String get emergencyContactExtension =>
      'Телефонът не набира вътрешен номер. Напишете го в бележката.';

  @override
  String get emergencyDoctorPlan => 'План от лекаря';

  @override
  String emergencyPlanChanged(String date) {
    return 'Последна промяна: $date';
  }

  @override
  String get emergencyOngoing => 'Постоянно лечение и добавки';

  @override
  String emergencyDuplicate(String name) {
    return '$name е в плана два пъти и двата реда важат. Не е сигурно кой се дава.';
  }

  @override
  String get emergencyStopped => 'Спрени през последните 30 дни';

  @override
  String get emergencyDuring => 'При пристъп, по плана на лекаря';

  @override
  String emergencyPrescribedBy(String name) {
    return 'Предписал: $name';
  }

  @override
  String get emergencyChangePlan => 'Промени лекарствата и дозите';

  @override
  String get emergencyLastGiven =>
      'Дадено при пристъп: последния и през последните 24 часа';

  @override
  String get emergencyIntakes => 'Отбелязани приеми през последните 24 часа';

  @override
  String emergencyDoseGiven(String amount) {
    return 'дадено $amount';
  }

  @override
  String emergencyDosePlanTime(String time) {
    return 'час по план $time, реалният не е записан';
  }

  @override
  String emergencyDosePlanned(String time) {
    return 'по план $time';
  }

  @override
  String get emergencyDoseLater => 'дадено по-късно, часът не е записан';

  @override
  String get emergencyDoseUnsure => 'не е сигурно дали е дадено';

  @override
  String get emergencyDoseDiffers => 'двама са отбелязали различно';

  @override
  String get emergencyAmountOpen => 'количеството не е потвърдено';

  @override
  String get emergencyNoRecords => 'няма записи';

  @override
  String emergencyGivenAt(String date, String time) {
    return '$date в $time';
  }

  @override
  String get emergencyEdit => 'Попълни или промени картата';

  @override
  String get emergencyEditTitle => 'Данни за спешната карта';

  @override
  String get emergencyEditHint =>
      'Пишете само каквото Ви е казал лекарят. Празното се показва на картата като невъведено.';

  @override
  String get emergencyQtcMs => 'QTc, в ms';

  @override
  String get emergencyQtcInvalid => 'Напишете цяло число милисекунди.';

  @override
  String get emergencyQtcDate => 'Дата на ЕКГ';

  @override
  String get emergencyAnaesthesiaHint =>
      'Какво са казали лекарите за упойка и седация.';

  @override
  String get emergencyAllergiesHint =>
      'Ако няма, напишете го. Празно значи „не е въведено“.';

  @override
  String get emergencyContactsHint => 'Свободен текст към контактите.';

  @override
  String get emergencyDoctorPlanHint => 'Планът, както го е написал лекарят.';

  @override
  String get backupTitle => 'Архив и експорт';

  @override
  String get backupImportTitle => 'Внасяне на файл';

  @override
  String get backupFormatArchive => 'Шифрован архив';

  @override
  String get backupFormatArchiveHint =>
      'всичко, и изтритите записи, и старите версии; с парола; може да се внесе обратно';

  @override
  String get backupFormatXlsx => 'Таблица за Excel';

  @override
  String get backupFormatXlsxHint => 'таблица за лекар или за Вас';

  @override
  String get backupFormatCsv => 'Файлове CSV';

  @override
  String get backupFormatCsvHint => 'за други програми';

  @override
  String get backupPasswordTitle => 'Парола за архива';

  @override
  String get backupPasswordField => 'Парола';

  @override
  String get backupPasswordHint =>
      'Предложена от приложението. Запишете я извън телефона и я кажете на получателя по друг канал.';

  @override
  String get backupPasswordAnother => 'Предложи друга';

  @override
  String get backupPasswordMine => 'Искам своя парола';

  @override
  String get backupPasswordSuggested => 'Искам предложена парола';

  @override
  String get backupPasswordOwn => 'Ваша парола';

  @override
  String get backupPasswordOwnHint =>
      'Вижда се, за да я препишете точно. Не ползвайте парола, която имате и другаде. Приложението не я пази.';

  @override
  String backupPasswordLength(int count) {
    return 'Поне $count знака.';
  }

  @override
  String get backupPasswordWritten => 'Записах паролата';

  @override
  String get backupPasswordWrittenMissing =>
      'Първо запишете паролата и отбележете тук.';

  @override
  String get backupPasswordShow => 'Покажи паролата';

  @override
  String get backupPasswordHide => 'Скрий паролата';

  @override
  String get backupForgottenTitle => 'Забравената парола не се възстановява.';

  @override
  String get backupForgottenBody =>
      'Без нея файлът не може да се отвори от никого.';

  @override
  String get backupAuthor => 'Кой създава архива';

  @override
  String get backupAuthorHint =>
      'Например Вашето име или „мама“. Пише се само вътре в архива и до новите записи от този телефон.';

  @override
  String backupSheetPreview(String name) {
    return 'Лист „$name“';
  }

  @override
  String get backupXlsxSheets =>
      'Още листове: Дни (със слабостта и сковаността извън пристъпите), План, Приеми, Помощ при пристъп, Ход на пристъпа, Наблюдения, Промени, Обобщение и Описание.';

  @override
  String get backupCsvFiles => 'По един файл за всяка избрана таблица.';

  @override
  String get backupCsvWhich => 'Кои таблици';

  @override
  String get backupCsvNone => 'Изберете поне една таблица.';

  @override
  String get backupNoEpisodes => 'Няма записани пристъпи за този период.';

  @override
  String get backupUnprotectedTitle => 'Файлът не е защитен.';

  @override
  String get backupUnprotectedBody =>
      'Всеки, който го получи, може да го прочете. Вътре са името и записите.';

  @override
  String get backupDelimiter => 'Разделител';

  @override
  String get backupDelimiterHint =>
      'Ако всичко се отвори в една колона, изберете другия.';

  @override
  String get backupDelimiterSemicolon => 'точка и запетая';

  @override
  String get backupDelimiterComma => 'запетая';

  @override
  String get backupForWhom => 'За кого';

  @override
  String get backupAllChildren => 'Всички профили';

  @override
  String get backupPeriod => 'Период';

  @override
  String get backupPeriodAll => 'Всичко';

  @override
  String backupPeriodMonths(int count) {
    return 'Последните $count месеца';
  }

  @override
  String get backupPeriodVisit => 'От последния преглед';

  @override
  String get backupVisitDate => 'Дата на последния преглед';

  @override
  String get backupDateMissing => 'Изберете дата.';

  @override
  String get backupWorking => 'Създава се. Може да отнеме няколко секунди.';

  @override
  String get backupCreateShare => 'Създай и сподели';

  @override
  String get backupCreateSave => 'Запази като файл';

  @override
  String get backupDone => 'Готово.';

  @override
  String get backupCancelled => 'Отказано. Временните файлове са изтрити.';

  @override
  String backupLast(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Последен архив: преди $days дни.',
      one: 'Последен архив: преди 1 ден.',
      zero: 'Последен архив: днес.',
    );
    return '$_temp0 Без архив данните се губят при счупен или загубен телефон.';
  }

  @override
  String get backupLastNone =>
      'Още няма архив. Без архив данните се губят при счупен или загубен телефон.';

  @override
  String get backupImportStart =>
      'Архив от друг телефон, например на близък, или от стар телефон';

  @override
  String get backupImportStartBody =>
      'Изберете файла, който приложението е създало с „Шифрован архив“. Excel и CSV не се внасят.';

  @override
  String get backupImportPick => 'Избери файл';

  @override
  String get backupImportSafe =>
      'Преди да се добави каквото и да е, виждате какво има във файла.';

  @override
  String backupImportFile(String name) {
    return 'Файл: $name';
  }

  @override
  String get backupImportPassword => 'Парола на архива';

  @override
  String get backupImportPasswordHint =>
      'Точно както е записана: с малките букви и тиретата.';

  @override
  String get backupImportOpen => 'Отвори';

  @override
  String get backupImportOther => 'Избери друг файл';

  @override
  String backupImportRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Внеси $count записа',
      one: 'Внеси 1 запис',
    );
    return '$_temp0';
  }

  @override
  String get backupImportUndoable =>
      'Нищо не се презаписва тихо. Внасянето може да се отмени.';

  @override
  String backupImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Внесени са $count записа',
      one: 'Внесен е 1 запис',
    );
    return '$_temp0';
  }

  @override
  String backupFrom(String date) {
    return 'Архив от $date';
  }

  @override
  String backupFromAuthor(String author, String date) {
    return 'Архив от „$author“, $date';
  }

  @override
  String get backupInFile => 'Във файла';

  @override
  String get backupSideMine => 'На този телефон';

  @override
  String get backupCountNew => 'Нови записи';

  @override
  String get backupCountSame => 'Вече ги имате';

  @override
  String get backupCountUpdated => 'Променени на другия телефон';

  @override
  String get backupCountDeleted => 'Изтрити на другия телефон';

  @override
  String get backupCountConflicts => 'Променени и на двете места';

  @override
  String get backupCountDuplicates => 'Възможни повторения';

  @override
  String get backupNothingNew =>
      'Няма нищо ново. Всичко от този файл вече е тук.';

  @override
  String get backupAnswerFirst => 'Първо отговорете за профила.';

  @override
  String backupChildKnown(String name) {
    return '$name, разпознато';
  }

  @override
  String backupChildQuestion(String name) {
    return 'Кой профил е „$name“?';
  }

  @override
  String get backupChildQuestionBody =>
      'Във файла профилът е добавен отделно. Ако е на същия човек, записите се събират на едно място.';

  @override
  String backupChildSame(String name) {
    return 'Същият човек: $name';
  }

  @override
  String get backupChildOther => 'Друг профил, добави го';

  @override
  String get backupChildPlanTwice =>
      'Лечението може да се повтори, ако и двамата сте го въвели. Проверете плана след внасянето.';

  @override
  String get backupConflictBody =>
      'Променено е и на двете места. Кое да остане?';

  @override
  String get backupKeptWithAdded => 'запазено, с всичко добавено към него';

  @override
  String get backupConflictDeleted =>
      'Единият го е изтрил, а другият го е променил или е добавил към него, например дадено лекарство. Какво да остане?';

  @override
  String get backupConflictChild =>
      'Профилът е изтрит на едното място. Ако се върне, връщат се и записите му от файла.';

  @override
  String get backupConflictSameDay =>
      'И двамата сте го попълнили, но различно. Кой отговор да остане?';

  @override
  String get backupDeletedVersion => 'изтрито';

  @override
  String get backupKeptVersion => 'запазено';

  @override
  String get backupEmptyValue => 'празно';

  @override
  String get backupDuplicateTitle => 'Един и същ пристъп ли е?';

  @override
  String get backupDuplicateYes => 'Да, един е';

  @override
  String get backupDuplicateNo => 'Не, два са';

  @override
  String get backupDuplicateKept =>
      'Остава един запис с всичко въведено от двамата. Ако една и съща помощ е записана два пъти, изтрийте повторената.';

  @override
  String get backupDuplicateFields =>
      'Отговорили сте различно. Изберете за всяко поле кое да остане; другото остава в историята на пристъпа. Частите от тялото, ходът и помощта остават и от двамата.';

  @override
  String get backupDuplicateAid =>
      'Ако една и съща помощ е записана два пъти, изтрийте повторената.';

  @override
  String get backupDuplicateFirst =>
      'Първо отговорете за възможното повторение.';

  @override
  String get backupUpdatedTitle => 'Какво се променя';

  @override
  String get backupUpdatedInside =>
      'промяна в хода, частите на тялото или помощта';

  @override
  String get backupDeletedTitle => 'Какво се изтрива';

  @override
  String backupFuture(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count записа са с час',
      one: '1 запис е с час',
    );
    return '$_temp0 в бъдещето. Проверете часовника на телефона, от който е архивът.';
  }

  @override
  String get backupInvalidTitle =>
      'Има записи, които не могат да влязат в архива';

  @override
  String get backupInvalidBody =>
      'В тях има невярна стойност. Поправете ги или създайте архив без тях. От телефона нищо не се изтрива.';

  @override
  String backupInvalidSkip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Създай без $count записа',
      one: 'Създай без 1 запис',
    );
    return '$_temp0';
  }

  @override
  String get backupInvalidHistory => 'История на поправките';

  @override
  String backupSavedPartly(int saved, int count) {
    return 'Запазени са $saved от $count файла.';
  }

  @override
  String backupLastFor(String name, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Последен архив за $name: преди $days дни.',
      one: 'Последен архив за $name: преди 1 ден.',
      zero: 'Последен архив за $name: днес.',
    );
    return '$_temp0 Без архив данните се губят при счупен или загубен телефон.';
  }

  @override
  String backupLastNoneFor(String name) {
    return 'Още няма архив за $name. Без архив данните се губят при счупен или загубен телефон.';
  }

  @override
  String get backupConflictFields =>
      'И двамата сте променили едно и също. Изберете за всяко поле. Останалите промени вече са събрани.';

  @override
  String get backupSettingsTitle => 'Настройки от другия телефон';

  @override
  String get backupSettingsBody =>
      'Отбелязаното ще се промени и тук. PIN кодът и заключването не се пренасят.';

  @override
  String backupSettingNumber(String number) {
    return 'Номер за спешна помощ: $number';
  }

  @override
  String backupSettingReminder(String time) {
    return 'Дневно напомняне в $time';
  }

  @override
  String get backupSettingReminderOff => 'Без дневно напомняне';

  @override
  String backupSettingHere(String value) {
    return 'Сега тук: $value';
  }

  @override
  String get backupTroubleUndo =>
      'Записите са внесени, но внасянето няма да може да се отмени.';

  @override
  String get backupTroubleSettings =>
      'Записите са внесени, но настройките не можаха да се запазят.';

  @override
  String get backupTroubleVideos =>
      'Записите са внесени, но видеата и снимките не можаха да се добавят.';

  @override
  String get backupTroubleDeletion =>
      'Записите са внесени, но профилът не можа да се изтрие. Изтрийте го от „Профили“.';

  @override
  String get backupImportedFinal =>
      'Изтриването на профил е завинаги, затова това внасяне не може да се отмени.';

  @override
  String backupMovedAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count пристъпа са преместени в друг профил и няма да са в този архив.',
      one: '1 пристъп е преместен в друг профил и няма да е в този архив.',
    );
    return '$_temp0 Изберете „Всички профили“, за да минат и те.';
  }

  @override
  String get backupUndoneInPart =>
      'Внасянето е отменено, но настройките не можаха да се върнат. Проверете номера за спешна помощ и напомнянето.';

  @override
  String backupMoreChanges(int count) {
    return 'и още $count';
  }

  @override
  String backupSharedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дни са попълнени',
      one: '1 ден е попълнен',
    );
    return '$_temp0 и от двамата. Пазят се и двата записа, а празните отговори се допълват от другия.';
  }

  @override
  String get backupUndoTitle => 'Последно внасяне';

  @override
  String get backupUndo => 'Отмени внасянето';

  @override
  String get backupUndoQuestion => 'Отмяна на внасянето?';

  @override
  String get backupUndoBody =>
      'Дневникът се връща, както беше преди него. Промененото след това остава.';

  @override
  String get backupUndone => 'Внасянето е отменено.';

  @override
  String backupUndoneKept(int count) {
    return 'Внасянето е отменено. Запазени са $count реда, променени след него.';
  }

  @override
  String get backupErrorNotBackup => 'Това не е архив от приложението.';

  @override
  String get backupErrorNewer =>
      'Архивът е от по-нова версия. Обновете приложението и опитайте пак.';

  @override
  String get backupErrorCannotOpen =>
      'Файлът не се отваря. Паролата е грешна или файлът е повреден. Нищо не е променено.';

  @override
  String get backupErrorTooLarge => 'Файлът е твърде голям.';

  @override
  String get backupErrorInvalid =>
      'Записите във файла не са верни и не могат да се внесат. Нищо не е променено.';

  @override
  String get backupErrorChanged =>
      'Дневникът се промени междувременно. Прегледайте отново и потвърдете.';

  @override
  String get backupErrorNoUndo =>
      'Копието за отмяна не можа да се запази, затова нищо не е внесено. Опитайте пак.';

  @override
  String get backupErrorCreate => 'Файлът не можа да се създаде. Опитайте пак.';

  @override
  String get backupErrorImport => 'Не се получи. Записите Ви не са променени.';

  @override
  String get backupSheetEpisodes => 'Пристъпи';

  @override
  String get backupSheetDays => 'Дни';

  @override
  String get backupSheetPlan => 'План';

  @override
  String get backupSheetIntakes => 'Приеми';

  @override
  String get backupSheetAid => 'Помощ при пристъп';

  @override
  String get backupSheetCourse => 'Ход на пристъпа';

  @override
  String get backupSheetChanges => 'Промени';

  @override
  String get backupSheetSummary => 'Обобщение';

  @override
  String get backupSheetFields => 'Описание';

  @override
  String get backupColChild => 'Име';

  @override
  String get backupColChildInfo => 'Името, както е въведено.';

  @override
  String get backupColDateInfo => 'По местното време при записа.';

  @override
  String get backupColStart => 'Начало';

  @override
  String get backupColStartInfo => 'Местен час на началото.';

  @override
  String get backupColPrecision => 'Точност на началото';

  @override
  String get backupColPrecisionInfo =>
      'Дали часът е точен, приблизителен или пристъпът е заварен.';

  @override
  String get backupColEndDate => 'Дата на края';

  @override
  String get backupColEndDateInfo =>
      'Празно, ако пристъпът още тече или краят не е известен.';

  @override
  String get backupColEnd => 'Край';

  @override
  String get backupColEndInfo =>
      'Местен час на края. Празно, ако не е известен.';

  @override
  String get backupColMinutes => 'Минути';

  @override
  String get backupColMinutesInfo =>
      'От началото до края. Празно, ако няма известен край.';

  @override
  String get backupColType => 'Вид';

  @override
  String get backupColTypeInfo => 'Видът, избран при записа.';

  @override
  String get backupColWhere => 'Къде';

  @override
  String get backupColWhereInfo =>
      'Отбелязаните части на тялото. Празно, ако не са отбелязани.';

  @override
  String get backupColSeverity => 'Тежест';

  @override
  String get backupColSeverityInfo =>
      'Най-тежкото, отбелязано за пристъпа: лек, среден или тежък.';

  @override
  String get backupColPain => 'Болка';

  @override
  String get backupColBreathing => 'Трудно диша или гълта';

  @override
  String get backupColAnswerInfo => 'Да или не. Празно, ако не е отговорено.';

  @override
  String get backupColSeizure => 'Гърч ли беше';

  @override
  String get backupColSeizureInfo => 'Мнение при записа, не диагноза.';

  @override
  String get backupColEnding => 'Как свърши';

  @override
  String get backupColEndingInfo =>
      'В будно състояние, със сън или не е видяно.';

  @override
  String get backupColAid => 'Помощ';

  @override
  String get backupColAidInfo =>
      'Какво е дадено и реалното количество, ако е записано.';

  @override
  String get backupColAidEffect => 'След помощта';

  @override
  String get backupColAidEffectInfo =>
      'Какво е забелязано. Не показва дали помощта е причината.';

  @override
  String get backupColNote => 'Бележка';

  @override
  String get backupColNoteInfo => 'Свободен текст от дневника.';

  @override
  String get backupColAuthor => 'Записал';

  @override
  String get backupColAuthorInfo =>
      'Кой последно е променил записа, ако е посочено.';

  @override
  String get backupColDayInfo =>
      'Само дни с някакъв запис. Липсващ ден значи, че няма данни.';

  @override
  String get backupColStatus => 'Пристъпи през деня';

  @override
  String get backupColStatusInfo =>
      'Отговорът за деня. Празно, ако не е отговорено.';

  @override
  String get backupColStarted => 'Започнали пристъпи';

  @override
  String get backupColStartedInfo =>
      'Започналите в този ден. Нула, когато е отбелязано, че не е имало, или има само пристъп, продължил от предишния ден. Празно, когато не се знае.';

  @override
  String get backupColDayMinutes => 'Минути в пристъп';

  @override
  String get backupColDayMinutesInfo =>
      'Застъпените минути се броят веднъж. Още течащ пристъп се брои до създаването на файла, а без известен край до последния сигурен час.';

  @override
  String get backupColOverall => 'Общо за деня';

  @override
  String get backupColWalking => 'Ходене';

  @override
  String get backupColSpeech => 'Говор';

  @override
  String get backupColEating => 'Хранене и гълтане';

  @override
  String get backupColMood => 'Настроение';

  @override
  String get backupColUsualInfo =>
      'Спрямо обичайното. При два записа за деня е последно промененият.';

  @override
  String get backupColSleep => 'Часове сън';

  @override
  String get backupColSleepInfo => 'През нощта. Празно, ако не е отговорено.';

  @override
  String get backupColAwakenings => 'Събуждания';

  @override
  String get backupColAwakeningsInfo =>
      'Брой през нощта. Празно, ако не е отговорено.';

  @override
  String get backupColStateInfo =>
      'Състояние извън пристъпите. „Няма“ е отговор, празно е без отговор.';

  @override
  String backupColStateWhere(String state) {
    return '$state: къде';
  }

  @override
  String backupColStateWhen(String state) {
    return '$state: кога';
  }

  @override
  String get backupColStateWhenInfo => 'Отбелязаните части от деня.';

  @override
  String get backupColFactors => 'Какво имаше през деня';

  @override
  String get backupColFactorsInfo =>
      'Отбелязаните фактори. Не са причина за пристъп.';

  @override
  String get backupColProduct => 'Лечение';

  @override
  String get backupColProductInfo => 'Името, както е въведено.';

  @override
  String get backupColRole => 'Кога се ползва';

  @override
  String get backupColRoleInfo => 'Постоянно или само при пристъп.';

  @override
  String get backupColCategory => 'Какво е';

  @override
  String get backupColCategoryInfo => 'Лекарство, добавка, кислород или друго.';

  @override
  String get backupColDose => 'Доза';

  @override
  String get backupColDoseInfo =>
      'За едно даване, както е въведена. Приложението не я проверява.';

  @override
  String get backupColStrength => 'Концентрация';

  @override
  String get backupColStrengthInfo => 'Както е въведена от опаковката.';

  @override
  String get backupColRoute => 'Как се дава';

  @override
  String get backupColRouteInfo => 'Начинът на даване.';

  @override
  String get backupColTimes => 'Часове';

  @override
  String get backupColTimesInfo =>
      'Планираните часове. Празно, ако е през деня.';

  @override
  String get backupColWhen => 'При какво се дава';

  @override
  String get backupColWhenInfo =>
      'Указанието от плана на лекаря, както е въведено.';

  @override
  String get backupColRepeat => 'Повторно даване';

  @override
  String get backupColRepeatInfo => 'Както е въведено от плана на лекаря.';

  @override
  String get backupColDetails => 'Подробности';

  @override
  String get backupColDetailsInfo =>
      'Марка, вид масло, храна, маска и източник на кислорода.';

  @override
  String get backupColPrescribed => 'Предписал';

  @override
  String get backupColPrescribedInfo => 'Кой и кога, както е въведено.';

  @override
  String get backupColFrom => 'От';

  @override
  String get backupColFromInfo => 'Първи ден. Празно, ако не е посочен.';

  @override
  String get backupColUntil => 'До';

  @override
  String get backupColUntilInfo =>
      'Първият ден, в който вече не се дава. Празно, ако продължава.';

  @override
  String get backupColReminder => 'Напомняне';

  @override
  String get backupColIntakeDayInfo =>
      'Денят на приема. Ден без ред няма запис и не е пропусната доза.';

  @override
  String get backupColPlanned => 'Час по план';

  @override
  String get backupColPlannedInfo => 'Празно, ако няма определен час.';

  @override
  String get backupColIntake => 'Прием';

  @override
  String get backupColIntakeInfo => 'Какво е отбелязано.';

  @override
  String get backupColTaken => 'Реален час';

  @override
  String get backupColTakenInfo =>
      'Празно, ако не е записан. С дата, ако е даден на друг ден.';

  @override
  String get backupColAmount => 'Реално количество';

  @override
  String get backupColAmountInfo =>
      'Както е записано. Празно, ако не е потвърдено.';

  @override
  String get backupRecordGone => 'вече го няма';

  @override
  String get backupColMarkedDose => 'Доза при отбелязването';

  @override
  String get backupColMarkedDoseInfo =>
      'По плана в момента на отбелязването. Не се променя, ако планът се поправи.';

  @override
  String get backupColGivenInfo => 'Местен час на даване.';

  @override
  String get backupColEpisodeStart => 'Пристъп от';

  @override
  String get backupColEpisodeStartInfo =>
      'Началото на пристъпа, за да се намери в лист „Пристъпи“.';

  @override
  String get backupColAidEndInfo => 'За кислород: кога е спрян.';

  @override
  String get backupColTolerance => 'Поносимост';

  @override
  String get backupColToleranceInfo => 'Дали маската е била търпяна.';

  @override
  String get backupColEventTimeInfo => 'Местен час на промяната.';

  @override
  String get backupColEvent => 'Какво се случи';

  @override
  String get backupColEventInfo => 'Промените по време на пристъпа, по ред.';

  @override
  String get backupColChangeDayInfo => 'Денят, от който важи промяната.';

  @override
  String get backupColChange => 'Промяна';

  @override
  String get backupColChangeInfo => 'Започнато, спряно, нова доза или друго.';

  @override
  String get backupColBefore => 'Беше';

  @override
  String get backupColBeforeInfo => 'Преди промяната, както е въведено.';

  @override
  String get backupColAfter => 'Става';

  @override
  String get backupColAfterInfo => 'След промяната, както е въведено.';

  @override
  String get backupColReason => 'Причина';

  @override
  String get backupColReasonInfo => 'Както е написана в дневника.';

  @override
  String get backupColPeriodInfo => 'Границите на периода във файла.';

  @override
  String get backupColDays => 'Дни в периода';

  @override
  String get backupColDaysInfo => 'Всички дни, и без данни.';

  @override
  String get backupColFilled => 'Попълнени дни';

  @override
  String get backupColFilledInfo =>
      'С отговор за пристъпите или с поне един пристъп.';

  @override
  String get backupColWith => 'Дни с пристъп';

  @override
  String get backupColWithInfo => 'Дни, засегнати от поне един пристъп.';

  @override
  String get backupColWithout => 'Дни без пристъп';

  @override
  String get backupColWithoutInfo =>
      'Само дни, за които изрично е отбелязано, че не е имало.';

  @override
  String get backupColCount => 'Брой пристъпи';

  @override
  String get backupColCountInfo => 'Започнали в периода.';

  @override
  String get backupColTotalInfo =>
      'За целия период, застъпените минути веднъж.';

  @override
  String get backupColPlegia => 'Минути плегия';

  @override
  String get backupColDystonia => 'Минути дистония';

  @override
  String get backupColMixedInfo => 'Смесеният пристъп се брои и в двете.';

  @override
  String get backupColSheet => 'Лист';

  @override
  String get backupColColumn => 'Колона';

  @override
  String get backupColMeaning => 'Какво значи';

  @override
  String get backupChildVariant => 'Генетичен вариант';

  @override
  String get backupChildEpilepsy => 'Епилепсия';

  @override
  String get backupChildQtc => 'QTc, милисекунди';

  @override
  String get backupChildQtcDate => 'Дата на QTc';

  @override
  String get backupChildApnea => 'Спиране на дишането';

  @override
  String get backupChildAnaesthesia => 'Анестезия';

  @override
  String get backupChildAllergies => 'Алергии';

  @override
  String get backupChildPlanChanged => 'План от лекаря, последна промяна';

  @override
  String get backupColNoStopInfo =>
      '„Да“, ако лекарят е казал така. Празно значи, че не е отбелязано, а не че може.';

  @override
  String get backupChildPlan => 'План от лекаря';

  @override
  String get backupChildFactors => 'Избрани фактори';

  @override
  String get backupErasedHere =>
      'Този профил е изтрит от този телефон. Да се върне ли?';

  @override
  String get backupErasedReturn => 'Да, върни го от файла';

  @override
  String get backupErasedKeep => 'Не, остава изтрито';

  @override
  String get backupErasedThere =>
      'Този профил е изтрит от другия телефон. Да се изтрие ли и тук?';

  @override
  String get backupErasedDelete => 'Да, изтрий завинаги';

  @override
  String get backupErasedStay => 'Не, остава тук';

  @override
  String get backupErasedQuestion => 'Изтриване завинаги?';

  @override
  String get backupErasedBody =>
      'Всички записи в този профил на този телефон ще изчезнат. Това и цялото внасяне няма да могат да се отменят.';

  @override
  String get backupSheetObservations => 'Наблюдения';

  @override
  String get backupColEndPrecision => 'Точност на края';

  @override
  String get backupColEndPrecisionInfo =>
      'Точен, приблизителен или неизвестен край. Празно, ако не е отбелязано.';

  @override
  String get backupColSeries => 'Приблизителен брой';

  @override
  String get backupColSeriesInfo =>
      'Когато един запис е за няколко поредни пристъпа.';

  @override
  String get backupColSwallowing => 'Трудно гълта';

  @override
  String get backupColResponds => 'Реагира ли';

  @override
  String get backupColColour => 'Промяна на цвета';

  @override
  String get backupColPause => 'Спиране на дишането';

  @override
  String get backupColStridor => 'Шум при вдишване';

  @override
  String get backupColDoctorInfo =>
      'Дали според лекар или ЕЕГ е било гърч, както е въведено в дневника.';

  @override
  String get backupColBeforeIt => 'Преди пристъпа';

  @override
  String get backupColBeforeItInfo =>
      '„Нищо особено“ или „не знам“. Отбелязаните неща са в лист „Дни“.';

  @override
  String get backupColPlace => 'Място';

  @override
  String get backupColPlaceInfo => 'Вкъщи или другаде.';

  @override
  String get backupColUsual => 'Върна ли се към обичайното';

  @override
  String get backupColContinues => 'Продължение на';

  @override
  String get backupColContinuesInfo =>
      'Началото на пристъпа, който продължава с този запис.';

  @override
  String get backupColFatigue => 'Умора';

  @override
  String get backupColDayPain => 'Болка през деня';

  @override
  String get backupColGradeInfo =>
      'Степен по преценка при записа. „Няма“ е отговор, празно е без отговор.';

  @override
  String get backupColFalls => 'Падания';

  @override
  String get backupColChoking => 'Задавяния';

  @override
  String get backupColNumberInfo =>
      'Брой за деня. Нула е отговор, празно е без отговор.';

  @override
  String get backupColBowel => 'Ходене по голяма нужда';

  @override
  String get backupColVomiting => 'Повръщане';

  @override
  String get backupColWeekdays => 'Дни от седмицата';

  @override
  String get backupColWeekdaysInfo => 'Празно, ако е за всеки ден.';

  @override
  String get backupColAhead => 'Предстояща промяна';

  @override
  String get backupColAheadInfo =>
      'От коя дата и какъв ще е режимът. Дозата, часовете и дните вляво са преди нея.';

  @override
  String get backupColForm => 'Форма';

  @override
  String get backupColFormInfo =>
      'Таблетка, сироп или друго, както е въведено.';

  @override
  String get backupColDrops => 'Капки в 1 ml';

  @override
  String get backupColDropsInfo => 'Както е въведено от опаковката.';

  @override
  String get backupColExpires => 'Срок на годност';

  @override
  String get backupColExpiresInfo => 'Както е въведен от опаковката.';

  @override
  String get backupColPlannedAmount => 'Количество по план';

  @override
  String get backupColPlannedAmountInfo =>
      'За този час, по плана, който е важал в този ден.';

  @override
  String get backupColMissed => 'Защо не е дадено';

  @override
  String get backupColGivenBy => 'Дадено от';

  @override
  String get backupColGivenByInfo => 'Кой го е дал, както е въведено.';

  @override
  String get backupColByTwo => 'Двама автори';

  @override
  String get backupColByTwoInfo =>
      'Има знак, когато приемът е отбелязан от двамата. Тук е и каквото другият е записал различно или само той, с името му.';

  @override
  String get backupColDayByTwoInfo =>
      'Различните отговори за деня, с името на записалия. В броя влиза първият. Празно е, когато са еднакви.';

  @override
  String backupShownBy(String who) {
    return 'показан е записът на $who';
  }

  @override
  String get backupColStopReason => 'Защо е спряно';

  @override
  String get backupColAfterEffects => 'След това';

  @override
  String get backupColObservedInfo => 'Местен час. Празно, ако не е записан.';

  @override
  String get backupColKind => 'Какво е наблюдавано';

  @override
  String get backupColKindInfo =>
      'Измерване, симптом, умение, изследване или посещение.';

  @override
  String get backupColValue => 'Стойност';

  @override
  String get backupColValueInfo =>
      'Измереното число. Приложението не го оценява.';

  @override
  String get backupColUnit => 'Мярка';

  @override
  String get backupColUnitInfo => 'Мярката на стойността.';

  @override
  String get backupColGrade => 'Степен';

  @override
  String get backupColLastDay => 'Последен ден';

  @override
  String get backupColLastDayInfo => 'Ако е продължило повече дни.';

  @override
  String get backupColAnaesthesia => 'Упойка или седация';

  @override
  String get backupColHadComplications => 'Имало ли е усложнения';

  @override
  String get backupColComplications => 'Усложнения';

  @override
  String get backupColText => 'Описание';

  @override
  String get backupUnitPerMinute => 'удара в минута';

  @override
  String get backupUnitKilogram => 'кг';

  @override
  String get backupChildUsual => 'Обичаен пристъп';

  @override
  String get backupChildCalming => 'Какво успокоява';

  @override
  String get backupChildFeeding => 'Хранене';

  @override
  String get backupChildNoStop => 'Да не се спира внезапно';

  @override
  String get quickRecordTitle => 'Заключен екран';

  @override
  String get quickRecordMoreHint => 'бърз запис без отваряне';

  @override
  String get quickRecordUnavailable =>
      'Бързият запис не е наличен в тази версия на приложението.';

  @override
  String get quickRecordIntroTitle => 'Едно докосване, когато започне пристъп';

  @override
  String get quickRecordIntro =>
      'Часът на началото се записва веднага. Подробностите добавяте после в приложението. „Дневен запис“ е само в големия widget и отваря приложението.';

  @override
  String get quickRecordPreviewLabel =>
      'Така изглежда: бутон за пристъп и бутон за дневен запис';

  @override
  String quickRecordChildNumber(int number) {
    return '$number';
  }

  @override
  String get quickRecordCheckHint =>
      'След докосване погледнете: бутонът светва и пише „Записано“ с часа на този пристъп, а widget-ът започва да брои. Ако не, докоснете пак. Заключеният телефон понякога не приема докосването, а второ докосване не прави втори запис.';

  @override
  String get quickRecordUndoHint =>
      'Докоснахте без да искате? На widget-а има „Отмени“ до 5 минути, а в приложението пристъпът се изтрива по всяко време. Второ докосване никога не отменя: само показва, че е записано.';

  @override
  String get quickRecordPrivacy =>
      'Освен името на приложението там не се виждат диагноза, вид на пристъпа и брой записи. Докато тече пристъп, се вижда кога е започнал.';

  @override
  String get quickRecordShowNames => 'Показвай имената';

  @override
  String get quickRecordShowNamesHint =>
      'Ще ги вижда всеки, който държи телефона, и когато дневникът е заключен. Когато е изключено, пише само „1“ и „2“.';

  @override
  String get quickRecordTileTitle => 'Бутон на заключения екран';

  @override
  String get quickRecordTileSteps =>
      'Плъзнете два пъти надолу от горния край на екрана.\nДокоснете молива или „Редактиране“.\nПреместете „Пристъп сега“ горе при другите бутони.';

  @override
  String get quickRecordTileHint =>
      'Записва и при заключен телефон, ако телефонът позволява тези бутони да се ползват тогава: плъзнете надолу и докоснете. „Записано“ свети няколко секунди, после бутонът пак е готов.';

  @override
  String get quickRecordTileLate =>
      'Ако приложението е било спряно принудително, часът може да е до половин минута по-късен. Можете да го поправите в пристъпа.';

  @override
  String get quickRecordTileAdd => 'Добави бутона';

  @override
  String get quickRecordWidgetTitle => 'Widget на началния екран';

  @override
  String get quickRecordWidgetSteps =>
      'Задръжте празно място на началния екран.\nДокоснете „Приспособления“ и намерете „AHC дневник“.\nПреместете го, където искате.';

  @override
  String get quickRecordWidgetHint =>
      'Широкият widget има бутон за всеки профил. На някои таблети и телефони с по-нов Android може да се сложи и на заключения екран, от настройките на телефона.';

  @override
  String get quickRecordWidgetAdd => 'Добави widget';

  @override
  String get quickRecordAppleControlTitle => 'Бутон на заключения екран';

  @override
  String get quickRecordAppleControlSteps =>
      'Задръжте заключения екран, докоснете бутона за персонализиране и после „Заключен екран“.\nМахнете един от двата бутона долу.\nДокоснете плюса и изберете „Пристъп сега“ от „AHC дневник“.';

  @override
  String get quickRecordAppleControlHint =>
      'Нужен е iOS 18 или по-нов. Може да се добави и в контролния център. Възможно е iPhone първо да поиска отключване.';

  @override
  String get quickRecordAppleWidgetTitle => 'Widget за екрана';

  @override
  String get quickRecordAppleWidgetSteps =>
      'Заключен екран: задръжте го, докоснете бутона за персонализиране и после мястото под часовника.\nНачален екран: задръжте празно място, докоснете „Редактиране“ и „Добавяне на widget“.\nИзберете „AHC дневник“.';

  @override
  String get quickRecordAppleWidgetHint =>
      'От iOS 17 записва, след като iPhone се отключи. На iOS 16 отваря приложението и започва записа. На iOS 15 няма бърз запис.';

  @override
  String get quickRecordAgainHint =>
      'Ако пристъп тече повече от час, ново докосване се пази отделно и приложението пита дали е нов.';

  @override
  String get quickRecordRestartHint =>
      'След рестарт отключете телефона веднъж: дотогава бутоните не записват.';

  @override
  String get quickRecordButtonChildTitle => 'За кого е бутонът?';

  @override
  String get quickRecordButtonChildHint =>
      'Бутонът за заключен екран и малкият widget записват за избрания тук. Напомнянията и изборът на другите екрани не го променят.';

  @override
  String get quickRecordButtonChildMissing =>
      'Изберете за кого е бутонът. Дотогава докосването се записва и приложението пита на кого е.';

  @override
  String quickRecordButtonChildItem(String label, String name) {
    return '$label: $name';
  }

  @override
  String quickRecordWhen(String day, String time) {
    return '$day, $time';
  }

  @override
  String get quickRecordDamagedTitle => 'Повреден бърз запис';

  @override
  String quickRecordDamagedBody(String when) {
    return 'Записът от $when е повреден. Часът е запазен, но не и за кого е.';
  }

  @override
  String get quickRecordFutureTitle => 'Верен ли е часът?';

  @override
  String quickRecordFutureBody(String when) {
    return 'Бърз запис е с час $when, но той може да е грешен: часовникът на телефона изглежда сменян.';
  }

  @override
  String get quickRecordFutureKeep => 'Остави този час';

  @override
  String quickRecordCancelledTitle(String when) {
    return 'Отменен бърз запис от $when. Да се върне ли?';
  }

  @override
  String get quickRecordCancelledRestore => 'Върни го';

  @override
  String get quickRecordCancelledDelete => 'Не, изтрий записа';

  @override
  String get quickRecordRunningTitle => 'Нов пристъп ли е?';

  @override
  String quickRecordRunningBody(String since, String when) {
    return 'Пристъпът от $since още е отворен, а в $when докоснахте „Пристъп сега“.';
  }

  @override
  String get quickRecordRunningNew => 'Нов е, старият е свършил';

  @override
  String get quickRecordRunningSame => 'Още е същият';

  @override
  String get quickRecordRunningHint =>
      'Ако е нов, краят на стария остава неизвестен. Можете да го поправите в подробностите му.';

  @override
  String get quickRecordSameTitle => 'Същият ли е пристъпът?';

  @override
  String quickRecordSameBody(String since, String when) {
    return 'Докоснахте „Пристъп сега“ в $when, а има записан пристъп от $since.';
  }

  @override
  String quickRecordSameHint(String when) {
    return 'Ако е същият, началото му става $when.';
  }

  @override
  String get quickRecordSameYes => 'Същият е';

  @override
  String get quickRecordSameNo => 'Различни са';

  @override
  String quickRecordPendingTitle(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бързи записа чакат, първият е от $when',
      one: '1 бърз запис от $when чака',
    );
    return '$_temp0';
  }

  @override
  String get quickRecordPendingBody =>
      'Запазен е на телефона, но още не е в дневника.';

  @override
  String quickRecordPendingUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бързи записа чакат',
      one: '1 бърз запис чака',
    );
    return '$_temp0';
  }

  @override
  String quickRecordQuestionsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count бързи записа чакат отговор',
      one: '1 бърз запис чака отговор',
    );
    return '$_temp0';
  }

  @override
  String quickRecordQuestionsBody(int count, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Първото докосване е в $when.',
      one: 'Докоснахте в $when.',
    );
    return '$_temp0';
  }

  @override
  String get quickRecordQuestionsOpen => 'Отговори';

  @override
  String quickRecordUnassignedBody(String when) {
    return 'Докоснахте в $when, преди да е избрано за кого е бутонът.';
  }

  @override
  String quickRecordFutureCorrected(String when) {
    return 'Започна в $when';
  }

  @override
  String get quickRecordFutureChoose => 'Избери час';

  @override
  String get quickRecordFutureChooseTitle => 'Кога започна?';

  @override
  String get quickRecordFutureDay => 'Ден';

  @override
  String get quickRecordFutureHour => 'Час';

  @override
  String get quickRecordWaitingTitle => 'На кого е този пристъп?';

  @override
  String quickRecordWaitingBody(String when) {
    return 'Има бърз запис от $when, чийто профил не е в дневника.';
  }

  @override
  String get quickRecordWaitingUnreadable =>
      'Един бърз запис е повреден и часът му не се чете.';

  @override
  String quickRecordWaitingAssign(String name) {
    return 'Добави към $name';
  }

  @override
  String get quickRecordDeleteTitle => 'Да се изтрие ли този бърз запис?';

  @override
  String get quickRecordDeleteBody => 'Няма да може да се върне.';

  @override
  String get moreTitle => 'Още';

  @override
  String get moreEmergencyHint => 'за екипа на 112 и анестезиолога';

  @override
  String get moreReportHint => 'една страница, за печат или PDF';

  @override
  String get moreBackup => 'Архив, Excel и CSV';

  @override
  String get moreBackupHint => 'запазване и споделяне';

  @override
  String get moreImportHint => 'от друг телефон или стар телефон';

  @override
  String get moreChildren => 'Профили';

  @override
  String get moreChildrenHint => 'име и рождена дата';

  @override
  String get moreSettingsHint => 'напомняне, заключване, език';

  @override
  String get moreLicenses => 'Лицензи';

  @override
  String get moreLicensesHint => 'шрифтове и софтуер с отворен код';

  @override
  String get feedbackTitle => 'Обратна връзка';

  @override
  String get feedbackMoreHint => 'грешка, идея или въпрос';

  @override
  String feedbackStopped(String date) {
    return 'Приложението спря неочаквано на $date.';
  }

  @override
  String feedbackScreenFailed(String date) {
    return 'На $date екран не се показа както трябва.';
  }

  @override
  String get feedbackReviewQuestion => 'Да прегледаме ли описанието?';

  @override
  String get feedbackDecline => 'Не, изтрий го';

  @override
  String get feedbackClearMessage => 'Изчисти съобщението';

  @override
  String get feedbackMessageCleared => 'Съобщението е изчистено.';

  @override
  String get feedbackLongConfirm => 'Копирай и отвори пощата';

  @override
  String get feedbackCopyDetails => 'Копирай описанието';

  @override
  String get feedbackStartupTitle => 'Приложението не можа да се отвори';

  @override
  String get feedbackStartupKept => 'Нищо не е изтрито.';

  @override
  String get feedbackStartupAdvice =>
      'Опитайте пак. Ако не помогне, не премахвайте приложението: така дневникът ще се изтрие. Копирайте описанието и ни го изпратете.';

  @override
  String feedbackStartupAdviceAddress(String address) {
    return 'Опитайте пак. Ако не помогне, не премахвайте приложението: така дневникът ще се изтрие. Копирайте описанието и го изпратете на $address.';
  }

  @override
  String get feedbackBrokenPart =>
      'Тази част не се показа. Отворете друг екран или пуснете приложението отново.';

  @override
  String feedbackDatabase(String date) {
    return 'Дневникът не можа да се отвори на $date.';
  }

  @override
  String get feedbackErrorContinued =>
      'В приложението имаше грешка, но то продължи да работи.';

  @override
  String get feedbackRecordsSafe =>
      'Вече записаното не е изтрито. Проверете последния си запис.';

  @override
  String get feedbackDetailsLocal =>
      'Описанието на грешката е само на този телефон, докато не решите да го изпратите.';

  @override
  String get feedbackReview => 'Прегледай';

  @override
  String get feedbackAbout => 'За какво пишете?';

  @override
  String get feedbackKindBug => 'Грешка';

  @override
  String get feedbackKindIdea => 'Идея';

  @override
  String get feedbackKindQuestion => 'Въпрос';

  @override
  String get feedbackMessage => 'Съобщение';

  @override
  String get feedbackHintBug => 'Какво направихте и какво се случи?';

  @override
  String get feedbackHintIdea => 'Какво Ви липсва или пречи?';

  @override
  String get feedbackHintQuestion => 'Какво искате да попитате?';

  @override
  String get feedbackNoHealthData =>
      'Не пишете име, здравни данни и не прикачвайте архив или снимки от дневника.';

  @override
  String get feedbackNoHealthDataWhy => 'За да помогнем, те не са нужни.';

  @override
  String get feedbackTechnical => 'Технически данни';

  @override
  String get feedbackTechnicalHint =>
      'Помагат да намерим грешката. В тях няма нищо от дневника.';

  @override
  String get feedbackTechnicalAdd => 'Добави';

  @override
  String get feedbackTechnicalSkip => 'Без тях';

  @override
  String get feedbackHide => 'Скрий';

  @override
  String get feedbackPreview => 'Виж какво точно се изпраща';

  @override
  String feedbackLanguageAndText(String language, int percent) {
    return '$language, размер на текста $percent %';
  }

  @override
  String feedbackSubject(String kind) {
    return 'AHC дневник: $kind';
  }

  @override
  String get feedbackOpenMail => 'Отвори в пощата';

  @override
  String get feedbackCopy => 'Копирай текста';

  @override
  String get feedbackCopied => 'Текстът е копиран.';

  @override
  String get feedbackNothingSent =>
      'Приложението не се свързва с интернет и не изпраща нищо само. Отваря се Вашата поща и Вие решавате дали да изпратите.';

  @override
  String get feedbackAddressHint => 'нашият адрес, докоснете за копиране';

  @override
  String get feedbackAddressCopied => 'Адресът е копиран.';

  @override
  String get feedbackNoAddress =>
      'Още няма адрес за обратна връзка. Изберете получателя сами в пощата.';

  @override
  String get feedbackDelete => 'Изтрий описанието на грешката';

  @override
  String get feedbackDeleted => 'Описанието на грешката е изтрито.';

  @override
  String get feedbackWriteMessage => 'Напишете съобщение.';

  @override
  String get feedbackLongTitle => 'Текстът е дълъг';

  @override
  String get feedbackLongBody =>
      'Може да не се събере в писмото. Целият текст ще се копира: поставете го в празното писмо, което ще се отвори.';

  @override
  String get feedbackNoMailTitle => 'Не е намерено приложение за поща';

  @override
  String get feedbackNoMailBody =>
      'Може да копирате текста и да го изпратите по друг начин.';

  @override
  String feedbackNoMailBodyAddress(String address) {
    return 'Може да копирате текста и да го изпратите до $address по друг начин, например от уеб страница или компютър.';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsLanguage => 'Език';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageBulgarian => 'Български';

  @override
  String get settingsTheme => 'Изглед';

  @override
  String get settingsThemeSystem => 'Като телефона';

  @override
  String get settingsThemeLight => 'Светъл';

  @override
  String get settingsThemeDark => 'Тъмен';

  @override
  String get settingsDaily => 'Напомняне за дневния запис';

  @override
  String get settingsDailyTime => 'Час на напомнянето';

  @override
  String get settingsDailyRepeat =>
      'Ако дотогава не е попълнен, още веднъж след час?';

  @override
  String get settingsDailyHint =>
      'Не идва, ако денят вече е попълнен за всички профили. На заключен екран се вижда името на приложението, но не и на кого е дневникът.';

  @override
  String get settingsPreview => 'Така ще изглежда:';

  @override
  String get settingsDoses => 'Напомняния за лекарства';

  @override
  String get settingsDosesFrom =>
      'Часовете идват от „Лечение“. Там се включва и изключва всяко поотделно.';

  @override
  String get settingsDosesEmpty => 'Няма лекарства с час на прием.';

  @override
  String get settingsDosesChange => 'Промени часовете';

  @override
  String get settingsDosesRepeat =>
      'Ако не е отбелязано, още веднъж след 30 минути?';

  @override
  String get settingsDoseNames => 'Името на лекарството в известието';

  @override
  String get settingsDoseNamesHidden => 'Скрито';

  @override
  String get settingsDoseNamesShown => 'Показано';

  @override
  String get settingsDoseNamesHint =>
      'Името на лекарството може да прочете всеки, който види телефона. Името от профила никога не се показва.';

  @override
  String get settingsDosesHint =>
      'Лекарствата в един и същи час идват в едно известие. То изчезва, когато дойде следващият прием на същото лекарство. Не идва за вече отбелязаните. Неотбелязаният прием остава „няма запис“, а не „пропуснат“.';

  @override
  String get settingsNoticeDailyTitle => 'Как мина денят?';

  @override
  String get settingsNoticeDailyBody => 'Отнема под минута.';

  @override
  String get settingsNoticeFill => 'Попълни';

  @override
  String get settingsNoticeInHour => 'След 1 час';

  @override
  String settingsNoticeDosesTitle(String time) {
    return '$time: време е за прием';
  }

  @override
  String settingsNoticeYesterday(String time) {
    return 'Вчера, $time';
  }

  @override
  String settingsNoticeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта.',
      one: '1 продукт.',
    );
    return '$_temp0';
  }

  @override
  String settingsNoticeFamily(int count, int children) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта',
      one: '1 продукт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      children,
      locale: localeName,
      other: '$children',
      two: 'двама',
    );
    return '$_temp0 за $_temp1.';
  }

  @override
  String get settingsNoticeAllGiven => 'Всички дадени';

  @override
  String settingsNoticeMissedTitle(String time) {
    return 'Не е отбелязан приемът в $time';
  }

  @override
  String settingsNoticeMissedYesterday(String time) {
    return 'Не е отбелязан вчерашният прием в $time';
  }

  @override
  String get settingsNoticeMissedBody => 'Отворете, за да проверите.';

  @override
  String settingsHourTitle(String time) {
    return 'Приеми в $time';
  }

  @override
  String get settingsRemindersFailedToday =>
      'Не разчитайте на тях, докато не се оправи.';

  @override
  String get settingsAlarmsWarning =>
      'Отваря се настройка на телефона. Ако после я изключите, телефонът затваря приложението и маха чакащите напомняния. Отворете го пак, за да се нагласят.';

  @override
  String get settingsZoneApple =>
      'На iPhone отворете приложението, след като смените часовата зона, за да минат напомнянията на новия местен час.';

  @override
  String get settingsScreenshotsRefused =>
      'Телефонът не прие този избор. Екранни снимки може още да са възможни. Отворете приложението пак и проверете тук.';

  @override
  String get settingsPinForgotten => 'Забравих PIN кода';

  @override
  String get settingsPinForgottenTitle => 'Ако сте забравили PIN кода';

  @override
  String get settingsPinForgottenIntact =>
      'Записите са цели и нищо не се изтрива, но без PIN кода не могат да се отворят, дори от нас. Не бързайте и опитайте пак.';

  @override
  String get settingsPinForgottenBackup =>
      'Ако имате архив: първо се уверете, че файлът е извън този телефон и че знаете паролата му. Записите след архива ще се загубят.';

  @override
  String get settingsPinForgottenReinstall =>
      'После премахнете приложението, инсталирайте го пак и изберете „Имам архив от друг телефон“.';

  @override
  String get settingsPinForgottenNoBackup =>
      'Ако нямате архив, не премахвайте приложението: така записите ще се изтрият завинаги.';

  @override
  String get settingsNoticeWeekdays =>
      'понеделник вторник сряда четвъртък петък събота неделя';

  @override
  String settingsNoticeOnDay(String day, String time) {
    return '$day, $time';
  }

  @override
  String settingsNoticeMissedOn(String when) {
    return 'Не е отбелязан приемът: $when';
  }

  @override
  String settingsNoticeUnclearTitle(String when) {
    return 'Не е записано: $when';
  }

  @override
  String get settingsNoticeUnclearBody =>
      'Докоснахте „Дадено“, след като беше дошъл следващият прием. Отворете и отбележете правилния.';

  @override
  String get settingsNoticeDosesBody => 'Отворете, за да видите подробности.';

  @override
  String get settingsNoticeGiven => 'Дадено';

  @override
  String get settingsNoticeInMinutes => 'След 15 мин';

  @override
  String get settingsNoticeResumeTitle => 'Напомнянията скоро спират';

  @override
  String get settingsNoticeResumeBody =>
      'Отворете приложението, за да продължат.';

  @override
  String get settingsChannelDaily => 'Дневен запис';

  @override
  String get settingsChannelDoses => 'Приеми';

  @override
  String get settingsAccessOff => 'Известията не са разрешени.';

  @override
  String get settingsAccessOffBody =>
      'Докато не ги разрешите, няма да идва нито едно напомняне.';

  @override
  String get settingsAccessAllow => 'Разреши известията';

  @override
  String get settingsAccessPartly =>
      'Част от известията са спрени в настройките на телефона.';

  @override
  String get settingsAccessPartlyBody => 'Тези напомняния няма да идват.';

  @override
  String get settingsAccessOpen => 'Отвори';

  @override
  String get settingsAlarmsOff =>
      'Напомнянията за лекарства може да закъсняват.';

  @override
  String get settingsAlarmsOffBody =>
      'За да пести батерията, телефонът може да ги забави, понякога с до час или повече. Разрешете точните аларми, ако часът е важен.';

  @override
  String get settingsAlarmsAllow => 'Разреши точните аларми';

  @override
  String get settingsRemindersFailed =>
      'Напомнянията не можаха да се нагласят.';

  @override
  String get settingsRemindersFailedBody =>
      'Затворете приложението, отворете го пак и проверете тук.';

  @override
  String get settingsDoseUnsaved =>
      'Прием, който отбелязахте от известие, още не е записан. Проверете приемите за деня.';

  @override
  String get settingsArchiveUnreadable =>
      'Другото приложение не даде файла. Запазете го на телефона и го изберете от „Внасяне“.';

  @override
  String get settingsArchiveWhose => 'Чий е дневникът в този архив?';

  @override
  String get settingsArchiveOwn => 'Мой профил';

  @override
  String get settingsArchivePatient => 'На пациент, лекар съм';

  @override
  String get settingsArchiveWaiting => 'Чака архив';

  @override
  String get settingsArchiveWaitingBody =>
      'Отворихте го от друго приложение. Нищо не се внася, докато не го прегледате.';

  @override
  String get settingsArchiveReview => 'Прегледай';

  @override
  String get settingsArchiveDiscard => 'Не го внасяй';

  @override
  String get settingsArchiveCopying => 'Файлът се отваря…';

  @override
  String get settingsArchiveLater => 'Архивът чака в „Днес“.';

  @override
  String get settingsBackup => 'Напомняне за архив';

  @override
  String get settingsBackupHint =>
      'Най-много едно известие за периода и нито едно, ако за всеки профил има скорошен архив. Без архив записите са само на този телефон.';

  @override
  String settingsBackupWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count седмици',
      one: '1 седмица',
    );
    return '$_temp0';
  }

  @override
  String get settingsBackupEvery => 'Колко седмици след последния архив?';

  @override
  String get settingsNoticeBackupTitle => 'Добро време за архив';

  @override
  String get settingsNoticeBackupBody =>
      'Той пази дневника, ако телефонът се загуби.';

  @override
  String get settingsChannelBackup => 'Архив';

  @override
  String get settingsLock => 'Отключване с пръст или лице';

  @override
  String get settingsLockHint =>
      'Дневникът иска пръст, лице или кода на телефона при отваряне и при всяко връщане в него.';

  @override
  String get settingsLockPinHint =>
      'Дневникът иска Вашия PIN при отваряне и при всяко връщане в него.';

  @override
  String get settingsLockNone => 'Този телефон няма заключване на екрана.';

  @override
  String get settingsLockNoneBody =>
      'Всеки, който го вземе, може да отвори дневника. Най-добре е да включите заключване в настройките на телефона. Може да изберете и PIN само за дневника.';

  @override
  String get settingsLockEmergency =>
      'Спешната карта да се отваря ли без отключване?';

  @override
  String get settingsLockEmergencyHint =>
      'Без отключване всеки, който държи телефона, ще вижда цялата карта на всеки профил: име, рождена дата, тегло, диагноза и генетичен вариант, алергии, рискове, телефони, лечение, последно дадените лекарства и всичко, което сте написали в нея.';

  @override
  String get settingsLockedTitle => 'Дневникът е заключен';

  @override
  String get settingsLockedBody => 'Отключете го, за да продължите.';

  @override
  String get settingsLockRefused =>
      'Телефонът не потвърди, че сте Вие. Опитайте пак или първо заключете и отключете телефона.';

  @override
  String get settingsLockStorage =>
      'Защитеното хранилище на телефона не отговори. Записите Ви не са изтрити.';

  @override
  String get settingsUnlock => 'Отключи';

  @override
  String get settingsUnlockTitle => 'AHC дневник';

  @override
  String get settingsUnlockReason => 'Потвърдете, че сте Вие';

  @override
  String get settingsPinTitle => 'PIN за дневника';

  @override
  String get settingsPinChoose => 'Избери PIN';

  @override
  String get settingsPinChange => 'Смени PIN кода';

  @override
  String get settingsPinRemove => 'Махни PIN кода';

  @override
  String get settingsPinToDevice => 'Ползвай заключването на телефона';

  @override
  String get settingsPinEnter => 'Въведете своя PIN.';

  @override
  String get settingsPinCurrent => 'Сегашен PIN';

  @override
  String get settingsPinNew => 'Изберете 6 цифри';

  @override
  String get settingsPinRepeat => 'Въведете ги още веднъж';

  @override
  String get settingsPinDifferent =>
      'Двата кода са различни. Започнете отначало.';

  @override
  String get settingsPinSaved => 'PIN кодът е избран.';

  @override
  String get settingsPinErase => 'Изтрий последната цифра';

  @override
  String get settingsPinWrong => 'Грешен PIN. Опитайте пак.';

  @override
  String get settingsPinForgot => 'Забравен PIN не може да се възстанови.';

  @override
  String get settingsPinForgotBody =>
      'Записите остават на телефона и нищо не се изтрива, но няма да можете да отворите дневника. Ще трябва да започнете отново от архив, затова го направете сега и запишете PIN кода на сигурно място.';

  @override
  String get settingsPinBetter =>
      'Заключването от настройките на телефона пази всичко в него и не иска отделен PIN.';

  @override
  String get settingsPinBackup => 'Направи архив';

  @override
  String get settingsPinContinue => 'Продължи';

  @override
  String get settingsScreenshots => 'Разрешени екранни снимки';

  @override
  String get settingsScreenshotsHint =>
      'Когато са изключени, телефонът не позволява дневникът да се снима или записва от екрана. В списъка с отворени приложения съдържанието винаги е покрито.';

  @override
  String get settingsFactors => 'Фактори, които показваме';

  @override
  String get settingsFactorsHint =>
      'Изберете само важните фактори и добавете свои. Така дневният запис остава кратък.';

  @override
  String get settingsFactorsPageHint =>
      'Докоснете, за да се показва или скрие фактор в дневния запис.';

  @override
  String get settingsFactorsOwn => 'Ваши';

  @override
  String get settingsFactorName => 'Нов фактор';

  @override
  String get settingsFactorAdd => 'Добави';

  @override
  String get settingsFactorsKept =>
      'Скритият фактор остава в дните, в които сте го отбелязали, и в справките.';

  @override
  String get settingsAbout => 'За приложението';

  @override
  String get settingsAboutHint => 'какво не е, автор, лиценз';

  @override
  String get settingsAboutWhat =>
      'Офлайн дневник за хора с алтернираща хемиплегия и близките им. Записвате какво се случва и го показвате на лекаря.';

  @override
  String get settingsAboutNotDevice => 'Не е медицинско изделие';

  @override
  String get settingsAboutNotDeviceBody =>
      'Приложението не е медицинско изделие и не диагностицира, не лекува и не предотвратява заболявания. Не оценява дали лечението действа и не изчислява дози.';

  @override
  String get settingsAboutDoctor =>
      'То не замества лекаря. Обсъждайте с него всяка промяна в лечението. При спешен случай следвайте плана от лекаря и се обадете на 112.';

  @override
  String get settingsAboutData => 'Данните остават на този телефон';

  @override
  String get settingsAboutDataBody =>
      'Няма акаунт и сървър. Ако телефонът се загуби, записите се връщат само от архив, който сте направили.';

  @override
  String get settingsAboutQuestions => 'Когато ни пишете с въпрос';

  @override
  String get settingsAboutQuestionsBody =>
      'Не изпращайте имена, снимки, видеа, отчети, архиви и пароли. Опишете какво сте докоснали и какво е написал екранът. На екранна снимка може да има здравни данни: първо я прегледайте.';

  @override
  String get settingsAboutAuthor => 'Автор и лиценз';

  @override
  String get settingsAboutSource => 'Изходен код';

  @override
  String get settingsAboutSourceHint =>
      'В GitHub. Отваря се браузърът на телефона.';

  @override
  String get settingsNoBrowserTitle => 'Не е намерен браузър';

  @override
  String settingsNoBrowserBody(String address) {
    return 'Изходният код е на адрес $address. Може да го копирате и да го отворите от друго устройство.';
  }

  @override
  String get settingsCopyAddress => 'Копирай адреса';

  @override
  String get settingsAboutAuthorName =>
      'Антон Кацаров и другите автори на „AHC дневник“, 2026 г.';

  @override
  String get settingsAboutLicense =>
      'Свободен софтуер под GNU General Public License, версия 3 или по-нова, с допълнително разрешение за магазините за приложения. Може да го ползвате, изучавате, споделяте и променяте.';

  @override
  String get settingsAboutWarranty =>
      'Предоставя се без никаква гаранция. Пълният текст е в „Лицензи“.';

  @override
  String get settingsPrivacy => 'Поверителност';

  @override
  String get settingsPrivacyHint => 'къде са данните и кой ги вижда';

  @override
  String get settingsPrivacyShort => 'Накратко';

  @override
  String get settingsPrivacyShortBody =>
      'Не събираме нищо. Приложението няма сървър, акаунт, реклами и статистика и не изпраща нищо само. Издадената версия за Android няма разрешение за интернет.';

  @override
  String get settingsPrivacyWhat => 'Какво въвеждате';

  @override
  String get settingsPrivacyWhatBody =>
      'В профила: име, рождена дата, генетичен вариант и спешна карта с алергии, рискове и телефони за връзка. Здравни записи: пристъпи с даденото и видеа, дневни записи и фактори, лечение, приеми и снимки на опаковки, измервания, прояви и странични ефекти, умения, изследвания, процедури и посещения при лекар. Пази се и историята на поправките: какво е пишело, кога и от кого е сменено. Ако внесете архив от друг човек, тук са и неговите записи; в режим за лекар това са записите на пациентите. Въвеждайте само каквото Ви трябва.';

  @override
  String get settingsPrivacyWhere => 'Къде се пази';

  @override
  String get settingsPrivacyWhereBody =>
      'В шифрована база на този телефон. Ключът е в защитеното хранилище на телефона. Отключването само крие екраните и не променя шифроването.';

  @override
  String get settingsPrivacySettingsFile =>
      'Някои неща са извън базата, във файлове, които не са шифровани. В настройките са езикът, видът, напомнянията и часът им, заключването, изборът за екранните снимки и за бързия запис, номерът за спешна помощ, името на този, който създава архивите (и имената, ползвани преди на този телефон), вътрешни номера на телефона и на профилите, кога е правен последният архив и докога са внесени записите от други телефони. Отделно са докосванията на известие или на бутона за бърз запис и отложените напомняния, само с ден, час и вътрешни номера, докато се обработят; за два дни часовете, за които вече Ви е казано, че приемът не е отбелязан; и това, което показва бутонът: откога тече пристъпът, вътрешните номера и цветовете на профилите и, само ако разрешите, имената им. Други здравни записи няма в тези файлове.';

  @override
  String get settingsPrivacyTemporary =>
      'Някои копия са за кратко в частната временна папка на приложението и не са шифровани: видеото, докато се снима, чака да бъде записано или се гледа; снимката, докато се прави или разглежда; и файловете PDF, Excel и CSV, които споделяте или запазвате. Споделените се изтриват около 10 минути по-късно, останалите веднага след това. Ако приложението спре преди това, се изтриват при следващото му отваряне.';

  @override
  String get settingsPrivacyCloud =>
      'Приложението е изключено от архива на телефона в облака. На iPhone системата приема това като молба, но без ключа копието не може да се прочете.';

  @override
  String get settingsPrivacyLeaves => 'Кога данните излизат от телефона';

  @override
  String get settingsPrivacyLeavesBody =>
      'Само когато Вие запазите, отпечатате или споделите архив, отчет или таблица. Оттам нататък за файла отговарят получателят и приложението, с което го изпращате.';

  @override
  String get settingsPrivacyPlainFiles =>
      'Архивите са шифровани с Вашата парола. Файловете PDF, Excel и CSV не са шифровани.';

  @override
  String get settingsPrivacyErrors => 'Описания на грешки';

  @override
  String get settingsPrivacyErrorsBody =>
      'Последните три описания на грешки се пазят само на този телефон, в нешифрован файл: датата, видът и мястото на грешката в кода, версията, моделът и системата на телефона, езикът и размерът на текста. В тях няма нищо от дневника и не влизат в архивите. Излизат от телефона само ако ги изпратите от „Обратна връзка“, а там може и да ги изтриете.';

  @override
  String get settingsPrivacyFeedback =>
      '„Обратна връзка“ отваря писмо във Вашата поща и само Вие можете да го изпратите. Получаваме само каквото изпратите, заедно с имейл адреса Ви, и го ползваме само за да отговорим и да поправим проблема.';

  @override
  String get settingsPrivacyUndo =>
      'След внасяне на архив приложението пази шифровано копие на промененото, за да можете да отмените внасянето. Архив, отворен от друго приложение, се копира за малко във вътрешна папка и копието се изтрива, щом файлът се прочете или се откажете. Така не се внася нищо, докато не прегледате файла и не потвърдите.';

  @override
  String get settingsPrivacyPin =>
      'Ако изберете собствен PIN, самият код не се пази: в защитеното хранилище на телефона са само стойност за проверката му и броят на грешните опити.';

  @override
  String get settingsPrivacyAccessVibration =>
      'Вибрация (Android): за известията.';

  @override
  String get settingsPrivacyVideo =>
      'Видеата на пристъпи и снимките на опаковки се пазят в шифровани файлове в приложението, а не в галерията на телефона. Влизат в архив само ако изберете.';

  @override
  String get settingsPrivacyAccessCamera =>
      'Камера: когато снимате видео на пристъп или опаковка на лекарство. Микрофон: само за видеото. По желание.';

  @override
  String get settingsPrivacyNotices => 'Известия';

  @override
  String get settingsPrivacyNoticesBody =>
      'В тях никога няма име на човек, а болестта личи само от името на приложението, „AHC дневник“. Телефонът пази чакащите известия извън шифрованата база: с часовете и вътрешни номера. Името на лекарството е в тях само ако го разрешите.';

  @override
  String get settingsPrivacyAccess => 'Разрешения';

  @override
  String get settingsPrivacyAccessNotices =>
      'Известия: за напомнянията. Всичко останало работи и без тях.';

  @override
  String get settingsPrivacyAccessAlarms =>
      'Точни аларми (Android): за да идват навреме напомнянията за лекарства. По желание. Без тях напомнянето може да закъснее, понякога с до час или повече.';

  @override
  String get settingsPrivacyAccessRestart =>
      'Стартиране след рестарт (Android): за да се нагласят пак напомнянията.';

  @override
  String get settingsPrivacyAccessUnlock =>
      'Пръст, лице или код на телефона: проверката прави телефонът и казва на приложението само „да“ или „не“.';

  @override
  String get settingsPrivacyDelete => 'Изтриване';

  @override
  String get settingsPrivacyDeleteBody =>
      '„Изтрий профила“ премахва завинаги от този телефон профила и всичките му записи. Остава само белег с вътрешен номер и час, за да не го върне стар архив. Отделният изтрит запис изчезва от екраните, но остава целият, отбелязан като изтрит, на този телефон и в шифрованите архиви. Остават и предишните версии на поправените записи. Който има архива и паролата му, получава и тях, например близък човек или лекарят. Само пристъп, преместен в друг профил, не оставя нищо след себе си. Премахването на приложението изтрива дневника от този телефон. На iPhone ключът на базата и PIN кодът може да останат в защитеното хранилище; без дневника ключът не отваря нищо, а PIN кодът се изтрива при новия дневник. Вече запазените и споделените файлове и копията на други телефони не се променят.';

  @override
  String get settingsPrivacyLimits => 'От какво не пази';

  @override
  String get settingsPrivacyLimitsBody =>
      'Телефон със зловреден софтуер, отключен телефон в чужди ръце, когато заключването на дневника е изключено, и архив, чиято парола някой знае. Прегледът за печат е прозорец на Android и може да остане видим от скорошните приложения, докато не го затворите. Затворете го, преди да дадете телефона на друг.';

  @override
  String get settingsPrintOpen =>
      'Затворете прегледа за печат, преди да дадете телефона на друг: заключването на дневника не го покрива.';

  @override
  String get settingsPrivacyDate => 'Последна промяна: 23 декември 2026 г.';

  @override
  String settingsFactorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'показват се $count',
      one: 'показва се 1',
      zero: 'не се показва нито един',
    );
    return '$_temp0';
  }

  @override
  String settingsFactorsTitle(String name) {
    return 'Фактори: $name';
  }

  @override
  String settingsFactorAdded(String name) {
    return 'Добавено: $name.';
  }

  @override
  String settingsPinEntered(int count, int total) {
    return 'Въведени са $count от $total цифри';
  }

  @override
  String settingsPinWait(String time) {
    return 'Твърде много грешни опити. Нищо не е изтрито. Може да опитате пак в $time.';
  }

  @override
  String settingsAboutVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get childWelcomeTitle => 'Добре дошли';

  @override
  String get childWelcomeAdd => 'Добавете профил, за да започнете';

  @override
  String get childWelcomeBody =>
      'Стигат име и рождена дата. Всичко остава на този телефон, без акаунт и без интернет.';

  @override
  String get childHaveArchive => 'Имам архив от друг телефон';

  @override
  String get childWelcomeNotice =>
      'Дневникът записва и показва въведеното от Вас. Не поставя диагноза и не замества лекаря.';

  @override
  String get childEdit => 'Промени';

  @override
  String get childListHint =>
      'При един профил изборът горе в „Днес“ не се показва. Появява се, щом добавите втори.';

  @override
  String get childVariant => 'Генетичен вариант';

  @override
  String get childVariantOptional => 'по желание';

  @override
  String get childFormHint =>
      'Стигат име и рождена дата. Рисковете, алергиите и контактите се попълват в спешната карта, когато имате време.';

  @override
  String get childDelete => 'Изтрий профила';

  @override
  String get childDeleteTitle =>
      'Изтриване на профила и всичките му записи от този телефон?';

  @override
  String get childDeleteBody => 'Не може да се отмени. Първо направете архив.';

  @override
  String get childDeleteRunning =>
      'В този профил тече пристъп. И той ще се изтрие.';

  @override
  String get childDeleteBackup => 'Направи архив';

  @override
  String get childDeleteForever => 'Изтрий окончателно';

  @override
  String get childDeleted => 'Профилът и записите в него са изтрити.';

  @override
  String get childDeleteError => 'Профилът не беше изтрит. Опитайте пак.';

  @override
  String get childAdded => 'Профилът е добавен.';

  @override
  String get childUndoHasRecords =>
      'В профила вече има записи или промени и той остава. Ако искате да го махнете, изтрийте го от „Профили“.';

  @override
  String get childSaved => 'Запазено.';

  @override
  String get childVariantExample => 'напр. ATP1A3, D801N';

  @override
  String get childListTitle => 'Профили';

  @override
  String get childAdd => 'Добави профил';

  @override
  String get childAddTitle => 'Нов профил';

  @override
  String get childEditTitle => 'Данни за профила';

  @override
  String get childName => 'Име';

  @override
  String get childBirthDate => 'Рождена дата';

  @override
  String get childNameMissing => 'Попълнете името.';

  @override
  String get childBirthDay => 'Ден';

  @override
  String get childBirthMonth => 'Месец';

  @override
  String get childBirthYear => 'Година';

  @override
  String get childBirthDateHint => 'С цифри, годината е с четири.';

  @override
  String get childBirthDateInvalid =>
      'Няма такава дата, тя е в бъдещето или е преди повече от 120 години.';

  @override
  String get childBirthDateMissing =>
      'Напишете ден, месец и година на раждане.';

  @override
  String get childPrivacy =>
      'Името остава на този телефон. Никога не се показва в известия.';

  @override
  String get childNone => 'Още няма добавен профил.';

  @override
  String get childSwitcher => 'Профил';

  @override
  String get childDiscardTitle => 'Излизане без запазване?';

  @override
  String get childDiscardBody => 'Промененото тук ще се загуби.';

  @override
  String get childDiscardLeave => 'Излез';

  @override
  String get childDiscardStay => 'Продължи';

  @override
  String get databaseMissingTitle => 'Дневникът не е намерен';

  @override
  String get databaseMissingBody =>
      'На този телефон е воден дневник, но файлът му сега го няма. Приложението не го е изтрило.';

  @override
  String get databaseMissingAdvice =>
      'Рестартирайте телефона и опитайте пак. Ако имате архив, внесете го. Новият дневник започва празен.';

  @override
  String get databaseMissingImport => 'Внеси архив';

  @override
  String get databaseMissingNew => 'Започни нов дневник';

  @override
  String get databaseMissingNewTitle => 'Да започне ли празен дневник?';

  @override
  String get databaseMissingNewBody =>
      'Ако старият файл се появи по-късно, приложението вече няма да го ползва.';

  @override
  String get databaseErrorFull =>
      'На телефона няма свободно място. Освободете място и опитайте пак.';

  @override
  String get databaseErrorRead =>
      'Телефонът не успя да прочете или запише файла на дневника.';

  @override
  String get databaseErrorTitle => 'Дневникът не можа да се отвори';

  @override
  String get databaseErrorKept =>
      'Приложението не е изтрило и не е презаписало нищо. Файлът на дневника е още на този телефон.';

  @override
  String get databaseErrorFeedback => 'Пишете ни за проблема';

  @override
  String get databaseErrorKeyMissing =>
      'Ключът, който отключва дневника, липсва от защитеното хранилище на телефона.';

  @override
  String get databaseErrorKeyUnavailable =>
      'Защитеното хранилище на телефона не отговори. Отключете телефона и опитайте пак.';

  @override
  String get databaseErrorCannotRead =>
      'Файлът на дневника не може да се прочете със запазения ключ.';

  @override
  String get databaseErrorNoEncryption =>
      'В тази версия на приложението няма шифроване, затова дневникът не беше отворен.';

  @override
  String get databaseErrorOther =>
      'При отварянето на дневника възникна неочаквана грешка.';

  @override
  String get databaseErrorAdvice =>
      'Не деинсталирайте приложението: това ще изтрие записите. Рестартирайте телефона и опитайте пак.';

  @override
  String get childEpisodeRunning => 'тече пристъп';

  @override
  String get dayStatusDiffers => 'Отговорите са различни';

  @override
  String dayStatusWho(String who, String answer) {
    return '$who: $answer';
  }

  @override
  String get dayStatusYou => 'Вие';

  @override
  String get dayStatusOther => 'Друг телефон';

  @override
  String get dayStatusChoose =>
      'Изберете кое остава. Другият отговор се пази в своя запис.';

  @override
  String dayStatusDecided(String answer) {
    return 'Избрано е: $answer.';
  }

  @override
  String dayStatusKeep(String answer) {
    return 'Остава „$answer“';
  }

  @override
  String get dayLaneOther => 'Гърч, друго';

  @override
  String get dayLanesEmpty => 'Няма записани пристъпи';

  @override
  String dayLanesAbout(String value) {
    return 'около $value';
  }

  @override
  String get dayLanesUnknownEnd => 'с неизвестен край';

  @override
  String dayLanesItem(String type, String time, String duration) {
    return '$type, $time, $duration';
  }

  @override
  String get bodyLabel => 'Засегнати части на тялото';

  @override
  String get bodyLeftMark => 'ляво';

  @override
  String get bodyRightMark => 'дясно';

  @override
  String get bodyFrontHint =>
      'Фигурата е с лице към Вас: ляво и дясно са на самия човек, не Вашите.';

  @override
  String get bodyLeftSide => 'Лява половина';

  @override
  String get bodyRightSide => 'Дясна половина';

  @override
  String get bodyBothSides => 'Двете страни';

  @override
  String get bodyNotRecorded => 'мястото не е отбелязано';

  @override
  String get enumEpisodePlegia => 'Плегия';

  @override
  String get enumEpisodeDystonia => 'Дистония';

  @override
  String get enumEpisodeMixed => 'Смесен';

  @override
  String get enumEpisodeSeizure => 'Гърч';

  @override
  String get enumEpisodeEyes => 'Очи';

  @override
  String get enumEpisodeUnknown => 'Не знам';

  @override
  String get enumEpisodeOther => 'Друго';

  @override
  String get enumEpisodePlegiaHint => 'отпуснато, слабо';

  @override
  String get enumEpisodeDystoniaHint => 'сковано, усукано';

  @override
  String get enumEpisodeMixedHint => 'и двете';

  @override
  String get enumEpisodeSeizureHint => 'потрепва, не реагира';

  @override
  String get enumEpisodeEyesHint => 'трептят, бягат';

  @override
  String get enumEpisodeUnknownHint => 'ще реша после';

  @override
  String get enumSeverityMild => 'Лек';

  @override
  String get enumSeverityModerate => 'Среден';

  @override
  String get enumSeveritySevere => 'Тежък';

  @override
  String get enumSeverityCannotTell => 'Не мога да преценя';

  @override
  String get enumSeverityMildHint => 'прави част от обичайните неща';

  @override
  String get enumSeverityModerateHint => 'спира, но гълта и се успокоява';

  @override
  String get enumSeveritySevereHint => 'не гълта, не говори или силно боли';

  @override
  String get enumBodyFace => 'лице';

  @override
  String get enumBodyRightArm => 'дясна ръка';

  @override
  String get enumBodyLeftArm => 'лява ръка';

  @override
  String get enumBodyTrunk => 'тяло';

  @override
  String get enumBodyRightLeg => 'десен крак';

  @override
  String get enumBodyLeftLeg => 'ляв крак';

  @override
  String get enumStateWeakness => 'Слабост през деня';

  @override
  String get enumStateStiffness => 'Скованост през деня';

  @override
  String get enumGradeNone => 'Няма';

  @override
  String get enumGradeMild => 'Лека';

  @override
  String get enumGradeModerate => 'Средна';

  @override
  String get enumGradeSevere => 'Силна';

  @override
  String get enumGradeMildHint => 'движи, но по-слабо';

  @override
  String get enumGradeModerateHint => 'трудно го ползва';

  @override
  String get enumGradeSevereHint => 'не може да го ползва';

  @override
  String get enumDayPartMorning => 'Сутрин';

  @override
  String get enumDayPartAfternoon => 'Следобед';

  @override
  String get enumDayPartEvening => 'Вечер';

  @override
  String get enumDayPartAll => 'Цял ден';

  @override
  String get enumOverallMuchWorse => 'Много по-зле';

  @override
  String get enumOverallWorse => 'По-зле';

  @override
  String get enumOverallSlightlyWorse => 'Малко по-зле';

  @override
  String get enumOverallUsual => 'Обичаен';

  @override
  String get enumOverallSlightlyBetter => 'Малко по-добре';

  @override
  String get enumOverallBetter => 'По-добре';

  @override
  String get enumOverallMuchBetter => 'Много по-добре';

  @override
  String get enumLevelWorse => 'По-зле';

  @override
  String get enumLevelUsual => 'Обичайно';

  @override
  String get enumLevelBetter => 'По-добре';

  @override
  String get enumFactorWater => 'Къпане, вода';

  @override
  String get enumFactorEmotion => 'Вълнение, стрес';

  @override
  String get enumFactorTemperature => 'Горещо или студено';

  @override
  String get enumFactorExertion => 'Натоварване';

  @override
  String get enumFactorTiredness => 'Умора, малко сън';

  @override
  String get enumFactorLight => 'Силна светлина';

  @override
  String get enumFactorIllness => 'Болест, температура';

  @override
  String get enumFactorTravel => 'Пътуване, промяна';

  @override
  String get enumFactorFood => 'Храна, пропуснато ядене';

  @override
  String get enumFactorNoise => 'Шум, много хора';

  @override
  String get enumFactorMedicineOrProcedure => 'Ново лекарство или процедура';

  @override
  String get enumFactorPainOrConstipation => 'Болка или запек';

  @override
  String get enumFactorRoutineChange => 'Смяна на рутината';

  @override
  String get enumFactorMenstruation => 'Менструация';

  @override
  String get enumFactorAlcohol => 'Алкохол';

  @override
  String get enumIntakeGiven => 'Дадено';

  @override
  String get enumIntakePartly => 'Частично';

  @override
  String get enumIntakeMissed => 'Пропуснато';

  @override
  String get enumIntakeVomited => 'Повърна го';

  @override
  String get enumIntakeLater => 'По-късно';

  @override
  String get enumIntakeUnknown => 'Не знам';

  @override
  String get enumCategoryMedicine => 'Лекарство';

  @override
  String get enumCategorySupplement => 'Добавка';

  @override
  String get enumCategoryCbd => 'CBD, масло';

  @override
  String get enumCategoryDiet => 'Диета, храна';

  @override
  String get enumCategoryOxygen => 'Кислород';

  @override
  String get enumCategoryMeasure => 'Друг метод';

  @override
  String get enumCategoryOther => 'Друго';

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
  String get enumUnitDrops => 'капки';

  @override
  String get enumUnitTablets => 'табл.';

  @override
  String get enumUnitCapsules => 'капс.';

  @override
  String get enumRouteMouth => 'през устата';

  @override
  String get enumRouteCheek => 'в бузата';

  @override
  String get enumRouteNose => 'в носа';

  @override
  String get enumRouteRectal => 'ректално';

  @override
  String get enumRouteTube => 'през сонда';

  @override
  String get enumRouteInhaled => 'инхалация';

  @override
  String get enumRouteOther => 'друго';

  @override
  String get enumChangeStarted => 'започнато';

  @override
  String get enumChangeStopped => 'спряно';

  @override
  String get enumChangeDose => 'нова доза';

  @override
  String get enumChangeTime => 'друг час';

  @override
  String get enumChangeDays => 'други дни';

  @override
  String get enumBeforeNothing => 'Нищо особено';

  @override
  String get enumBeforeUnknown => 'Не знам';

  @override
  String get enumEndExact => 'Точен край';

  @override
  String get enumEndApproximate => 'Приблизителен край';

  @override
  String get enumEndUnknown => 'Краят не е видян';

  @override
  String get enumPlaceHome => 'У дома';

  @override
  String get enumPlaceAway => 'Извън дома';

  @override
  String get enumOriginOwn => 'Мой профил';

  @override
  String get enumOriginPatient => 'Пациент';

  @override
  String get enumObservationTemperature => 'Температура';

  @override
  String get enumObservationOxygenSaturation => 'Сатурация';

  @override
  String get enumObservationPulse => 'Пулс';

  @override
  String get enumObservationWeight => 'Тегло';

  @override
  String get enumObservationSymptom => 'Проява или страничен ефект';

  @override
  String get enumObservationSkillLost => 'Загубено умение';

  @override
  String get enumObservationSkillGained => 'Ново умение';

  @override
  String get enumObservationProcedure => 'Процедура или анестезия';

  @override
  String get enumObservationEcg => 'ЕКГ';

  @override
  String get enumObservationEeg => 'ЕЕГ';

  @override
  String get enumObservationVisit => 'Посещение при лекар';

  @override
  String get enumObservationOther => 'Друго';

  @override
  String get enumAttachmentVideo => 'Видео';

  @override
  String get enumAttachmentPhoto => 'Снимка';

  @override
  String get enumChangeOther => 'друга промяна';

  @override
  String get setupTitle => 'Настройка';

  @override
  String setupStep(int step, int total) {
    return 'Стъпка $step от $total';
  }

  @override
  String get setupProfileHint =>
      'Щом го запишете, дневникът работи. Следват няколко кратки стъпки и всяка може да се пропусне.';

  @override
  String get setupSaveContinue => 'Запази и продължи';

  @override
  String get setupSaveStart => 'Запази и настрой стъпка по стъпка';

  @override
  String get setupStart => 'Настрой стъпка по стъпка';

  @override
  String get setupFinishTitle => 'Довърши настройката';

  @override
  String get setupFinishHint => 'стъпка по стъпка';

  @override
  String setupFinishBody(String step) {
    return 'Следва: $step. Записаното досега е запазено.';
  }

  @override
  String get setupResume => 'Продължи';

  @override
  String get setupHide => 'Не показвай повече';

  @override
  String get setupHidden => 'Остава в „Още“.';

  @override
  String get setupLater => 'Довърши по-късно';

  @override
  String get setupNext => 'Напред';

  @override
  String get setupSkip => 'Пропусни';

  @override
  String get setupTreatment => 'Лечение, което се приема редовно';

  @override
  String get setupTreatmentBody =>
      'Лекарства, добавки, CBD масло, диета. Добавяйте едно по едно, точно както са предписани. После приемите се отбелязват с едно докосване в „Днес“.';

  @override
  String get setupAdd => 'Добави';

  @override
  String get setupAddMore => 'Добави още';

  @override
  String get setupTakesNothing => 'Не приема нищо';

  @override
  String get setupTakesNothingMarked => 'Отговорено е: не приема нищо.';

  @override
  String get setupAnswerLater => 'По-късно';

  @override
  String get setupReminders => 'Напомняния за приемите';

  @override
  String get setupRemindersBody =>
      'Напомнянето идва в часовете, които въведохте. Приемът се отбелязва направо от известието.';

  @override
  String get setupAccessWhy => 'За напомняне е нужно разрешение от телефона.';

  @override
  String get setupAccessHow =>
      'След докосването телефонът ще попита дали приложението може да показва известия. Нужни са само за напомняния, реклами няма.';

  @override
  String get setupNamesHidden =>
      'Името на лекарството не се вижда в известието, докато не го разрешите в „Настройки“.';

  @override
  String get setupEpisode => 'При пристъп';

  @override
  String get setupEpisodeBody =>
      'Въведете само това, което лекарят е предписал за пристъп. Появява се като бутон в самия пристъп и в спешната карта. Приложението не предлага лекарство, доза или кога да се даде.';

  @override
  String get setupEpisodePlan => 'По плана от лекаря';

  @override
  String get setupPhones => 'Телефони за спешната карта';

  @override
  String get setupPhonesNone => 'Още няма въведени телефони.';

  @override
  String get setupPhonesEdit => 'Добави или промени телефон';

  @override
  String get setupDetails => 'Какво още да се следи';

  @override
  String get setupDetailsBody =>
      'Пристъпите, дневният запис и лечението вече се следят. Това е по желание. Включете само нужното: по-малко полета се попълват по-лесно.';

  @override
  String setupDetailsCount(int count, int total) {
    return '$count от $total';
  }

  @override
  String get setupDetailsChoose => 'Избери поотделно';

  @override
  String get setupDetailsTreatment =>
      'Там са и полетата към лечението: лекарствена форма, капки в 1 ml, срок на годност, кой даде дозата, снимка.';

  @override
  String get setupGroupEffects => 'Странични ефекти и умения';

  @override
  String get setupGroupEffectsHint => 'какво сте забелязали и от кога';

  @override
  String get setupGroupWellbeing => 'Умора, болка и падания';

  @override
  String get setupGroupWellbeingHint => 'въпроси в дневния запис';

  @override
  String get setupGroupEating => 'Хранене и храносмилане';

  @override
  String get setupGroupEatingHint =>
      'задавяне, повръщане и ходене по голяма нужда';

  @override
  String get setupGroupMeasurements => 'Измервания с уред';

  @override
  String get setupGroupMeasurementsHint =>
      'температура, сатурация, пулс и тегло';

  @override
  String get setupGroupVisits => 'Прегледи и изследвания';

  @override
  String get setupGroupVisitsHint =>
      'посещения при лекар, ЕКГ и ЕЕГ, процедури';

  @override
  String get setupGroupEpisodes => 'Повече за пристъпите';

  @override
  String get setupGroupEpisodesHint =>
      'реакция, цвят, дишане, къде се случи и други';

  @override
  String get setupDailyBody =>
      'Дневният запис отнема под минута. С него и спокойните дни се виждат в справките, а не само пристъпите.';

  @override
  String get setupQuick => 'Бърз запис от заключен екран';

  @override
  String get setupQuickBody =>
      'Пристъпът се записва с едно докосване, без да търсите приложението. Подробностите се добавят после.';

  @override
  String get setupData => 'Пазене на данните';

  @override
  String get setupDataBody =>
      'Записите са само на този телефон. Няма акаунт и нищо не се изпраща. При счупен или загубен телефон се връщат само от архив: прави се от „Още“.';

  @override
  String get setupDone => 'Готово';

  @override
  String get setupDoneBody =>
      'Дневникът работи. Всичко може да се промени по всяко време.';

  @override
  String get setupToToday => 'Към „Днес“';

  @override
  String get setupNotSet => 'не е настроено';

  @override
  String setupEntered(int count) {
    return 'въведени: $count';
  }

  @override
  String setupPhonesCount(int count) {
    return 'телефони: $count';
  }

  @override
  String setupOnCount(int count) {
    return 'включени: $count';
  }

  @override
  String get setupTakesNothingAnswer => 'не приема нищо, по Ваш отговор';

  @override
  String get setupOn => 'включени';

  @override
  String get setupNoAccess => 'известията не са разрешени';

  @override
  String setupDailyAt(String time) {
    return 'всеки ден в $time';
  }

  @override
  String get setupQuickCheck => 'проверете дали се вижда на екрана';

  @override
  String get setupLockOn => 'заключването е включено';

  @override
  String get setupBackupOn => 'има напомняне за архив';

  @override
  String setupWhere(String place) {
    return 'Къде: $place';
  }

  @override
  String get setupInTreatment => '„Лечение“';

  @override
  String get setupInSettings => '„Още“, „Настройки“';

  @override
  String get setupInEpisode => '„Лечение“ и „Спешна карта“';

  @override
  String get setupInDetails => '„Още“, „Подробности“';

  @override
  String get setupInQuick => '„Още“, „Заключен екран“';

  @override
  String get setupInData => '„Още“, „Настройки“ и „Архив“';

  @override
  String get detailsTemperatureHint => 'ако я мерите при болест или пристъп';

  @override
  String get detailsPulseHint => 'ако имате уред';

  @override
  String get detailsWeightHint => 'показва се и в спешната карта';

  @override
  String get detailsFatigueHint => 'колко силна е била през деня';

  @override
  String get detailsPainHint => 'колко силна е била през деня';

  @override
  String get detailsFallsHint => 'брой за деня';

  @override
  String get detailsBowelMovementHint => 'имало ли е през деня';

  @override
  String get detailsVomitingHint => 'имало ли е през деня';

  @override
  String get detailsFormHint => 'таблетки, капки, разтвор и други';

  @override
  String get detailsExpiresHint => 'за всеки продукт от лечението';

  @override
  String get detailsMissedReasonHint => 'причината остава при приема';

  @override
  String get detailsGivenByHint => 'ако лекарствата се дават от няколко души';

  @override
  String get detailsEpisodeRespondsHint => 'отговаря ли по време на пристъпа';

  @override
  String get detailsEpisodeColourChangeHint => 'на кожата или устните';

  @override
  String get detailsEpisodeBreathingPauseHint => 'дали е спирало дишането';

  @override
  String get detailsEpisodeStridorHint =>
      'шум при вдишване по време на пристъпа';

  @override
  String get detailsEpisodeSwallowingHint => 'отделно от трудното дишане';

  @override
  String get detailsEpisodeOwnTypeHint =>
      'Вашето име, когато видовете не стигат';

  @override
  String get detailsEpisodeSeriesHint => 'един запис за много поредни';

  @override
  String get detailsEpisodeContinuationHint =>
      'когато пристъпът се върне след събуждане';

  @override
  String get detailsEpisodePlaceHint => 'у дома или другаде';

  @override
  String get detailsEpisodeDoctorConfirmedHint =>
      'отговорът на лекаря, отделно от Вашето мнение';

  @override
  String get detailsEpisodeBackToUsualHint => 'и след колко време';
}
