// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:dsv/models/bst_provider.dart';
import 'package:dsv/models/ds_type.dart';
import 'layouts/tree_layout.dart';
import 'painters/tree_layout_painter.dart';
import 'widgets/tree_node_widget.dart';

class BSTVisualizerPage extends StatefulWidget {
  final DSInfo ds;
  const BSTVisualizerPage({super.key, required this.ds});

  @override
  State<BSTVisualizerPage> createState() => _BSTVisualizerPageState();
}

class _BSTVisualizerPageState extends State<BSTVisualizerPage> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _requestFocus();
  }

  void _requestFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNode.canRequestFocus) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleAction(BSTProvider provider, String actionType) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    int? val = int.tryParse(text);
    if (val == null) return;

    HapticFeedback.lightImpact();

    if (actionType == 'insert') provider.insert(val);
    if (actionType == 'delete') provider.delete(val);
    if (actionType == 'search') provider.search(val);

    _controller.clear();
    _requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider(
      create: (_) => BSTProvider(),
      child: Consumer<BSTProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            appBar: AppBar(
              title: Text(widget.ds.name),
              actions: [
                IconButton(
                  icon: const Icon(Icons.cleaning_services_rounded),
                  onPressed: () =>
                      _requestFocus(), // Add clear logic here if provider supports it
                  tooltip: 'Reset Focus',
                ),
              ],
            ),
            body: Column(
              children: [
                // Simplified status bar
                _buildStatusHeader(provider, colorScheme),

                Expanded(
                  child: ClipRect(
                    child: InteractiveViewer(
                      constrained:
                          false, // Allows the child to be larger than the viewport
                      boundaryMargin: const EdgeInsets.all(
                        1000,
                      ), // Huge space to pan
                      minScale: 0.1,
                      maxScale: 2.5,
                      child: Container(
                        width: 2000, // Large canvas area for the tree
                        height: 2000,
                        alignment: Alignment.topCenter,
                        padding: const EdgeInsets.only(top: 100),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final layout = TreeLayout(tree: provider.tree);
                            layout.calculateLayout(Size(2000, 2000));

                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CustomPaint(
                                  size: const Size(2000, 2000),
                                  painter: TreeLayoutPainter(
                                    lines: layout.lines,
                                  ),
                                ),
                                ...layout.nodePositions.entries.map((entry) {
                                  return AnimatedPositioned(
                                    key: ValueKey(entry.key.value),
                                    duration: const Duration(milliseconds: 400),
                                    curve: Curves.easeOutCubic,
                                    left: entry.value.dx - 20,
                                    top: entry.value.dy - 20,
                                    child: TreeNodeWidget(
                                      value: entry.key.value,
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                // Clean Bottom Input
                _buildInputSection(provider, colorScheme),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusHeader(BSTProvider provider, ColorScheme color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: color.primaryContainer.withOpacity(0.2),
      child: Text(
        provider.message.isEmpty
            ? "Tap 'Insert' or hit Enter to add nodes"
            : provider.message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color.primary,
        ),
      ),
    );
  }

  Widget _buildInputSection(BSTProvider provider, ColorScheme color) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        color: color.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "Enter value",
                filled: true,
                fillColor: color.surfaceVariant.withOpacity(0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _handleAction(provider, 'insert'),
            ),
          ),
          const SizedBox(width: 8),
          _buildCompactButton(
            "Add",
            () => _handleAction(provider, 'insert'),
            widget.ds.color,
          ),
          const SizedBox(width: 4),
          _buildCompactButton(
            "Del",
            () => _handleAction(provider, 'delete'),
            Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildCompactButton(
    String label,
    VoidCallback onPressed,
    Color color,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
