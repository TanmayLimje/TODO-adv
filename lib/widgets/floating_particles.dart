import 'dart:math';
import 'package:flutter/material.dart';

/// Animated floating particles for background decoration
/// Creates a subtle, non-distracting animated effect
class FloatingParticles extends StatefulWidget {
  /// Number of particles to display
  final int particleCount;

  /// Colors for particles (randomly selected)
  final List<Color> colors;

  /// Minimum particle size
  final double minSize;

  /// Maximum particle size
  final double maxSize;

  /// Animation speed multiplier (1.0 = normal)
  final double speed;

  /// Maximum opacity of particles
  final double maxOpacity;

  const FloatingParticles({
    super.key,
    this.particleCount = 15,
    this.colors = const [
      Colors.white,
      Color(0xFFFBCFE8),
      Color(0xFFBAE6FD),
      Color(0xFFC4B5FD),
    ],
    this.minSize = 4,
    this.maxSize = 12,
    this.speed = 1.0,
    this.maxOpacity = 0.4,
  });

  @override
  State<FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<FloatingParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (10000 / widget.speed).round()),
      vsync: this,
    )..repeat();

    _initializeParticles();
  }

  void _initializeParticles() {
    _particles = List.generate(widget.particleCount, (index) {
      return _Particle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size:
            widget.minSize +
            _random.nextDouble() * (widget.maxSize - widget.minSize),
        speedX: (_random.nextDouble() - 0.5) * 0.02 * widget.speed,
        speedY: -(_random.nextDouble() * 0.015 + 0.005) * widget.speed,
        opacity: _random.nextDouble() * widget.maxOpacity,
        color: widget.colors[_random.nextInt(widget.colors.length)],
        phase: _random.nextDouble() * 2 * pi,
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
          painter: _ParticlesPainter(
            particles: _particles,
            animationValue: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  double x;
  double y;
  final double size;
  final double speedX;
  final double speedY;
  final double opacity;
  final Color color;
  final double phase;

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speedX,
    required this.speedY,
    required this.opacity,
    required this.color,
    required this.phase,
  });
}

class _ParticlesPainter extends CustomPainter {
  final List<_Particle> particles;
  final double animationValue;

  _ParticlesPainter({required this.particles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      // Calculate position with wrapping
      final progress = animationValue * 2 * pi + particle.phase;
      final x =
          (particle.x +
              sin(progress) * 0.02 +
              animationValue * particle.speedX) %
          1.0;
      final y = (particle.y + animationValue * particle.speedY * 10) % 1.0;

      // Pulse opacity
      final pulseOpacity = particle.opacity * (0.5 + 0.5 * sin(progress * 2));

      final paint = Paint()
        ..color = particle.color.withOpacity(pulseOpacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlesPainter oldDelegate) => true;
}

/// Floating orbs with blur effect for a more premium look
class FloatingOrbs extends StatefulWidget {
  final int orbCount;
  final List<Color> colors;
  final double minSize;
  final double maxSize;
  final double blur;

  const FloatingOrbs({
    super.key,
    this.orbCount = 5,
    this.colors = const [
      Color(0xFF6366F1),
      Color(0xFFEC4899),
      Color(0xFF8B5CF6),
    ],
    this.minSize = 40,
    this.maxSize = 120,
    this.blur = 40,
  });

  @override
  State<FloatingOrbs> createState() => _FloatingOrbsState();
}

class _FloatingOrbsState extends State<FloatingOrbs>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Orb> _orbs;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _initializeOrbs();
  }

  void _initializeOrbs() {
    _orbs = List.generate(widget.orbCount, (index) {
      return _Orb(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size:
            widget.minSize +
            _random.nextDouble() * (widget.maxSize - widget.minSize),
        speedX: (_random.nextDouble() - 0.5) * 0.3,
        speedY: (_random.nextDouble() - 0.5) * 0.3,
        color: widget.colors[_random.nextInt(widget.colors.length)],
        phase: _random.nextDouble() * 2 * pi,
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
        return Stack(
          children: _orbs.map((orb) {
            final progress = _controller.value * 2 * pi + orb.phase;
            final x = 0.5 + sin(progress) * orb.speedX;
            final y = 0.5 + cos(progress * 0.7) * orb.speedY;

            return Positioned(
              left: x * MediaQuery.of(context).size.width - orb.size / 2,
              top: y * 200 - orb.size / 2,
              child: Container(
                width: orb.size,
                height: orb.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      orb.color.withOpacity(0.4),
                      orb.color.withOpacity(0.0),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: orb.color.withOpacity(0.3),
                      blurRadius: widget.blur,
                      spreadRadius: widget.blur / 2,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _Orb {
  final double x;
  final double y;
  final double size;
  final double speedX;
  final double speedY;
  final Color color;
  final double phase;

  _Orb({
    required this.x,
    required this.y,
    required this.size,
    required this.speedX,
    required this.speedY,
    required this.color,
    required this.phase,
  });
}

/// Simple animated dots pattern
class AnimatedDots extends StatefulWidget {
  final int rows;
  final int columns;
  final double dotSize;
  final Color color;
  final double spacing;

  const AnimatedDots({
    super.key,
    this.rows = 3,
    this.columns = 8,
    this.dotSize = 4,
    this.color = Colors.white,
    this.spacing = 24,
  });

  @override
  State<AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<AnimatedDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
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
          painter: _DotsPainter(
            rows: widget.rows,
            columns: widget.columns,
            dotSize: widget.dotSize,
            color: widget.color,
            spacing: widget.spacing,
            animationValue: _controller.value,
          ),
          size: Size(
            widget.columns * widget.spacing,
            widget.rows * widget.spacing,
          ),
        );
      },
    );
  }
}

class _DotsPainter extends CustomPainter {
  final int rows;
  final int columns;
  final double dotSize;
  final Color color;
  final double spacing;
  final double animationValue;

  _DotsPainter({
    required this.rows,
    required this.columns,
    required this.dotSize,
    required this.color,
    required this.spacing,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < columns; col++) {
        final delay = (row + col) / (rows + columns);
        final progress = (animationValue + delay) % 1.0;
        final opacity = (sin(progress * 2 * pi) + 1) / 2 * 0.5 + 0.2;

        final paint = Paint()
          ..color = color.withOpacity(opacity)
          ..style = PaintingStyle.fill;

        canvas.drawCircle(
          Offset(col * spacing + spacing / 2, row * spacing + spacing / 2),
          dotSize / 2,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter oldDelegate) =>
      animationValue != oldDelegate.animationValue;
}
