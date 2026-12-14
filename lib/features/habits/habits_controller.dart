import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:habit_spark/features/habits/data/habit_repository.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:habit_spark/features/progress/progress_calculator.dart';

class HabitsController extends ChangeNotifier {
  HabitsController({
    required this._repository,
    DateTime Function()? nowProvider,
  }) : _nowProvider = nowProvider ?? DateTime.now;

  final HabitRepository _repository;
  final DateTime Function() _nowProvider;
  final math.Random _random = math.Random();

  bool _isLoading = true;
  bool _disposed = false;
  List<Habit> _allHabits = const [];
  List<HabitCompletion> _allCompletions = const [];
  Map<String, HabitCompletion> _todayCompletions = {};
  int _tokenBalance = 0;
  String? _loadedDateKey;

  bool get isLoading => _isLoading;

  DateTime get today => _nowProvider();

  String get todayKey => formatDateKey(today);

  List<Habit> get allHabits => List.unmodifiable(_allHabits);

  List<HabitCompletion> get allCompletions =>
      List.unmodifiable(_allCompletions);

  ProgressSummary get progressSummary => ProgressCalculator.calculate(
    activeHabits: _allHabits,
    completions: _allCompletions,
    tokenBalance: _tokenBalance,
    today: today,
  );

  bool get hasAnyHabits => _allHabits.isNotEmpty;

  List<Habit> get todayHabits =>
      _allHabits.where((habit) => habit.isScheduledFor(today)).toList();

  int get tokenBalance => _tokenBalance;

  CompletionType completionForToday(String habitId) =>
      _todayCompletions[habitId]?.type ?? CompletionType.none;

  int get completedTodayCount => todayHabits
      .where((habit) => completionForToday(habit.id).isCompleted)
      .length;

  double get todayProgress {
    final scheduled = todayHabits;
    if (scheduled.isEmpty) return 0;
    return completedTodayCount / scheduled.length;
  }

  Future<void> load() async {
    _isLoading = true;
    _safeNotify();

    final dateKey = todayKey;
    final habits = await _repository.getActiveHabits();
    final allCompletions = await _repository.getAllCompletions();
    final balance = await _repository.getTokenBalance();

    _allHabits = habits;
    _allCompletions = allCompletions;
    _todayCompletions = {
      for (final completion in allCompletions)
        if (completion.dateKey == dateKey) completion.habitId: completion,
    };
    _tokenBalance = balance;
    _loadedDateKey = dateKey;
    _isLoading = false;
    _safeNotify();
  }

  Future<void> refreshIfDateChanged() async {
    if (_loadedDateKey == todayKey) return;
    await load();
  }

  Future<Habit> createHabit({
    required String title,
    String? twoMinuteRule,
    String? habitStackAnchor,
    required List<int> scheduledWeekdays,
    required String colorKey,
    required String iconKey,
  }) async {
    final now = _nowProvider();
    final cleanedTwoMinute = _cleanOptional(twoMinuteRule);
    final cleanedStack = _cleanOptional(habitStackAnchor);

    final habit = Habit(
      id: _generateId(now),
      title: title.trim(),
      twoMinuteRule: cleanedTwoMinute,
      habitStackAnchor: cleanedStack,
      scheduledWeekdays: scheduledWeekdays,
      colorKey: colorKey,
      iconKey: iconKey,
      createdAt: now,
      updatedAt: now,
    );

    await _repository.saveHabit(habit);
    _allHabits = [..._allHabits, habit];
    _safeNotify();
    return habit;
  }

  Future<Habit> updateHabit({
    required Habit existing,
    required String title,
    String? twoMinuteRule,
    String? habitStackAnchor,
    required List<int> scheduledWeekdays,
    required String colorKey,
    required String iconKey,
  }) async {
    final cleanedTwoMinute = _cleanOptional(twoMinuteRule);
    final cleanedStack = _cleanOptional(habitStackAnchor);

    final updated = existing.copyWith(
      title: title.trim(),
      twoMinuteRule: cleanedTwoMinute,
      clearTwoMinuteRule: cleanedTwoMinute == null,
      habitStackAnchor: cleanedStack,
      clearHabitStackAnchor: cleanedStack == null,
      scheduledWeekdays: scheduledWeekdays,
      colorKey: colorKey,
      iconKey: iconKey,
      updatedAt: _nowProvider(),
    );

    await _repository.saveHabit(updated);
    _allHabits = [
      for (final item in _allHabits)
        if (item.id == updated.id) updated else item,
    ];
    _safeNotify();
    return updated;
  }

  Future<void> deleteHabit(String habitId) async {
    await _repository.deleteHabit(habitId);
    _allHabits = _allHabits.where((habit) => habit.id != habitId).toList();
    _allCompletions = _allCompletions
        .where((completion) => completion.habitId != habitId)
        .toList();
    _todayCompletions = Map<String, HabitCompletion>.from(_todayCompletions)
      ..remove(habitId);
    _safeNotify();
  }

  Future<CompletionUpdateResult> completeTwoMinute(String habitId) {
    return _complete(habitId: habitId, targetType: CompletionType.twoMinute);
  }

  Future<CompletionUpdateResult> completeFull(String habitId) {
    return _complete(habitId: habitId, targetType: CompletionType.full);
  }

  Future<CompletionUpdateResult> _complete({
    required String habitId,
    required CompletionType targetType,
  }) async {
    final dateKey = todayKey;
    final previousType = completionForToday(habitId);
    final result = await _repository.completeHabit(
      habitId: habitId,
      dateKey: dateKey,
      targetType: targetType,
    );

    if (!result.wasUpdated) {
      return result;
    }

    final completion = HabitCompletion(
      id: '${habitId}_$dateKey',
      habitId: habitId,
      dateKey: dateKey,
      type: result.newType,
      tokensAwarded: result.newType.tokens,
      updatedAt: _nowProvider(),
      upgradedFromTwoMinute:
          previousType == CompletionType.twoMinute &&
          result.newType == CompletionType.full,
    );

    final updatedCompletions = Map<String, HabitCompletion>.from(
      _todayCompletions,
    );
    updatedCompletions[habitId] = completion;

    _todayCompletions = updatedCompletions;
    _allCompletions = [
      for (final item in _allCompletions)
        if (item.id != completion.id) item,
      completion,
    ];
    _tokenBalance = result.newTokenBalance;
    _loadedDateKey = dateKey;
    _safeNotify();
    return result;
  }

  String _generateId(DateTime now) {
    final suffix = _random.nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return 'habit_${now.microsecondsSinceEpoch}_$suffix';
  }

  String? _cleanOptional(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
