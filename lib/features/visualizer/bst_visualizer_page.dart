import 'package:dsv/models/bst_provider.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'layouts/tree_layout.dart';
import 'painters/tree_layout_painter.dart';
import 'widgets/tree_node_widget.dart';

class BSTVisualizerPage extends StatelessWidget {
  final DSInfo ds;
  const BSTVisualizerPage({super.key, required this.ds});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BSTProvider()),
        ChangeNotifierProvider(create: (_) => TextEditingController()),
      ],
      child: Consumer<BSTProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            appBar: AppBar(title: Text(ds.name)),
            body: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final layout = TreeLayout(tree: provider.tree);
                      layout.calculateLayout(constraints.biggest);
                      return Stack(
                        children: [
                          CustomPaint(
                            size: Size.infinite,
                            painter: TreeLayoutPainter(lines: layout.lines),
                          ),
                          ...layout.nodePositions.entries.map((entry) {
                            return AnimatedPositioned(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              left: entry.value.dx - 20,
                              top: entry.value.dy - 20,
                              child: TreeNodeWidget(value: entry.key.value),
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
                    provider.message,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const _InputBar(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar();

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<TextEditingController>(context);
    final provider = Provider.of<BSTProvider>(context, listen: false);

    void handleSubmitted() {
      if (controller.text.isEmpty) return;
      int? value = int.tryParse(controller.text);
      if (value == null) return;
      provider.insert(value);
      controller.clear();
    }

    void insert() {
      if (controller.text.isEmpty) return;
      int? value = int.tryParse(controller.text);
      if (value == null) return;
      provider.insert(value);
      controller.clear();
    }

    void delete() {
      if (controller.text.isEmpty) return;
      int? value = int.tryParse(controller.text);
      if (value == null) return;
      provider.delete(value);
      controller.clear();
    }

    void search() {
      if (controller.text.isEmpty) return;
      int? value = int.tryParse(controller.text);
      if (value == null) return;
      provider.search(value);
      controller.clear();
    }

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
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "Enter value...",
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => handleSubmitted(),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(onPressed: insert, child: const Text('Insert')),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: delete, child: const Text('Delete')),
            const SizedBox(width: 8),
            ElevatedButton(onPressed: search, child: const Text('Search')),
          ],
        ),
      ),
    );
  }
}
