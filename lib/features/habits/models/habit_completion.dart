enum CompletionType {
  none(0, 'none'),
  twoMinute(5, 'two_minute'),
  full(10, 'full');

  const CompletionType(this.tokens, this.storageValue);

  final int tokens;
  final String storageValue;

  bool get isCompleted => this != CompletionType.none;

  static CompletionType fromStorage(String value) {
    for (final type in values) {
      if (type.storageValue == value) return type;
    }
    return CompletionType.none;
  }
}

class HabitCompletion {
  const HabitCompletion({
    required this.id,
    required this.habitId,
    required this.dateKey,
    required this.type,
    required this.tokensAwarded,
    required this.updatedAt,
    this.upgradedFromTwoMinute = false,
  });

  final String id;
  final String habitId;
  final String dateKey;
  final CompletionType type;
  final int tokensAwarded;
  final DateTime updatedAt;
  final bool upgradedFromTwoMinute;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'habit_id': habitId,
      'date_key': dateKey,
      'completion_type': type.storageValue,
      'tokens_awarded': tokensAwarded,
      'updated_at': updatedAt.millisecondsSinceEpoch,
      'upgraded_from_two_minute': upgradedFromTwoMinute ? 1 : 0,
    };
  }

  factory HabitCompletion.fromMap(Map<String, Object?> map) {
    return HabitCompletion(
      id: map['id']! as String,
      habitId: map['habit_id']! as String,
      dateKey: map['date_key']! as String,
      type: CompletionType.fromStorage(map['completion_type']! as String),
      tokensAwarded: map['tokens_awarded']! as int,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at']! as int),
      upgradedFromTwoMinute: (map['upgraded_from_two_minute'] as int? ?? 0) == 1,
    );
  }
}

String formatDateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String previousDateKey(String dateKey) {
  final parts = dateKey.split('-');
  final year = int.parse(parts[0]);
  final month = int.parse(parts[1]);
  final day = int.parse(parts[2]);
  return formatDateKey(DateTime(year, month, day - 1));
}
