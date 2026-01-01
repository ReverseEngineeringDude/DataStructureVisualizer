import 'dart:math';
import 'package:dsv/models/graph.dart';
import 'package:flutter/material.dart';

class GraphLayout {
  final Graph graph;
  final Map<int, Offset> nodePositions = {};
  final Map<int, GlobalKey> nodeKeys =
      {}; // To get render box size and position

  GraphLayout({required this.graph});

  void calculateLayout(Size canvasSize) {
    // For simplicity, a random layout for now.
    // In a real application, you'd use a force-directed algorithm, spring layout, etc.
    final random = Random();
    for (var node in graph.nodes) {
      if (!nodePositions.containsKey(node.id)) {
        nodePositions[node.id] = Offset(
          random.nextDouble() * (canvasSize.width - 60) + 30, // Node width/2
          random.nextDouble() * (canvasSize.height - 60) + 30, // Node height/2
        );
      }
    }
  }

  // A method to manually set a node's position (e.g., if dragged)
  void setNodePosition(int nodeId, Offset position) {
    nodePositions[nodeId] = position;
  }
}
