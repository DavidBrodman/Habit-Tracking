import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemePreference {
  system('system'),
  dayNight('day_night'),
  light('light'),
  dark('dark');

  const AppThemePreference(this.storageValue);

  final String storageValue;

  static AppThemePreference fromStorage(String? value) {
    for (final item in values) {
      if (item.storageValue == value) return item;
    }
    return AppThemePreference.system;
  }
}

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
    AppThemePreference? initialThemePreference,
    ThemeMode initialThemeMode = ThemeMode.system,
    AppLanguage initialLanguage = AppLanguage.system,
    bool initialOnboardingCompleted = false,
    DateTime Function()? nowProvider,
  }) : _themePreference =
           initialThemePreference ?? _preferenceFromThemeMode(initialThemeMode),
       _language = initialLanguage,
       _hasCompletedOnboarding = initialOnboardingCompleted,
       _nowProvider = nowProvider ?? DateTime.now;

  static const String themeModeKey = 'settings_theme_mode';
  static const String languageKey = 'settings_language';
  static const String onboardingCompletedKey = 'onboarding_completed';

  /// Daytime (light theme) starts at 07:00 and lasts until 19:59.
  static const int dayStartHour = 7;

  /// Nighttime (dark theme) starts at 20:00 and lasts until 06:59.
  static const int nightStartHour = 20;

  final SharedPreferences? _preferences;
  final DateTime Function() _nowProvider;

  AppThemePreference _themePreference;
  AppLanguage _language;
  bool _hasCompletedOnboarding;

  AppThemePreference get themePreference => _themePreference;
  AppLanguage get language => _language;
  Locale? get locale => _language.locale;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  DateTime get currentTime => _nowProvider();

  static bool isDaytime(DateTime time) =>
      time.hour >= dayStartHour && time.hour < nightStartHour;

  static DateTime nextBoundaryAfter(DateTime now) {
    if (now.hour < dayStartHour) {
      return DateTime(now.year, now.month, now.day, dayStartHour);
    }
    if (now.hour < nightStartHour) {
      return DateTime(now.year, now.month, now.day, nightStartHour);
    }
    return DateTime(now.year, now.month, now.day + 1, dayStartHour);
  }

  /// Effective [ThemeMode] passed to [MaterialApp].
  ThemeMode get themeMode => switch (_themePreference) {
    AppThemePreference.system => ThemeMode.system,
    AppThemePreference.light => ThemeMode.light,
    AppThemePreference.dark => ThemeMode.dark,
    AppThemePreference.dayNight =>
      isDaytime(_nowProvider()) ? ThemeMode.light : ThemeMode.dark,
  };

  static Future<SettingsController> create({
    SharedPreferences? preferences,
    DateTime Function()? nowProvider,
  }) async {
    final prefs = preferences ?? await SharedPreferences.getInstance();
    final savedTheme = AppThemePreference.fromStorage(
      prefs.getString(themeModeKey),
    );
    final savedLanguage = AppLanguage.fromStorage(prefs.getString(languageKey));
    final savedOnboarding = prefs.getBool(onboardingCompletedKey) ?? false;

    return SettingsController(
      preferences: prefs,
      initialThemePreference: savedTheme,
      initialLanguage: savedLanguage,
      initialOnboardingCompleted: savedOnboarding,
      nowProvider: nowProvider,
    );
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    if (_themePreference == preference) return;
    _themePreference = preference;
    notifyListeners();
    await _preferences?.setString(themeModeKey, preference.storageValue);
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return setThemePreference(_preferenceFromThemeMode(mode));
  }

  /// Re-evaluates the time-of-day theme when [AppThemePreference.dayNight] is active.
  void refreshTimeOfDay() {
    if (_themePreference != AppThemePreference.dayNight) return;
    notifyListeners();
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

  static AppThemePreference _preferenceFromThemeMode(ThemeMode mode) =>
      switch (mode) {
        ThemeMode.system => AppThemePreference.system,
        ThemeMode.light => AppThemePreference.light,
        ThemeMode.dark => AppThemePreference.dark,
      };
}
