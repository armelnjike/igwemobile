import 'package:flutter/material.dart';
import 'dart:math';

class AnimatedBubbleBackground extends StatefulWidget {
  const AnimatedBubbleBackground({super.key});

  @override
  State<AnimatedBubbleBackground> createState() =>
      _AnimatedBubbleBackgroundState();
}

class _AnimatedBubbleBackgroundState extends State<AnimatedBubbleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Bubble> _bubbles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();

    _initializeBubbles();
  }

  void _initializeBubbles() {
    _bubbles.clear();

    for (int i = 0; i < 12; i++) {
      _bubbles.add(
        Bubble(
          size: 30.0 + (i * 15.0),
          color: Colors.white.withOpacity(0.05 + (i * 0.02)),
          isCircle: i % 3 == 0,
          speed: 0.3 + (i * 0.05),
          direction: i % 2 == 0 ? 1 : -1,
        ),
      );
    }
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
          painter: BubblePainter(
            bubbles: _bubbles, // Passer les bulles au painter
            animationValue: _controller.value,
          ),
        );
      },
    );
  }
}

class Bubble {
  final double size;
  final Color color;
  final bool isCircle;
  final double speed;
  final int direction;

  Bubble({
    required this.size,
    required this.color,
    required this.isCircle,
    required this.speed,
    required this.direction,
  });
}

class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;
  final double animationValue;

  BubblePainter({required this.bubbles, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    for (int i = 0; i < bubbles.length; i++) {
      final bubble = bubbles[i];

      // Position avec animation
      final x =
          (animationValue *
              bubble.speed *
              bubble.direction *
              size.width *
              1.5) %
          size.width;
      final y =
          size.height * (0.1 + (i * 0.07)) +
          (size.height * 0.3) * sin(animationValue * 2 * pi * bubble.speed + i);

      paint.color = bubble.color;

      // Dessiner la forme
      if (bubble.isCircle) {
        canvas.drawCircle(Offset(x, y), bubble.size / 2, paint);
      } else {
        final rect = Rect.fromCenter(
          center: Offset(x, y),
          width: bubble.size,
          height: bubble.size * 0.7,
        );
        canvas.drawOval(rect, paint);
      }

      // Ajouter un effet de brillance occasionnel
      if (i % 4 == 0) {
        final highlightPaint = Paint()
          ..color = Colors.white.withOpacity(0.15)
          ..style = PaintingStyle.fill;

        canvas.drawCircle(
          Offset(x - bubble.size * 0.25, y - bubble.size * 0.25),
          bubble.size * 0.15,
          highlightPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
