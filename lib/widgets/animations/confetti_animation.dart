import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Confetti Animation Widget
/// 
/// Creates a simple particle/confetti effect for celebration.
class ConfettiAnimation extends StatefulWidget {
  final int particleCount;
  final Duration duration;
  final VoidCallback? onComplete;

  const ConfettiAnimation({
    super.key,
    this.particleCount = 50,
    this.duration = const Duration(milliseconds: 2000),
    this.onComplete,
  });

  @override
  State<ConfettiAnimation> createState() => _ConfettiAnimationState();
}

class _ConfettiAnimationState extends State<ConfettiAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    // Initialize particles
    for (int i = 0; i < widget.particleCount; i++) {
      _particles.add(Particle(
        x: _random.nextDouble(),
        y: 0.0,
        color: _getRandomColor(),
        speed: 0.5 + _random.nextDouble() * 0.5,
        size: 4.0 + _random.nextDouble() * 6.0,
        angle: _random.nextDouble() * 2 * math.pi,
      ));
    }

    _controller.forward().then((_) {
      if (mounted) {
        widget.onComplete?.call();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getRandomColor() {
    final colors = [
      Colors.green,
      Colors.blue,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
      Colors.pink,
    ];
    return colors[_random.nextInt(colors.length)];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: ConfettiPainter(
            particles: _particles,
            progress: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class Particle {
  double x;
  double y;
  final Color color;
  final double speed;
  final double size;
  final double angle;

  Particle({
    required this.x,
    required this.y,
    required this.color,
    required this.speed,
    required this.size,
    required this.angle,
  });
}

class ConfettiPainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;

  ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final paint = Paint()
        ..color = particle.color.withOpacity(1.0 - progress)
        ..style = PaintingStyle.fill;

      final y = particle.y + (particle.speed * progress);
      final x = particle.x + math.sin(particle.angle) * progress * 50;

      if (y <= 1.0 && x >= 0 && x <= 1.0) {
        canvas.drawCircle(
          Offset(x * size.width, y * size.height),
          particle.size * (1.0 - progress * 0.5),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

