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
