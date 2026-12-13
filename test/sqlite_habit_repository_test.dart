import 'package:flutter_test/flutter_test.dart';
import 'package:habit_spark/features/habits/data/habit_database.dart';
import 'package:habit_spark/features/habits/data/habit_repository.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:habit_spark/features/habits/models/habit_style.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late SqliteHabitRepository repository;

  setUp(() {
    repository = SqliteHabitRepository(
      database: HabitDatabase(
        factory: databaseFactoryFfi,
        customPath: inMemoryDatabasePath,
      ),
    );
  });

  tearDown(() async {
    await repository.close();
  });

  Habit buildHabit({String id = 'h1', String title = 'Read a book'}) {
    final now = DateTime(2026, 12, 13, 10, 0);
    return Habit(
      id: id,
      title: title,
      twoMinuteRule: 'Read 1 page',
      habitStackAnchor: 'Morning coffee',
      scheduledWeekdays: const [1, 2, 3, 4, 5, 6, 7],
      colorKey: HabitStyles.defaultColorKey,
      iconKey: HabitStyles.defaultIconKey,
      createdAt: now,
      updatedAt: now,
    );
  }

  test('saves, updates, and archives habits while preserving tokens', () async {
    final habit = buildHabit();
    await repository.saveHabit(habit);

    var habits = await repository.getActiveHabits();
    expect(habits, hasLength(1));
    expect(habits.first.title, 'Read a book');
    expect(habits.first.twoMinuteRule, 'Read 1 page');
    expect(habits.first.habitStackAnchor, 'Morning coffee');

    final updated = habit.copyWith(title: 'Read 20 pages');
    await repository.saveHabit(updated);

    habits = await repository.getActiveHabits();
    expect(habits.first.title, 'Read 20 pages');

    await repository.setCompletion(
      habitId: habit.id,
      dateKey: '2026-12-13',
      newType: CompletionType.full,
    );
    expect(await repository.getTokenBalance(), 10);

    await repository.archiveHabit(habit.id);
    expect(await repository.getActiveHabits(), isEmpty);
    expect(await repository.getTokenBalance(), 10);
  });

  test(
    'accurately awards and deducts tokens across full, 2-min, and cancel transitions',
    () async {
      final habit = buildHabit();
      await repository.saveHabit(habit);
      const todayKey = '2026-12-13';

      // None -> Full (+10)
      var result = await repository.setCompletion(
        habitId: habit.id,
        dateKey: todayKey,
        newType: CompletionType.full,
      );
      expect(result.tokenDelta, 10);
      expect(result.newTokenBalance, 10);

      // Full -> TwoMinute (-5 net)
      result = await repository.setCompletion(
        habitId: habit.id,
        dateKey: todayKey,
        newType: CompletionType.twoMinute,
      );
      expect(result.tokenDelta, -5);
      expect(result.newTokenBalance, 5);

      // TwoMinute -> Full (+5 net)
      result = await repository.setCompletion(
        habitId: habit.id,
        dateKey: todayKey,
        newType: CompletionType.full,
      );
      expect(result.tokenDelta, 5);
      expect(result.newTokenBalance, 10);

      // Full -> None (-10)
      result = await repository.setCompletion(
        habitId: habit.id,
        dateKey: todayKey,
        newType: CompletionType.none,
      );
      expect(result.tokenDelta, -10);
      expect(result.newTokenBalance, 0);
      expect(await repository.getCompletionsForDate(todayKey), isEmpty);

      // None -> TwoMinute (+5) -> None (-5)
      result = await repository.setCompletion(
        habitId: habit.id,
        dateKey: todayKey,
        newType: CompletionType.twoMinute,
      );
      expect(result.tokenDelta, 5);
      expect(result.newTokenBalance, 5);

      result = await repository.setCompletion(
        habitId: habit.id,
        dateKey: todayKey,
        newType: CompletionType.none,
      );
      expect(result.tokenDelta, -5);
      expect(result.newTokenBalance, 0);
    },
  );

  test('tracks completions independently across dates', () async {
    final habit = buildHabit();
    await repository.saveHabit(habit);

    await repository.setCompletion(
      habitId: habit.id,
      dateKey: '2026-12-12',
      newType: CompletionType.full,
    );
    await repository.setCompletion(
      habitId: habit.id,
      dateKey: '2026-12-13',
      newType: CompletionType.twoMinute,
    );

    expect(await repository.getTokenBalance(), 15);
    expect(
      (await repository.getCompletionsForDate('2026-12-12'))[habit.id]?.type,
      CompletionType.full,
    );
    expect(
      (await repository.getCompletionsForDate('2026-12-13'))[habit.id]?.type,
      CompletionType.twoMinute,
    );
  });
}
