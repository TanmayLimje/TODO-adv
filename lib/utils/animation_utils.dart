import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Animation timing constants inspired by Wonderous app
/// Provides consistent, polished animation durations throughout the app
class AnimationTimes {
  AnimationTimes._();

  /// Fast animations for micro-interactions (200ms)
  static const Duration fast = Duration(milliseconds: 200);

  /// Medium animations for standard transitions (400ms)
  static const Duration med = Duration(milliseconds: 400);

  /// Slow animations for emphasis (600ms)
  static const Duration slow = Duration(milliseconds: 600);

  /// Extra slow for dramatic effect (900ms)
  static const Duration extraSlow = Duration(milliseconds: 900);

  /// Page transition duration (300ms)
  static const Duration pageTransition = Duration(milliseconds: 300);

  /// Stagger delay between list items (50ms)
  static const Duration staggerDelay = Duration(milliseconds: 50);
}

/// Common animation curves for consistent feel
class AnimationCurves {
  AnimationCurves._();

  /// Standard ease out for most animations
  static const Curve defaultCurve = Curves.easeOutCubic;

  /// Bouncy curve for playful animations
  static const Curve bounce = Curves.elasticOut;

  /// Spring-like curve for natural feel
  static const Curve spring = Curves.easeOutBack;

  /// Smooth deceleration
  static const Curve decelerate = Curves.decelerate;

  /// Quick ease in-out for toggle animations
  static const Curve toggle = Curves.easeInOutCubic;
}

/// Helper class for calculating stagger delays
class StaggerHelper {
  StaggerHelper._();

  /// Calculate delay for a list item based on its index
  /// Max delay is capped to avoid very long waits for large lists
  static Duration getDelay(int index, {int maxItems = 10}) {
    final clampedIndex = index.clamp(0, maxItems);
    return Duration(
      milliseconds: clampedIndex * AnimationTimes.staggerDelay.inMilliseconds,
    );
  }

  /// Get animation interval for staggered animations
  /// Returns a tuple of (begin, end) for Interval
  static Interval getInterval(int index, {int totalItems = 10}) {
    final itemDuration = 1.0 / totalItems;
    final begin = (index * itemDuration * 0.5).clamp(0.0, 0.7);
    final end = (begin + 0.3).clamp(0.0, 1.0);
    return Interval(begin, end, curve: AnimationCurves.defaultCurve);
  }
}

/// Haptic feedback helpers for micro-interactions
class AppHaptics {
  AppHaptics._();

  /// Light haptic for subtle feedback (checkbox, toggle)
  static void lightImpact() {
    HapticFeedback.lightImpact();
  }

  /// Medium haptic for actions (button press, selection)
  static void mediumImpact() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy haptic for important actions (delete, complete)
  static void heavyImpact() {
    HapticFeedback.heavyImpact();
  }

  /// Selection feedback for scrolling through items
  static void selectionClick() {
    HapticFeedback.selectionClick();
  }
}

/// Extension to easily add fade-in animation to any widget
extension AnimatedWidgetExtension on Widget {
  Widget fadeIn({
    Duration duration = const Duration(milliseconds: 400),
    Duration delay = Duration.zero,
    Curve curve = Curves.easeOutCubic,
  }) {
    return _FadeInWidget(
      duration: duration,
      delay: delay,
      curve: curve,
      child: this,
    );
  }

  Widget slideUp({
    Duration duration = const Duration(milliseconds: 400),
    Duration delay = Duration.zero,
    Curve curve = Curves.easeOutCubic,
    double offset = 20,
  }) {
    return _SlideUpWidget(
      duration: duration,
      delay: delay,
      curve: curve,
      offset: offset,
      child: this,
    );
  }
}

class _FadeInWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final Curve curve;

  const _FadeInWidget({
    required this.child,
    required this.duration,
    required this.delay,
    required this.curve,
  });

  @override
  State<_FadeInWidget> createState() => _FadeInWidgetState();
}

class _FadeInWidgetState extends State<_FadeInWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _animation, child: widget.child);
  }
}

class _SlideUpWidget extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final Curve curve;
  final double offset;

  const _SlideUpWidget({
    required this.child,
    required this.duration,
    required this.delay,
    required this.curve,
    required this.offset,
  });

  @override
  State<_SlideUpWidget> createState() => _SlideUpWidgetState();
}

class _SlideUpWidgetState extends State<_SlideUpWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: widget.duration, vsync: this);

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: widget.curve);

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, widget.offset),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: AnimatedBuilder(
        animation: _slideAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: _slideAnimation.value,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
