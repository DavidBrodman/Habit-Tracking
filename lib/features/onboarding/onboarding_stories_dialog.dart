import 'package:habit_spark/core/l10n/l10n_extension.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showOnboardingStories(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black87,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return const OnboardingStoriesScreen();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class OnboardingStoriesScreen extends StatefulWidget {
  const OnboardingStoriesScreen({super.key});

  @override
  State<OnboardingStoriesScreen> createState() =>
      _OnboardingStoriesScreenState();
}

class _OnboardingStoriesScreenState extends State<OnboardingStoriesScreen>
    with SingleTickerProviderStateMixin {
  static const int _slideCount = 4;
  static const Duration _slideDuration = Duration(seconds: 6);

  late final AnimationController _progressController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: _slideDuration,
    )..addStatusListener(_onStoryProgressStatus);
    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController
      ..removeStatusListener(_onStoryProgressStatus)
      ..dispose();
    super.dispose();
  }

  void _onStoryProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _currentIndex < _slideCount - 1) {
      setState(() {
        _currentIndex++;
      });
      _progressController.forward(from: 0);
    }
  }

  void _goToNext() {
    if (_currentIndex < _slideCount - 1) {
      setState(() {
        _currentIndex++;
      });
      _progressController.forward(from: 0);
    } else {
      _close();
    }
  }

  void _goToPrevious() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
    _progressController.forward(from: 0);
  }

  void _close() {
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  List<Color> _gradientForSlide(int index) => switch (index) {
    0 => const [Color(0xFF0F766E), Color(0xFF134E4A)],
    1 => const [Color(0xFF4338CA), Color(0xFF1E1B4B)],
    2 => const [Color(0xFF0369A1), Color(0xFF1E3A8A)],
    _ => const [Color(0xFFB45309), Color(0xFF78350F)],
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isLastSlide = _currentIndex == _slideCount - 1;
    final gradient = _gradientForSlide(_currentIndex);

    final (title, body) = switch (_currentIndex) {
      0 => (l10n.onboardingSlide1Title, l10n.onboardingSlide1Body),
      1 => (l10n.onboardingSlide2Title, l10n.onboardingSlide2Body),
      2 => (l10n.onboardingSlide3Title, l10n.onboardingSlide3Body),
      _ => (l10n.onboardingSlide4Title, l10n.onboardingSlide4Body),
    };

    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Tap zones (left 35% previous, right 65% next) + hold to pause.
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (details) {
                        if (details.localPosition.dx <
                            constraints.maxWidth * 0.35) {
                          _goToPrevious();
                        } else {
                          _goToNext();
                        }
                      },
                      onLongPressStart: (_) => _progressController.stop(),
                      onLongPressEnd: (_) {
                        if (_progressController.value < 1.0) {
                          _progressController.forward();
                        }
                      },
                      child: const SizedBox.expand(),
                    );
                  },
                ),
              ),
              // Main content
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  children: [
                    // Stories progress bars
                    AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, _) {
                        return Row(
                          children: [
                            for (var i = 0; i < _slideCount; i++) ...[
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: i < _currentIndex
                                        ? 1.0
                                        : i == _currentIndex
                                        ? _progressController.value
                                        : 0.0,
                                    minHeight: 4,
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.28,
                                    ),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                  ),
                                ),
                              ),
                              if (i < _slideCount - 1) const SizedBox(width: 6),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    // Top header row
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.auto_awesome_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.appTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: l10n.onboardingCloseTooltip,
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                          ),
                          onPressed: _close,
                        ),
                      ],
                    ),
                    // Slide illustration + text (IgnorePointer so taps fall through to tap zones)
                    Expanded(
                      child: IgnorePointer(
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 360),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                transitionBuilder: (child, animation) {
                                  final slide = Tween<Offset>(
                                    begin: const Offset(0, 0.06),
                                    end: Offset.zero,
                                  ).animate(animation);
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: slide,
                                      child: child,
                                    ),
                                  );
                                },
                                child: Column(
                                  key: ValueKey<int>(_currentIndex),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _SlideIllustration(index: _currentIndex),
                                    const SizedBox(height: 24),
                                    Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      body,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.9,
                                            ),
                                            height: 1.45,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Bottom hint + action button
                    IgnorePointer(
                      child: Text(
                        l10n.onboardingTapHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: _goToNext,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: Colors.white,
                        foregroundColor: gradient.first,
                      ),
                      child: Text(
                        isLastSlide
                            ? l10n.onboardingDoneButton
                            : l10n.onboardingNextButton,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideIllustration extends StatelessWidget {
  const _SlideIllustration({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(index),
      tween: Tween<double>(begin: 0.85, end: 1.0),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: switch (index) {
        0 => _IconBadgeVisual(
          icon: Icons.bolt_rounded,
          badgeText: l10n.onboardingSlide1Badge,
        ),
        1 => _IconBadgeVisual(
          icon: Icons.stars_rounded,
          badgeText: l10n.onboardingSlide2Badge,
          secondaryIcon: Icons.lock_outline_rounded,
        ),
        2 => _SwipeVisual(
          editLabel: l10n.onboardingSlide3EditChip,
          deleteLabel: l10n.onboardingSlide3DeleteChip,
        ),
        _ => _ComebackVisual(badgeText: l10n.onboardingSlide4Badge),
      },
    );
  }
}

class _IconBadgeVisual extends StatelessWidget {
  const _IconBadgeVisual({
    required this.icon,
    required this.badgeText,
    this.secondaryIcon,
  });

  final IconData icon;
  final String badgeText;
  final IconData? secondaryIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 54),
            ),
            if (secondaryIcon != null)
              Positioned(
                right: -4,
                bottom: -4,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    secondaryIcon,
                    color: const Color(0xFF4338CA),
                    size: 20,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _StoryPill(text: badgeText),
      ],
    );
  }
}

class _SwipeVisual extends StatelessWidget {
  const _SwipeVisual({required this.editLabel, required this.deleteLabel});

  final String editLabel;
  final String deleteLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 220,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.4),
              width: 1.5,
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(Icons.edit_rounded, color: Colors.white, size: 26),
              Icon(Icons.swipe_rounded, color: Colors.white, size: 36),
              Icon(Icons.delete_outline_rounded, color: Colors.white, size: 26),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _StoryPill(text: editLabel),
            _StoryPill(text: deleteLabel),
          ],
        ),
      ],
    );
  }
}

class _ComebackVisual extends StatelessWidget {
  const _ComebackVisual({required this.badgeText});

  final String badgeText;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, color: Colors.white, size: 34),
              SizedBox(width: 10),
              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 24),
              SizedBox(width: 10),
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 34),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _StoryPill(text: badgeText),
      ],
    );
  }
}

class _StoryPill extends StatelessWidget {
  const _StoryPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
