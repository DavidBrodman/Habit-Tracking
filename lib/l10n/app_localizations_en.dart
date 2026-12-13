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
  String get todayGestureHint =>
      'Tap to complete (+10) • Hold or tap 2 min (+5)';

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
  String get avatarTitle => 'Avatar';

  @override
  String get avatarPlaceholderTitle => 'Avatar & Shop';

  @override
  String get avatarPlaceholderSubtitle =>
      'Spend earned tokens and unlock milestone items to customize your avatar.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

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
}
