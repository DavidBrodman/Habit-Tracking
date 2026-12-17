import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/onboarding/onboarding_stories_dialog.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsController>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SettingsSectionHeader(title: l10n.settingsAppearanceSection),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    l10n.settingsThemeLabel,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                _SettingsOptionTile(
                  icon: Icons.brightness_auto_rounded,
                  title: l10n.settingsThemeSystem,
                  selected:
                      settings.themePreference == AppThemePreference.system,
                  onTap: () =>
                      settings.setThemePreference(AppThemePreference.system),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _SettingsOptionTile(
                  icon: Icons.wb_twilight_rounded,
                  title: l10n.settingsThemeDayNight,
                  subtitle: l10n.settingsThemeDayNightSubtitle,
                  selected:
                      settings.themePreference == AppThemePreference.dayNight,
                  onTap: () =>
                      settings.setThemePreference(AppThemePreference.dayNight),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _SettingsOptionTile(
                  icon: Icons.light_mode_rounded,
                  title: l10n.settingsThemeLight,
                  selected:
                      settings.themePreference == AppThemePreference.light,
                  onTap: () =>
                      settings.setThemePreference(AppThemePreference.light),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _SettingsOptionTile(
                  icon: Icons.dark_mode_rounded,
                  title: l10n.settingsThemeDark,
                  selected: settings.themePreference == AppThemePreference.dark,
                  onTap: () =>
                      settings.setThemePreference(AppThemePreference.dark),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SettingsSectionHeader(title: l10n.settingsLanguageSection),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    l10n.settingsLanguageLabel,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                _SettingsOptionTile(
                  icon: Icons.translate_rounded,
                  title: l10n.settingsLanguageSystem,
                  selected: settings.language == AppLanguage.system,
                  onTap: () => settings.setLanguage(AppLanguage.system),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _SettingsOptionTile(
                  icon: Icons.language_rounded,
                  title: l10n.settingsLanguageUkrainian,
                  selected: settings.language == AppLanguage.uk,
                  onTap: () => settings.setLanguage(AppLanguage.uk),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                _SettingsOptionTile(
                  icon: Icons.language_rounded,
                  title: l10n.settingsLanguageEnglish,
                  selected: settings.language == AppLanguage.en,
                  onTap: () => settings.setLanguage(AppLanguage.en),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SettingsSectionHeader(title: l10n.settingsTutorialSection),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(
                Icons.auto_stories_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(l10n.settingsReplayOnboarding),
              subtitle: Text(l10n.settingsReplayOnboardingSubtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showOnboardingStories(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionHeader extends StatelessWidget {
  const _SettingsSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SettingsOptionTile extends StatelessWidget {
  const _SettingsOptionTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(
        icon,
        color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
      ),
      title: Text(
        title,
        style: selected
            ? TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600)
            : null,
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Icon(
        selected
            ? Icons.radio_button_checked_rounded
            : Icons.radio_button_unchecked_rounded,
        color: selected ? colorScheme.primary : colorScheme.outline,
      ),
      selected: selected,
      onTap: onTap,
    );
  }
}
