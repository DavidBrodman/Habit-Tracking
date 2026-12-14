import 'dart:math' as math;

import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';

class StreakInfo {
  const StreakInfo({
    required this.currentStreak,
    required this.bestStreak,
    required this.showNeverMissTwiceWarning,
  });

  final int currentStreak;
  final int bestStreak;
  final bool showNeverMissTwiceWarning;
}

class HabitProgressStats {
  const HabitProgressStats({
    required this.habit,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalCompletions,
    required this.showNeverMissTwiceWarning,
  });

  final Habit habit;
  final int currentStreak;
  final int bestStreak;
  final int totalCompletions;
  final bool showNeverMissTwiceWarning;
}

class HeatmapDayData {
  const HeatmapDayData({
    required this.date,
    required this.dateKey,
    required this.completedCount,
    required this.scheduledCount,
    required this.isFuture,
  });

  final DateTime date;
  final String dateKey;
  final int completedCount;
  final int scheduledCount;
  final bool isFuture;

  double get completionRatio {
    if (isFuture || completedCount <= 0 || scheduledCount <= 0) return 0;
    return (completedCount / scheduledCount).clamp(0.0, 1.0);
  }

  int get completionPercent => (completionRatio * 100).round();

  int get intensityLevel {
    if (isFuture || completedCount <= 0) return 0;
    final ratio = completionRatio;
    if (ratio >= 1.0) return 4;
    if (ratio > 0.5) return 3;
    if (ratio > 0.25) return 2;
    return 1;
  }
}

class ProgressSummary {
  const ProgressSummary({
    required this.overallCurrentStreak,
    required this.overallBestStreak,
    required this.showOverallNeverMissTwiceWarning,
    required this.totalCompletions,
    required this.weeklyCompletions,
    required this.weeklyScheduledSoFar,
    required this.tokenBalance,
    required this.habitStats,
    required this.heatmapWeeks,
  });

  final int overallCurrentStreak;
  final int overallBestStreak;
  final bool showOverallNeverMissTwiceWarning;
  final int totalCompletions;
  final int weeklyCompletions;
  final int weeklyScheduledSoFar;
  final int tokenBalance;
  final List<HabitProgressStats> habitStats;
  final List<List<HeatmapDayData>> heatmapWeeks;

  List<HeatmapDayData> get currentWeekDays =>
      heatmapWeeks.isEmpty ? const [] : heatmapWeeks.last;

  double get weeklyProgress {
    if (weeklyScheduledSoFar <= 0) return 0;
    return (weeklyCompletions / weeklyScheduledSoFar).clamp(0.0, 1.0);
  }
}

abstract final class ProgressCalculator {
  static const int heatmapWeekCount = 12;

  static ProgressSummary calculate({
    required List<Habit> activeHabits,
    required List<HabitCompletion> completions,
    required int tokenBalance,
    required DateTime today,
  }) {
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final activeIds = {for (final h in activeHabits) h.id};

    // Keep valid completed records (both full and 2-minute rule count!).
    final validCompletions = completions
        .where((c) => c.type.isCompleted && activeIds.contains(c.habitId))
        .toList();

    final completionsByHabit = <String, Set<String>>{};
    final completedHabitsByDate = <String, Set<String>>{};

    for (final completion in validCompletions) {
      completionsByHabit
          .putIfAbsent(completion.habitId, () => <String>{})
          .add(completion.dateKey);
      completedHabitsByDate
          .putIfAbsent(completion.dateKey, () => <String>{})
          .add(completion.habitId);
    }

    // Overall streak across all habits (any completed habit counts for a day).
    final overallStreak = calculateStreak(
      completedDateKeys: completedHabitsByDate.keys.toSet(),
      isScheduledDay: (date) =>
          activeHabits.any((habit) => habit.isScheduledFor(date)),
      today: normalizedToday,
    );

    // Per-habit streaks & totals.
    final habitStats = <HabitProgressStats>[];
    for (final habit in activeHabits) {
      final habitDates = completionsByHabit[habit.id] ?? const <String>{};
      final streak = calculateStreak(
        completedDateKeys: habitDates,
        isScheduledDay: habit.isScheduledFor,
        today: normalizedToday,
      );
      habitStats.add(
        HabitProgressStats(
          habit: habit,
          currentStreak: streak.currentStreak,
          bestStreak: streak.bestStreak,
          totalCompletions: habitDates.length,
          showNeverMissTwiceWarning: streak.showNeverMissTwiceWarning,
        ),
      );
    }

    // 12-week GitHub-style heatmap aligned Mon..Sun.
    final heatmapWeeks = _buildHeatmapWeeks(
      activeHabits: activeHabits,
      completedHabitsByDate: completedHabitsByDate,
      today: normalizedToday,
    );

    final currentWeek = heatmapWeeks.last;
    var weeklyCompletions = 0;
    var weeklyScheduledSoFar = 0;
    for (final day in currentWeek) {
      if (!day.isFuture) {
        weeklyCompletions += day.completedCount;
        weeklyScheduledSoFar += day.scheduledCount;
      }
    }

    return ProgressSummary(
      overallCurrentStreak: overallStreak.currentStreak,
      overallBestStreak: overallStreak.bestStreak,
      showOverallNeverMissTwiceWarning: overallStreak.showNeverMissTwiceWarning,
      totalCompletions: validCompletions.length,
      weeklyCompletions: weeklyCompletions,
      weeklyScheduledSoFar: weeklyScheduledSoFar,
      tokenBalance: tokenBalance,
      habitStats: habitStats,
      heatmapWeeks: heatmapWeeks,
    );
  }

