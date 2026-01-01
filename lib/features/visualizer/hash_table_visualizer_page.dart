import 'package:dsv/features/visualizer/layouts/hash_table_layout.dart';
import 'package:dsv/features/visualizer/widgets/hash_bucket_widget.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:dsv/models/hash_table.dart';
import 'package:flutter/material.dart';

class HashTableVisualizerPage extends StatefulWidget {
  final DSInfo ds;
  const HashTableVisualizerPage({super.key, required this.ds});

  @override
  State<HashTableVisualizerPage> createState() =>
      _HashTableVisualizerPageState();
}

class _HashTableVisualizerPageState extends State<HashTableVisualizerPage> {
  final HashTable _hashTable = HashTable(5); // Fixed capacity for now
  final TextEditingController _keyController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();
  String _message = '';

  late HashTableLayout _hashTableLayout;

  @override
  void initState() {
    super.initState();
    _hashTableLayout = HashTableLayout(table: _hashTable);
    _hashTable.insert("apple", "red");
    _hashTable.insert("banana", "yellow");
    _hashTable.insert("cherry", "red");
    _hashTable.insert("date", "brown");
    _hashTable.insert("elderberry", "purple");
  }

  void _insert() {
    if (_keyController.text.isEmpty) return;
    setState(() {
      _hashTable.insert(
        _keyController.text,
        _valueController.text.isEmpty ? null : _valueController.text,
      );
      _message =
          'Inserted Key: ${_keyController.text}, Value: ${_valueController.text}';
    });
    _keyController.clear();
    _valueController.clear();
  }

  void _search() {
    if (_keyController.text.isEmpty) return;
    dynamic result = _hashTable.search(_keyController.text);
    setState(() {
      _message = result != null
          ? 'Found Key: ${_keyController.text}, Value: $result'
          : 'Key: ${_keyController.text} not found';
    });
    _keyController.clear();
  }

  void _delete() {
    if (_keyController.text.isEmpty) return;
    setState(() {
      _hashTable.delete(_keyController.text);
      _message = 'Deleted Key: ${_keyController.text}';
    });
    _keyController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.ds.name)),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: Theme.of(context).scaffoldBackgroundColor,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _hashTableLayout.calculateLayout(constraints.biggest);
                  return Stack(
                    children: [
                      ..._hashTable.buckets.asMap().entries.map((entry) {
                        int index = entry.key;
                        HashEntry? head = entry.value;
                        final position =
                            _hashTableLayout.bucketPositions[index];
                        if (position == null) return const SizedBox.shrink();

                        return Positioned(
                          left: position.dx - 60, // half of bucket width
                          top: position.dy - 75, // half of bucket height
                          child: HashBucketWidget(
                            bucketIndex: index,
                            head: head,
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              _message,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _keyController,
                    decoration: InputDecoration(
                      hintText: "Key...",
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _valueController,
                    decoration: InputDecoration(
                      hintText: "Value (optional)...",
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(onPressed: _insert, child: const Text('Insert')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(onPressed: _search, child: const Text('Search')),
                ElevatedButton(onPressed: _delete, child: const Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
