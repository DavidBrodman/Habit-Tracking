import 'package:flutter_test/flutter_test.dart';
import 'package:habit_spark/features/avatar/models/avatar_item.dart';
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

  test('saves, updates, and deletes habits while preserving tokens', () async {
    final habit = buildHabit().copyWith(
      reminderEnabled: true,
      reminderHour: 8,
      reminderMinute: 30,
    );
    await repository.saveHabit(habit);

    var habits = await repository.getActiveHabits();
    expect(habits, hasLength(1));
    expect(habits.first.title, 'Read a book');
    expect(habits.first.reminderEnabled, isTrue);
    expect(habits.first.reminderHour, 8);
    expect(habits.first.reminderMinute, 30);
    expect(habits.first.formattedReminderTime, '08:30');

    final updated = habit.copyWith(
      title: 'Read 20 pages',
      reminderEnabled: false,
      clearReminderTime: true,
    );
    await repository.saveHabit(updated);

    habits = await repository.getActiveHabits();
    expect(habits.first.title, 'Read 20 pages');
    expect(habits.first.reminderEnabled, isFalse);
    expect(habits.first.reminderHour, isNull);
    expect(habits.first.reminderMinute, isNull);

    await repository.completeHabit(
      habitId: habit.id,
      dateKey: '2026-12-13',
      targetType: CompletionType.full,
    );
    expect(await repository.getTokenBalance(), 10);

    await repository.deleteHabit(habit.id);
    expect(await repository.getActiveHabits(), isEmpty);
    expect(await repository.getTokenBalance(), 10);
  });

  test(
    'enforces no cancellation and allows upgrading from 2-min to full',
    () async {
      final habit = buildHabit();
      await repository.saveHabit(habit);
      const todayKey = '2026-12-13';

      // None -> TwoMinute (+5)
      var result = await repository.completeHabit(
        habitId: habit.id,
        dateKey: todayKey,
        targetType: CompletionType.twoMinute,
      );
      expect(result.wasUpdated, isTrue);
      expect(result.tokenDelta, 5);
      expect(result.bonusTokens, 0);
      expect(result.newTokenBalance, 5);

      // Cannot repeat or cancel TwoMinute
      result = await repository.completeHabit(
        habitId: habit.id,
        dateKey: todayKey,
        targetType: CompletionType.twoMinute,
      );
      expect(result.wasUpdated, isFalse);
      expect(result.tokenDelta, 0);
      expect(result.newTokenBalance, 5);

      result = await repository.completeHabit(
        habitId: habit.id,
        dateKey: todayKey,
        targetType: CompletionType.none,
      );
      expect(result.wasUpdated, isFalse);
      expect(result.newTokenBalance, 5);

      // Upgrade TwoMinute -> Full (+5)
      result = await repository.completeHabit(
        habitId: habit.id,
        dateKey: todayKey,
        targetType: CompletionType.full,
      );
      expect(result.wasUpdated, isTrue);
      expect(result.tokenDelta, 5);
      expect(result.bonusTokens, 0);
      expect(result.newTokenBalance, 10);

      // Locked once Full: cannot revert or re-award
      for (final target in CompletionType.values) {
        result = await repository.completeHabit(
          habitId: habit.id,
          dateKey: todayKey,
          targetType: target,
        );
        expect(result.wasUpdated, isFalse);
        expect(result.tokenDelta, 0);
        expect(result.newTokenBalance, 10);
      }
    },
  );

  test(
    'awards +5 comeback bonus once per day on 2 consecutive days of 2-min -> full upgrades',
    () async {
      final habitA = buildHabit(id: 'h1', title: 'Read');
      final habitB = buildHabit(id: 'h2', title: 'Stretch');
      await repository.saveHabit(habitA);
      await repository.saveHabit(habitB);

      // Day 1: 2-min (+5) -> full (+5), no bonus yet.
      await repository.completeHabit(
        habitId: habitA.id,
        dateKey: '2026-12-12',
        targetType: CompletionType.twoMinute,
      );
      var res = await repository.completeHabit(
        habitId: habitA.id,
        dateKey: '2026-12-12',
        targetType: CompletionType.full,
      );
      expect(res.tokenDelta, 5);
      expect(res.bonusTokens, 0);
      expect(res.newTokenBalance, 10);

      // Day 2: 2-min (+5) -> full (+5 + 5 bonus = +10).
      await repository.completeHabit(
        habitId: habitA.id,
        dateKey: '2026-12-13',
        targetType: CompletionType.twoMinute,
      );
      res = await repository.completeHabit(
        habitId: habitA.id,
        dateKey: '2026-12-13',
        targetType: CompletionType.full,
      );
      expect(res.bonusTokens, 5);
      expect(res.tokenDelta, 10);
      expect(res.newTokenBalance, 25);

      // Second habit upgraded on the same Day 2 should NOT double-award bonus.
      await repository.completeHabit(
        habitId: habitB.id,
        dateKey: '2026-12-13',
        targetType: CompletionType.twoMinute,
      );
      res = await repository.completeHabit(
        habitId: habitB.id,
        dateKey: '2026-12-13',
        targetType: CompletionType.full,
      );
      expect(res.bonusTokens, 0);
      expect(res.tokenDelta, 5);
      expect(res.newTokenBalance, 35);

      // Skipping Day 3 and upgrading on Day 4 yields no bonus.
      await repository.completeHabit(
        habitId: habitA.id,
        dateKey: '2026-12-15',
        targetType: CompletionType.twoMinute,
      );
      res = await repository.completeHabit(
        habitId: habitA.id,
        dateKey: '2026-12-15',
        targetType: CompletionType.full,
      );
      expect(res.bonusTokens, 0);
      expect(res.tokenDelta, 5);
      expect(res.newTokenBalance, 45);

      final allHistory = await repository.getAllCompletions();
      expect(allHistory, hasLength(4));
      expect(allHistory.first.dateKey, '2026-12-12');
      expect(allHistory.last.dateKey, '2026-12-15');
    },
  );

  test(
    'persists avatar item purchases, token deduction, and slot equipment in SQLite',
    () async {
      final habit = buildHabit();
      await repository.saveHabit(habit);

      // Cannot buy without enough tokens.
      var purchase = await repository.purchaseAvatarItem(
        itemId: 'bg_meadow',
        price: 15,
      );
      expect(purchase.status, AvatarPurchaseStatus.insufficientTokens);
      expect(purchase.newTokenBalance, 0);
      expect(await repository.getUnlockedAvatarItems(), isEmpty);

      // Earn 20 tokens across 2 days.
      await repository.completeHabit(
        habitId: habit.id,
        dateKey: '2026-12-14',
        targetType: CompletionType.full,
      );
      await repository.completeHabit(
        habitId: habit.id,
        dateKey: '2026-12-15',
        targetType: CompletionType.full,
      );
      expect(await repository.getTokenBalance(), 20);

      // Buy bg_meadow for 15 tokens -> balance becomes 5.
      purchase = await repository.purchaseAvatarItem(
        itemId: 'bg_meadow',
        price: 15,
      );
      expect(purchase.status, AvatarPurchaseStatus.success);
      expect(purchase.newTokenBalance, 5);
      expect(await repository.getTokenBalance(), 5);
      expect(await repository.getUnlockedAvatarItems(), contains('bg_meadow'));

      // Repurchasing returns alreadyOwned without charging again.
      purchase = await repository.purchaseAvatarItem(
        itemId: 'bg_meadow',
        price: 15,
      );
      expect(purchase.status, AvatarPurchaseStatus.alreadyOwned);
      expect(await repository.getTokenBalance(), 5);

      // Equip and unequip slots.
      await repository.setEquippedAvatarItem(
        slot: AvatarSlot.background,
        itemId: 'bg_meadow',
      );
      expect(
        (await repository.getEquippedAvatarItems())[AvatarSlot.background],
        'bg_meadow',
      );

      await repository.setEquippedAvatarItem(
        slot: AvatarSlot.background,
        itemId: null,
      );
      expect(await repository.getEquippedAvatarItems(), isEmpty);
    },
  );
}
