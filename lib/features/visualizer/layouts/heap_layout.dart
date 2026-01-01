import 'package:dsv/models/heap.dart';
import 'package:flutter/material.dart';

class HeapLayout {
  final MinHeap heap;
  final Map<int, Offset> nodePositions = {}; // Map index to its center position
  final List<Offset> lines = [];

  HeapLayout({required this.heap});

  void calculateLayout(Size canvasSize) {
    nodePositions.clear();
    lines.clear();
    if (heap.heap.isEmpty) return;
    _calculateNodePosition(0, canvasSize.width / 2, 50, canvasSize.width / 4);
  }

  void _calculateNodePosition(int index, double x, double y, double dx) {
    if (index >= heap.heap.length) return;

    nodePositions[index] = Offset(x, y);

    int leftChildIndex = 2 * index + 1;
    int rightChildIndex = 2 * index + 2;

    if (leftChildIndex < heap.heap.length) {
      final leftChildX = x - dx;
      final leftChildY = y + 80;
      lines.add(Offset(x, y + 20));
      lines.add(Offset(leftChildX, leftChildY - 20));
      _calculateNodePosition(leftChildIndex, leftChildX, leftChildY, dx / 2);
    }

    if (rightChildIndex < heap.heap.length) {
      final rightChildX = x + dx;
      final rightChildY = y + 80;
      lines.add(Offset(x, y + 20));
      lines.add(Offset(rightChildX, rightChildY - 20));
      _calculateNodePosition(rightChildIndex, rightChildX, rightChildY, dx / 2);
    }
  }
}
