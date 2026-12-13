import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/core/theme/app_theme.dart';
import 'package:habit_spark/features/navigation/main_shell.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:habit_spark/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HabitSparkApp extends StatelessWidget {
  const HabitSparkApp({super.key, this.settingsController});

  final SettingsController? settingsController;

  @override
  Widget build(BuildContext context) {
    final controller = settingsController;

    if (controller != null) {
      return ChangeNotifierProvider<SettingsController>.value(
        value: controller,
        child: const _HabitSparkMaterialApp(),
      );
    }

    return ChangeNotifierProvider<SettingsController>(
      create: (_) => SettingsController(),
      child: const _HabitSparkMaterialApp(),
    );
  }
}

class _HabitSparkMaterialApp extends StatelessWidget {
  const _HabitSparkMaterialApp();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const MainShell(),
    );
  }
}
