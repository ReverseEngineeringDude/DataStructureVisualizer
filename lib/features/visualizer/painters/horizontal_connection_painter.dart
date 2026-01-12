// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class HorizontalConnectionPainter extends CustomPainter {
  final int count;
  final Color color;
  HorizontalConnectionPainter({required this.count, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;
    final paint = Paint()
      ..color = color.withOpacity(0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final arrowPaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.fill;

    const double y = 15.0;
    const double nodeSpacing = 180.0;
    const double nodeWidth = 120.0;

    for (int i = 0; i < count - 1; i++) {
      double startX = i * nodeSpacing + nodeWidth;
      double endX = (i + 1) * nodeSpacing;

      // Line
      canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);

      // Arrow head (pointing right)
      Path path = Path();
      path.moveTo(endX, y); // Tip of the arrow
      path.lineTo(endX - 10, y - 5);
      path.lineTo(endX - 10, y + 5);
      path.close();
      canvas.drawPath(path, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(HorizontalConnectionPainter oldDelegate) =>
      oldDelegate.count != count || oldDelegate.color != color;
}
