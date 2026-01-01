import 'package:dsv/models/graph.dart';
import 'package:flutter/material.dart';

class GraphEdgePainter extends CustomPainter {
  final List<GraphEdge> edges;
  final Map<int, Offset> nodePositions; // Map nodeId to its center position

  GraphEdgePainter({required this.edges, required this.nodePositions});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (var edge in edges) {
      final Offset? sourcePos = nodePositions[edge.sourceId];
      final Offset? destPos = nodePositions[edge.destinationId];

      if (sourcePos != null && destPos != null) {
        canvas.drawLine(sourcePos, destPos, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant GraphEdgePainter oldDelegate) {
    return oldDelegate.edges != edges ||
        oldDelegate.nodePositions != nodePositions;
  }
}
