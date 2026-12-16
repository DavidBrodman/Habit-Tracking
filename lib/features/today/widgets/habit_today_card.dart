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
    required this.onCompleteTwoMinute,
    required this.onCompleteFull,
    this.lastTokenDelta,
    this.tokenDeltaEventId = 0,
  });

  final Habit habit;
  final CompletionType completionType;
  final VoidCallback onCompleteTwoMinute;
  final VoidCallback onCompleteFull;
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
          end: 1.025,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.025,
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
        ? colorScheme.tertiaryContainer.withValues(alpha: 0.32)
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
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                          Row(
                            children: [
                              Expanded(
                                child: Text(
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
                              ),
                              if (widget.habit.hasActiveReminder) ...[
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.notifications_active_outlined,
                                      size: 14,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      widget.habit.formattedReminderTime!,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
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
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (isFull)
                  _LockedCompletedBanner(
                    label: l10n.todayCompletedLockedBadge,
                    accentColor: accentColor,
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isTwoMinute
                              ? null
                              : widget.onCompleteTwoMinute,
                          icon: Icon(
                            isTwoMinute
                                ? Icons.check_rounded
                                : Icons.bolt_rounded,
                            size: 18,
                          ),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              isTwoMinute
                                  ? l10n.todayTwoMinuteDoneLabel
                                  : l10n.todayTwoMinuteActionButton,
                              maxLines: 1,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            side: BorderSide(
                              color: isTwoMinute
                                  ? colorScheme.tertiary.withValues(alpha: 0.5)
                                  : colorScheme.outline,
                            ),
                            foregroundColor: colorScheme.tertiary,
                            disabledForegroundColor: colorScheme.tertiary,
                            disabledBackgroundColor: colorScheme
                                .tertiaryContainer
                                .withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: widget.onCompleteFull,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              isTwoMinute
                                  ? l10n.todayUpgradeFullActionButton
                                  : l10n.todayFullActionButton,
                              maxLines: 1,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          if (_visibleDelta != null)
            Positioned(
              top: 8,
              right: 14,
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

class _LockedCompletedBanner extends StatelessWidget {
  const _LockedCompletedBanner({
    required this.label,
    required this.accentColor,
  });

  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock_outline_rounded, size: 16, color: accentColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w600,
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

class _FloatingTokenBadge extends StatelessWidget {
  const _FloatingTokenBadge({required this.delta});

  final int delta;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.primary,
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
          Icon(Icons.stars_rounded, size: 14, color: colorScheme.onPrimary),
          const SizedBox(width: 4),
          Text(
            l10n.todayTokenDeltaPositive(delta),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
