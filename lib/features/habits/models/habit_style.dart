import 'package:material_ui/material_ui.dart';

class HabitColorOption {
  const HabitColorOption({required this.key, required this.color});

  final String key;
  final Color color;
}

class HabitIconOption {
  const HabitIconOption({required this.key, required this.icon});

  final String key;
  final IconData icon;
}

abstract final class HabitStyles {
  static const String defaultColorKey = 'teal';
  static const String defaultIconKey = 'check';

  static const List<HabitColorOption> colors = [
    HabitColorOption(key: 'teal', color: Color(0xFF0F766E)),
    HabitColorOption(key: 'emerald', color: Color(0xFF15803D)),
    HabitColorOption(key: 'sky', color: Color(0xFF0369A1)),
    HabitColorOption(key: 'indigo', color: Color(0xFF4338CA)),
    HabitColorOption(key: 'violet', color: Color(0xFF7C3AED)),
    HabitColorOption(key: 'rose', color: Color(0xFFBE123C)),
    HabitColorOption(key: 'coral', color: Color(0xFFEA580C)),
    HabitColorOption(key: 'amber', color: Color(0xFFB45309)),
    HabitColorOption(key: 'cyan', color: Color(0xFF0E7490)),
    HabitColorOption(key: 'slate', color: Color(0xFF475569)),
  ];

  static const List<HabitIconOption> icons = [
    HabitIconOption(key: 'check', icon: Icons.check_circle_outline_rounded),
    HabitIconOption(key: 'book', icon: Icons.menu_book_rounded),
    HabitIconOption(key: 'fitness', icon: Icons.fitness_center_rounded),
    HabitIconOption(key: 'water', icon: Icons.water_drop_rounded),
    HabitIconOption(key: 'meditation', icon: Icons.self_improvement_rounded),
    HabitIconOption(key: 'run', icon: Icons.directions_run_rounded),
    HabitIconOption(key: 'code', icon: Icons.code_rounded),
    HabitIconOption(key: 'sleep', icon: Icons.bedtime_rounded),
    HabitIconOption(key: 'journal', icon: Icons.edit_note_rounded),
    HabitIconOption(key: 'spark', icon: Icons.auto_awesome_rounded),
  ];

  static Color colorForKey(String key) {
    for (final option in colors) {
      if (option.key == key) return option.color;
    }
    return colors.first.color;
  }

  static IconData iconForKey(String key) {
    for (final option in icons) {
      if (option.key == key) return option.icon;
    }
    return icons.first.icon;
  }
}
