import 'dart:math' as math;

import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/progress/progress_calculator.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class ActivityHeatmapCard extends StatefulWidget {
  const ActivityHeatmapCard({super.key, required this.weeks});

  final List<List<HeatmapDayData>> weeks;

  @override
  State<ActivityHeatmapCard> createState() => _ActivityHeatmapCardState();
}

class _ActivityHeatmapCardState extends State<ActivityHeatmapCard> {
  String? _selectedDateKey;

  HeatmapDayData? get _selectedDay {
    final key = _selectedDateKey;
    if (key == null) return null;
    for (final week in widget.weeks) {
      for (final day in week) {
        if (day.dateKey == key && !day.isFuture) {
          return day;
        }
      }
    }
    return null;
  }

  Color _colorForLevel(ColorScheme colorScheme, int level) => switch (level) {
    0 => colorScheme.surfaceContainerHighest,
    1 => colorScheme.primary.withValues(alpha: 0.28),
    2 => colorScheme.primary.withValues(alpha: 0.52),
    3 => colorScheme.primary.withValues(alpha: 0.78),
    _ => colorScheme.primary,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedDay = _selectedDay;

    final weekdayLabels = <int, String>{
      0: l10n.weekdayShortMon,
      2: l10n.weekdayShortWed,
      4: l10n.weekdayShortFri,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.progressHeatmapTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _HeatmapLegend(
                  lessLabel: l10n.progressHeatmapLegendLess,
                  moreLabel: l10n.progressHeatmapLegendMore,
                  colorForLevel: (level) => _colorForLevel(colorScheme, level),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 4.0;
                const labelWidth = 30.0;
                final weekCount = widget.weeks.length;
                final availableForCells =
                    constraints.maxWidth - labelWidth - gap;
                final computedCellSize =
                    (availableForCells - gap * (weekCount - 1)) / weekCount;
                final cellSize = math.max(14.0, math.min(22.0, computedCellSize));

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: labelWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var row = 0; row < 7; row++) ...[
                              SizedBox(
                                height: cellSize,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: weekdayLabels.containsKey(row)
                                      ? Text(
                                          weekdayLabels[row]!,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                                fontSize: 10,
                                              ),
                                        )
                                      : null,
                                ),
                              ),
                              if (row < 6) const SizedBox(height: gap),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: gap),
                      for (var w = 0; w < weekCount; w++) ...[
                        Column(
                          children: [
                            for (var d = 0; d < 7; d++) ...[
                              _HeatmapCell(
                                day: widget.weeks[w][d],
                                size: cellSize,
                                color: _colorForLevel(
                                  colorScheme,
                                  widget.weeks[w][d].intensityLevel,
                                ),
                                selected:
                                    _selectedDateKey ==
                                    widget.weeks[w][d].dateKey,
                                onTap: widget.weeks[w][d].isFuture
                                    ? null
                                    : () {
                                        setState(() {
                                          _selectedDateKey =
                                              widget.weeks[w][d].dateKey;
                                        });
                                      },
                              ),
                              if (d < 6) const SizedBox(height: gap),
                            ],
                          ],
                        ),
                        if (w < weekCount - 1) const SizedBox(width: gap),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Container(
                key: ValueKey<String?>(_selectedDateKey),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      selectedDay == null
                          ? Icons.touch_app_outlined
                          : Icons.calendar_today_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selectedDay == null
                            ? l10n.progressHeatmapTapHint
                            : _formatDayDetails(context, selectedDay),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: selectedDay == null
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                          fontWeight: selectedDay == null
                              ? null
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDayDetails(BuildContext context, HeatmapDayData day) {
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toString();
    final formattedDate = DateFormat.yMMMd(localeTag).format(day.date);

    if (day.scheduledCount > 0) {
      return l10n.progressHeatmapDayDetails(
        formattedDate,
        day.completedCount,
        day.scheduledCount,
        day.completionPercent,
      );
    }
    return l10n.progressHeatmapDayNoScheduled(formattedDate, day.completedCount);
  }
}

class _HeatmapCell extends StatelessWidget {
  const _HeatmapCell({
    required this.day,
    required this.size,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final HeatmapDayData day;
  final double size;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (day.isFuture) {
      return SizedBox(width: size, height: size);
    }

    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      key: ValueKey<String>('heatmap_cell_${day.dateKey}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
          border: selected
              ? Border.all(color: colorScheme.onSurface, width: 1.8)
              : null,
        ),
      ),
    );
  }
}

class _HeatmapLegend extends StatelessWidget {
  const _HeatmapLegend({
    required this.lessLabel,
    required this.moreLabel,
    required this.colorForLevel,
  });

  final String lessLabel;
  final String moreLabel;
  final Color Function(int level) colorForLevel;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontSize: 10,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(lessLabel, style: textStyle),
        const SizedBox(width: 4),
        for (var level = 0; level <= 4; level++) ...[
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: colorForLevel(level),
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
          if (level < 4) const SizedBox(width: 3),
        ],
        const SizedBox(width: 4),
        Text(moreLabel, style: textStyle),
      ],
    );
  }
}
