import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:habit_spark/features/habits/data/habit_repository.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';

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
  Map<String, HabitCompletion> _todayCompletions = {};
  int _tokenBalance = 0;
  String? _loadedDateKey;

  bool get isLoading => _isLoading;

  DateTime get today => _nowProvider();

  String get todayKey => formatDateKey(today);

  List<Habit> get allHabits => List.unmodifiable(_allHabits);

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
    final completions = await _repository.getCompletionsForDate(dateKey);
    final balance = await _repository.getTokenBalance();

    _allHabits = habits;
    _todayCompletions = completions;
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
    await _repository.archiveHabit(habitId);
    _allHabits = _allHabits.where((habit) => habit.id != habitId).toList();
    _todayCompletions = Map<String, HabitCompletion>.from(_todayCompletions)
      ..remove(habitId);
    _safeNotify();
  }

  Future<CompletionUpdateResult> toggleFullCompletion(String habitId) {
    final current = completionForToday(habitId);
    final target = current == CompletionType.full
        ? CompletionType.none
        : CompletionType.full;
    return _setCompletion(habitId: habitId, newType: target);
  }

  Future<CompletionUpdateResult> toggleTwoMinuteCompletion(String habitId) {
    final current = completionForToday(habitId);
    final target = current == CompletionType.twoMinute
        ? CompletionType.none
        : CompletionType.twoMinute;
    return _setCompletion(habitId: habitId, newType: target);
  }

  Future<CompletionUpdateResult> _setCompletion({
    required String habitId,
    required CompletionType newType,
  }) async {
    final dateKey = todayKey;
    final result = await _repository.setCompletion(
      habitId: habitId,
      dateKey: dateKey,
      newType: newType,
    );

    final updatedCompletions = Map<String, HabitCompletion>.from(
      _todayCompletions,
    );

    if (result.newType == CompletionType.none) {
      updatedCompletions.remove(habitId);
    } else {
      updatedCompletions[habitId] = HabitCompletion(
        id: '${habitId}_$dateKey',
        habitId: habitId,
        dateKey: dateKey,
        type: result.newType,
        tokensAwarded: result.newType.tokens,
        updatedAt: _nowProvider(),
      );
    }

    _todayCompletions = updatedCompletions;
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
