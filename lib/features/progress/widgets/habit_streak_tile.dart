import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/habits/models/habit_style.dart';
import 'package:habit_spark/features/progress/progress_calculator.dart';
import 'package:material_ui/material_ui.dart';

class HabitStreakTile extends StatelessWidget {
  const HabitStreakTile({super.key, required this.stats});

  final HabitProgressStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = HabitStyles.colorForKey(stats.habit.colorKey);
    final iconData = HabitStyles.iconForKey(stats.habit.iconKey);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(iconData, color: accentColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stats.habit.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          _MetricBadge(
                            icon: Icons.local_fire_department_rounded,
                            color: stats.currentStreak > 0
                                ? accentColor
                                : colorScheme.onSurfaceVariant,
                            text: l10n.progressHabitCurrentLabel(
                              l10n.progressDaysCount(stats.currentStreak),
                            ),
                            emphasize: stats.currentStreak > 0,
                          ),
                          _MetricBadge(
                            icon: Icons.emoji_events_outlined,
                            color: colorScheme.onSurfaceVariant,
                            text: l10n.progressHabitBestLabel(
                              l10n.progressDaysCount(stats.bestStreak),
                            ),
                          ),
                          _MetricBadge(
                            icon: Icons.check_rounded,
                            color: colorScheme.onSurfaceVariant,
                            text: l10n.progressHabitTotalLabel(
                              stats.totalCompletions,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (stats.showNeverMissTwiceWarning) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.tertiaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.wb_sunny_outlined,
                      size: 16,
                      color: colorScheme.onTertiaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.progressNeverMissTwiceMessage,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onTertiaryContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricBadge extends StatelessWidget {
  const _MetricBadge({
    required this.icon,
    required this.color,
    required this.text,
    this.emphasize = false,
  });

  final IconData icon;
  final Color color;
  final String text;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 3),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: emphasize ? FontWeight.w600 : null,
          ),
        ),
      ],
    );
  }
}
