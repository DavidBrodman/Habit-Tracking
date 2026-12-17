// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'HabitSpark';

  @override
  String get navToday => 'Today';

  @override
  String get navProgress => 'Progress';

  @override
  String get navAvatar => 'Avatar';

  @override
  String get navSettings => 'Settings';

  @override
  String get todayTitle => 'Today';

  @override
  String get todayPlaceholderTitle => 'Your daily habits will appear here';

  @override
  String get todayPlaceholderSubtitle =>
      'Track full completions or use the 2-minute rule to keep your streak alive and earn tokens.';

  @override
  String get todayProgressLabel => 'Daily progress';

  @override
  String todayProgressCount(int completed, int total) {
    return '$completed of $total done';
  }

  @override
  String get todayAllCompleted => 'All habits completed for today!';

  @override
  String get todayEmptyTitle => 'No habits yet';

  @override
  String get todayEmptySubtitle =>
      'Tap + to create your first habit and start earning tokens.';

  @override
  String get todayRestDayTitle => 'Nothing scheduled for today';

  @override
  String get todayRestDaySubtitle =>
      'Enjoy your rest day or tap + to add a habit for today.';

  @override
  String get todayAddHabitTooltip => 'Add habit';

  @override
  String get todayEditHabitTooltip => 'Edit habit';

  @override
  String todayTokensLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tokens',
      one: '$count token',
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
  String get todayTwoMinuteButton => '2 min';

  @override
  String get todayTwoMinuteTooltip => 'Complete with 2-minute rule (+5)';

  @override
  String get todayFullCompleteTooltip => 'Mark full completion (+10)';

  @override
  String get todayTwoMinuteCompletedBadge => '2-min rule';

  @override
  String get todayCompletedBadge => 'Done';

  @override
  String todayHabitStackDisplay(String anchor) {
    return 'After $anchor';
  }

  @override
  String todayTwoMinuteHint(String rule) {
    return '2 min: $rule';
  }

  @override
  String get todayGestureHint => 'Swipe right to edit • Swipe left to delete';

  @override
  String get todaySwipeEditLabel => 'Edit';

  @override
  String get todaySwipeDeleteLabel => 'Delete';

  @override
  String get todayTwoMinuteActionButton => '2 min (+5)';

  @override
  String get todayTwoMinuteDoneLabel => '2 min done';

  @override
  String get todayFullActionButton => 'Full (+10)';

  @override
  String get todayUpgradeFullActionButton => 'Finish (+5)';

  @override
  String get todayCompletedLockedBadge => 'Completed for today';

  @override
  String todayComebackBonusSnackBar(int bonus) {
    return '2-day comeback streak! Bonus +$bonus tokens';
  }

  @override
  String get habitFormCreateTitle => 'New habit';

  @override
  String get habitFormEditTitle => 'Edit habit';

  @override
  String get habitFormSaveButton => 'Save';

  @override
  String get habitFormDeleteButton => 'Delete habit';

  @override
  String get habitFormDeleteDialogTitle => 'Delete habit?';

  @override
  String get habitFormDeleteDialogBody =>
      'This habit will be removed from your schedule. Your earned tokens will stay.';

  @override
  String get habitFormCancelButton => 'Cancel';

  @override
  String get habitFormConfirmDeleteButton => 'Delete';

  @override
  String get habitFormNameLabel => 'Habit name';

  @override
  String get habitFormNameHint => 'e.g. Read a book';

  @override
  String get habitFormNameRequired => 'Please enter a habit name';

  @override
  String get habitFormTwoMinuteLabel => '2-minute rule (optional)';

  @override
  String get habitFormTwoMinuteHint => 'e.g. Read 1 page';

  @override
  String get habitFormTwoMinuteHelper =>
      'Minimal version for busy days (+5 tokens)';

  @override
  String get habitFormStackLabel => 'Habit stacking (optional)';

  @override
  String get habitFormStackHint => 'e.g. Morning coffee';

  @override
  String get habitFormStackHelper => 'Existing habit that triggers this one';

  @override
  String habitFormStackPreview(String anchor, String habit) {
    return 'After $anchor, I will $habit';
  }

  @override
  String get habitFormScheduleLabel => 'Schedule';

  @override
  String get habitFormScheduleError => 'Select at least one day';

  @override
  String get habitFormEverydayLabel => 'Every day';

  @override
  String get habitFormColorLabel => 'Color';

  @override
  String get habitFormIconLabel => 'Icon';

  @override
  String get habitFormReminderSection => 'Reminder';

  @override
  String get habitFormReminderSwitchLabel => 'Enable reminder';

  @override
  String get habitFormReminderSwitchSubtitle =>
      'Notify me on selected days of the week';

  @override
  String get habitFormReminderTimeLabel => 'Reminder time';

  @override
  String get habitFormReminderPermissionDenied =>
      'Notification permission was denied. Enable notifications in system settings to receive reminders.';

  @override
  String get notificationChannelName => 'Habit reminders';

  @override
  String get notificationChannelDescription =>
      'Scheduled reminders for your daily habits';

  @override
  String notificationReminderTitle(String habitName) {
    return 'Time for your habit: $habitName';
  }

  @override
  String get notificationReminderBodyDefault =>
      'Take a small step today — even 2 minutes count!';

  @override
  String notificationReminderBodyTwoMinute(String rule) {
    return 'Or start with 2 minutes: $rule';
  }

  @override
  String get weekdayShortMon => 'Mon';

  @override
  String get weekdayShortTue => 'Tue';

  @override
  String get weekdayShortWed => 'Wed';

  @override
  String get weekdayShortThu => 'Thu';

  @override
  String get weekdayShortFri => 'Fri';

  @override
  String get weekdayShortSat => 'Sat';

  @override
  String get weekdayShortSun => 'Sun';

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressPlaceholderTitle => 'Activity heatmap & streaks';

  @override
  String get progressPlaceholderSubtitle =>
      'Your consistency grid, current streak, and best streak will be tracked here.';

  @override
  String get progressEmptyTitle => 'Your progress starts with one habit';

  @override
  String get progressEmptySubtitle =>
      'Create a habit on the Today tab to start tracking streaks and your 12-week heatmap.';

  @override
  String get progressStatCurrentStreak => 'Current streak';

  @override
  String get progressStatBestStreak => 'Best streak';

  @override
  String get progressStatTotalCompletions => 'Completions';

  @override
  String get progressStatTokenBalance => 'Token balance';

  @override
  String progressDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get progressNeverMissTwiceTitle => 'Never miss twice';

  @override
  String get progressNeverMissTwiceMessage =>
      'You missed yesterday — just don\'t miss twice!';

  @override
  String get progressHeatmapTitle => 'Last 12 weeks';

  @override
  String get progressHeatmapLegendLess => 'Less';

  @override
  String get progressHeatmapLegendMore => 'More';

  @override
  String get progressHeatmapTapHint => 'Tap any day to see details';

  @override
  String progressHeatmapDayDetails(
    String date,
    int completed,
    int scheduled,
    int percent,
  ) {
    return '$date • $completed of $scheduled habits done ($percent%)';
  }

  @override
  String progressHeatmapDayNoScheduled(String date, int completed) {
    String _temp0 = intl.Intl.pluralLogic(
      completed,
      locale: localeName,
      other: '$completed habits completed',
      one: '1 habit completed',
      zero: 'No habits completed',
    );
    return '$date • $_temp0';
  }

  @override
  String get progressHabitStreaksTitle => 'Habit streaks';

  @override
  String progressHabitCurrentLabel(String days) {
    return 'Current: $days';
  }

  @override
  String progressHabitBestLabel(String days) {
    return 'Best: $days';
  }

  @override
  String progressHabitTotalLabel(int count) {
    return 'Total: $count';
  }

  @override
  String get progressThisWeekTitle => 'This week';

  @override
  String get progressStatWeeklyCompletions => 'This week';

  @override
  String progressWeeklySummaryCount(int completed, int scheduled) {
    return '$completed of $scheduled scheduled done';
  }

  @override
  String get progressAllTimeButton => 'All-time Progress';

  @override
  String get progressAllTimeButtonSubtitle =>
      '12-week heatmap, best streaks & habit breakdown';

  @override
  String get progressAllTimeTitle => 'All-time Progress';

  @override
  String get avatarTitle => 'Avatar';

  @override
  String get avatarPlaceholderTitle => 'Avatar & Shop';

  @override
  String get avatarPlaceholderSubtitle =>
      'Spend earned tokens and unlock milestone items to customize your avatar.';

  @override
  String avatarBestStreakLabel(String days) {
    return 'Best streak: $days';
  }

  @override
  String get avatarSlotBackground => 'Background';

  @override
  String get avatarSlotOutfit => 'Outfit';

  @override
  String get avatarSlotAccessory => 'Accessories';

  @override
  String get avatarSlotHat => 'Hats';

  @override
  String avatarBuyForTokens(int price) {
    return 'Buy ($price)';
  }

  @override
  String avatarLockedMilestone(int days) {
    return 'Streak ${days}d';
  }

  @override
  String get avatarLockedBadge => 'Locked';

  @override
  String get avatarEquipButton => 'Equip';

  @override
  String get avatarEquippedButton => 'Equipped';

  @override
  String get avatarUnequipTooltip => 'Tap to unequip';

  @override
  String get avatarUnequipSlotButton => 'Reset slot';

  @override
  String get avatarInsufficientTokens => 'Not enough tokens';

  @override
  String avatarPurchasedMessage(String itemName) {
    return 'Unlocked: $itemName';
  }

  @override
  String avatarMilestoneRequirementMessage(int days) {
    return 'Reach a $days-day best streak to unlock';
  }

  @override
  String get avatarItemBgMeadow => 'Morning Meadow';

  @override
  String get avatarItemBgSunset => 'Sunset Glow';

  @override
  String get avatarItemBgNightSky => 'Starry Night';

  @override
  String get avatarItemBgAurora => 'Northern Lights';

  @override
  String get avatarItemOutfitHoodie => 'Cozy Hoodie';

  @override
  String get avatarItemOutfitSport => 'Runner Jacket';

  @override
  String get avatarItemOutfitBlazer => 'Smart Blazer';

  @override
  String get avatarItemOutfitCape => 'Hero Cape';

  @override
  String get avatarItemAccGlasses => 'Round Glasses';

  @override
  String get avatarItemAccScarf => 'Warm Scarf';

  @override
  String get avatarItemAccHeadphones => 'Headphones';

  @override
  String get avatarItemAccSparkAura => 'Spark Aura';

  @override
  String get avatarItemHatBeanie => 'Knit Beanie';

  @override
  String get avatarItemHatCap => 'Street Cap';

  @override
  String get avatarItemHatWizard => 'Wizard Hat';

  @override
  String get avatarItemHatCrown => 'Legend Crown';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeDayNight => 'Day / Night';

  @override
  String get settingsThemeDayNightSubtitle =>
      'Light 07:00–20:00 • Dark 20:00–07:00';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageLabel => 'App language';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageUkrainian => 'Українська';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsTutorialSection => 'Guide';

  @override
  String get settingsReplayOnboarding => 'Show tutorial again';

  @override
  String get settingsReplayOnboardingSubtitle =>
      'Review 2-minute rule, tokens, swipes, and bonuses';

  @override
  String get onboardingCloseTooltip => 'Close tutorial';

  @override
  String get onboardingNextButton => 'Next';

  @override
  String get onboardingDoneButton => 'Get started';

  @override
  String get onboardingTapHint => 'Tap left or right to switch slides';

  @override
  String get onboardingSlide1Title => 'The 2-Minute Rule';

  @override
  String get onboardingSlide1Body =>
      'Low on energy or time? Tap the 2-minute button to do a tiny version of your habit and keep your momentum alive.';

  @override
  String get onboardingSlide1Badge => '+5 tokens';

  @override
  String get onboardingSlide2Title => 'Earn Tokens Every Day';

  @override
  String get onboardingSlide2Body =>
      'Earn +5 tokens for the 2-minute rule and +10 for full completion. Once fully done, your win is locked in for today!';

  @override
  String get onboardingSlide2Badge => '+10 tokens';

  @override
  String get onboardingSlide3Title => 'Quick Card Swipes';

  @override
  String get onboardingSlide3Body =>
      'Swipe a habit right to edit its details, or swipe left to remove it with a confirmation dialog.';

  @override
  String get onboardingSlide3EditChip => 'Right -> Edit';

  @override
  String get onboardingSlide3DeleteChip => 'Left <- Delete';

  @override
  String get onboardingSlide4Title => 'Comeback Bonus';

  @override
  String get onboardingSlide4Body =>
      'Started with 2 minutes and came back later to finish fully? Do this 2 days in a row for an extra +5 bonus tokens!';

  @override
  String get onboardingSlide4Badge => '+5 bonus';
}
