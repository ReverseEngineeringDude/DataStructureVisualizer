import 'package:dsv/features/visualizer/layouts/graph_layout.dart';
import 'package:dsv/features/visualizer/painters/graph_edge_painter.dart';
import 'package:dsv/features/visualizer/widgets/graph_node_widget.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:dsv/models/graph.dart';
import 'package:flutter/material.dart';

class GraphVisualizerPage extends StatefulWidget {
  final DSInfo ds;
  const GraphVisualizerPage({super.key, required this.ds});

  @override
  State<GraphVisualizerPage> createState() => _GraphVisualizerPageState();
}

class _GraphVisualizerPageState extends State<GraphVisualizerPage> {
  final Graph _graph = Graph();
  final TextEditingController _nodeValueController = TextEditingController();
  final TextEditingController _edgeSourceController = TextEditingController();
  final TextEditingController _edgeDestinationController =
      TextEditingController();
  String _message = '';

  late GraphLayout _graphLayout;

  @override
  void initState() {
    super.initState();
    _graphLayout = GraphLayout(graph: _graph);

    // Add some initial nodes and edges
    final nodeA = _graph.addNode('A');
    final nodeB = _graph.addNode('B');
    final nodeC = _graph.addNode('C');
    final nodeD = _graph.addNode('D');
    _graph.addEdge(nodeA.id, nodeB.id);
    _graph.addEdge(nodeA.id, nodeC.id);
    _graph.addEdge(nodeB.id, nodeD.id);
    _graph.addEdge(nodeC.id, nodeD.id);
  }

  void _addNode() {
    if (_nodeValueController.text.isEmpty) return;
    setState(() {
      _graph.addNode(_nodeValueController.text);
      _message = 'Added node ${_nodeValueController.text}';
      // Recalculate layout for new node
      _graphLayout.calculateLayout(
        const Size(0, 0),
      ); // Size will be provided by LayoutBuilder
    });
    _nodeValueController.clear();
  }

  void _addEdge() {
    if (_edgeSourceController.text.isEmpty ||
        _edgeDestinationController.text.isEmpty) {
      return;
    }
    int? sourceId = int.tryParse(_edgeSourceController.text);
    int? destinationId = int.tryParse(_edgeDestinationController.text);
    if (sourceId == null || destinationId == null) return;
    try {
      setState(() {
        _graph.addEdge(sourceId, destinationId);
        _message = 'Added edge $sourceId -> $destinationId';
      });
    } catch (e) {
      setState(() {
        _message = 'Error: ${e.toString()}';
      });
    }
    _edgeSourceController.clear();
    _edgeDestinationController.clear();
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
                _graphLayout.calculateLayout(constraints.biggest);
                return Stack(
                  children: [
                    CustomPaint(
                      size: constraints.biggest,
                      painter: GraphEdgePainter(
                        edges: _graph.edges,
                        nodePositions: _graphLayout.nodePositions,
                      ),
                    ),
                    ..._graph.nodes.map((node) {
                      final position = _graphLayout.nodePositions[node.id];
                      if (position == null) {
                        return const SizedBox.shrink(); // Should not happen
                      }
                      return Positioned(
                        left: position.dx - 30, // nodeWidth / 2
                        top: position.dy - 30, // nodeHeight / 2
                        child: GraphNodeWidget(node: node),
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
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nodeValueController,
                    decoration: InputDecoration(
                      hintText: "Add node value...",
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _addNode(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _addNode,
                  child: const Text('Add Node'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _edgeSourceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Source ID...",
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
                    controller: _edgeDestinationController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Destination ID...",
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _addEdge(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _addEdge,
                  child: const Text('Add Edge'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
