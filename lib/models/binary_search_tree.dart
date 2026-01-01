class BSTNode {
  int value;
  BSTNode? left;
  BSTNode? right;

  BSTNode(this.value);
}

class BinarySearchTree {
  BSTNode? root;

  void insert(int value) {
    root = _insertRec(root, value);
  }

  BSTNode? _insertRec(BSTNode? root, int value) {
    if (root == null) {
      return BSTNode(value);
    }

    if (value < root.value) {
      root.left = _insertRec(root.left, value);
    } else if (value > root.value) {
      root.right = _insertRec(root.right, value);
    }

    return root;
  }

  bool search(int value) {
    return _searchRec(root, value);
  }

  bool _searchRec(BSTNode? root, int value) {
    if (root == null) {
      return false;
    }

    if (root.value == value) {
      return true;
    }

    if (value < root.value) {
      return _searchRec(root.left, value);
    } else {
      return _searchRec(root.right, value);
    }
  }

  void delete(int value) {
    root = _deleteRec(root, value);
  }

  BSTNode? _deleteRec(BSTNode? root, int value) {
    if (root == null) {
      return root;
    }

    if (value < root.value) {
      root.left = _deleteRec(root.left, value);
    } else if (value > root.value) {
      root.right = _deleteRec(root.right, value);
    } else {
      if (root.left == null) {
        return root.right;
      } else if (root.right == null) {
        return root.left;
      }

      root.value = _minValue(root.right!);
      root.right = _deleteRec(root.right, root.value);
    }

    return root;
  }

  int _minValue(BSTNode root) {
    int minValue = root.value;
    while (root.left != null) {
      minValue = root.left!.value;
      root = root.left!;
    }
    return minValue;
  }
}
