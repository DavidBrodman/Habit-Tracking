import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/avatar/avatar_screen.dart';
import 'package:habit_spark/features/onboarding/onboarding_stories_dialog.dart';
import 'package:habit_spark/features/progress/progress_screen.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:habit_spark/features/settings/settings_screen.dart';
import 'package:habit_spark/features/today/today_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  bool _onboardingChecked = false;

  static const List<Widget> _screens = [
    TodayScreen(),
    ProgressScreen(),
    AvatarScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowOnboarding();
    });
  }

  Future<void> _maybeShowOnboarding() async {
    if (_onboardingChecked || !mounted) return;
    _onboardingChecked = true;

    final settings = context.read<SettingsController>();
    if (settings.hasCompletedOnboarding) return;

    await showOnboardingStories(context);
    if (mounted) {
      await settings.completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today_rounded),
            label: l10n.navToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights_rounded),
            label: l10n.navProgress,
          ),
          NavigationDestination(
            icon: const Icon(Icons.face_outlined),
            selectedIcon: const Icon(Icons.face_rounded),
            label: l10n.navAvatar,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}
