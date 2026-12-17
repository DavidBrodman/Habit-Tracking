import 'package:flutter_test/flutter_test.dart';
import 'package:habit_spark/app.dart';
import 'package:habit_spark/core/notifications/notification_service.dart';
import 'package:habit_spark/features/avatar/models/avatar_item.dart';
import 'package:habit_spark/features/habits/data/habit_repository.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:material_ui/material_ui.dart';

class _InMemoryHabitRepository implements HabitRepository {
  final Map<String, Habit> _habits = {};
  final Map<String, Map<String, HabitCompletion>> _completionsByDate = {};
  final Set<String> _unlockedAvatarItems = {};
  final Map<AvatarSlot, String> _equippedAvatarItems = {};
  int _tokenBalance = 0;
  String? _lastComebackBonusDate;

  @override
  Future<List<Habit>> getActiveHabits() async {
    return _habits.values.where((h) => !h.isArchived).toList();
  }

  @override
  Future<Map<String, HabitCompletion>> getCompletionsForDate(
    String dateKey,
  ) async {
    return Map<String, HabitCompletion>.from(
      _completionsByDate[dateKey] ?? const {},
    );
  }

  @override
  Future<List<HabitCompletion>> getAllCompletions() async {
    final result = <HabitCompletion>[];
    final sortedDates = _completionsByDate.keys.toList()..sort();
    for (final dateKey in sortedDates) {
      result.addAll(_completionsByDate[dateKey]!.values);
    }
    return result;
  }

  @override
  Future<int> getTokenBalance() async => _tokenBalance;

  @override
  Future<Habit> saveHabit(Habit habit) async {
    _habits[habit.id] = habit;
    return habit;
  }

  @override
  Future<void> deleteHabit(String habitId) async {
    _habits.remove(habitId);
    for (final map in _completionsByDate.values) {
      map.remove(habitId);
    }
  }

  @override
  Future<CompletionUpdateResult> completeHabit({
    required String habitId,
    required String dateKey,
    required CompletionType targetType,
  }) async {
    final dateMap = _completionsByDate.putIfAbsent(dateKey, () => {});
    final existingType = dateMap[habitId]?.type ?? CompletionType.none;

    final isValid = switch ((existingType, targetType)) {
      (CompletionType.none, CompletionType.twoMinute) => true,
      (CompletionType.none, CompletionType.full) => true,
      (CompletionType.twoMinute, CompletionType.full) => true,
      _ => false,
    };

    if (!isValid) {
      return CompletionUpdateResult(
        newType: existingType,
        tokenDelta: 0,
        bonusTokens: 0,
        newTokenBalance: _tokenBalance,
        wasUpdated: false,
      );
    }

    final isUpgrade =
        existingType == CompletionType.twoMinute &&
        targetType == CompletionType.full;
    final baseDelta = targetType.tokens - existingType.tokens;

    var bonusTokens = 0;
    if (isUpgrade && _lastComebackBonusDate != dateKey) {
      final yesterdayMap = _completionsByDate[previousDateKey(dateKey)];
      final hadYesterdayUpgrade =
          yesterdayMap?.values.any((c) => c.upgradedFromTwoMinute) ?? false;
      if (hadYesterdayUpgrade) {
        bonusTokens = HabitRepository.comebackBonusTokens;
        _lastComebackBonusDate = dateKey;
      }
    }

    dateMap[habitId] = HabitCompletion(
      id: '${habitId}_$dateKey',
      habitId: habitId,
      dateKey: dateKey,
      type: targetType,
      tokensAwarded: targetType.tokens,
      updatedAt: DateTime.now(),
      upgradedFromTwoMinute: isUpgrade,
    );

    final totalDelta = baseDelta + bonusTokens;
    _tokenBalance += totalDelta;

    return CompletionUpdateResult(
      newType: targetType,
      tokenDelta: totalDelta,
      bonusTokens: bonusTokens,
      newTokenBalance: _tokenBalance,
      wasUpdated: true,
    );
  }

  @override
  Future<Set<String>> getUnlockedAvatarItems() async =>
      Set<String>.from(_unlockedAvatarItems);

  @override
  Future<Map<AvatarSlot, String>> getEquippedAvatarItems() async =>
      Map<AvatarSlot, String>.from(_equippedAvatarItems);

