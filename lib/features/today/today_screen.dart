import 'package:flutter/services.dart';
import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/core/widgets/screen_placeholder.dart';
import 'package:habit_spark/features/habits/habit_form_screen.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:habit_spark/features/today/widgets/habit_today_card.dart';
import 'package:habit_spark/features/today/widgets/today_summary_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final Map<String, int> _lastTokenDeltas = {};
  final Map<String, int> _deltaEventIds = {};

  Future<void> _openHabitForm([Habit? habit]) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => HabitFormScreen(habit: habit)),
    );
  }

  Future<void> _handleToggleFull(Habit habit) async {
    final controller = context.read<HabitsController>();
    final result = await controller.toggleFullCompletion(habit.id);

    if (result.newType == CompletionType.full) {
      await HapticFeedback.mediumImpact();
    } else {
      await HapticFeedback.selectionClick();
    }

    if (!mounted) return;
    _recordTokenDelta(habit.id, result.tokenDelta);
  }

  Future<void> _handleToggleTwoMinute(Habit habit) async {
    final controller = context.read<HabitsController>();
    final result = await controller.toggleTwoMinuteCompletion(habit.id);

    if (result.newType == CompletionType.twoMinute) {
      await HapticFeedback.lightImpact();
    } else {
      await HapticFeedback.selectionClick();
    }

    if (!mounted) return;
    _recordTokenDelta(habit.id, result.tokenDelta);
  }

  void _recordTokenDelta(String habitId, int delta) {
    if (delta == 0) return;
    setState(() {
      _lastTokenDeltas[habitId] = delta;
      _deltaEventIds[habitId] = (_deltaEventIds[habitId] ?? 0) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final controller = context.watch<HabitsController>();
    final todayHabits = controller.todayHabits;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.todayTitle)),
      body: controller.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                TodaySummaryCard(
                  completedCount: controller.completedTodayCount,
                  totalCount: todayHabits.length,
                  progress: controller.todayProgress,
                  tokenBalance: controller.tokenBalance,
                ),
                const SizedBox(height: 16),
                if (todayHabits.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: ScreenPlaceholder(
                      icon: Icons.check_circle_outline_rounded,
                      title: controller.hasAnyHabits
                          ? l10n.todayRestDayTitle
                          : l10n.todayEmptyTitle,
                      subtitle: controller.hasAnyHabits
                          ? l10n.todayRestDaySubtitle
                          : l10n.todayEmptySubtitle,
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      l10n.todayGestureHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (var i = 0; i < todayHabits.length; i++) ...[
                    HabitTodayCard(
                      key: ValueKey<String>(todayHabits[i].id),
                      habit: todayHabits[i],
                      completionType: controller.completionForToday(
                        todayHabits[i].id,
                      ),
                      lastTokenDelta: _lastTokenDeltas[todayHabits[i].id],
                      tokenDeltaEventId: _deltaEventIds[todayHabits[i].id] ?? 0,
                      onToggleFull: () => _handleToggleFull(todayHabits[i]),
                      onToggleTwoMinute: () =>
                          _handleToggleTwoMinute(todayHabits[i]),
                      onEdit: () => _openHabitForm(todayHabits[i]),
                    ),
                    if (i < todayHabits.length - 1) const SizedBox(height: 10),
                  ],
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openHabitForm(),
        tooltip: l10n.todayAddHabitTooltip,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
