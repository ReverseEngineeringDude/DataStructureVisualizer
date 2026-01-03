import 'package:dsv/features/visualizer/painters/vertical_connection_painter.dart';
import 'package:dsv/features/visualizer/widgets/input_bar.dart';
import 'package:dsv/features/visualizer/widgets/node_widget.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:dsv/models/stack_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StackVisualizerPage extends StatelessWidget {
  final DSInfo ds;
  const StackVisualizerPage({super.key, required this.ds});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StackProvider()),
        ChangeNotifierProvider(create: (_) => TextEditingController()),
      ],
      child: Consumer<StackProvider>(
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
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: SizedBox(
                          width: 300,
                          height: (provider.nodes.length * 140.0).clamp(
                            400,
                            10000,
                          ),
                          child: Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              CustomPaint(
                                size: Size(300, provider.nodes.length * 140.0),
                                painter: VerticalConnectionPainter(
                                  count: provider.nodes.length,
                                  color: ds.color,
                                  pointDown: true,
                                ),
                              ),
                              ...provider.nodes.asMap().entries.map((entry) {
                                int idx = entry.key;
                                var node = entry.value;

                                int displayIdx =
                                    provider.nodes.length - 1 - idx;

                                return AnimatedPositioned(
                                  key: ValueKey(node.id),
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeInOutCubic,
                                  top: displayIdx * 140.0,
                                  left: 100,
                                  child: NodeWidget(
                                    val: node.val,
                                    color: ds.color,
                                    index: idx,
                                    type: ds.type,
                                    isFirst: idx == provider.nodes.length - 1,
                                    isLast: idx == 0,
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
                    provider.push(val);
                    controller.clear();
                  },
                  onRemove: () {
                    provider.pop();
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
