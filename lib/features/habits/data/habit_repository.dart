import 'package:habit_spark/features/avatar/models/avatar_item.dart';
import 'package:habit_spark/features/habits/data/habit_database.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:sqflite/sqflite.dart';

enum AvatarPurchaseStatus { success, insufficientTokens, alreadyOwned }

class AvatarPurchaseResult {
  const AvatarPurchaseResult({
    required this.status,
    required this.newTokenBalance,
  });

  final AvatarPurchaseStatus status;
  final int newTokenBalance;
}

class CompletionUpdateResult {
  const CompletionUpdateResult({
    required this.newType,
    required this.tokenDelta,
    required this.bonusTokens,
    required this.newTokenBalance,
    required this.wasUpdated,
  });

  final CompletionType newType;
  final int tokenDelta;
  final int bonusTokens;
  final int newTokenBalance;
  final bool wasUpdated;
}

abstract class HabitRepository {
  static const int comebackBonusTokens = 5;

  Future<List<Habit>> getActiveHabits();

  Future<Map<String, HabitCompletion>> getCompletionsForDate(String dateKey);

  Future<List<HabitCompletion>> getAllCompletions();

  Future<int> getTokenBalance();

  Future<Habit> saveHabit(Habit habit);

  Future<void> deleteHabit(String habitId);

  Future<CompletionUpdateResult> completeHabit({
    required String habitId,
    required String dateKey,
    required CompletionType targetType,
  });

  Future<Set<String>> getUnlockedAvatarItems();

  Future<Map<AvatarSlot, String>> getEquippedAvatarItems();

  Future<AvatarPurchaseResult> purchaseAvatarItem({
    required String itemId,
    required int price,
  });

  Future<void> unlockAvatarItem(String itemId);

