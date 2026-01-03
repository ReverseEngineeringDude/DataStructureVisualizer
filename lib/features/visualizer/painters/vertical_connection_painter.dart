import 'package:flutter/material.dart';

class VerticalConnectionPainter extends CustomPainter {
  final int count;
  final Color color;
  final bool pointDown;

  VerticalConnectionPainter({
    required this.count,
    required this.color,
    this.pointDown = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2) return;
    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const double x = 160.0;

    for (int i = 0; i < count - 1; i++) {
      final startY = pointDown ? i * 140.0 + 110 : i * 140.0 + 30;
      final endY = pointDown ? (i + 1) * 140.0 + 10 : (i + 1) * 140.0 + 110;

      canvas.drawLine(Offset(x, startY), Offset(x, endY), paint);

      final path = Path();
      if (pointDown) {
        path.moveTo(x, endY);
        path.lineTo(x - 5, endY - 8);
        path.moveTo(x, endY);
        path.lineTo(x + 5, endY - 8);
      } else {
        path.moveTo(x, startY);
        path.lineTo(x - 5, startY + 8);
        path.moveTo(x, startY);
        path.lineTo(x + 5, startY + 8);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(VerticalConnectionPainter oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.pointDown != pointDown ||
      oldDelegate.color != color;
}
