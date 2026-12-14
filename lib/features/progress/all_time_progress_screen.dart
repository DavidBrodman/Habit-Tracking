import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/core/widgets/screen_placeholder.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:habit_spark/features/progress/widgets/activity_heatmap_card.dart';
import 'package:habit_spark/features/progress/widgets/habit_streak_tile.dart';
import 'package:habit_spark/features/progress/widgets/progress_stats_grid.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AllTimeProgressScreen extends StatelessWidget {
  const AllTimeProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final controller = context.watch<HabitsController>();
    final summary = controller.progressSummary;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.progressAllTimeTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ProgressStatsGrid(summary: summary),
          const SizedBox(height: 16),
          if (summary.habitStats.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ScreenPlaceholder(
                icon: Icons.insights_rounded,
                title: l10n.progressEmptyTitle,
                subtitle: l10n.progressEmptySubtitle,
              ),
            )
          else ...[
            ActivityHeatmapCard(weeks: summary.heatmapWeeks),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.progressHabitStreaksTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < summary.habitStats.length; i++) ...[
              HabitStreakTile(stats: summary.habitStats[i]),
              if (i < summary.habitStats.length - 1) const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}
