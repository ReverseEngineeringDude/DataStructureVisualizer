import 'package:dsv/features/visualizer/painters/horizontal_connection_painter.dart';
import 'package:dsv/features/visualizer/widgets/input_bar.dart';
import 'package:dsv/features/visualizer/widgets/node_widget.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:dsv/models/linked_list_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LinkedListVisualizerPage extends StatelessWidget {
  final DSInfo ds;
  const LinkedListVisualizerPage({super.key, required this.ds});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LinkedListProvider()),
        ChangeNotifierProvider(create: (_) => TextEditingController()),
      ],
      child: Consumer<LinkedListProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            appBar: AppBar(title: Text(ds.name)),
            body: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Center(
                        child: SizedBox(
                          height: 300,
                          width: (provider.nodes.length * 140.0).clamp(
                            400,
                            10000,
                          ),
                          child: Stack(
                            children: [
                              CustomPaint(
                                size:
                                    Size(provider.nodes.length * 140.0, 300),
                                painter: HorizontalConnectionPainter(
                                  count: provider.nodes.length,
                                  color: ds.color,
                                ),
                              ),
                              ...provider.nodes.asMap().entries.map((entry) {
                                int idx = entry.key;
                                var node = entry.value;

                                return AnimatedPositioned(
                                  key: ValueKey(node.id),
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeInOutCubic,
                                  left: idx * 140.0,
                                  top: 90,
                                  child: NodeWidget(
                                    val: node.val,
                                    color: ds.color,
                                    index: idx,
                                    type: ds.type,
                                    isFirst: idx == 0,
                                    isLast: idx == provider.nodes.length - 1,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                InputBar(
                  onAdd: () {
                    final controller = Provider.of<TextEditingController>(
                      context,
                      listen: false,
                    );
                    if (controller.text.isEmpty) return;
                    int? val = int.tryParse(controller.text);
                    if (val == null) return;
                    provider.insertAtHead(val);
                    controller.clear();
                  },
                  onRemove: () {
                    provider.removeFromHead();
                  },
                  dsType: ds.type,
                  color: ds.color,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
