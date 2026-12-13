import 'package:flutter_test/flutter_test.dart';
import 'package:habit_spark/app.dart';
import 'package:habit_spark/features/habits/data/habit_repository.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:habit_spark/features/settings/settings_controller.dart';
import 'package:material_ui/material_ui.dart';

class _InMemoryHabitRepository implements HabitRepository {
  final Map<String, Habit> _habits = {};
  final Map<String, Map<String, HabitCompletion>> _completionsByDate = {};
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
  Future<void> close() async {}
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
    expect(find.text('Activity heatmap & streaks'), findsOneWidget);

    await tester.tap(find.text('Avatar'));
    await tester.pumpAndSettle();
    expect(find.text('Avatar & Shop'), findsOneWidget);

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
}
