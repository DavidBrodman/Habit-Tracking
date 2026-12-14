import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/progress/progress_calculator.dart';
import 'package:habit_spark/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class CurrentWeekCard extends StatelessWidget {
  const CurrentWeekCard({
    super.key,
    required this.summary,
    required this.todayKey,
  });

  final ProgressSummary summary;
  final String todayKey;

  String _weekdayLabel(AppLocalizations l10n, int weekday) => switch (weekday) {
    DateTime.monday => l10n.weekdayShortMon,
    DateTime.tuesday => l10n.weekdayShortTue,
    DateTime.wednesday => l10n.weekdayShortWed,
    DateTime.thursday => l10n.weekdayShortThu,
    DateTime.friday => l10n.weekdayShortFri,
    DateTime.saturday => l10n.weekdayShortSat,
    DateTime.sunday => l10n.weekdayShortSun,
    _ => l10n.weekdayShortMon,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final days = summary.currentWeekDays;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.progressThisWeekTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.progressWeeklySummaryCount(
                summary.weeklyCompletions,
                summary.weeklyScheduledSoFar,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: _WeekDayIndicator(
                      label: _weekdayLabel(l10n, day.date.weekday),
                      day: day,
                      isToday: day.dateKey == todayKey,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: summary.weeklyProgress),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 8,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colorScheme.primary,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekDayIndicator extends StatelessWidget {
  const _WeekDayIndicator({
    required this.label,
    required this.day,
    required this.isToday,
  });

  final String label;
  final HeatmapDayData day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isFull =
        !day.isFuture && day.completedCount > 0 && day.intensityLevel == 4;
    final isPartial =
        !day.isFuture && day.completedCount > 0 && day.intensityLevel < 4;

    final Color circleColor;
    if (day.isFuture) {
      circleColor = colorScheme.surfaceContainerLow;
    } else if (isFull) {
      circleColor = colorScheme.primary;
    } else if (isPartial) {
      circleColor = colorScheme.primary.withValues(alpha: 0.24);
    } else {
      circleColor = colorScheme.surfaceContainerHighest;
    }

    final Border? border;
    if (isToday) {
      border = Border.all(color: colorScheme.primary, width: 2);
    } else if (day.isFuture) {
      border = Border.all(
        color: colorScheme.outlineVariant.withValues(alpha: 0.6),
      );
    } else if (isPartial) {
      border = Border.all(color: colorScheme.primary.withValues(alpha: 0.6));
    } else {
      border = null;
    }

    Widget? content;
    if (isFull) {
      content = Icon(
        Icons.check_rounded,
        size: 18,
        color: colorScheme.onPrimary,
      );
    } else if (isPartial) {
      content = Text(
        day.completedCount.toString(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isToday
                ? colorScheme.primary
                : day.isFuture
                ? colorScheme.onSurfaceVariant.withValues(alpha: 0.6)
                : colorScheme.onSurfaceVariant,
            fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          key: ValueKey<String>('week_day_${day.dateKey}'),
          duration: const Duration(milliseconds: 220),
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            border: border,
          ),
          child: content,
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 14,
          child: day.isFuture
              ? null
              : Text(
                  day.completedCount.toString(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: day.completedCount > 0
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                    fontWeight: day.completedCount > 0 ? FontWeight.w600 : null,
                  ),
                ),
        ),
      ],
    );
  }
}
