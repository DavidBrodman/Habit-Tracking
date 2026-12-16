import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/l10n/app_localizations.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class HabitNotificationCopy {
  const HabitNotificationCopy({
    required this.channelName,
    required this.channelDescription,
    required this.title,
    required this.body,
  });

  final String channelName;
  final String channelDescription;
  final String title;
  final String body;

  factory HabitNotificationCopy.fromLocalizations({
    required AppLocalizations l10n,
    required Habit habit,
  }) {
    return HabitNotificationCopy(
      channelName: l10n.notificationChannelName,
      channelDescription: l10n.notificationChannelDescription,
      title: l10n.notificationReminderTitle(habit.title),
      body: habit.hasTwoMinuteRule
          ? l10n.notificationReminderBodyTwoMinute(habit.twoMinuteRule!)
          : l10n.notificationReminderBodyDefault,
    );
  }
}

abstract class NotificationService {
  Future<void> initialize();

  Future<bool> requestPermissions();

  Future<void> scheduleHabitReminders({
    required Habit habit,
    required HabitNotificationCopy copy,
  });

  Future<void> cancelHabitReminders(String habitId);
}

class NoopNotificationService implements NotificationService {
  const NoopNotificationService();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> scheduleHabitReminders({
    required Habit habit,
    required HabitNotificationCopy copy,
  }) async {}

  @override
  Future<void> cancelHabitReminders(String habitId) async {}
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'habit_spark_reminders';
  static bool _timeZonesInitialized = false;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  /// Deterministic positive 32-bit ID per `(habitId, weekday)` pair (`1..7`).
  static int notificationIdForHabitWeekday(String habitId, int weekday) {
    var hash = 0x811c9dc5;
    for (final codeUnit in habitId.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    final base = (hash % 200000000) * 10;
    return base + weekday;
  }

  /// Computes the next future [tz.TZDateTime] matching [weekday] (`1..7`),
  /// [hour] (`0..23`), and [minute] (`0..59`) relative to [now].
  static tz.TZDateTime nextInstanceOfWeekdayTime({
    required int weekday,
    required int hour,
    required int minute,
    required tz.TZDateTime now,
  }) {
    var scheduled = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    final daysUntilWeekday = (weekday - now.weekday + 7) % 7;
    if (daysUntilWeekday > 0) {
      scheduled = scheduled.add(Duration(days: daysUntilWeekday));
    } else if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 7));
    }

    return scheduled;
  }

  static void ensureTimeZonesInitialized() {
    if (_timeZonesInitialized) return;
    tz_data.initializeTimeZones();
    tz.setLocalLocation(_resolveLocalLocation());
    _timeZonesInitialized = true;
  }

  static tz.Location _resolveLocalLocation() {
    final now = DateTime.now();
    final tzName = now.timeZoneName;
    final locations = tz.timeZoneDatabase.locations;

    if (locations.containsKey(tzName)) {
      return locations[tzName]!;
    }

    final offsetMs = now.timeZoneOffset.inMilliseconds;
    tz.Location? fallbackMatch;

    for (final location in locations.values) {
      if (location.currentTimeZone.offset == offsetMs) {
        if (!location.name.startsWith('Etc/')) {
          return location;
        }
        fallbackMatch ??= location;
      }
    }

    return fallbackMatch ?? tz.UTC;
  }

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    ensureTimeZonesInitialized();

    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.macOS)) {
      _initialized = true;
      return;
    }

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(settings);
    _initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    await initialize();

    if (kIsWeb) return true;

    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await androidPlugin?.requestNotificationsPermission();
      return granted ?? true;
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final granted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }

    return true;
  }

  @override
  Future<void> scheduleHabitReminders({
    required Habit habit,
    required HabitNotificationCopy copy,
  }) async {
    await initialize();
    await cancelHabitReminders(habit.id);

    if (!habit.hasActiveReminder) return;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.macOS)) {
      return;
    }

    final hour = habit.reminderHour!;
    final minute = habit.reminderMinute!;
    final now = tz.TZDateTime.now(tz.local);

    var scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final canExact = await androidPlugin?.canScheduleExactNotifications();
      if (canExact == true) {
        scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    }

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        copy.channelName,
        channelDescription: copy.channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    for (final weekday in habit.scheduledWeekdays) {
      final id = notificationIdForHabitWeekday(habit.id, weekday);
      final scheduledDate = nextInstanceOfWeekdayTime(
        weekday: weekday,
        hour: hour,
        minute: minute,
        now: now,
      );

      await _plugin.zonedSchedule(
        id,
        copy.title,
        copy.body,
        scheduledDate,
        details,
        androidScheduleMode: scheduleMode,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  @override
  Future<void> cancelHabitReminders(String habitId) async {
    if (!_initialized) return;
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.macOS)) {
      return;
    }

    for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++) {
      await _plugin.cancel(notificationIdForHabitWeekday(habitId, weekday));
    }
  }
}
