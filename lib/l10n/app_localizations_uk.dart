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
  String get progressTitle => 'Прогрес';

  @override
  String get progressPlaceholderTitle => 'Теплова карта та серії';

  @override
  String get progressPlaceholderSubtitle =>
      'Тут відображатимуться сітка активності, поточна та найкраща серії.';

  @override
  String get avatarTitle => 'Аватар';

  @override
  String get avatarPlaceholderTitle => 'Аватар і магазин';

  @override
  String get avatarPlaceholderSubtitle =>
      'Витрачайте зароблені токени та відкривайте нагороди за серії для кастомізації аватара.';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get settingsAppearanceSection => 'Оформлення';

  @override
  String get settingsThemeLabel => 'Тема оформлення';

  @override
  String get settingsThemeSystem => 'Системна';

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
}
