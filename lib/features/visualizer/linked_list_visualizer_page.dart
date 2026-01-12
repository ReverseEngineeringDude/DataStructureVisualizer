// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:dsv/features/visualizer/painters/horizontal_connection_painter.dart';
import 'package:dsv/features/visualizer/widgets/input_bar.dart';
import 'package:dsv/features/visualizer/widgets/node_widget.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:dsv/models/linked_list_provider.dart';

class LinkedListVisualizerPage extends StatefulWidget {
  final DSInfo ds;
  const LinkedListVisualizerPage({super.key, required this.ds});

  @override
  State<LinkedListVisualizerPage> createState() =>
      _LinkedListVisualizerPageState();
}

class _LinkedListVisualizerPageState extends State<LinkedListVisualizerPage> {
  late TextEditingController _controller;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  // Track IDs being removed for specialized exit animations
  final Set<int> _removingIds = {};

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    // Auto-focus the input field when the page opens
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
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToHead() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onAdd(LinkedListProvider provider) {
    if (_controller.text.isEmpty) return;
    int? val = int.tryParse(_controller.text);
    if (val == null) return;

    HapticFeedback.mediumImpact();
    provider.insertAtHead(val);
    _controller.clear();
    _scrollToHead();

    // Maintain focus for rapid input
    _requestFocus();
  }

  void _onRemove(LinkedListProvider provider) async {
    if (provider.nodes.isEmpty) return;

    final idToRemove = provider.nodes.first.id;

    setState(() {
      _removingIds.add(idToRemove);
    });

    HapticFeedback.lightImpact();

    // Allow animation to play before actual state removal
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      provider.removeFromHead();
      setState(() {
        _removingIds.remove(idToRemove);
      });
    }
    _requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider(
      create: (_) => LinkedListProvider(),
      child: Consumer<LinkedListProvider>(
        builder: (context, provider, _) {
          final nodeCount = provider.nodes.length;
          const double nodeSpacing = 180.0;
          final double totalWidth = nodeCount > 0
              ? (nodeCount * nodeSpacing)
              : 0;

          return KeyboardListener(
            focusNode: FocusNode(), // Dummy node to capture global keys
            onKeyEvent: (event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.enter) {
                _onAdd(provider);
              }
            },
            child: Scaffold(
              appBar: AppBar(
                title: Text(widget.ds.name),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Center(
                      child: Text(
                        "Nodes: $nodeCount",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              body: Column(
                children: [
                  _buildLegend(colorScheme),

                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        image: DecorationImage(
                          image: const NetworkImage(
                            'https://www.transparenttextures.com/patterns/cubes.png',
                          ),
                          opacity: 0.05,
                          repeat: ImageRepeat.repeat,
                        ),
                      ),
                      child: nodeCount == 0
                          ? _buildEmptyPlaceholder(colorScheme)
                          : SingleChildScrollView(
                              controller: _scrollController,
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 100,
                              ),
                              child: Center(
                                child: SizedBox(
                                  height: 350,
                                  width: totalWidth,
                                  child: Stack(
                                    children: [
                                      // 1. Connection Lines (Centered Arrows)
                                      if (nodeCount > 1)
                                        Positioned(
                                          top: 135,
                                          left: 0,
                                          child: CustomPaint(
                                            size: Size(
                                              (nodeCount - 1) * nodeSpacing,
                                              20,
                                            ),
                                            painter:
                                                HorizontalConnectionPainter(
                                                  count: nodeCount,
                                                  color: widget.ds.color
                                                      .withValues(alpha: 0.4),
                                                ),
                                          ),
                                        ),

                                      // 2. Nodes
                                      ...provider.nodes.asMap().entries.map((
                                        entry,
                                      ) {
                                        int idx = entry.key;
                                        var node = entry.value;
                                        bool isRemoving = _removingIds.contains(
                                          node.id,
                                        );

                                        return AnimatedPositioned(
                                          key: ValueKey(node.id),
                                          duration: const Duration(
                                            milliseconds: 600,
                                          ),
                                          curve: Curves.easeInOutBack,
                                          left: idx * nodeSpacing,
                                          top: isRemoving ? -100 : 60,
                                          child: AnimatedOpacity(
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            opacity: isRemoving ? 0 : 1,
                                            child: _HoverableNode(
                                              child: Column(
                                                children: [
                                                  _buildPointerLabel(
                                                    idx,
                                                    nodeCount,
                                                  ),
                                                  const SizedBox(height: 10),
                                                  NodeWidget(
                                                    val: node.val,
                                                    color: widget.ds.color,
                                                    index: idx,
                                                    type: widget.ds.type,
                                                    isFirst: idx == 0,
                                                    isLast:
                                                        idx == nodeCount - 1,
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Text(
                                                    idx == nodeCount - 1
                                                        ? "NULL"
                                                        : "Next →",
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.grey
                                                          .withValues(
                                                            alpha: 0.5,
                                                          ),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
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

                  // Interaction Area
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 10),
                      ],
                    ),
                    child: ListenableProvider<TextEditingController>.value(
                      value: _controller,
                      child: InputBar(
                        onAdd: () => _onAdd(provider),
                        onRemove: () => _onRemove(provider),
                        dsType: widget.ds.type,
                        color: widget.ds.color,
                        // FocusNode passed here to ensure TextField captures it
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLegend(ColorScheme color) {
    return Container(
      padding: const EdgeInsets.all(8),
      color: color.primaryContainer.withValues(alpha: 0.3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.info_outline, size: 14),
          const SizedBox(width: 8),
          const Text(
            "Linked List: Elements are connected via pointers. Removal/Addition happens at the HEAD.",
            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildPointerLabel(int idx, int total) {
    String text = "";
    Color color = Colors.grey;
    if (idx == 0) {
      text = "HEAD";
      color = Colors.redAccent;
    } else if (idx == total - 1) {
      text = "TAIL";
      color = Colors.blueAccent;
    }

    if (text.isEmpty) return const SizedBox(height: 20);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyPlaceholder(ColorScheme color) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.account_tree_outlined,
            size: 64,
            color: widget.ds.color.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          const Text(
            "The list is currently empty.",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _HoverableNode extends StatefulWidget {
  final Widget child;
  const _HoverableNode({required this.child});

  @override
  State<_HoverableNode> createState() => _HoverableNodeState();
}

class _HoverableNodeState extends State<_HoverableNode> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _isHovered ? 1.05 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()
            ..translate(0.0, _isHovered ? -5.0 : 0.0, 0.0),
          child: widget.child,
        ),
      ),
    );
  }
}
