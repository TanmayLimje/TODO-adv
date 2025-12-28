import 'dart:math';
import 'package:flutter/material.dart';

/// Custom confetti overlay for celebrations
/// No external dependencies - pure Dart/Flutter implementation
class ConfettiOverlay extends StatefulWidget {
  final Widget child;
  final ConfettiController controller;

  const ConfettiOverlay({
    super.key,
    required this.child,
    required this.controller,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChange);
  }

  void _onControllerChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.controller.isActive)
          Positioned.fill(
            child: IgnorePointer(
              child: _ConfettiAnimation(
                numberOfParticles: widget.controller.numberOfParticles,
                colors: widget.controller.colors,
                onComplete: () {
                  widget.controller.stop();
                },
              ),
            ),
          ),
      ],
    );
  }
}

/// Controller for managing confetti state
class ConfettiController extends ChangeNotifier {
  bool _isActive = false;
  int _numberOfParticles = 100;
  List<Color> _colors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.purple,
    Colors.orange,
    Colors.pink,
    Colors.cyan,
  ];

  bool get isActive => _isActive;
  int get numberOfParticles => _numberOfParticles;
  List<Color> get colors => _colors;

  void play({int? particles, List<Color>? customColors}) {
    _numberOfParticles = particles ?? 100;
    _colors = customColors ?? _colors;
    _isActive = true;
    notifyListeners();
  }

  void stop() {
    _isActive = false;
    notifyListeners();
  }
}

class _ConfettiAnimation extends StatefulWidget {
  final int numberOfParticles;
  final List<Color> colors;
  final VoidCallback? onComplete;

  const _ConfettiAnimation({
    required this.numberOfParticles,
    required this.colors,
    this.onComplete,
  });

  @override
  State<_ConfettiAnimation> createState() => _ConfettiAnimationState();
}

class _ConfettiAnimationState extends State<_ConfettiAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_ConfettiParticle> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _initializeParticles();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onComplete?.call();
      }
    });

    _controller.forward();
  }

  void _initializeParticles() {
    _particles = List.generate(widget.numberOfParticles, (index) {
      return _ConfettiParticle(
        x: _random.nextDouble(),
        y: -_random.nextDouble() * 0.5,
        velocityX: (_random.nextDouble() - 0.5) * 0.3,
        velocityY: 0.02 + _random.nextDouble() * 0.03,
        rotation: _random.nextDouble() * 2 * pi,
        rotationSpeed: (_random.nextDouble() - 0.5) * 0.2,
        size: 6 + _random.nextDouble() * 8,
        color: widget.colors[_random.nextInt(widget.colors.length)],
        shape: _ConfettiShape
            .values[_random.nextInt(_ConfettiShape.values.length)],
        delay: _random.nextDouble() * 0.3,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ConfettiPainter(
            particles: _particles,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

enum _ConfettiShape { rectangle, circle, strip }

class _ConfettiParticle {
  double x;
  double y;
  final double velocityX;
  final double velocityY;
  double rotation;
  final double rotationSpeed;
  final double size;
  final Color color;
  final _ConfettiShape shape;
  final double delay;

  _ConfettiParticle({
    required this.x,
    required this.y,
    required this.velocityX,
    required this.velocityY,
    required this.rotation,
    required this.rotationSpeed,
    required this.size,
    required this.color,
    required this.shape,
    required this.delay,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  _ConfettiPainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      // Apply delay
      final adjustedProgress =
          ((progress - particle.delay) / (1 - particle.delay)).clamp(0.0, 1.0);

      if (adjustedProgress <= 0) continue;

      // Calculate position with physics
      final gravity = 0.5 * adjustedProgress * adjustedProgress;
      final x = particle.x + particle.velocityX * adjustedProgress;
      final y = particle.y + particle.velocityY * adjustedProgress + gravity;

      // Fade out at the end
      final opacity = (1 - adjustedProgress).clamp(0.0, 1.0);

      // Update rotation
      final rotation =
          particle.rotation + particle.rotationSpeed * adjustedProgress * 10;

      // Skip if off screen
      if (y > 1.2) continue;

      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x * size.width, y * size.height);
      canvas.rotate(rotation);

      switch (particle.shape) {
        case _ConfettiShape.rectangle:
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: particle.size,
              height: particle.size * 0.6,
            ),
            paint,
          );
          break;
        case _ConfettiShape.circle:
          canvas.drawCircle(Offset.zero, particle.size / 2, paint);
          break;
        case _ConfettiShape.strip:
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset.zero,
              width: particle.size * 0.3,
              height: particle.size,
            ),
            paint,
          );
          break;
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

/// Simple celebration widget that shows confetti when triggered
class CelebrationEffect extends StatefulWidget {
  final Widget child;
  final bool trigger;
  final int particles;
  final List<Color>? colors;

  const CelebrationEffect({
    super.key,
    required this.child,
    required this.trigger,
    this.particles = 80,
    this.colors,
  });

  @override
  State<CelebrationEffect> createState() => _CelebrationEffectState();
}

class _CelebrationEffectState extends State<CelebrationEffect> {
  final ConfettiController _controller = ConfettiController();
  bool _lastTriggerState = false;

  @override
  void didUpdateWidget(CelebrationEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Trigger celebration on rising edge
    if (widget.trigger && !_lastTriggerState) {
      _controller.play(
        particles: widget.particles,
        customColors: widget.colors,
      );
    }
    _lastTriggerState = widget.trigger;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConfettiOverlay(controller: _controller, child: widget.child);
  }
}

/// Mini celebration burst for small accomplishments
class MiniBurst extends StatefulWidget {
  final Widget child;
  final Color color;
  final bool trigger;

  const MiniBurst({
    super.key,
    required this.child,
    required this.color,
    required this.trigger,
  });

  @override
  State<MiniBurst> createState() => _MiniBurstState();
}

class _MiniBurstState extends State<MiniBurst>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _lastTriggerState = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(MiniBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !_lastTriggerState) {
      _controller.forward(from: 0);
    }
    _lastTriggerState = widget.trigger;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        widget.child,
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            if (_controller.value == 0) return const SizedBox();
            return Transform.scale(
              scale: 1 + _controller.value * 2,
              child: Opacity(
                opacity: 1 - _controller.value,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: widget.color, width: 3),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
