class Habit {
  Habit({
    required this.id,
    required this.title,
    this.twoMinuteRule,
    this.habitStackAnchor,
    required List<int> scheduledWeekdays,
    required this.colorKey,
    required this.iconKey,
    required this.createdAt,
    required this.updatedAt,
    this.isArchived = false,
    this.reminderEnabled = false,
    this.reminderHour,
    this.reminderMinute,
  }) : scheduledWeekdays = List.unmodifiable(
         (scheduledWeekdays.toSet().toList()..sort()),
       );

  final String id;
  final String title;
  final String? twoMinuteRule;
  final String? habitStackAnchor;
  final List<int> scheduledWeekdays;
  final String colorKey;
  final String iconKey;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isArchived;
  final bool reminderEnabled;
  final int? reminderHour;
  final int? reminderMinute;

  bool isScheduledFor(DateTime date) =>
      scheduledWeekdays.contains(date.weekday);

  bool get hasTwoMinuteRule =>
      twoMinuteRule != null && twoMinuteRule!.trim().isNotEmpty;

  bool get hasHabitStack =>
      habitStackAnchor != null && habitStackAnchor!.trim().isNotEmpty;

  bool get hasActiveReminder =>
      reminderEnabled && reminderHour != null && reminderMinute != null;

  String? get formattedReminderTime {
    final hour = reminderHour;
    final minute = reminderMinute;
    if (hour == null || minute == null) return null;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  Habit copyWith({
    String? id,
    String? title,
    String? twoMinuteRule,
    bool clearTwoMinuteRule = false,
    String? habitStackAnchor,
    bool clearHabitStackAnchor = false,
    List<int>? scheduledWeekdays,
    String? colorKey,
    String? iconKey,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isArchived,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool clearReminderTime = false,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      twoMinuteRule: clearTwoMinuteRule
          ? null
          : (twoMinuteRule ?? this.twoMinuteRule),
      habitStackAnchor: clearHabitStackAnchor
          ? null
          : (habitStackAnchor ?? this.habitStackAnchor),
      scheduledWeekdays: scheduledWeekdays ?? this.scheduledWeekdays,
      colorKey: colorKey ?? this.colorKey,
      iconKey: iconKey ?? this.iconKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isArchived: isArchived ?? this.isArchived,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: clearReminderTime
          ? null
          : (reminderHour ?? this.reminderHour),
      reminderMinute: clearReminderTime
          ? null
          : (reminderMinute ?? this.reminderMinute),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'two_minute_rule': twoMinuteRule,
      'habit_stack_anchor': habitStackAnchor,
      'scheduled_weekdays': scheduledWeekdays.join(','),
      'color_key': colorKey,
      'icon_key': iconKey,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
      'is_archived': isArchived ? 1 : 0,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_hour': reminderHour,
      'reminder_minute': reminderMinute,
    };
  }

  factory Habit.fromMap(Map<String, Object?> map) {
    final weekdaysRaw = (map['scheduled_weekdays'] as String? ?? '').trim();
    final weekdays = weekdaysRaw.isEmpty
        ? <int>[]
        : weekdaysRaw
              .split(',')
              .map((part) => int.tryParse(part.trim()))
              .whereType<int>()
              .where((day) => day >= DateTime.monday && day <= DateTime.sunday)
              .toList();

    return Habit(
      id: map['id']! as String,
      title: map['title']! as String,
      twoMinuteRule: map['two_minute_rule'] as String?,
      habitStackAnchor: map['habit_stack_anchor'] as String?,
      scheduledWeekdays: weekdays,
      colorKey: map['color_key']! as String,
      iconKey: map['icon_key']! as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
      isArchived: (map['is_archived'] as int? ?? 0) == 1,
      reminderEnabled: (map['reminder_enabled'] as int? ?? 0) == 1,
      reminderHour: map['reminder_hour'] as int?,
      reminderMinute: map['reminder_minute'] as int?,
    );
  }
}
