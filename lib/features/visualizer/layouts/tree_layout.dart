import 'package:dsv/models/binary_search_tree.dart';
import 'package:flutter/material.dart';

class TreeLayout {
  final BinarySearchTree tree;
  final Map<BSTNode, Offset> nodePositions = {};
  final List<Offset> lines = [];

  TreeLayout({required this.tree});

  void calculateLayout(Size size) {
    nodePositions.clear();
    lines.clear();
    if (tree.root == null) return;
    _calculateNodePosition(tree.root!, size.width / 2, 50, size.width / 4);
  }

  void _calculateNodePosition(BSTNode node, double x, double y, double dx) {
    nodePositions[node] = Offset(x, y);

    if (node.left != null) {
      final leftChildX = x - dx;
      final leftChildY = y + 80;
      lines.add(Offset(x, y + 20));
      lines.add(Offset(leftChildX, leftChildY - 20));
      _calculateNodePosition(node.left!, leftChildX, leftChildY, dx / 2);
    }

    if (node.right != null) {
      final rightChildX = x + dx;
      final rightChildY = y + 80;
      lines.add(Offset(x, y + 20));
      lines.add(Offset(rightChildX, rightChildY - 20));
      _calculateNodePosition(node.right!, rightChildX, rightChildY, dx / 2);
    }
  }
}
