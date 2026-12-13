import 'dart:async';

import 'package:flutter/services.dart';
import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/core/widgets/screen_placeholder.dart';
import 'package:habit_spark/features/habits/habit_form_screen.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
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

  Future<bool> _confirmDeleteDialog() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.habitFormDeleteDialogTitle),
          content: Text(l10n.habitFormDeleteDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.habitFormCancelButton),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.habitFormConfirmDeleteButton),
            ),
          ],
        );
      },
    );
    return confirmed == true;
  }

  Future<void> _handleCompleteFull(Habit habit) async {
    final controller = context.read<HabitsController>();
    final result = await controller.completeFull(habit.id);
    if (!result.wasUpdated) return;

    unawaited(HapticFeedback.mediumImpact());
    if (!mounted) return;

    _recordTokenDelta(habit.id, result.tokenDelta);

    if (result.bonusTokens > 0) {
      final l10n = context.l10n;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(l10n.todayComebackBonusSnackBar(result.bonusTokens)),
          ),
        );
    }
  }

  Future<void> _handleCompleteTwoMinute(Habit habit) async {
    final controller = context.read<HabitsController>();
    final result = await controller.completeTwoMinute(habit.id);
    if (!result.wasUpdated) return;

    unawaited(HapticFeedback.lightImpact());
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
    final colorScheme = theme.colorScheme;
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
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (var i = 0; i < todayHabits.length; i++) ...[
                    Dismissible(
                      key: ValueKey<String>('dismiss_${todayHabits[i].id}'),
                      direction: DismissDirection.horizontal,
                      background: _SwipeActionBackground(
                        alignment: Alignment.centerLeft,
                        color: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                        icon: Icons.edit_rounded,
                        label: l10n.todaySwipeEditLabel,
                      ),
                      secondaryBackground: _SwipeActionBackground(
                        alignment: Alignment.centerRight,
                        color: colorScheme.errorContainer,
                        foregroundColor: colorScheme.onErrorContainer,
                        icon: Icons.delete_outline_rounded,
                        label: l10n.todaySwipeDeleteLabel,
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          await _openHabitForm(todayHabits[i]);
                          return false;
                        }
                        return _confirmDeleteDialog();
                      },
                      onDismissed: (_) {
                        controller.deleteHabit(todayHabits[i].id);
                      },
                      child: HabitTodayCard(
                        key: ValueKey<String>(todayHabits[i].id),
                        habit: todayHabits[i],
                        completionType: controller.completionForToday(
                          todayHabits[i].id,
                        ),
                        lastTokenDelta: _lastTokenDeltas[todayHabits[i].id],
                        tokenDeltaEventId:
                            _deltaEventIds[todayHabits[i].id] ?? 0,
                        onCompleteTwoMinute: () =>
                            _handleCompleteTwoMinute(todayHabits[i]),
                        onCompleteFull: () =>
                            _handleCompleteFull(todayHabits[i]),
                      ),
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

class _SwipeActionBackground extends StatelessWidget {
  const _SwipeActionBackground({
    required this.alignment,
    required this.color,
    required this.foregroundColor,
    required this.icon,
    required this.label,
  });

  final Alignment alignment;
  final Color color;
  final Color foregroundColor;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isLeft = alignment == Alignment.centerLeft;

    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLeft) ...[
            Icon(icon, color: foregroundColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else ...[
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            Icon(icon, color: foregroundColor),
          ],
        ],
      ),
    );
  }
}
