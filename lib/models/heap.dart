class MinHeap {
  final List<int> _heap = [];

  void insert(int value) {
    _heap.add(value);
    _heapifyUp(_heap.length - 1);
  }

  int? getMin() {
    if (_heap.isEmpty) return null;
    return _heap[0];
  }

  int? extractMin() {
    if (_heap.isEmpty) return null;
    if (_heap.length == 1) return _heap.removeLast();

    int min = _heap[0];
    _heap[0] = _heap.removeLast();
    _heapifyDown(0);
    return min;
  }

  void _heapifyUp(int index) {
    if (index == 0) return;
    int parentIndex = (index - 1) ~/ 2;
    if (_heap[parentIndex] > _heap[index]) {
      _swap(parentIndex, index);
      _heapifyUp(parentIndex);
    }
  }

  void _heapifyDown(int index) {
    int leftChildIndex = 2 * index + 1;
    int rightChildIndex = 2 * index + 2;
    int smallest = index;

    if (leftChildIndex < _heap.length &&
        _heap[leftChildIndex] < _heap[smallest]) {
      smallest = leftChildIndex;
    }
    if (rightChildIndex < _heap.length &&
        _heap[rightChildIndex] < _heap[smallest]) {
      smallest = rightChildIndex;
    }

    if (smallest != index) {
      _swap(index, smallest);
      _heapifyDown(smallest);
    }
  }

  void _swap(int i, int j) {
    int temp = _heap[i];
    _heap[i] = _heap[j];
    _heap[j] = temp;
  }

  List<int> get heap => _heap;
}
