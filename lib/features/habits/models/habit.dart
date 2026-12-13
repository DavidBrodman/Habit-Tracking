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

  bool isScheduledFor(DateTime date) =>
      scheduledWeekdays.contains(date.weekday);

  bool get hasTwoMinuteRule =>
      twoMinuteRule != null && twoMinuteRule!.trim().isNotEmpty;

  bool get hasHabitStack =>
      habitStackAnchor != null && habitStackAnchor!.trim().isNotEmpty;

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
    );
  }
}
