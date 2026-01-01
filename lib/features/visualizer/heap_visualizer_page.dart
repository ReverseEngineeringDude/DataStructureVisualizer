import 'package:dsv/features/visualizer/layouts/heap_layout.dart';
import 'package:dsv/features/visualizer/painters/tree_layout_painter.dart';
import 'package:dsv/features/visualizer/widgets/tree_node_widget.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:dsv/models/heap.dart';
import 'package:flutter/material.dart';

class HeapVisualizerPage extends StatefulWidget {
  final DSInfo ds;
  const HeapVisualizerPage({super.key, required this.ds});

  @override
  State<HeapVisualizerPage> createState() => _HeapVisualizerPageState();
}

class _HeapVisualizerPageState extends State<HeapVisualizerPage> {
  final MinHeap _heap = MinHeap();
  final TextEditingController _controller = TextEditingController();
  String _message = '';

  @override
  void initState() {
    super.initState();
    _heap.insert(10);
    _heap.insert(20);
    _heap.insert(5);
    _heap.insert(30);
    _heap.insert(15);
  }

  void _insert() {
    if (_controller.text.isEmpty) return;
    int? value = int.tryParse(_controller.text);
    if (value == null) return;
    setState(() {
      _heap.insert(value);
      _message = 'Inserted $value';
    });
    _controller.clear();
  }

  void _extractMin() {
    setState(() {
      int? min = _heap.extractMin();
      _message = min != null ? 'Extracted Min: $min' : 'Heap is empty';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.ds.name)),
      body: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final layout = HeapLayout(heap: _heap);
                layout.calculateLayout(constraints.biggest);
                return Stack(
                  children: [
                    CustomPaint(
                      size: constraints.biggest,
                      painter: TreeLayoutPainter(lines: layout.lines),
                    ),
                    ...layout.nodePositions.entries.map((entry) {
                      return Positioned(
                        left: entry.value.dx - 20,
                        top: entry.value.dy - 20,
                        child: TreeNodeWidget(value: _heap.heap[entry.key]),
                      );
                    }),
                  ],
                );
              },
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
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "Enter value...",
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => _insert(),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(onPressed: _insert, child: const Text('Insert')),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _extractMin,
              child: const Text('Extract Min'),
            ),
          ],
        ),
      ),
    );
  }
}
