// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'HabitSpark';

  @override
  String get navToday => 'Сьогодні';

  @override
  String get navProgress => 'Прогрес';

  @override
  String get navAvatar => 'Аватар';

  @override
  String get navSettings => 'Налаштування';

  @override
  String get todayTitle => 'Сьогодні';

  @override
  String get todayPlaceholderTitle => 'Тут з\'являться ваші щоденні звички';

  @override
  String get todayPlaceholderSubtitle =>
      'Відмічайте повне виконання або користуйтеся правилом 2 хвилин, щоб зберігати серію та отримувати токени.';

  @override
  String get todayProgressLabel => 'Прогрес за день';

  @override
  String todayProgressCount(int completed, int total) {
    return 'Виконано $completed з $total';
  }

  @override
  String get todayAllCompleted => 'Усі звички на сьогодні виконано!';

  @override
  String get todayEmptyTitle => 'Ще немає звичок';

  @override
  String get todayEmptySubtitle =>
      'Натисніть «+», щоб створити першу звичку та почати заробляти токени.';

  @override
  String get todayRestDayTitle => 'На сьогодні нічого не заплановано';

  @override
  String get todayRestDaySubtitle =>
      'Відпочиньте сьогодні або натисніть «+», щоб додати звичку на цей день.';

  @override
  String get todayAddHabitTooltip => 'Додати звичку';

  @override
  String get todayEditHabitTooltip => 'Редагувати звичку';

  @override
  String todayTokensLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count токенів',
      many: '$count токенів',
      few: '$count токени',
      one: '$count токен',
    );
    return '$_temp0';
  }

  @override
  String todayTokenDeltaPositive(int amount) {
    return '+$amount';
  }

  @override
  String todayTokenDeltaNegative(int amount) {
    return '-$amount';
  }

  @override
  String get todayTwoMinuteButton => '2 хв';

  @override
  String get todayTwoMinuteTooltip => 'Виконати за правилом 2 хв (+5)';

  @override
  String get todayFullCompleteTooltip => 'Позначити повне виконання (+10)';

  @override
  String get todayTwoMinuteCompletedBadge => 'Правило 2 хв';

  @override
  String get todayCompletedBadge => 'Виконано';

  @override
  String todayHabitStackDisplay(String anchor) {
    return 'Після: $anchor';
  }

  @override
  String todayTwoMinuteHint(String rule) {
    return '2 хв: $rule';
  }

  @override
  String get todayGestureHint =>
      'Свайп праворуч — редагувати • Ліворуч — видалити';

  @override
  String get todaySwipeEditLabel => 'Редагувати';

  @override
  String get todaySwipeDeleteLabel => 'Видалити';

  @override
  String get todayTwoMinuteActionButton => '2 хв (+5)';

  @override
  String get todayTwoMinuteDoneLabel => '2 хв зроблено';

  @override
  String get todayFullActionButton => 'Повністю (+10)';

  @override
  String get todayUpgradeFullActionButton => 'Доробити (+5)';

  @override
  String get todayCompletedLockedBadge => 'Виконано на сьогодні';

  @override
  String todayComebackBonusSnackBar(int bonus) {
    return '2 дні поспіль довиконання! Бонус +$bonus токенів';
  }

  @override
  String get habitFormCreateTitle => 'Нова звичка';

  @override
  String get habitFormEditTitle => 'Редагувати звичку';

  @override
  String get habitFormSaveButton => 'Зберегти';

  @override
  String get habitFormDeleteButton => 'Видалити звичку';

  @override
  String get habitFormDeleteDialogTitle => 'Видалити звичку?';

  @override
  String get habitFormDeleteDialogBody =>
      'Звичку буде прибрано з вашого розкладу. Зароблені токени збережуться.';

  @override
  String get habitFormCancelButton => 'Скасувати';

  @override
  String get habitFormConfirmDeleteButton => 'Видалити';

  @override
  String get habitFormNameLabel => 'Назва звички';

  @override
  String get habitFormNameHint => 'Напр. Читати книгу';

  @override
  String get habitFormNameRequired => 'Введіть назву звички';

  @override
  String get habitFormTwoMinuteLabel => 'Правило 2 хвилин (необов\'язково)';

  @override
  String get habitFormTwoMinuteHint => 'Напр. Прочитати 1 сторінку';

  @override
  String get habitFormTwoMinuteHelper =>
      'Мінімальна версія дії для складних днів (+5 токенів)';

  @override
  String get habitFormStackLabel => 'Накладання звичок (необов\'язково)';

  @override
  String get habitFormStackHint => 'Напр. Ранкова кава';

  @override
  String get habitFormStackHelper => 'Існуюча дія, яка запускає цю звичку';

  @override
  String habitFormStackPreview(String anchor, String habit) {
    return 'Після «$anchor» я зроблю «$habit»';
  }

  @override
  String get habitFormScheduleLabel => 'Графік';

  @override
  String get habitFormScheduleError => 'Оберіть хоча б один день';

  @override
  String get habitFormEverydayLabel => 'Щодня';

  @override
  String get habitFormColorLabel => 'Колір';

  @override
  String get habitFormIconLabel => 'Іконка';

  @override
  String get habitFormReminderSection => 'Нагадування';

  @override
  String get habitFormReminderSwitchLabel => 'Увімкнути нагадування';

  @override
  String get habitFormReminderSwitchSubtitle =>
      'Надсилати сповіщення у вибрані дні тижня';

  @override
  String get habitFormReminderTimeLabel => 'Час нагадування';

  @override
  String get habitFormReminderPermissionDenied =>
      'Дозвіл на сповіщення відхилено. Увімкніть сповіщення в налаштуваннях пристрою, щоб отримувати нагадування.';

  @override
  String get notificationChannelName => 'Нагадування про звички';

  @override
  String get notificationChannelDescription =>
      'Заплановані нагадування для ваших щоденних звичок';

  @override
  String notificationReminderTitle(String habitName) {
    return 'Час для звички: $habitName';
  }

  @override
  String get notificationReminderBodyDefault =>
      'Зробіть маленький крок сьогодні — навіть 2 хвилини мають значення!';

  @override
  String notificationReminderBodyTwoMinute(String rule) {
    return 'Або почніть із 2 хвилин: $rule';
  }

  @override
  String get weekdayShortMon => 'Пн';

  @override
  String get weekdayShortTue => 'Вт';

  @override
  String get weekdayShortWed => 'Ср';

  @override
  String get weekdayShortThu => 'Чт';

  @override
  String get weekdayShortFri => 'Пт';

  @override
  String get weekdayShortSat => 'Сб';

  @override
  String get weekdayShortSun => 'Нд';

  @override
  String get progressTitle => 'Прогрес';

  @override
  String get progressPlaceholderTitle => 'Теплова карта та серії';

  @override
  String get progressPlaceholderSubtitle =>
      'Тут відображатимуться сітка активності, поточна та найкраща серії.';

  @override
  String get progressEmptyTitle => 'Ваш прогрес починається з першої звички';

  @override
  String get progressEmptySubtitle =>
      'Створіть звичку на вкладці «Сьогодні», щоб відстежувати серії та теплову карту за 12 тижнів.';

  @override
  String get progressStatCurrentStreak => 'Поточна серія';

  @override
  String get progressStatBestStreak => 'Найкраща серія';

  @override
  String get progressStatTotalCompletions => 'Всього виконань';

  @override
  String get progressStatTokenBalance => 'Баланс токенів';

  @override
  String progressDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count днів',
      many: '$count днів',
      few: '$count дні',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get progressNeverMissTwiceTitle => 'Не пропускай двічі';

  @override
  String get progressNeverMissTwiceMessage =>
      'Вчора був пропуск — головне не пропустити двічі!';

  @override
  String get progressHeatmapTitle => 'Останні 12 тижнів';

  @override
  String get progressHeatmapLegendLess => 'Менше';

  @override
  String get progressHeatmapLegendMore => 'Більше';

  @override
  String get progressHeatmapTapHint =>
      'Натисніть на клітинку, щоб побачити деталі';

  @override
  String progressHeatmapDayDetails(
    String date,
    int completed,
    int scheduled,
    int percent,
  ) {
    return '$date • Виконано $completed з $scheduled звичок ($percent%)';
  }

  @override
  String progressHeatmapDayNoScheduled(String date, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: 'Виконано $completed звичок',
      many: 'Виконано $completed звичок',
      few: 'Виконано $completed звички',
      one: 'Виконано 1 звичку',
      zero: 'Немає виконаних звичок',
    );
    return '$date • $_temp0';
  }

  @override
  String get progressHabitStreaksTitle => 'Серії за звичками';

  @override
  String progressHabitCurrentLabel(String days) {
    return 'Поточна: $days';
  }

  @override
  String progressHabitBestLabel(String days) {
    return 'Найкраща: $days';
  }

  @override
  String progressHabitTotalLabel(int count) {
    return 'Всього: $count';
  }

  @override
  String get progressThisWeekTitle => 'Поточний тиждень';

  @override
  String get progressStatWeeklyCompletions => 'За цей тиждень';

  @override
  String progressWeeklySummaryCount(int completed, int scheduled) {
    return 'Виконано $completed з $scheduled запланованих';
  }

  @override
  String get progressAllTimeButton => 'Загальний прогрес';

  @override
  String get progressAllTimeButtonSubtitle =>
      'Теплова карта за 12 тижнів, найкращі серії та звички';

  @override
  String get progressAllTimeTitle => 'Загальний прогрес';

  @override
  String get avatarTitle => 'Аватар';

  @override
  String get avatarPlaceholderTitle => 'Аватар і магазин';

  @override
  String get avatarPlaceholderSubtitle =>
      'Витрачайте зароблені токени та відкривайте нагороди за серії для кастомізації аватара.';

  @override
  String avatarBestStreakLabel(String days) {
    return 'Найкраща серія: $days';
  }

  @override
  String get avatarSlotBackground => 'Фон';

  @override
  String get avatarSlotOutfit => 'Одяг';

  @override
  String get avatarSlotAccessory => 'Аксесуари';

  @override
  String get avatarSlotHat => 'Головні убори';

  @override
  String avatarBuyForTokens(int price) {
    return 'Купити ($price)';
  }

  @override
  String avatarLockedMilestone(int days) {
    return 'Серія $days дн.';
  }

  @override
  String get avatarLockedBadge => 'Заблоковано';

  @override
  String get avatarEquipButton => 'Одягти';

  @override
  String get avatarEquippedButton => 'Одягнено';

  @override
  String get avatarUnequipTooltip => 'Натисніть, щоб зняти';

  @override
  String get avatarUnequipSlotButton => 'Зняти';

  @override
  String get avatarInsufficientTokens => 'Недостатньо токенів';

  @override
  String avatarPurchasedMessage(String itemName) {
    return 'Відкрито: $itemName';
  }

  @override
  String avatarMilestoneRequirementMessage(int days) {
    return 'Потрібна найкраща серія $days днів';
  }

  @override
  String get avatarItemBgMeadow => 'Ранковий луг';

  @override
  String get avatarItemBgSunset => 'Захід сонця';

  @override
  String get avatarItemBgNightSky => 'Зоряне небо';

  @override
  String get avatarItemBgAurora => 'Північне сяйво';

  @override
  String get avatarItemOutfitHoodie => 'Затишне худі';

  @override
  String get avatarItemOutfitSport => 'Спортивна куртка';

  @override
  String get avatarItemOutfitBlazer => 'Стильний піджак';

  @override
  String get avatarItemOutfitCape => 'Плащ героя';

  @override
  String get avatarItemAccGlasses => 'Круглі окуляри';

  @override
  String get avatarItemAccScarf => 'Теплий шарф';

  @override
  String get avatarItemAccHeadphones => 'Навушники';

  @override
  String get avatarItemAccSparkAura => 'Аура іскри';

  @override
  String get avatarItemHatBeanie => 'В\'язана шапка';

  @override
  String get avatarItemHatCap => 'Кепка';

  @override
  String get avatarItemHatWizard => 'Капелюх чарівника';

  @override
  String get avatarItemHatCrown => 'Корона легенди';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get settingsAppearanceSection => 'Оформлення';

  @override
  String get settingsThemeLabel => 'Тема оформлення';

  @override
  String get settingsThemeSystem => 'Системна';

  @override
  String get settingsThemeDayNight => 'День / Ніч';

  @override
  String get settingsThemeDayNightSubtitle =>
      'Світла 07:00–20:00 • Темна 20:00–07:00';

  @override
  String get settingsThemeLight => 'Світла';

  @override
  String get settingsThemeDark => 'Темна';

  @override
  String get settingsLanguageSection => 'Мова';

  @override
  String get settingsLanguageLabel => 'Мова додатку';

  @override
  String get settingsLanguageSystem => 'Системна';

  @override
  String get settingsLanguageUkrainian => 'Українська';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsTutorialSection => 'Навчання';

  @override
  String get settingsReplayOnboarding => 'Показати навчання знову';

  @override
  String get settingsReplayOnboardingSubtitle =>
      'Правило 2 хвилин, токени, свайпи та бонуси';

  @override
  String get onboardingCloseTooltip => 'Закрити навчання';

  @override
  String get onboardingNextButton => 'Далі';

  @override
  String get onboardingDoneButton => 'Почати';

  @override
  String get onboardingTapHint =>
      'Торкніться зліва або справа, щоб перемикати слайди';

  @override
  String get onboardingSlide1Title => 'Правило 2 хвилин';

  @override
  String get onboardingSlide1Body =>
      'Бракує сил чи часу? Натисніть «2 хв», щоб виконати мінімальну версію звички та зберегти щоденний ритм.';

  @override
  String get onboardingSlide1Badge => '+5 токенів';

  @override
  String get onboardingSlide2Title => 'Система токенів';

  @override
  String get onboardingSlide2Body =>
      'Отримуйте +5 токенів за правило 2 хвилин та +10 за повне виконання. Після повного виконання результат фіксується на сьогодні!';

  @override
  String get onboardingSlide2Badge => '+10 токенів';

  @override
  String get onboardingSlide3Title => 'Швидкі свайпи на картках';

  @override
  String get onboardingSlide3Body =>
      'Свайпніть картку звички праворуч, щоб відкрити редагування, або ліворуч — щоб видалити її з підтвердженням.';

  @override
  String get onboardingSlide3EditChip => 'Праворуч -> Редагувати';

  @override
  String get onboardingSlide3DeleteChip => 'Ліворуч <- Видалити';

  @override
  String get onboardingSlide4Title => 'Бонус за повернення';

  @override
  String get onboardingSlide4Body =>
      'Почали з 2 хвилин, а пізніше повернулися і доробили повністю? Зробіть так 2 дні поспіль — і отримаєте бонус +5 токенів!';

  @override
  String get onboardingSlide4Badge => '+5 бонус';
}
