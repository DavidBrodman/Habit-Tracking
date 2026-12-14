import 'package:flutter_test/flutter_test.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:habit_spark/features/habits/models/habit_style.dart';
import 'package:habit_spark/features/progress/progress_calculator.dart';

void main() {
  Habit makeHabit({
    required String id,
    String title = 'Habit',
    List<int> weekdays = const [1, 2, 3, 4, 5, 6, 7],
  }) {
    final created = DateTime(2026, 12, 1);
    return Habit(
      id: id,
      title: title,
      scheduledWeekdays: weekdays,
      colorKey: HabitStyles.defaultColorKey,
      iconKey: HabitStyles.defaultIconKey,
      createdAt: created,
      updatedAt: created,
    );
  }

  HabitCompletion makeCompletion({
    required String habitId,
    required String dateKey,
    CompletionType type = CompletionType.full,
  }) {
    return HabitCompletion(
      id: '${habitId}_$dateKey',
      habitId: habitId,
      dateKey: dateKey,
      type: type,
      tokensAwarded: type.tokens,
      updatedAt: DateTime(2026, 12, 14),
    );
  }

  test(
    'counts 2-minute rule completions toward current and best streaks',
    () {
      final habit = makeHabit(id: 'h1');
      final summary = ProgressCalculator.calculate(
        activeHabits: [habit],
        completions: [
          makeCompletion(
            habitId: 'h1',
            dateKey: '2026-12-12',
            type: CompletionType.full,
          ),
          makeCompletion(
            habitId: 'h1',
            dateKey: '2026-12-13',
            type: CompletionType.twoMinute,
          ),
          makeCompletion(
            habitId: 'h1',
            dateKey: '2026-12-14',
            type: CompletionType.twoMinute,
          ),
        ],
        tokenBalance: 20,
        today: DateTime(2026, 12, 14),
      );

      expect(summary.overallCurrentStreak, 3);
      expect(summary.overallBestStreak, 3);
      expect(summary.showOverallNeverMissTwiceWarning, isFalse);
      expect(summary.totalCompletions, 3);
      expect(summary.habitStats.single.currentStreak, 3);
      expect(summary.habitStats.single.bestStreak, 3);
    },
  );

  test(
    'Never Miss Twice: 1 missed day preserves streak with warning; completing today saves it; 2 missed days resets it',
    () {
      final habit = makeHabit(id: 'h1');

      // Completed Dec 11 & Dec 12, missed Dec 13 (yesterday), today is Dec 14 (not done yet).
      final afterOneMiss = ProgressCalculator.calculate(
        activeHabits: [habit],
        completions: [
          makeCompletion(habitId: 'h1', dateKey: '2026-12-11'),
          makeCompletion(habitId: 'h1', dateKey: '2026-12-12'),
        ],
        tokenBalance: 20,
        today: DateTime(2026, 12, 14),
      );
      expect(afterOneMiss.overallCurrentStreak, 2);
      expect(afterOneMiss.overallBestStreak, 2);
      expect(afterOneMiss.showOverallNeverMissTwiceWarning, isTrue);
      expect(afterOneMiss.habitStats.single.showNeverMissTwiceWarning, isTrue);

      // Completing Dec 14 via 2-min rule extends streak to 3 and clears warning.
      final recovered = ProgressCalculator.calculate(
        activeHabits: [habit],
        completions: [
          makeCompletion(habitId: 'h1', dateKey: '2026-12-11'),
          makeCompletion(habitId: 'h1', dateKey: '2026-12-12'),
          makeCompletion(
            habitId: 'h1',
            dateKey: '2026-12-14',
            type: CompletionType.twoMinute,
          ),
        ],
        tokenBalance: 25,
        today: DateTime(2026, 12, 14),
      );
      expect(recovered.overallCurrentStreak, 3);
      expect(recovered.overallBestStreak, 3);
      expect(recovered.showOverallNeverMissTwiceWarning, isFalse);

      // Missed Dec 13 AND Dec 14 -> on Dec 15 streak resets to 0, best remains 2.
      final afterTwoMisses = ProgressCalculator.calculate(
        activeHabits: [habit],
        completions: [
          makeCompletion(habitId: 'h1', dateKey: '2026-12-11'),
          makeCompletion(habitId: 'h1', dateKey: '2026-12-12'),
        ],
        tokenBalance: 20,
        today: DateTime(2026, 12, 15),
      );
      expect(afterTwoMisses.overallCurrentStreak, 0);
      expect(afterTwoMisses.overallBestStreak, 2);
      expect(afterTwoMisses.showOverallNeverMissTwiceWarning, isFalse);
    },
  );

  test('skips unscheduled weekdays for habit-specific streaks', () {
    // Scheduled Mon (1), Wed (3), Fri (5).
    // Dec 7 = Mon, Dec 9 = Wed, Dec 11 = Fri, Dec 14 = Mon.
    final habit = makeHabit(id: 'h1', weekdays: const [1, 3, 5]);
    final summary = ProgressCalculator.calculate(
      activeHabits: [habit],
      completions: [
        makeCompletion(habitId: 'h1', dateKey: '2026-12-07'),
        makeCompletion(habitId: 'h1', dateKey: '2026-12-09'),
        makeCompletion(habitId: 'h1', dateKey: '2026-12-11'),
        makeCompletion(habitId: 'h1', dateKey: '2026-12-14'),
      ],
      tokenBalance: 40,
      today: DateTime(2026, 12, 14),
    );

    expect(summary.habitStats.single.currentStreak, 4);
    expect(summary.habitStats.single.bestStreak, 4);
    expect(summary.habitStats.single.showNeverMissTwiceWarning, isFalse);
  });

  test('builds 12-week heatmap with accurate completion percentages and levels', () {
    final h1 = makeHabit(id: 'h1');
    final h2 = makeHabit(id: 'h2');

    // Dec 14, 2026 is a Monday.
    final summary = ProgressCalculator.calculate(
      activeHabits: [h1, h2],
      completions: [
        // Dec 13: 1 of 2 (50% -> level 2)
        makeCompletion(habitId: 'h1', dateKey: '2026-12-13'),
        // Dec 14: 2 of 2 (100% -> level 4)
        makeCompletion(habitId: 'h1', dateKey: '2026-12-14'),
        makeCompletion(
          habitId: 'h2',
          dateKey: '2026-12-14',
          type: CompletionType.twoMinute,
        ),
      ],
      tokenBalance: 25,
      today: DateTime(2026, 12, 14),
    );

    expect(summary.heatmapWeeks, hasLength(12));
    for (final week in summary.heatmapWeeks) {
      expect(week, hasLength(7));
    }

    // Last week starts on Monday Dec 14 -> index 0 is today, indices 1..6 are future.
    final currentWeek = summary.heatmapWeeks.last;
    expect(summary.currentWeekDays, hasLength(7));
    expect(summary.weeklyCompletions, 2);
    expect(summary.weeklyScheduledSoFar, 2);
    expect(summary.weeklyProgress, 1.0);
    expect(currentWeek[0].dateKey, '2026-12-14');
    expect(currentWeek[0].completedCount, 2);
    expect(currentWeek[0].scheduledCount, 2);
    expect(currentWeek[0].completionPercent, 100);
    expect(currentWeek[0].intensityLevel, 4);
    expect(currentWeek[0].isFuture, isFalse);
    expect(currentWeek[1].isFuture, isTrue);

    // Previous week Sunday is Dec 13 -> 1/2 = 50% -> intensity level 2.
    final previousWeek = summary.heatmapWeeks[10];
    expect(previousWeek[6].dateKey, '2026-12-13');
    expect(previousWeek[6].completedCount, 1);
    expect(previousWeek[6].scheduledCount, 2);
    expect(previousWeek[6].completionPercent, 50);
    expect(previousWeek[6].intensityLevel, 2);
  });
}
