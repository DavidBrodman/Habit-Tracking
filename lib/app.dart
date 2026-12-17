import 'dart:async';

import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/core/notifications/notification_service.dart';
import 'package:habit_spark/core/theme/app_theme.dart';
import 'package:habit_spark/features/habits/data/habit_repository.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:habit_spark/features/navigation/main_shell.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:habit_spark/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HabitSparkApp extends StatelessWidget {
  const HabitSparkApp({
    super.key,
    this.settingsController,
    this.habitsController,
    this.habitRepository,
    this.notificationService,
  });

  final SettingsController? settingsController;
  final HabitsController? habitsController;
  final HabitRepository? habitRepository;
  final NotificationService? notificationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (settingsController != null)
          ChangeNotifierProvider<SettingsController>.value(
            value: settingsController!,
          )
        else
          ChangeNotifierProvider<SettingsController>(
            create: (_) => SettingsController(),
          ),
        if (habitsController != null)
          ChangeNotifierProvider<HabitsController>.value(
            value: habitsController!,
          )
        else
          ChangeNotifierProvider<HabitsController>(
            create: (_) => HabitsController(
              repository: habitRepository ?? SqliteHabitRepository(),
              notificationService: notificationService,
            )..load(),
          ),
      ],
      child: const _HabitSparkMaterialApp(),
    );
  }
}

class _HabitSparkMaterialApp extends StatefulWidget {
  const _HabitSparkMaterialApp();

  @override
  State<_HabitSparkMaterialApp> createState() => _HabitSparkMaterialAppState();
}

class _HabitSparkMaterialAppState extends State<_HabitSparkMaterialApp>
    with WidgetsBindingObserver {
  SettingsController? _settings;
  Timer? _dayNightTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final settings = context.read<SettingsController>();
    if (_settings != settings) {
      _settings?.removeListener(_syncDayNightSchedule);
      _settings = settings;
      _settings!.addListener(_syncDayNightSchedule);
      _syncDayNightSchedule();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _settings?.refreshTimeOfDay();
      _syncDayNightSchedule();
    }
  }

  void _syncDayNightSchedule() {
    _dayNightTimer?.cancel();
    _dayNightTimer = null;

    final settings = _settings;
    if (settings == null ||
        settings.themePreference != AppThemePreference.dayNight) {
      return;
    }

    final now = settings.currentTime;
    final nextBoundary = SettingsController.nextBoundaryAfter(now);
    final delay = nextBoundary.difference(now) + const Duration(seconds: 1);

    _dayNightTimer = Timer(delay, () {
      if (!mounted) return;
      _settings?.refreshTimeOfDay();
      _syncDayNightSchedule();
    });
  }

  @override
  void dispose() {
    _dayNightTimer?.cancel();
    _settings?.removeListener(_syncDayNightSchedule);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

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
