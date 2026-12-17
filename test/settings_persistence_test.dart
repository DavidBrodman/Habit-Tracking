import 'package:flutter_test/flutter_test.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'persists and restores theme, language, and onboarding completion',
    () async {
      SharedPreferences.setMockInitialValues({});

      final controller = await SettingsController.create();
      expect(controller.themeMode, ThemeMode.system);
      expect(controller.themePreference, AppThemePreference.system);
      expect(controller.language, AppLanguage.system);
      expect(controller.hasCompletedOnboarding, isFalse);

      await controller.setThemeMode(ThemeMode.dark);
      await controller.setLanguage(AppLanguage.uk);
      await controller.completeOnboarding();

      // Simulate app restart by creating a new controller from stored prefs.
      final restored = await SettingsController.create();
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.themePreference, AppThemePreference.dark);
      expect(restored.language, AppLanguage.uk);
      expect(restored.hasCompletedOnboarding, isTrue);
    },
  );

  test(
    'persists Day/Night preference and resolves light/dark theme by time of day',
    () async {
      SharedPreferences.setMockInitialValues({});
      var now = DateTime(2026, 12, 17, 14, 0);

      final controller = await SettingsController.create(
        nowProvider: () => now,
      );
      await controller.setThemePreference(AppThemePreference.dayNight);

      // Daytime (14:00) -> light
      expect(controller.themePreference, AppThemePreference.dayNight);
      expect(controller.themeMode, ThemeMode.light);

      // Nighttime (20:00) -> dark
      now = DateTime(2026, 12, 17, 20, 0);
      controller.refreshTimeOfDay();
      expect(controller.themeMode, ThemeMode.dark);

      // Early morning before 07:00 (06:59) -> dark
      now = DateTime(2026, 12, 18, 6, 59);
      expect(controller.themeMode, ThemeMode.dark);

      // Morning at 07:00 -> light
      now = DateTime(2026, 12, 18, 7, 0);
      expect(controller.themeMode, ThemeMode.light);

      // Restored after restart keeps dayNight preference.
      final restored = await SettingsController.create(
        nowProvider: () => DateTime(2026, 12, 17, 22, 30),
      );
      expect(restored.themePreference, AppThemePreference.dayNight);
      expect(restored.themeMode, ThemeMode.dark);
    },
  );

  test('computes next Day/Night boundary accurately', () {
    expect(
      SettingsController.nextBoundaryAfter(DateTime(2026, 12, 17, 5, 30)),
      DateTime(2026, 12, 17, 7, 0),
    );
    expect(
      SettingsController.nextBoundaryAfter(DateTime(2026, 12, 17, 14, 15)),
      DateTime(2026, 12, 17, 20, 0),
    );
    expect(
      SettingsController.nextBoundaryAfter(DateTime(2026, 12, 17, 22, 0)),
      DateTime(2026, 12, 18, 7, 0),
    );
  });
}