  @override
  Future<AvatarPurchaseResult> purchaseAvatarItem({
    required String itemId,
    required int price,
  }) async {
    if (_unlockedAvatarItems.contains(itemId)) {
      return AvatarPurchaseResult(
        status: AvatarPurchaseStatus.alreadyOwned,
        newTokenBalance: _tokenBalance,
      );
    }
    if (_tokenBalance < price) {
      return AvatarPurchaseResult(
        status: AvatarPurchaseStatus.insufficientTokens,
        newTokenBalance: _tokenBalance,
      );
    }
    _tokenBalance -= price;
    _unlockedAvatarItems.add(itemId);
    return AvatarPurchaseResult(
      status: AvatarPurchaseStatus.success,
      newTokenBalance: _tokenBalance,
    );
  }

  @override
  Future<void> unlockAvatarItem(String itemId) async {
    _unlockedAvatarItems.add(itemId);
  }

  @override
  Future<void> setEquippedAvatarItem({
    required AvatarSlot slot,
    String? itemId,
  }) async {
    if (itemId == null) {
      _equippedAvatarItems.remove(slot);
    } else {
      _equippedAvatarItems[slot] = itemId;
    }
  }

  @override
  Future<void> close() async {}
}

class _SpyNotificationService implements NotificationService {
  bool grantPermission = true;
  int permissionRequests = 0;
  final List<(Habit, HabitNotificationCopy)> scheduled = [];
  final List<String> canceledIds = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async {
    permissionRequests++;
    return grantPermission;
  }

  @override
  Future<void> scheduleHabitReminders({
    required Habit habit,
    required HabitNotificationCopy copy,
  }) async {
    scheduled.add((habit, copy));
  }

  @override
  Future<void> cancelHabitReminders(String habitId) async {
    canceledIds.add(habitId);
  }
}

