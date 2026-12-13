import 'dart:math' as math;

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
  Future<void> archiveHabit(String habitId) async {
    final existing = _habits[habitId];
    if (existing != null) {
      _habits[habitId] = existing.copyWith(isArchived: true);
    }
  }

  @override
  Future<CompletionUpdateResult> setCompletion({
    required String habitId,
    required String dateKey,
    required CompletionType newType,
  }) async {
    final dateMap = _completionsByDate.putIfAbsent(dateKey, () => {});
    final previousTokens = dateMap[habitId]?.tokensAwarded ?? 0;
    final newTokens = newType.tokens;
    final delta = newTokens - previousTokens;

    if (newType == CompletionType.none) {
      dateMap.remove(habitId);
    } else {
      dateMap[habitId] = HabitCompletion(
        id: '${habitId}_$dateKey',
        habitId: habitId,
        dateKey: dateKey,
        type: newType,
        tokensAwarded: newTokens,
        updatedAt: DateTime.now(),
      );
    }

    _tokenBalance = math.max(0, _tokenBalance + delta);
    return CompletionUpdateResult(
      newType: newType,
      tokenDelta: delta,
      newTokenBalance: _tokenBalance,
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
        settingsController: SettingsController(initialLanguage: AppLanguage.en),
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

  testWidgets('Settings switches language between English and Ukrainian', (
    WidgetTester tester,
  ) async {
    final controller = SettingsController(initialLanguage: AppLanguage.en);

    await tester.pumpWidget(
      HabitSparkApp(
        settingsController: controller,
        habitRepository: _InMemoryHabitRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Українська'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Українська'));
    await tester.pumpAndSettle();

    expect(controller.language, AppLanguage.uk);
    expect(find.text('Налаштування'), findsWidgets);
    expect(find.text('Сьогодні'), findsWidgets);
    expect(find.text('Прогрес'), findsOneWidget);
    expect(find.text('Аватар'), findsOneWidget);

    await tester.ensureVisible(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(controller.language, AppLanguage.en);
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Today'), findsWidgets);
  });

  testWidgets('Settings switches theme mode between system, light, and dark', (
    WidgetTester tester,
  ) async {
    final controller = SettingsController(initialLanguage: AppLanguage.en);

    await tester.pumpWidget(
      HabitSparkApp(
        settingsController: controller,
        habitRepository: _InMemoryHabitRepository(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.light);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
  });

  testWidgets(
    'Creates, completes (full & 2-min), cancels, and edits a habit on Today screen',
    (WidgetTester tester) async {
      final repository = _InMemoryHabitRepository();
      final habitsController = HabitsController(
        repository: repository,
        nowProvider: () => DateTime(2026, 12, 13, 12, 0),
      );
      await habitsController.load();

      await tester.pumpWidget(
        HabitSparkApp(
          settingsController: SettingsController(
            initialLanguage: AppLanguage.en,
          ),
          habitsController: habitsController,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0 tokens'), findsOneWidget);

      // Open create habit screen via FAB.
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.text('New habit'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Habit name'),
        'Morning reading',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, '2-minute rule (optional)'),
        'Read 1 page',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Habit stacking (optional)'),
        'Morning coffee',
      );
      await tester.pump();

      expect(
        find.text('After Morning coffee, I will Morning reading'),
        findsOneWidget,
      );

      // Save habit from AppBar action button.
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Morning reading'), findsOneWidget);
      expect(find.text('After Morning coffee'), findsOneWidget);
      expect(find.text('2 min: Read 1 page'), findsOneWidget);
      expect(find.text('0 of 1 done'), findsOneWidget);

      // Regular tap -> Full completion (+10 tokens).
      await tester.tap(find.text('Morning reading'));
      await tester.pumpAndSettle();

      expect(habitsController.tokenBalance, 10);
      expect(find.text('10 tokens'), findsOneWidget);
      expect(find.text('All habits completed for today!'), findsOneWidget);

      // Tap again -> Cancel (-10 tokens).
      await tester.tap(find.text('Morning reading'));
      await tester.pumpAndSettle();

      expect(habitsController.tokenBalance, 0);
      expect(find.text('0 tokens'), findsOneWidget);
      expect(find.text('0 of 1 done'), findsOneWidget);

      // Tap 2-min mini button -> 2-minute completion (+5 tokens).
      await tester.tap(find.text('2 min'));
      await tester.pumpAndSettle();

      expect(habitsController.tokenBalance, 5);
      expect(find.text('5 tokens'), findsOneWidget);
      expect(find.text('2-min rule'), findsOneWidget);
      expect(find.text('All habits completed for today!'), findsOneWidget);

      // Tap 2-min button again -> Cancel (-5 tokens).
      await tester.tap(find.text('2 min'));
      await tester.pumpAndSettle();

      expect(habitsController.tokenBalance, 0);
      expect(find.text('0 tokens'), findsOneWidget);

      // Open edit screen and update habit title.
      await tester.tap(find.byTooltip('Edit habit'));
      await tester.pumpAndSettle();

      expect(find.text('Edit habit'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Habit name'),
        'Evening reading',
      );
      await tester.tap(find.widgetWithText(TextButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Evening reading'), findsOneWidget);
      expect(find.text('Morning reading'), findsNothing);
    },
  );
}
