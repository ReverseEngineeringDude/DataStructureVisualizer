import 'package:dsv/models/hash_table.dart';
import 'package:flutter/material.dart';

class HashTableLayout {
  final HashTable table;
  final Map<int, Offset> bucketPositions =
      {}; // Map bucket index to its center position

  HashTableLayout({required this.table});

  void calculateLayout(Size canvasSize) {
    // Layout buckets in a horizontal row
    const double bucketWidth = 120;
    const double bucketHeight = 150; // Approximate height, depends on content
    const double horizontalSpacing = 20;
    const double verticalOffset = 50; // Offset from top

    double currentX = horizontalSpacing;
    for (int i = 0; i < table.capacity; i++) {
      bucketPositions[i] = Offset(
        currentX + bucketWidth / 2,
        verticalOffset + bucketHeight / 2,
      );
      currentX += bucketWidth + horizontalSpacing;
    }
  }
}
