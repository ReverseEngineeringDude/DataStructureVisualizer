import 'package:dsv/models/node_model.dart';
import 'package:flutter/material.dart';

class StackProvider extends ChangeNotifier {
  final List<NodeModel> _nodes = [];
  int _nextId = 0;

  List<NodeModel> get nodes => _nodes;

  void push(int val) {
    _nodes.add(NodeModel(id: _nextId++, val: val));
    notifyListeners();
  }

  void pop() {
    if (_nodes.isNotEmpty) {
      _nodes.removeLast();
      notifyListeners();
    }
  }
}
