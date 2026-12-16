import 'package:flutter_test/flutter_test.dart';
import 'package:habit_spark/core/notifications/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    LocalNotificationService.ensureTimeZonesInitialized();
  });

  test(
    'generates deterministic positive 32-bit IDs per habit and weekday',
    () {
      final idsForH1 = {
        for (var day = 1; day <= 7; day++)
          LocalNotificationService.notificationIdForHabitWeekday('habit_1', day),
      };
      expect(idsForH1, hasLength(7));
      for (final id in idsForH1) {
        expect(id, greaterThan(0));
        expect(id, lessThan(0x7fffffff));
      }

      // Deterministic across calls.
      expect(
        LocalNotificationService.notificationIdForHabitWeekday('habit_1', 3),
        LocalNotificationService.notificationIdForHabitWeekday('habit_1', 3),
      );
      // Distinct across different habits.
      expect(
        LocalNotificationService.notificationIdForHabitWeekday('habit_1', 1),
        isNot(
          LocalNotificationService.notificationIdForHabitWeekday('habit_2', 1),
        ),
      );
    },
  );

  test(
    'computes next weekday and time instance accurately for same day, past time, and upcoming weekday',
    () {
      // Wednesday, Dec 16, 2026 at 10:00 UTC.
      final now = tz.TZDateTime.utc(2026, 12, 16, 10, 0);

      // Same weekday (Wednesday = 3), later time (18:30) -> today.
      final laterToday = LocalNotificationService.nextInstanceOfWeekdayTime(
        weekday: DateTime.wednesday,
        hour: 18,
        minute: 30,
        now: now,
      );
      expect(laterToday, tz.TZDateTime.utc(2026, 12, 16, 18, 30));

      // Same weekday (Wednesday = 3), earlier time (08:15) -> next Wednesday (Dec 23).
      final nextWeek = LocalNotificationService.nextInstanceOfWeekdayTime(
        weekday: DateTime.wednesday,
        hour: 8,
        minute: 15,
        now: now,
      );
      expect(nextWeek, tz.TZDateTime.utc(2026, 12, 23, 8, 15));

      // Upcoming Friday (5) -> Dec 18 at 07:00.
      final friday = LocalNotificationService.nextInstanceOfWeekdayTime(
        weekday: DateTime.friday,
        hour: 7,
        minute: 0,
        now: now,
      );
      expect(friday, tz.TZDateTime.utc(2026, 12, 18, 7, 0));

      // Past weekday Monday (1) -> next Monday (Dec 21) at 09:00.
      final monday = LocalNotificationService.nextInstanceOfWeekdayTime(
        weekday: DateTime.monday,
        hour: 9,
        minute: 0,
        now: now,
      );
      expect(monday, tz.TZDateTime.utc(2026, 12, 21, 9, 0));
    },
  );
}
