import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:habit_spark/core/notifications/notification_service.dart';
import 'package:habit_spark/features/avatar/data/avatar_catalog.dart';
import 'package:habit_spark/features/avatar/models/avatar_item.dart';
import 'package:habit_spark/features/habits/data/habit_repository.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:habit_spark/features/progress/progress_calculator.dart';
import 'package:habit_spark/l10n/app_localizations.dart';

class HabitsController extends ChangeNotifier {
  HabitsController({
    required this._repository,
    NotificationService? notificationService,
    DateTime Function()? nowProvider,
  }) : _notificationService =
           notificationService ?? const NoopNotificationService(),
       _nowProvider = nowProvider ?? DateTime.now;

  final HabitRepository _repository;
  final NotificationService _notificationService;
  final DateTime Function() _nowProvider;
  final math.Random _random = math.Random();

  bool _isLoading = true;
  bool _disposed = false;
  List<Habit> _allHabits = const [];
  List<HabitCompletion> _allCompletions = const [];
  Map<String, HabitCompletion> _todayCompletions = {};
  Set<String> _unlockedAvatarItemIds = <String>{};
  Map<AvatarSlot, String> _equippedAvatarItems = <AvatarSlot, String>{};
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

  int get bestStreak => progressSummary.overallBestStreak;

  AvatarEquipment get avatarEquipment => AvatarEquipment(
    background: AvatarCatalog.byId(_equippedAvatarItems[AvatarSlot.background]),
    outfit: AvatarCatalog.byId(_equippedAvatarItems[AvatarSlot.outfit]),
    accessory: AvatarCatalog.byId(_equippedAvatarItems[AvatarSlot.accessory]),
    hat: AvatarCatalog.byId(_equippedAvatarItems[AvatarSlot.hat]),
  );

  bool isAvatarItemUnlocked(AvatarItem item) {
    if (_unlockedAvatarItemIds.contains(item.id)) return true;
    final required = item.requiredStreak;
    return required != null && bestStreak >= required;
  }

  bool isAvatarItemEquipped(AvatarItem item) =>
      _equippedAvatarItems[item.slot] == item.id;

  bool hasEquippedInSlot(AvatarSlot slot) =>
      _equippedAvatarItems.containsKey(slot);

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
    final unlockedItems = await _repository.getUnlockedAvatarItems();
    final equippedItems = await _repository.getEquippedAvatarItems();

    _allHabits = habits;
    _allCompletions = allCompletions;
    _todayCompletions = {
      for (final completion in allCompletions)
        if (completion.dateKey == dateKey) completion.habitId: completion,
    };
    _tokenBalance = balance;
    _unlockedAvatarItemIds = Set<String>.from(unlockedItems);
    _equippedAvatarItems = Map<AvatarSlot, String>.from(equippedItems);
    _loadedDateKey = dateKey;

    await _syncMilestoneUnlocks();

    _isLoading = false;
    _safeNotify();
  }

  Future<void> refreshIfDateChanged() async {
    if (_loadedDateKey == todayKey) return;
    await load();
  }

  Future<bool> requestNotificationPermission() =>
      _notificationService.requestPermissions();

  Future<Habit> createHabit({
    required String title,
    String? twoMinuteRule,
    String? habitStackAnchor,
    required List<int> scheduledWeekdays,
    required String colorKey,
    required String iconKey,
    bool reminderEnabled = false,
    int? reminderHour,
    int? reminderMinute,
    AppLocalizations? l10n,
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
      reminderEnabled: reminderEnabled,
      reminderHour: reminderEnabled ? reminderHour : null,
      reminderMinute: reminderEnabled ? reminderMinute : null,
    );

    await _repository.saveHabit(habit);
    await _syncHabitReminder(habit, l10n);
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
    bool reminderEnabled = false,
    int? reminderHour,
    int? reminderMinute,
    AppLocalizations? l10n,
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
      reminderEnabled: reminderEnabled,
      reminderHour: reminderEnabled ? reminderHour : null,
      reminderMinute: reminderEnabled ? reminderMinute : null,
      clearReminderTime: !reminderEnabled,
    );

    await _repository.saveHabit(updated);
    await _syncHabitReminder(updated, l10n);
    _allHabits = [
      for (final item in _allHabits)
        if (item.id == updated.id) updated else item,
    ];
    _safeNotify();
    return updated;
  }

  Future<void> deleteHabit(String habitId) async {
    await _notificationService.cancelHabitReminders(habitId);
    await _repository.deleteHabit(habitId);
    _allHabits = _allHabits.where((habit) => habit.id != habitId).toList();
    _allCompletions = _allCompletions
        .where((completion) => completion.habitId != habitId)
        .toList();
    _todayCompletions = Map<String, HabitCompletion>.from(_todayCompletions)
      ..remove(habitId);
    _safeNotify();
  }

  Future<void> _syncHabitReminder(Habit habit, AppLocalizations? l10n) async {
    if (habit.hasActiveReminder && l10n != null) {
      await _notificationService.scheduleHabitReminders(
        habit: habit,
        copy: HabitNotificationCopy.fromLocalizations(l10n: l10n, habit: habit),
      );
    } else {
      await _notificationService.cancelHabitReminders(habit.id);
    }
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
    await _syncMilestoneUnlocks();
    _safeNotify();
    return result;
  }

  Future<void> _syncMilestoneUnlocks() async {
    final currentBest = bestStreak;
    for (final item in AvatarCatalog.milestoneItems) {
      final required = item.requiredStreak;
      if (required != null &&
          currentBest >= required &&
          !_unlockedAvatarItemIds.contains(item.id)) {
        await _repository.unlockAvatarItem(item.id);
        _unlockedAvatarItemIds = {..._unlockedAvatarItemIds, item.id};
      }
    }
  }

  Future<AvatarPurchaseResult> purchaseAvatarItem(AvatarItem item) async {
    final price = item.price;
    if (price == null) {
      return AvatarPurchaseResult(
        status: AvatarPurchaseStatus.insufficientTokens,
        newTokenBalance: _tokenBalance,
      );
    }

    final result = await _repository.purchaseAvatarItem(
      itemId: item.id,
      price: price,
    );

    if (result.status == AvatarPurchaseStatus.success) {
      _tokenBalance = result.newTokenBalance;
      _unlockedAvatarItemIds = {..._unlockedAvatarItemIds, item.id};
      _safeNotify();
    } else if (result.status == AvatarPurchaseStatus.alreadyOwned) {
      _unlockedAvatarItemIds = {..._unlockedAvatarItemIds, item.id};
      _safeNotify();
    }

    return result;
  }

  Future<void> equipAvatarItem(AvatarItem item) async {
    if (!isAvatarItemUnlocked(item)) return;
    if (_equippedAvatarItems[item.slot] == item.id) return;

    await _repository.setEquippedAvatarItem(slot: item.slot, itemId: item.id);
    _equippedAvatarItems = {..._equippedAvatarItems, item.slot: item.id};
    _safeNotify();
  }

  Future<void> unequipAvatarSlot(AvatarSlot slot) async {
    if (!_equippedAvatarItems.containsKey(slot)) return;

    await _repository.setEquippedAvatarItem(slot: slot, itemId: null);
    final updated = Map<AvatarSlot, String>.from(_equippedAvatarItems)
      ..remove(slot);
    _equippedAvatarItems = updated;
    _safeNotify();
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
