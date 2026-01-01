import 'package:dsv/models/node_model.dart';
import 'package:flutter/material.dart';

class QueueProvider extends ChangeNotifier {
  final List<NodeModel> _nodes = [];
  int _nextId = 0;

  List<NodeModel> get nodes => _nodes;

  void enqueue(int val) {
    _nodes.add(NodeModel(id: _nextId++, val: val));
    notifyListeners();
  }

  void dequeue() {
    if (_nodes.isNotEmpty) {
      _nodes.removeAt(0);
      notifyListeners();
    }
  }
}
