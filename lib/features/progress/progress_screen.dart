import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/core/widgets/screen_placeholder.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:habit_spark/features/progress/all_time_progress_screen.dart';
import 'package:habit_spark/features/progress/widgets/current_week_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  void _openAllTimeProgress(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const AllTimeProgressScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final controller = context.watch<HabitsController>();

    if (controller.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.progressTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final summary = controller.progressSummary;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.progressTitle)),
      body: summary.habitStats.isEmpty
          ? ScreenPlaceholder(
              icon: Icons.insights_rounded,
              title: l10n.progressEmptyTitle,
              subtitle: l10n.progressEmptySubtitle,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _WeeklyStatCard(
                        icon: Icons.check_circle_outline_rounded,
                        iconColor: colorScheme.secondary,
                        label: l10n.progressStatWeeklyCompletions,
                        value: summary.weeklyCompletions.toString(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _WeeklyStatCard(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: colorScheme.primary,
                        label: l10n.progressStatCurrentStreak,
                        value: l10n.progressDaysCount(
                          summary.overallCurrentStreak,
                        ),
                      ),
                    ),
                  ],
                ),
                if (summary.showOverallNeverMissTwiceWarning) ...[
                  const SizedBox(height: 16),
                  _NeverMissTwiceBanner(
                    title: l10n.progressNeverMissTwiceTitle,
                    message: l10n.progressNeverMissTwiceMessage,
                  ),
                ],
                const SizedBox(height: 16),
                CurrentWeekCard(summary: summary, todayKey: controller.todayKey),
                const SizedBox(height: 16),
                _AllTimeProgressButtonCard(
                  title: l10n.progressAllTimeButton,
                  subtitle: l10n.progressAllTimeButtonSubtitle,
                  onTap: () => _openAllTimeProgress(context),
                ),
              ],
            ),
    );
  }
}

class _WeeklyStatCard extends StatelessWidget {
  const _WeeklyStatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AllTimeProgressButtonCard extends StatelessWidget {
  const _AllTimeProgressButtonCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.primaryContainer.withValues(alpha: 0.55),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.bar_chart_rounded,
                  color: colorScheme.onPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 18,
                color: colorScheme.onPrimaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NeverMissTwiceBanner extends StatelessWidget {
  const _NeverMissTwiceBanner({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colorScheme.tertiary.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.wb_sunny_outlined,
              color: colorScheme.onTertiaryContainer,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
