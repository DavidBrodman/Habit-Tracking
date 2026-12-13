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
      expect(controller.language, AppLanguage.system);
      expect(controller.hasCompletedOnboarding, isFalse);

      await controller.setThemeMode(ThemeMode.dark);
      await controller.setLanguage(AppLanguage.uk);
      await controller.completeOnboarding();

      // Simulate app restart by creating a new controller from stored prefs.
      final restored = await SettingsController.create();
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.language, AppLanguage.uk);
      expect(restored.hasCompletedOnboarding, isTrue);
    },
  );
}
