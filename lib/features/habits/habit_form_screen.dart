import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/habits/habits_controller.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_style.dart';
import 'package:habit_spark/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HabitFormScreen extends StatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends State<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _twoMinuteController;
  late final TextEditingController _stackController;

  late Set<int> _selectedWeekdays;
  late String _selectedColorKey;
  late String _selectedIconKey;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;
  bool _showScheduleError = false;
  bool _isSaving = false;

  bool get _isEditing => widget.habit != null;

  static const List<int> _allWeekdays = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
    DateTime.sunday,
  ];

  @override
  void initState() {
    super.initState();
    final existing = widget.habit;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _twoMinuteController = TextEditingController(
      text: existing?.twoMinuteRule ?? '',
    );
    _stackController = TextEditingController(
      text: existing?.habitStackAnchor ?? '',
    );
    _selectedWeekdays = existing != null
        ? existing.scheduledWeekdays.toSet()
        : _allWeekdays.toSet();
    _selectedColorKey = existing?.colorKey ?? HabitStyles.defaultColorKey;
    _selectedIconKey = existing?.iconKey ?? HabitStyles.defaultIconKey;
    _reminderEnabled = existing?.reminderEnabled ?? false;
    _reminderTime =
        (existing?.reminderHour != null && existing?.reminderMinute != null)
        ? TimeOfDay(
            hour: existing!.reminderHour!,
            minute: existing.reminderMinute!,
          )
        : const TimeOfDay(hour: 9, minute: 0);

    _titleController.addListener(_onPreviewChanged);
    _stackController.addListener(_onPreviewChanged);
  }

  @override
  void dispose() {
    _titleController
      ..removeListener(_onPreviewChanged)
      ..dispose();
    _twoMinuteController.dispose();
    _stackController
      ..removeListener(_onPreviewChanged)
      ..dispose();
    super.dispose();
  }

  void _onPreviewChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _toggleWeekday(int weekday) {
    setState(() {
      if (_selectedWeekdays.contains(weekday)) {
        _selectedWeekdays.remove(weekday);
      } else {
        _selectedWeekdays.add(weekday);
      }
      if (_selectedWeekdays.isNotEmpty) {
        _showScheduleError = false;
      }
    });
  }

  void _selectEveryDay() {
    setState(() {
      _selectedWeekdays = _allWeekdays.toSet();
      _showScheduleError = false;
    });
  }

  Future<void> _onReminderToggled(bool enabled) async {
    if (!enabled) {
      setState(() => _reminderEnabled = false);
      return;
    }

    final granted = await context
        .read<HabitsController>()
        .requestNotificationPermission();
    if (!mounted) return;

    if (granted) {
      setState(() => _reminderEnabled = true);
    } else {
      setState(() => _reminderEnabled = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(context.l10n.habitFormReminderPermissionDenied),
          ),
        );
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null && mounted) {
      setState(() => _reminderTime = picked);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final formValid = _formKey.currentState?.validate() ?? false;
    final hasDays = _selectedWeekdays.isNotEmpty;
    if (!hasDays) {
      setState(() => _showScheduleError = true);
    }
    if (!formValid || !hasDays) return;

    setState(() => _isSaving = true);
    final controller = context.read<HabitsController>();
    final l10n = context.l10n;
    final weekdays = _selectedWeekdays.toList()..sort();

    try {
      final existing = widget.habit;
      if (existing != null) {
        await controller.updateHabit(
          existing: existing,
          title: _titleController.text,
          twoMinuteRule: _twoMinuteController.text,
          habitStackAnchor: _stackController.text,
          scheduledWeekdays: weekdays,
          colorKey: _selectedColorKey,
          iconKey: _selectedIconKey,
          reminderEnabled: _reminderEnabled,
          reminderHour: _reminderEnabled ? _reminderTime.hour : null,
          reminderMinute: _reminderEnabled ? _reminderTime.minute : null,
          l10n: l10n,
        );
      } else {
        await controller.createHabit(
          title: _titleController.text,
          twoMinuteRule: _twoMinuteController.text,
          habitStackAnchor: _stackController.text,
          scheduledWeekdays: weekdays,
          colorKey: _selectedColorKey,
          iconKey: _selectedIconKey,
          reminderEnabled: _reminderEnabled,
          reminderHour: _reminderEnabled ? _reminderTime.hour : null,
          reminderMinute: _reminderEnabled ? _reminderTime.minute : null,
          l10n: l10n,
        );
      }

      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final existing = widget.habit;
    if (existing == null || _isSaving) return;

    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.habitFormDeleteDialogTitle),
          content: Text(l10n.habitFormDeleteDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.habitFormCancelButton),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.habitFormConfirmDeleteButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await context.read<HabitsController>().deleteHabit(existing.id);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String _weekdayLabel(AppLocalizations l10n, int weekday) => switch (weekday) {
    DateTime.monday => l10n.weekdayShortMon,
    DateTime.tuesday => l10n.weekdayShortTue,
    DateTime.wednesday => l10n.weekdayShortWed,
    DateTime.thursday => l10n.weekdayShortThu,
    DateTime.friday => l10n.weekdayShortFri,
    DateTime.saturday => l10n.weekdayShortSat,
    DateTime.sunday => l10n.weekdayShortSun,
    _ => l10n.weekdayShortMon,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = HabitStyles.colorForKey(_selectedColorKey);
    final selectedIcon = HabitStyles.iconForKey(_selectedIconKey);

    final trimmedTitle = _titleController.text.trim();
    final trimmedStack = _stackController.text.trim();
    final showStackPreview =
        trimmedTitle.isNotEmpty && trimmedStack.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? l10n.habitFormEditTitle : l10n.habitFormCreateTitle,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _isSaving ? null : _save,
              child: Text(l10n.habitFormSaveButton),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.habitFormNameLabel,
                hintText: l10n.habitFormNameHint,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(selectedIcon, color: accentColor),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return l10n.habitFormNameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _twoMinuteController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.habitFormTwoMinuteLabel,
                hintText: l10n.habitFormTwoMinuteHint,
                helperText: l10n.habitFormTwoMinuteHelper,
                helperMaxLines: 2,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.bolt_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stackController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.habitFormStackLabel,
                hintText: l10n.habitFormStackHint,
                helperText: l10n.habitFormStackHelper,
                helperMaxLines: 2,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.link_rounded),
              ),
            ),
            if (showStackPreview) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.habitFormStackPreview(trimmedStack, trimmedTitle),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.habitFormScheduleLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (_selectedWeekdays.length < _allWeekdays.length)
                  TextButton(
                    onPressed: _selectEveryDay,
                    child: Text(l10n.habitFormEverydayLabel),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final weekday in _allWeekdays)
                  FilterChip(
                    label: Text(_weekdayLabel(l10n, weekday)),
                    selected: _selectedWeekdays.contains(weekday),
                    showCheckmark: false,
                    selectedColor: accentColor.withValues(alpha: 0.2),
                    checkmarkColor: accentColor,
                    labelStyle: TextStyle(
                      color: _selectedWeekdays.contains(weekday)
                          ? accentColor
                          : colorScheme.onSurface,
                      fontWeight: _selectedWeekdays.contains(weekday)
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                    side: BorderSide(
                      color: _selectedWeekdays.contains(weekday)
                          ? accentColor
                          : colorScheme.outlineVariant,
                    ),
                    onSelected: (_) => _toggleWeekday(weekday),
                  ),
              ],
            ),
            if (_showScheduleError) ...[
              const SizedBox(height: 8),
              Text(
                l10n.habitFormScheduleError,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 24),
            Text(
              l10n.habitFormReminderSection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      _reminderEnabled
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_off_outlined,
                      color: _reminderEnabled
                          ? accentColor
                          : colorScheme.onSurfaceVariant,
                    ),
                    title: Text(l10n.habitFormReminderSwitchLabel),
                    subtitle: Text(l10n.habitFormReminderSwitchSubtitle),
                    value: _reminderEnabled,
                    onChanged: _onReminderToggled,
                  ),
                  if (_reminderEnabled) ...[
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      leading: Icon(
                        Icons.access_time_rounded,
                        color: accentColor,
                      ),
                      title: Text(l10n.habitFormReminderTimeLabel),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _reminderTime.format(context),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: accentColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      onTap: _pickReminderTime,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.habitFormColorLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final option in HabitStyles.colors)
                  _ColorSwatchButton(
                    color: option.color,
                    selected: _selectedColorKey == option.key,
                    onTap: () =>
                        setState(() => _selectedColorKey = option.key),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              l10n.habitFormIconLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final option in HabitStyles.icons)
                  _IconOptionButton(
                    icon: option.icon,
                    accentColor: accentColor,
                    selected: _selectedIconKey == option.key,
                    onTap: () => setState(() => _selectedIconKey = option.key),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(l10n.habitFormSaveButton),
            ),
            if (_isEditing) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isSaving ? null : _confirmDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l10n.habitFormDeleteButton),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  foregroundColor: colorScheme.error,
                  side: BorderSide(color: colorScheme.error.withValues(alpha: 0.5)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ColorSwatchButton extends StatelessWidget {
  const _ColorSwatchButton({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? Theme.of(context).colorScheme.onSurface
        : Colors.transparent;

    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: 2),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: selected
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
              : null,
        ),
      ),
    );
  }
}

class _IconOptionButton extends StatelessWidget {
  const _IconOptionButton({
    required this.icon,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.16)
              : colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accentColor : colorScheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Icon(
          icon,
          color: selected ? accentColor : colorScheme.onSurfaceVariant,
          size: 24,
        ),
      ),
    );
  }
}
