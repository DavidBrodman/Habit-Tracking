import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:habit_spark/features/habits/models/habit.dart';
import 'package:habit_spark/features/habits/models/habit_completion.dart';
import 'package:habit_spark/features/habits/models/habit_style.dart';
import 'package:material_ui/material_ui.dart';

class HabitTodayCard extends StatefulWidget {
  const HabitTodayCard({
    super.key,
    required this.habit,
    required this.completionType,
    required this.onToggleFull,
    required this.onToggleTwoMinute,
    required this.onEdit,
    this.lastTokenDelta,
    this.tokenDeltaEventId = 0,
  });

  final Habit habit;
  final CompletionType completionType;
  final VoidCallback onToggleFull;
  final VoidCallback onToggleTwoMinute;
  final VoidCallback onEdit;
  final int? lastTokenDelta;
  final int tokenDeltaEventId;

  @override
  State<HabitTodayCard> createState() => _HabitTodayCardState();
}

class _HabitTodayCardState extends State<HabitTodayCard>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;

  late final AnimationController _deltaController;
  late final Animation<double> _deltaOpacity;
  late final Animation<Offset> _deltaSlide;

  int? _visibleDelta;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.03,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.03,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 55,
      ),
    ]).animate(_pulseController);

    _deltaController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _deltaOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: 1),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 0),
        weight: 35,
      ),
    ]).animate(_deltaController);
    _deltaSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: const Offset(0, -0.55),
    ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(_deltaController);
  }

  @override
  void didUpdateWidget(covariant HabitTodayCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.completionType != oldWidget.completionType) {
      _pulseController.forward(from: 0);
    }
    if (widget.tokenDeltaEventId != oldWidget.tokenDeltaEventId &&
        widget.lastTokenDelta != null &&
        widget.lastTokenDelta != 0) {
      _visibleDelta = widget.lastTokenDelta;
      _deltaController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _deltaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = HabitStyles.colorForKey(widget.habit.colorKey);
    final iconData = HabitStyles.iconForKey(widget.habit.iconKey);

    final isFull = widget.completionType == CompletionType.full;
    final isTwoMinute = widget.completionType == CompletionType.twoMinute;
    final isCompleted = widget.completionType.isCompleted;

    final cardBackground = isFull
        ? accentColor.withValues(alpha: 0.12)
        : isTwoMinute
        ? colorScheme.tertiaryContainer.withValues(alpha: 0.35)
        : colorScheme.surface;

    final borderColor = isFull
        ? accentColor
        : isTwoMinute
        ? colorScheme.tertiary
        : colorScheme.outlineVariant;

    return ScaleTransition(
      scale: _pulseScale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: cardBackground,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: borderColor,
                width: isCompleted ? 1.5 : 1,
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onToggleFull,
                onLongPress: widget.onToggleTwoMinute,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _CompletionIndicator(
                        iconData: iconData,
                        accentColor: accentColor,
                        completionType: widget.completionType,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.habit.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                decoration: isFull
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: isFull
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.onSurface,
                              ),
                            ),
                            if (widget.habit.hasHabitStack) ...[
                              const SizedBox(height: 3),
                              Text(
                                l10n.todayHabitStackDisplay(
                                  widget.habit.habitStackAnchor!,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                            if (widget.habit.hasTwoMinuteRule) ...[
                              const SizedBox(height: 2),
                              Text(
                                l10n.todayTwoMinuteHint(
                                  widget.habit.twoMinuteRule!,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isTwoMinute
                                      ? colorScheme.tertiary
                                      : colorScheme.onSurfaceVariant,
                                  fontWeight: isTwoMinute
                                      ? FontWeight.w600
                                      : null,
                                ),
                              ),
                            ],
                            if (isCompleted) ...[
                              const SizedBox(height: 6),
                              _StatusChip(
                                label: isFull
                                    ? l10n.todayCompletedBadge
                                    : l10n.todayTwoMinuteCompletedBadge,
                                color: isFull
                                    ? accentColor
                                    : colorScheme.tertiary,
                                icon: isFull
                                    ? Icons.check_rounded
                                    : Icons.bolt_rounded,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Tooltip(
                        message: l10n.todayTwoMinuteTooltip,
                        child: _TwoMinuteMiniButton(
                          label: l10n.todayTwoMinuteButton,
                          selected: isTwoMinute,
                          onPressed: widget.onToggleTwoMinute,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.todayEditHabitTooltip,
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        visualDensity: VisualDensity.compact,
                        onPressed: widget.onEdit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_visibleDelta != null)
            Positioned(
              top: 6,
              right: 52,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _deltaController,
                  builder: (context, child) {
                    if (_deltaController.isDismissed ||
                        _deltaController.isCompleted) {
                      return const SizedBox.shrink();
                    }
                    return FadeTransition(
                      opacity: _deltaOpacity,
                      child: SlideTransition(
                        position: _deltaSlide,
                        child: child,
                      ),
                    );
                  },
                  child: _FloatingTokenBadge(delta: _visibleDelta!),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CompletionIndicator extends StatelessWidget {
  const _CompletionIndicator({
    required this.iconData,
    required this.accentColor,
    required this.completionType,
  });

  final IconData iconData;
  final Color accentColor;
  final CompletionType completionType;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isFull = completionType == CompletionType.full;
    final isTwoMinute = completionType == CompletionType.twoMinute;

    final backgroundColor = isFull
        ? accentColor
        : isTwoMinute
        ? colorScheme.tertiaryContainer
        : accentColor.withValues(alpha: 0.14);

    final foregroundColor = isFull
        ? Colors.white
        : isTwoMinute
        ? colorScheme.onTertiaryContainer
        : accentColor;

    final displayIcon = isFull
        ? Icons.check_rounded
        : isTwoMinute
        ? Icons.bolt_rounded
        : iconData;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: isTwoMinute
            ? Border.all(color: colorScheme.tertiary, width: 1.5)
            : null,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          displayIcon,
          key: ValueKey<CompletionType>(completionType),
          color: foregroundColor,
          size: 22,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TwoMinuteMiniButton extends StatelessWidget {
  const _TwoMinuteMiniButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.tertiary
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? colorScheme.tertiary : colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bolt_rounded,
              size: 14,
              color: selected
                  ? colorScheme.onTertiary
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected
                    ? colorScheme.onTertiary
                    : colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingTokenBadge extends StatelessWidget {
  const _FloatingTokenBadge({required this.delta});

  final int delta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final isPositive = delta > 0;
    final text = isPositive
        ? l10n.todayTokenDeltaPositive(delta)
        : l10n.todayTokenDeltaNegative(delta.abs());

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPositive ? colorScheme.primary : colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.stars_rounded,
            size: 14,
            color: isPositive
                ? colorScheme.onPrimary
                : colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: isPositive
                  ? colorScheme.onPrimary
                  : colorScheme.onErrorContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