void main() {
  testWidgets('Bottom navigation switches between all 4 tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      HabitSparkApp(
        settingsController: SettingsController(
          initialLanguage: AppLanguage.en,
          initialOnboardingCompleted: true,
        ),
        habitRepository: _InMemoryHabitRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No habits yet'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Your progress starts with one habit'), findsOneWidget);

    await tester.tap(find.text('Avatar'));
    await tester.pumpAndSettle();
    expect(find.text('Background'), findsOneWidget);
    expect(find.text('Morning Meadow'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('Settings switches language and theme mode', (
    WidgetTester tester,
  ) async {
    final controller = SettingsController(
      initialLanguage: AppLanguage.en,
      initialOnboardingCompleted: true,
    );

    await tester.pumpWidget(
      HabitSparkApp(
        settingsController: controller,
        habitRepository: _InMemoryHabitRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.ensureVisible(find.text('Українська'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Українська'));
    await tester.pumpAndSettle();

    expect(controller.language, AppLanguage.uk);
    expect(find.text('Налаштування'), findsWidgets);
    expect(find.text('Сьогодні'), findsWidgets);
  });

  testWidgets(
    'Explicit 2-min -> full upgrade locks card, awards comeback bonus SnackBar, and swipes edit/delete',
    (WidgetTester tester) async {
      final repository = _InMemoryHabitRepository();
      var currentNow = DateTime(2026, 12, 12, 12, 0);

      final habitsController = HabitsController(
        repository: repository,
        nowProvider: () => currentNow,
      );
      await habitsController.load();

      // Pre-seed Day 1 comeback upgrade (2-min -> full) so Day 2 triggers bonus.
      final created = await habitsController.createHabit(
        title: 'Morning reading',
        twoMinuteRule: 'Read 1 page',
        habitStackAnchor: 'Morning coffee',
        scheduledWeekdays: const [1, 2, 3, 4, 5, 6, 7],
        colorKey: 'teal',
        iconKey: 'book',
      );
      await habitsController.completeTwoMinute(created.id);
      await habitsController.completeFull(created.id);
      expect(habitsController.tokenBalance, 10);

      // Advance to Day 2.
      currentNow = DateTime(2026, 12, 13, 12, 0);
      await habitsController.load();

      await tester.pumpWidget(
        HabitSparkApp(
          settingsController: SettingsController(
            initialLanguage: AppLanguage.en,
            initialOnboardingCompleted: true,
          ),
          habitsController: habitsController,
        ),
      );
      await tester.pumpAndSettle();

      // Both explicit buttons are visible.
      expect(find.text('2 min (+5)'), findsOneWidget);
      expect(find.text('Full (+10)'), findsOneWidget);

      // Press 2-min button -> +5 tokens, upgrades full button to Finish (+5).
      await tester.tap(find.text('2 min (+5)'));
      await tester.pumpAndSettle();

      expect(habitsController.tokenBalance, 15);
      expect(find.text('2 min done'), findsOneWidget);
      expect(find.text('Finish (+5)'), findsOneWidget);

      // Press Finish (+5) -> +5 upgrade + 5 comeback bonus = +10 (total 25) + SnackBar + locked card.
      await tester.tap(find.text('Finish (+5)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(habitsController.tokenBalance, 25);
      expect(find.text('Completed for today'), findsOneWidget);
      expect(find.text('2 min done'), findsNothing);
      expect(
        find.text('2-day comeback streak! Bonus +5 tokens'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();

      // Swipe left-to-right opens Edit screen without deleting card.
      final habitDismissible = find.byKey(
        ValueKey<String>('dismiss_${created.id}'),
      );
      await tester.drag(habitDismissible, const Offset(500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Edit habit'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Habit name'),
        'Evening reading',
      );
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Evening reading'), findsOneWidget);

      // Swipe right-to-left shows confirmation dialog and deletes habit.
      await tester.drag(habitDismissible, const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Delete habit?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Evening reading'), findsNothing);
      expect(find.text('No habits yet'), findsOneWidget);
    },
  );

  testWidgets(
    'Shows Stories onboarding on first launch and allows replaying from Settings',
    (WidgetTester tester) async {
      final settingsController = SettingsController(
        initialLanguage: AppLanguage.en,
        initialOnboardingCompleted: false,
      );

      await tester.pumpWidget(
        HabitSparkApp(
          settingsController: settingsController,
          habitRepository: _InMemoryHabitRepository(),
        ),
      );
      // Let post-frame callback open the onboarding modal.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      // Slide 1
      expect(find.text('The 2-Minute Rule'), findsOneWidget);

      // Tap Next through slides 2 -> 3 -> 4 -> Get started.
      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Earn Tokens Every Day'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Quick Card Swipes'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Comeback Bonus'), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      expect(settingsController.hasCompletedOnboarding, isTrue);
      expect(find.text('No habits yet'), findsOneWidget);

      // Replay from Settings.
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Show tutorial again'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show tutorial again'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('The 2-Minute Rule'), findsOneWidget);

      await tester.tap(find.byTooltip('Close tutorial'));
      await tester.pumpAndSettle();
      expect(find.text('Show tutorial again'), findsOneWidget);
    },
  );

  testWidgets(
    'Progress tab shows current week only and opens All-time Progress with heatmap and habit stats',
    (WidgetTester tester) async {
      final repository = _InMemoryHabitRepository();
      var currentNow = DateTime(2026, 12, 11, 10, 0);

      final habitsController = HabitsController(
        repository: repository,
        nowProvider: () => currentNow,
      );
      await habitsController.load();

      final habit = await habitsController.createHabit(
        title: 'Daily walk',
        scheduledWeekdays: const [1, 2, 3, 4, 5, 6, 7],
        colorKey: 'emerald',
        iconKey: 'run',
      );

      // Complete on Dec 11 (full) and Dec 12 (2-min). Skip Dec 13 (yesterday).
      await habitsController.completeFull(habit.id);
      currentNow = DateTime(2026, 12, 12, 10, 0);
      await habitsController.load();
      await habitsController.completeTwoMinute(habit.id);

      // Today is Dec 14 (Monday of new week, missed Dec 13 -> Never Miss Twice active).
      currentNow = DateTime(2026, 12, 14, 10, 0);
      await habitsController.load();

      await tester.pumpWidget(
        HabitSparkApp(
          settingsController: SettingsController(
            initialLanguage: AppLanguage.en,
            initialOnboardingCompleted: true,
          ),
          habitsController: habitsController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();

      // Main Progress tab shows ONLY current week, current streak, and Never Miss Twice banner.
      expect(find.text('This week'), findsWidgets);
      expect(find.text('Current streak'), findsOneWidget);
      expect(find.text('2 days'), findsOneWidget);
      expect(
        find.text("You missed yesterday — just don't miss twice!"),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey<String>('week_day_2026-12-14')), findsOneWidget);

      // 12-week heatmap & all-time habit streaks are NOT on the main Progress tab.
      expect(find.text('Last 12 weeks'), findsNothing);
      expect(find.text('Habit streaks'), findsNothing);
      expect(find.text('Best streak'), findsNothing);

      // Open All-time Progress screen via prominent button.
      final allTimeButton = find.text('All-time Progress');
      await tester.ensureVisible(allTimeButton);
      await tester.pumpAndSettle();
      await tester.tap(allTimeButton);
      await tester.pumpAndSettle();

      // All-time Progress shows stats, 12-week interactive heatmap, and per-habit breakdown.
      expect(find.text('Best streak'), findsOneWidget);
      expect(find.text('15'), findsOneWidget); // 10 + 5 tokens
      expect(find.text('Last 12 weeks'), findsOneWidget);
      expect(find.text('Tap any day to see details'), findsOneWidget);

      final targetCell = find.byKey(
        const ValueKey<String>('heatmap_cell_2026-12-12'),
      );
      await tester.ensureVisible(targetCell);
      await tester.pumpAndSettle();
      await tester.tap(targetCell);
      await tester.pumpAndSettle();
      expect(find.textContaining('1 of 1 habits done (100%)'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Daily walk'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Daily walk'), findsOneWidget);
      expect(find.text('Current: 2 days'), findsOneWidget);
      expect(find.text('Best: 2 days'), findsOneWidget);
    },
  );

  testWidgets(
    'Avatar & Shop buys items with tokens, equips/unequips slots, and enforces streak milestones',
    (WidgetTester tester) async {
      final repository = _InMemoryHabitRepository();
      var currentNow = DateTime(2026, 12, 9, 10, 0);

      final habitsController = HabitsController(
        repository: repository,
        nowProvider: () => currentNow,
      );
      await habitsController.load();

      final habit = await habitsController.createHabit(
        title: 'Meditation',
        scheduledWeekdays: const [1, 2, 3, 4, 5, 6, 7],
        colorKey: 'indigo',
        iconKey: 'meditation',
      );

      // Complete 7 days in a row (Dec 9..Dec 15) -> 70 tokens & 7-day best streak!
      for (var day = 9; day <= 15; day++) {
        currentNow = DateTime(2026, 12, day, 10, 0);
        await habitsController.load();
        await habitsController.completeFull(habit.id);
      }
      expect(habitsController.tokenBalance, 70);
      expect(habitsController.bestStreak, 7);

      await tester.pumpWidget(
        HabitSparkApp(
          settingsController: SettingsController(
            initialLanguage: AppLanguage.en,
            initialOnboardingCompleted: true,
          ),
          habitsController: habitsController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Avatar'));
      await tester.pumpAndSettle();

      // Header shows balance & best streak.
      expect(find.text('70 tokens'), findsOneWidget);
      expect(find.text('Best streak: 7 days'), findsOneWidget);

      final verticalScrollable = find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first;

      // Buy Morning Meadow (15 tokens) -> balance becomes 55.
      final meadowCard = find.byKey(
        const ValueKey<String>('avatar_item_bg_meadow'),
      );
      await tester.ensureVisible(meadowCard);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: meadowCard, matching: find.text('Buy (15)')),
      );
      await tester.pumpAndSettle();

      expect(habitsController.tokenBalance, 55);

      // Equip Morning Meadow -> state becomes Equipped.
      await tester.tap(
        find.descendant(of: meadowCard, matching: find.text('Equip')),
      );
      await tester.pumpAndSettle();
      expect(
        habitsController.avatarEquipment.background?.id,
        'bg_meadow',
      );
      expect(
        find.descendant(of: meadowCard, matching: find.text('Equipped')),
        findsOneWidget,
      );

      // Unequip Morning Meadow -> returns to base slot.
      await tester.tap(
        find.descendant(of: meadowCard, matching: find.text('Equipped')),
      );
      await tester.pumpAndSettle();
      expect(habitsController.avatarEquipment.background, isNull);
      expect(
        find.descendant(of: meadowCard, matching: find.text('Equip')),
        findsOneWidget,
      );

      // 30-day milestone background is still locked.
      final auroraCard = find.byKey(
        const ValueKey<String>('avatar_item_bg_aurora'),
      );
      await tester.scrollUntilVisible(
        auroraCard,
        200,
        scrollable: verticalScrollable,
      );
      expect(
        find.descendant(of: auroraCard, matching: find.text('Streak 30d')),
        findsOneWidget,
      );

      // Scroll back up to verify updated token balance and switch to Accessories.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
      await tester.pumpAndSettle();
      expect(find.text('55 tokens'), findsOneWidget);

      await tester.tap(find.text('Accessories'));
      await tester.pumpAndSettle();

      final sparkAuraCard = find.byKey(
        const ValueKey<String>('avatar_item_acc_spark_aura'),
      );
      await tester.scrollUntilVisible(
        sparkAuraCard,
        200,
        scrollable: verticalScrollable,
      );
      expect(
        find.descendant(of: sparkAuraCard, matching: find.text('Equip')),
        findsOneWidget,
      );

      // Switch to Outfit and try to buy Hero Cape (90 tokens) with 55 tokens -> Not enough tokens SnackBar!
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Outfit'));
      await tester.pumpAndSettle();

      final capeBuyButton = find.descendant(
        of: find.byKey(const ValueKey<String>('avatar_item_outfit_cape')),
        matching: find.text('Buy (90)'),
      );
      await tester.scrollUntilVisible(
        capeBuyButton,
        200,
        scrollable: verticalScrollable,
      );
      await tester.ensureVisible(capeBuyButton);
      await tester.pumpAndSettle();
      await tester.tap(capeBuyButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Not enough tokens'), findsOneWidget);
      expect(habitsController.tokenBalance, 55);
    },
  );

  testWidgets(
    'HabitForm requests notification permission, schedules reminders on save, and cancels on delete',
    (WidgetTester tester) async {
      final repository = _InMemoryHabitRepository();
      final spyNotifications = _SpyNotificationService();

      final habitsController = HabitsController(
        repository: repository,
        notificationService: spyNotifications,
        nowProvider: () => DateTime(2026, 12, 16, 10, 0),
      );
      await habitsController.load();

      await tester.pumpWidget(
        HabitSparkApp(
          settingsController: SettingsController(
            initialLanguage: AppLanguage.en,
            initialOnboardingCompleted: true,
          ),
          habitsController: habitsController,
        ),
      );
      await tester.pumpAndSettle();

      // Open create form.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Habit name'),
        'Stretch',
      );

      // First test denied permission -> switch stays off and SnackBar appears.
      spyNotifications.grantPermission = false;
      final reminderSwitch = find.text('Enable reminder');
      await tester.scrollUntilVisible(
        reminderSwitch,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(reminderSwitch);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(spyNotifications.permissionRequests, 1);
      expect(find.text('Reminder time'), findsNothing);
      expect(
        find.textContaining('Notification permission was denied'),
        findsOneWidget,
      );

      // Now grant permission -> switch turns on and shows Reminder time.
      await tester.pumpAndSettle();
      spyNotifications.grantPermission = true;
      final switchWidget = find.byType(Switch);
      await tester.ensureVisible(switchWidget);
      await tester.pumpAndSettle();
      await tester.tap(switchWidget);
      await tester.pumpAndSettle();

      expect(spyNotifications.permissionRequests, 2);
      expect(find.text('Reminder time'), findsOneWidget);

      // Save habit -> schedules localized reminder.
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();

      expect(spyNotifications.scheduled, hasLength(1));
      final (scheduledHabit, copy) = spyNotifications.scheduled.single;
      expect(scheduledHabit.reminderEnabled, isTrue);
      expect(scheduledHabit.reminderHour, 9);
      expect(scheduledHabit.reminderMinute, 0);
      expect(copy.title, 'Time for your habit: Stretch');
      expect(find.text('09:00'), findsOneWidget);

      // Swipe left to delete -> cancels habit reminders!
      final habitDismissible = find.byKey(
        ValueKey<String>('dismiss_${scheduledHabit.id}'),
      );
      await tester.drag(habitDismissible, const Offset(-500, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(spyNotifications.canceledIds, contains(scheduledHabit.id));
    },
  );

  testWidgets(
    'Day / Night theme mode switches automatically from light to dark when night begins',
    (WidgetTester tester) async {
      var simulatedNow = DateTime(2026, 12, 17, 19, 59, 0);
      final settingsController = SettingsController(
        initialLanguage: AppLanguage.en,
        initialOnboardingCompleted: true,
        nowProvider: () => simulatedNow,
      );

      await tester.pumpWidget(
        HabitSparkApp(
          settingsController: settingsController,
          habitRepository: _InMemoryHabitRepository(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Day / Night'));
      await tester.pump();

      expect(settingsController.themePreference, AppThemePreference.dayNight);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );

      // Advance time past 20:00 and let the scheduled boundary timer fire.
      simulatedNow = DateTime(2026, 12, 17, 20, 0, 1);
      await tester.pump(const Duration(minutes: 1, seconds: 2));

      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
    },
  );
}
