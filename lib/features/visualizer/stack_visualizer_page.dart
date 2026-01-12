import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:dsv/features/visualizer/painters/vertical_connection_painter.dart';
import 'package:dsv/features/visualizer/widgets/input_bar.dart';
import 'package:dsv/features/visualizer/widgets/node_widget.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:dsv/models/stack_provider.dart';
import 'package:dsv/features/visualizer/infix_postfix_page.dart';

class StackVisualizerPage extends StatefulWidget {
  final DSInfo ds;
  const StackVisualizerPage({super.key, required this.ds});

  @override
  State<StackVisualizerPage> createState() => _StackVisualizerPageState();
}

class _StackVisualizerPageState extends State<StackVisualizerPage> {
  late TextEditingController _controller;
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  // Track IDs being removed for specialized exit animations
  final Set<int> _removingIds = {};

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
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onAdd(StackProvider provider) {
    if (_controller.text.isEmpty) return;
    int? val = int.tryParse(_controller.text);
    if (val == null) return;

    HapticFeedback.mediumImpact();
    provider.push(val);
    _controller.clear();
    _scrollToTop();
    _requestFocus();
  }

  void _onRemove(StackProvider provider) async {
    if (provider.nodes.isEmpty) return;

    // In a stack, the last item in the list is the "TOP"
    final idToRemove = provider.nodes.last.id;

    setState(() {
      _removingIds.add(idToRemove);
    });

    HapticFeedback.lightImpact();

    // Exit animation duration
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      provider.pop();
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
      create: (_) => StackProvider(),
      child: Consumer<StackProvider>(
        builder: (context, provider, _) {
          final nodeCount = provider.nodes.length;
          const double nodeHeight = 160.0;
          final double totalHeight = (nodeCount * nodeHeight).clamp(
            400.0,
            10000.0,
          );

          return KeyboardListener(
            focusNode: FocusNode(),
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
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const InfixPostfixVisualizer(),
                            ),
                          );
                        },
                        child: const Text('Infix → Postfix'),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Center(
                      child: Text(
                        "Size: $nodeCount",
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
                              padding: const EdgeInsets.symmetric(vertical: 60),
                              physics: const BouncingScrollPhysics(),
                              child: Center(
                                child: SizedBox(
                                  width: 300,
                                  height: totalHeight,
                                  child: Stack(
                                    alignment: Alignment.topCenter,
                                    children: [
                                      // 1. Vertical Connection Line
                                      if (nodeCount > 1)
                                        CustomPaint(
                                          size: Size(300, totalHeight),
                                          painter: VerticalConnectionPainter(
                                            count: nodeCount,
                                            color: widget.ds.color.withValues(
                                              alpha: 0.3,
                                            ),
                                            nodeHeight: nodeHeight,
                                          ),
                                        ),

                                      // 2. Animated Stack Nodes
                                      ...provider.nodes.asMap().entries.map((
                                        entry,
                                      ) {
                                        int idx = entry.key;
                                        var node = entry.value;
                                        bool isRemoving = _removingIds.contains(
                                          node.id,
                                        );

                                        // Logic: Latest item (index length-1) is at the TOP (displayIdx 0)
                                        int displayIdx = nodeCount - 1 - idx;

                                        return AnimatedPositioned(
                                          key: ValueKey(node.id),
                                          duration: const Duration(
                                            milliseconds: 600,
                                          ),
                                          curve: Curves.easeInOutBack,
                                          top: isRemoving
                                              ? -150
                                              : (displayIdx * nodeHeight),
                                          left: 0,
                                          right: 0,
                                          child: AnimatedOpacity(
                                            duration: const Duration(
                                              milliseconds: 300,
                                            ),
                                            opacity: isRemoving ? 0 : 1,
                                            child: _HoverableNode(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  _buildStackPointerLabel(
                                                    idx,
                                                    nodeCount,
                                                  ),
                                                  const SizedBox(height: 8),
                                                  NodeWidget(
                                                    val: node.val,
                                                    color: widget.ds.color,
                                                    index: idx,
                                                    type: widget.ds.type,
                                                    isFirst:
                                                        idx == nodeCount - 1,
                                                    isLast: idx == 0,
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
      color: color.secondaryContainer.withValues(alpha: 0.2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.vertical_align_top_rounded, size: 14),
          const SizedBox(width: 8),
          const Text(
            "Stack: Last-In, First-Out (LIFO). Items are pushed and popped from the TOP.",
            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildStackPointerLabel(int idx, int total) {
    String text = "";
    Color color = Colors.grey;
    if (idx == total - 1) {
      text = "TOP";
      color = Colors.orangeAccent;
    } else if (idx == 0) {
      text = "BOTTOM";
      color = Colors.blueGrey;
    }

    if (text.isEmpty) return const SizedBox(height: 18);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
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
            Icons.inventory_2_outlined,
            size: 64,
            color: widget.ds.color.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          const Text(
            "Stack is empty",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const Text(
            "Push a value to begin",
            style: TextStyle(fontSize: 12, color: Colors.grey),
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
        scale: _isHovered ? 1.08 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