  /// Calculates current streak, best streak, and whether the "Never Miss Twice"
  /// soft reminder should be shown today.
  ///
  /// Rules:
  /// - Completing a habit (full OR 2-minute rule) increments the streak.
  /// - Missing exactly 1 scheduled day preserves the streak (does not reset).
  /// - If yesterday (most recent scheduled day before today) was missed and
  ///   today is not yet completed, [StreakInfo.showNeverMissTwiceWarning] is true.
  /// - Missing 2 consecutive scheduled days resets the streak to 0.
  static StreakInfo calculateStreak({
    required Set<String> completedDateKeys,
    required bool Function(DateTime date) isScheduledDay,
    required DateTime today,
  }) {
    if (completedDateKeys.isEmpty) {
      return const StreakInfo(
        currentStreak: 0,
        bestStreak: 0,
        showNeverMissTwiceWarning: false,
      );
    }

    final normalizedToday = DateTime(today.year, today.month, today.day);
    final parsedDates = completedDateKeys.map(_parseDateKey).toList()..sort();
    final earliest = parsedDates.first;

    if (earliest.isAfter(normalizedToday)) {
      return const StreakInfo(
        currentStreak: 0,
        bestStreak: 0,
        showNeverMissTwiceWarning: false,
      );
    }

    var streak = 0;
    var bestStreak = 0;
    var consecutiveMisses = 0;

    var cursor = earliest;
    while (!cursor.isAfter(normalizedToday)) {
      final dateKey = formatDateKey(cursor);
      final isCompleted = completedDateKeys.contains(dateKey);
      final isScheduled = isScheduledDay(cursor);

      if (cursor.isBefore(normalizedToday)) {
        if (isCompleted) {
          streak += 1;
          consecutiveMisses = 0;
          if (streak > bestStreak) {
            bestStreak = streak;
          }
        } else if (isScheduled) {
          consecutiveMisses += 1;
          if (consecutiveMisses >= 2) {
            streak = 0;
          }
        }
      } else {
        // Today: reward immediately if completed, otherwise keep open without penalizing.
        if (isCompleted) {
          streak += 1;
          consecutiveMisses = 0;
          if (streak > bestStreak) {
            bestStreak = streak;
          }
        }
      }

      cursor = DateTime(cursor.year, cursor.month, cursor.day + 1);
    }

    final todayCompleted = completedDateKeys.contains(
      formatDateKey(normalizedToday),
    );
    final showWarning = !todayCompleted && streak > 0 && consecutiveMisses == 1;

    return StreakInfo(
      currentStreak: streak,
      bestStreak: bestStreak,
      showNeverMissTwiceWarning: showWarning,
    );
  }

  static List<List<HeatmapDayData>> _buildHeatmapWeeks({
    required List<Habit> activeHabits,
    required Map<String, Set<String>> completedHabitsByDate,
    required DateTime today,
  }) {
    final daysSinceMonday = today.weekday - DateTime.monday;
    final currentWeekMonday = DateTime(
      today.year,
      today.month,
      today.day - daysSinceMonday,
    );
    final gridStartMonday = DateTime(
      currentWeekMonday.year,
      currentWeekMonday.month,
      currentWeekMonday.day - (heatmapWeekCount - 1) * 7,
    );

    final weeks = <List<HeatmapDayData>>[];
    for (var week = 0; week < heatmapWeekCount; week++) {
      final days = <HeatmapDayData>[];
      for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
        final date = DateTime(
          gridStartMonday.year,
          gridStartMonday.month,
          gridStartMonday.day + week * 7 + dayOffset,
        );
        final dateKey = formatDateKey(date);
        final isFuture = date.isAfter(today);

        if (isFuture) {
          days.add(
            HeatmapDayData(
              date: date,
              dateKey: dateKey,
              completedCount: 0,
              scheduledCount: 0,
              isFuture: true,
            ),
          );
          continue;
        }

        final completedCount = completedHabitsByDate[dateKey]?.length ?? 0;
        final rawScheduled = activeHabits
            .where((habit) => habit.isScheduledFor(date))
            .length;
        final scheduledCount = math.max(rawScheduled, completedCount);

        days.add(
          HeatmapDayData(
            date: date,
            dateKey: dateKey,
            completedCount: completedCount,
            scheduledCount: scheduledCount,
            isFuture: false,
          ),
        );
      }
      weeks.add(days);
    }

    return weeks;
  }

  static DateTime _parseDateKey(String dateKey) {
    final parts = dateKey.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
