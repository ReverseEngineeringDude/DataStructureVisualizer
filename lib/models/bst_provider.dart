import 'package:dsv/models/binary_search_tree.dart';
import 'package:flutter/material.dart';

class BSTProvider extends ChangeNotifier {
  final BinarySearchTree _tree = BinarySearchTree();
  String _message = '';

  BinarySearchTree get tree => _tree;
  String get message => _message;

  BSTProvider() {
    // Insert some initial values
    _tree.insert(10);
    _tree.insert(5);
    _tree.insert(15);
    _tree.insert(3);
    _tree.insert(7);
    _tree.insert(12);
    _tree.insert(18);
  }

  void insert(int value) {
    _tree.insert(value);
    _message = 'Inserted $value';
    notifyListeners();
  }

  void delete(int value) {
    _tree.delete(value);
    _message = 'Deleted $value';
    notifyListeners();
  }

  void search(int value) {
    bool found = _tree.search(value);
    _message = found ? 'Found $value' : 'Did not find $value';
    notifyListeners();
  }
}