  Future<void> setEquippedAvatarItem({
    required AvatarSlot slot,
    String? itemId,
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
  Future<List<HabitCompletion>> getAllCompletions() async {
    final db = await _database.database;
    final rows = await db.query(
      HabitDatabase.completionsTable,
      orderBy: 'date_key ASC',
    );
    return rows.map(HabitCompletion.fromMap).toList();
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
  Future<void> deleteHabit(String habitId) async {
    final db = await _database.database;
    await db.delete(
      HabitDatabase.habitsTable,
      where: 'id = ?',
      whereArgs: [habitId],
    );
  }

  @override
  Future<CompletionUpdateResult> completeHabit({
    required String habitId,
    required String dateKey,
    required CompletionType targetType,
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

      final existingType = existingRows.isEmpty
          ? CompletionType.none
          : CompletionType.fromStorage(
              existingRows.first['completion_type']! as String,
            );

      final statsRows = await txn.query(
        HabitDatabase.userStatsTable,
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );

      final currentBalance = statsRows.isEmpty
          ? 0
          : statsRows.first['token_balance']! as int;
      final lastBonusDate = statsRows.isEmpty
          ? null
          : statsRows.first['last_comeback_bonus_date'] as String?;

      // Only monotonic forward transitions are allowed:
      // none -> twoMinute (+5), none -> full (+10), twoMinute -> full (+5 + optional bonus).
      final isValidTransition = switch ((existingType, targetType)) {
        (CompletionType.none, CompletionType.twoMinute) => true,
        (CompletionType.none, CompletionType.full) => true,
        (CompletionType.twoMinute, CompletionType.full) => true,
        _ => false,
      };

      if (!isValidTransition) {
        return CompletionUpdateResult(
          newType: existingType,
          tokenDelta: 0,
          bonusTokens: 0,
          newTokenBalance: currentBalance,
          wasUpdated: false,
        );
      }

      final isUpgradeFromTwoMinute =
          existingType == CompletionType.twoMinute &&
          targetType == CompletionType.full;
      final baseDelta = targetType.tokens - existingType.tokens;

      var bonusTokens = 0;
      var updatedLastBonusDate = lastBonusDate;

      if (isUpgradeFromTwoMinute && lastBonusDate != dateKey) {
        final yesterdayKey = previousDateKey(dateKey);
        final yesterdayUpgrades = await txn.query(
          HabitDatabase.completionsTable,
          columns: ['id'],
          where: 'date_key = ? AND upgraded_from_two_minute = 1',
          whereArgs: [yesterdayKey],
          limit: 1,
        );

        if (yesterdayUpgrades.isNotEmpty) {
          bonusTokens = HabitRepository.comebackBonusTokens;
          updatedLastBonusDate = dateKey;
        }
      }

      await txn.insert(
        HabitDatabase.completionsTable,
        {
          'id': '${habitId}_$dateKey',
          'habit_id': habitId,
          'date_key': dateKey,
          'completion_type': targetType.storageValue,
          'tokens_awarded': targetType.tokens,
          'updated_at': now,
          'upgraded_from_two_minute': isUpgradeFromTwoMinute ? 1 : 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      final totalDelta = baseDelta + bonusTokens;
      final updatedBalance = currentBalance + totalDelta;

      if (statsRows.isEmpty) {
        await txn.insert(HabitDatabase.userStatsTable, {
          'id': 1,
          'token_balance': updatedBalance,
          'last_comeback_bonus_date': updatedLastBonusDate,
          'updated_at': now,
        });
      } else {
        await txn.update(
          HabitDatabase.userStatsTable,
          {
            'token_balance': updatedBalance,
            'last_comeback_bonus_date': updatedLastBonusDate,
            'updated_at': now,
          },
          where: 'id = ?',
          whereArgs: [1],
        );
      }

      return CompletionUpdateResult(
        newType: targetType,
        tokenDelta: totalDelta,
        bonusTokens: bonusTokens,
        newTokenBalance: updatedBalance,
        wasUpdated: true,
      );
    });
  }

  @override
  Future<Set<String>> getUnlockedAvatarItems() async {
    final db = await _database.database;
    final rows = await db.query(HabitDatabase.avatarUnlockedTable);
    return {for (final row in rows) row['item_id']! as String};
  }

  @override
  Future<Map<AvatarSlot, String>> getEquippedAvatarItems() async {
    final db = await _database.database;
    final rows = await db.query(HabitDatabase.avatarEquipmentTable);
    final result = <AvatarSlot, String>{};
    for (final row in rows) {
      final slot = AvatarSlot.fromStorage(row['slot'] as String?);
      final itemId = row['item_id'] as String?;
      if (slot != null && itemId != null && itemId.isNotEmpty) {
        result[slot] = itemId;
      }
    }
    return result;
  }

  @override
  Future<AvatarPurchaseResult> purchaseAvatarItem({
    required String itemId,
    required int price,
  }) async {
    final db = await _database.database;
    final now = DateTime.now().millisecondsSinceEpoch;

    return db.transaction((txn) async {
      final statsRows = await txn.query(
        HabitDatabase.userStatsTable,
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );
      final currentBalance = statsRows.isEmpty
          ? 0
          : statsRows.first['token_balance']! as int;

      final existingItem = await txn.query(
        HabitDatabase.avatarUnlockedTable,
        where: 'item_id = ?',
        whereArgs: [itemId],
        limit: 1,
      );
      if (existingItem.isNotEmpty) {
        return AvatarPurchaseResult(
          status: AvatarPurchaseStatus.alreadyOwned,
          newTokenBalance: currentBalance,
        );
      }

      if (currentBalance < price) {
        return AvatarPurchaseResult(
          status: AvatarPurchaseStatus.insufficientTokens,
          newTokenBalance: currentBalance,
        );
      }

      final updatedBalance = currentBalance - price;
      await txn.update(
        HabitDatabase.userStatsTable,
        {'token_balance': updatedBalance, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [1],
      );

      await txn.insert(
        HabitDatabase.avatarUnlockedTable,
        {'item_id': itemId, 'unlocked_at': now},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      return AvatarPurchaseResult(
        status: AvatarPurchaseStatus.success,
        newTokenBalance: updatedBalance,
      );
    });
  }

  @override
  Future<void> unlockAvatarItem(String itemId) async {
    final db = await _database.database;
    await db.insert(
      HabitDatabase.avatarUnlockedTable,
      {
        'item_id': itemId,
        'unlocked_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<void> setEquippedAvatarItem({
    required AvatarSlot slot,
    String? itemId,
  }) async {
    final db = await _database.database;
    if (itemId == null) {
      await db.delete(
        HabitDatabase.avatarEquipmentTable,
        where: 'slot = ?',
        whereArgs: [slot.storageValue],
      );
    } else {
      await db.insert(
        HabitDatabase.avatarEquipmentTable,
        {
          'slot': slot.storageValue,
          'item_id': itemId,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  @override
  Future<void> close() => _database.close();
}
