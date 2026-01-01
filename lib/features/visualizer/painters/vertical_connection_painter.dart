// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class VerticalConnectionPainter extends CustomPainter {
  final int count;
  final Color color;
  VerticalConnectionPainter({required this.count, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;
    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Calculate center X based on:
    // left: 100 + label section: 60 + spacing: 12 + half of node: 50 = 222
    const double x = 222.0;

    // We draw arrows pointing from one node to the next based on logical sequence
    for (int i = 0; i < count - 1; i++) {
      double startY = i * 140.0 + 80 + 20; // Bottom of node box i
      double endY = (i + 1) * 140.0 + 20; // Top of node box i+1

      canvas.drawLine(Offset(x, startY), Offset(x, endY), paint);

      // Arrow head pointing down
      Path path = Path();
      path.moveTo(x, endY);
      path.lineTo(x - 5, endY - 8);
      path.moveTo(x, endY);
      path.lineTo(x + 5, endY - 8);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(VerticalConnectionPainter oldDelegate) =>
      oldDelegate.count != count;
}
