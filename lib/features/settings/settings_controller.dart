import 'package:material_ui/material_ui.dart';

enum AppLanguage {
  system,
  uk,
  en;

  Locale? get locale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.uk => const Locale('uk'),
    AppLanguage.en => const Locale('en'),
  };
}

class SettingsController extends ChangeNotifier {
  SettingsController({
    ThemeMode initialThemeMode = ThemeMode.system,
    AppLanguage initialLanguage = AppLanguage.system,
  }) : _themeMode = initialThemeMode,
       _language = initialLanguage;

  ThemeMode _themeMode;
  AppLanguage _language;

  ThemeMode get themeMode => _themeMode;
  AppLanguage get language => _language;
  Locale? get locale => _language.locale;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  void setLanguage(AppLanguage language) {
    if (_language == language) return;
    _language = language;
    notifyListeners();
  }
}
