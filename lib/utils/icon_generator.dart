import 'package:flutter/material.dart';
import 'dart:math' as math;

class MagnifyingGlassIcon extends StatelessWidget {
  final double size;
  final Color? color;
  final Color? backgroundColor;

  const MagnifyingGlassIcon({
    super.key,
    this.size = 120,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFFB71C1C), // Rich red background
        borderRadius: BorderRadius.circular(size * 0.2),
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.7, size * 0.7),
          painter: MagnifyingGlassPainter(
            color: color ?? Colors.white,
          ),
        ),
      ),
    );
  }
}

class MagnifyingGlassPainter extends CustomPainter {
  final Color color;

  MagnifyingGlassPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Calculate dimensions
    final centerX = size.width * 0.35;
    final centerY = size.height * 0.35;
    final radius = size.width * 0.25;

    // Draw the magnifying glass lens (circle)
    canvas.drawCircle(Offset(centerX, centerY), radius, fillPaint);
    canvas.drawCircle(Offset(centerX, centerY), radius, paint);

    // Draw the handle
    final handleStartX = centerX + radius * math.cos(math.pi * 0.25);
    final handleStartY = centerY + radius * math.sin(math.pi * 0.25);
    final handleEndX = size.width * 0.85;
    final handleEndY = size.height * 0.85;

    canvas.drawLine(
      Offset(handleStartX, handleStartY),
      Offset(handleEndX, handleEndY),
      paint,
    );

    // Add a subtle highlight to the lens
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(centerX - radius * 0.3, centerY - radius * 0.3),
      radius * 0.2,
      highlightPaint,
    );

    // Add detective-themed details - small question mark in center
    final textPainter = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          color: color,
          fontSize: size.width * 0.15,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        centerX - textPainter.width / 2,
        centerY - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}