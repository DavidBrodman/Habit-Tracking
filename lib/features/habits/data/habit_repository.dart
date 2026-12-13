import 'dart:math' as math;

import 'package:habit_spark/features/habits/data/habit_database.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:sqflite/sqflite.dart';

class CompletionUpdateResult {
  const CompletionUpdateResult({
    required this.newType,
    required this.tokenDelta,
    required this.newTokenBalance,
  });

  final CompletionType newType;
  final int tokenDelta;
  final int newTokenBalance;
}

abstract class HabitRepository {
  Future<List<Habit>> getActiveHabits();

  Future<Map<String, HabitCompletion>> getCompletionsForDate(String dateKey);

  Future<int> getTokenBalance();

  Future<Habit> saveHabit(Habit habit);

  Future<void> archiveHabit(String habitId);

  Future<CompletionUpdateResult> setCompletion({
    required String habitId,
    required String dateKey,
    required CompletionType newType,
  });

  Future<void> close();
}

class SqliteHabitRepository implements HabitRepository {
  SqliteHabitRepository({HabitDatabase? database})
    : _database = database ?? HabitDatabase();

  final HabitDatabase _database;

  @override
  Future<List<Habit>> getActiveHabits() async {
    final db = await _database.database;
    final rows = await db.query(
      HabitDatabase.habitsTable,
      where: 'is_archived = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );
    return rows.map(Habit.fromMap).toList();
  }

  @override
  Future<Map<String, HabitCompletion>> getCompletionsForDate(
    String dateKey,
  ) async {
    final db = await _database.database;
    final rows = await db.query(
      HabitDatabase.completionsTable,
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
    return {
      for (final row in rows)
        row['habit_id']! as String: HabitCompletion.fromMap(row),
    };
  }

  @override
  Future<int> getTokenBalance() async {
    final db = await _database.database;
    final rows = await db.query(
      HabitDatabase.userStatsTable,
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (rows.isEmpty) {
      return 0;
    }
    return rows.first['token_balance']! as int;
  }

  @override
  Future<Habit> saveHabit(Habit habit) async {
    final db = await _database.database;
    await db.insert(
      HabitDatabase.habitsTable,
      habit.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return habit;
  }

  @override
  Future<void> archiveHabit(String habitId) async {
    final db = await _database.database;
    await db.update(
      HabitDatabase.habitsTable,
      {'is_archived': 1, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [habitId],
    );
  }

  @override
  Future<CompletionUpdateResult> setCompletion({
    required String habitId,
    required String dateKey,
    required CompletionType newType,
  }) async {
    final db = await _database.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    return db.transaction((txn) async {
      final existingRows = await txn.query(
        HabitDatabase.completionsTable,
        where: 'habit_id = ? AND date_key = ?',
        whereArgs: [habitId, dateKey],
        limit: 1,
      );

      final previousTokens = existingRows.isEmpty
          ? 0
          : existingRows.first['tokens_awarded']! as int;
      final newTokens = newType.tokens;
      final tokenDelta = newTokens - previousTokens;

      if (newType == CompletionType.none) {
        await txn.delete(
          HabitDatabase.completionsTable,
          where: 'habit_id = ? AND date_key = ?',
          whereArgs: [habitId, dateKey],
        );
      } else {
        await txn.insert(
          HabitDatabase.completionsTable,
          {
            'id': '${habitId}_$dateKey',
            'habit_id': habitId,
            'date_key': dateKey,
            'completion_type': newType.storageValue,
            'tokens_awarded': newTokens,
            'updated_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final statsRows = await txn.query(
        HabitDatabase.userStatsTable,
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );

      final currentBalance = statsRows.isEmpty
          ? 0
          : statsRows.first['token_balance']! as int;
      final updatedBalance = math.max(0, currentBalance + tokenDelta);

      if (statsRows.isEmpty) {
        await txn.insert(HabitDatabase.userStatsTable, {
          'id': 1,
          'token_balance': updatedBalance,
          'updated_at': now,
        });
      } else {
        await txn.update(
          HabitDatabase.userStatsTable,
          {'token_balance': updatedBalance, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [1],
        );
      }

      return CompletionUpdateResult(
        newType: newType,
        tokenDelta: tokenDelta,
        newTokenBalance: updatedBalance,
      );
    });
  }

  @override
  Future<void> close() => _database.close();
}
