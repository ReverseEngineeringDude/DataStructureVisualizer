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
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const double y = 150.0;

    for (int i = 0; i < count - 1; i++) {
      double startX = i * 140.0 + 120;
      double endX = (i + 1) * 140.0;

      canvas.drawLine(Offset(startX, y), Offset(endX, y), paint);

      Path path = Path();
      path.moveTo(endX, y);
      path.lineTo(endX - 8, y - 5);
      path.moveTo(endX, y);
      path.lineTo(endX - 8, y + 5);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(HorizontalConnectionPainter oldDelegate) =>
      oldDelegate.count != count;
}
