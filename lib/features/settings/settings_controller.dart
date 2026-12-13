import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  system('system'),
  uk('uk'),
  en('en');

  const AppLanguage(this.storageValue);

  final String storageValue;

  Locale? get locale => switch (this) {
    AppLanguage.system => null,
    AppLanguage.uk => const Locale('uk'),
    AppLanguage.en => const Locale('en'),
  };

  static AppLanguage fromStorage(String? value) {
    for (final item in values) {
      if (item.storageValue == value) return item;
    }
    return AppLanguage.system;
  }
}

class SettingsController extends ChangeNotifier {
  SettingsController({
    this._preferences,
    ThemeMode initialThemeMode = ThemeMode.system,
    AppLanguage initialLanguage = AppLanguage.system,
    bool initialOnboardingCompleted = false,
  }) : _themeMode = initialThemeMode,
       _language = initialLanguage,
       _hasCompletedOnboarding = initialOnboardingCompleted;

  static const String themeModeKey = 'settings_theme_mode';
  static const String languageKey = 'settings_language';
  static const String onboardingCompletedKey = 'onboarding_completed';

  final SharedPreferences? _preferences;

  ThemeMode _themeMode;
  AppLanguage _language;
  bool _hasCompletedOnboarding;

  ThemeMode get themeMode => _themeMode;
  AppLanguage get language => _language;
  Locale? get locale => _language.locale;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  static Future<SettingsController> create({
    SharedPreferences? preferences,
  }) async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    final savedTheme = _themeModeFromStorage(prefs.getString(themeModeKey));
    final savedLanguage = AppLanguage.fromStorage(prefs.getString(languageKey));
    final savedOnboarding = prefs.getBool(onboardingCompletedKey) ?? false;

    return SettingsController(
      preferences: prefs,
      initialThemeMode: savedTheme,
      initialLanguage: savedLanguage,
      initialOnboardingCompleted: savedOnboarding,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _preferences?.setString(themeModeKey, _themeModeToStorage(mode));
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    await _preferences?.setString(languageKey, language.storageValue);
  }

  Future<void> completeOnboarding() async {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    notifyListeners();
    await _preferences?.setBool(onboardingCompletedKey, true);
  }

  static String _themeModeToStorage(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'system',
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
  };

  static ThemeMode _themeModeFromStorage(String? value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
