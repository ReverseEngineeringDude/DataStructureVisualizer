import 'package:flutter/material.dart';

class VerticalConnectionPainter extends CustomPainter {
  final int count;
  final Color color;
  final double nodeHeight;
  final double nodeContentHeight;

  VerticalConnectionPainter({
    required this.count,
    required this.color,
    this.nodeHeight = 160.0,
    this.nodeContentHeight = 146.0,
  });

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

    final double x = size.width / 2;
    final double verticalSpacing = (nodeHeight - nodeContentHeight) / 2;

    for (int i = 0; i < count - 1; i++) {
      final double startY = i * nodeHeight + verticalSpacing + nodeContentHeight;
      final double endY = (i + 1) * nodeHeight + verticalSpacing;

      canvas.drawLine(
        Offset(x, startY),
        Offset(x, endY),
        paint,
      );

      final double arrowY = startY + (endY - startY) / 2;

      final path = Path();
      path.moveTo(x, arrowY); // Tip of the arrow
      path.lineTo(x - 5, arrowY - 10);
      path.lineTo(x + 5, arrowY - 10);
      path.close();
      canvas.drawPath(path, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(VerticalConnectionPainter oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.color != color ||
      oldDelegate.nodeHeight != nodeHeight ||
      oldDelegate.nodeContentHeight != nodeContentHeight;
}
