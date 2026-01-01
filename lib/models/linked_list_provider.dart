import 'package:dsv/models/node_model.dart';
import 'package:flutter/material.dart';

class LinkedListProvider extends ChangeNotifier {
  final List<NodeModel> _nodes = [];
  int _nextId = 0;

  List<NodeModel> get nodes => _nodes;

  void insertAtHead(int val) {
    _nodes.insert(0, NodeModel(id: _nextId++, val: val));
    notifyListeners();
  }

  void removeFromHead() {
    if (_nodes.isNotEmpty) {
      _nodes.removeAt(0);
      notifyListeners();
    }
  }
}
