import 'package:flutter_test/flutter_test.dart';
import 'package:habit_spark/app.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Bottom navigation switches between all 4 tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      HabitSparkApp(
        settingsController: SettingsController(initialLanguage: AppLanguage.en),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your daily habits will appear here'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Activity heatmap & streaks'), findsOneWidget);

    await tester.tap(find.text('Avatar'));
    await tester.pumpAndSettle();
    expect(find.text('Avatar & Shop'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('Settings switches language between English and Ukrainian', (
    WidgetTester tester,
  ) async {
    final controller = SettingsController(initialLanguage: AppLanguage.en);
    await tester.pumpWidget(HabitSparkApp(settingsController: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Українська'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Українська'));
    await tester.pumpAndSettle();

    expect(controller.language, AppLanguage.uk);
    expect(find.text('Налаштування'), findsWidgets);
    expect(find.text('Сьогодні'), findsOneWidget);
    expect(find.text('Прогрес'), findsOneWidget);
    expect(find.text('Аватар'), findsOneWidget);

    await tester.ensureVisible(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(controller.language, AppLanguage.en);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets('Settings switches theme mode between system, light, and dark', (
    WidgetTester tester,
  ) async {
    final controller = SettingsController(initialLanguage: AppLanguage.en);
    await tester.pumpWidget(HabitSparkApp(settingsController: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.light);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });
}
