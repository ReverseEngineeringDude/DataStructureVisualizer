class HashEntry {
  final String key;
  dynamic value;
  HashEntry? next;

  HashEntry({required this.key, this.value, this.next});
}

class HashTable {
  late List<HashEntry?> _buckets;
  final int _capacity;
  int _size = 0;

  HashTable(this._capacity) {
    if (_capacity <= 0) {
      throw ArgumentError('Capacity must be greater than 0');
    }
    _buckets = List.generate(_capacity, (index) => null);
  }

  int _hash(String key) {
    int hash = 0;
    for (int i = 0; i < key.length; i++) {
      hash = (hash * 31 + key.codeUnitAt(i)) % _capacity;
    }
    return hash;
  }

  void insert(String key, dynamic value) {
    int index = _hash(key);
    HashEntry? current = _buckets[index];

    // Check if key already exists, update value
    while (current != null) {
      if (current.key == key) {
        current.value = value;
        return;
      }
      current = current.next;
    }

    // Key does not exist, insert at the beginning of the list
    HashEntry newEntry = HashEntry(
      key: key,
      value: value,
      next: _buckets[index],
    );
    _buckets[index] = newEntry;
    _size++;
  }

  dynamic search(String key) {
    int index = _hash(key);
    HashEntry? current = _buckets[index];

    while (current != null) {
      if (current.key == key) {
        return current.value;
      }
      current = current.next;
    }
    return null; // Key not found
  }

  void delete(String key) {
    int index = _hash(key);
    HashEntry? current = _buckets[index];
    HashEntry? previous;

    while (current != null) {
      if (current.key == key) {
        if (previous == null) {
          // Deleting the head of the list
          _buckets[index] = current.next;
        } else {
          // Deleting a node in the middle or end
          previous.next = current.next;
        }
        _size--;
        return;
      }
      previous = current;
      current = current.next;
    }
  }

  List<HashEntry?> get buckets => _buckets;
  int get size => _size;
  int get capacity => _capacity;
}
