class GraphNode {
  int id;
  String value;
  GraphNode({required this.id, required this.value});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GraphNode && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class GraphEdge {
  int sourceId;
  int destinationId;
  double weight;

  GraphEdge({
    required this.sourceId,
    required this.destinationId,
    this.weight = 1.0,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GraphEdge &&
          runtimeType == other.runtimeType &&
          sourceId == other.sourceId &&
          destinationId == other.destinationId;

  @override
  int get hashCode => sourceId.hashCode ^ destinationId.hashCode;
}

class Graph {
  final List<GraphNode> nodes = [];
  final List<GraphEdge> edges = [];
  int _nextNodeId = 0;

  GraphNode addNode(String value) {
    final newNode = GraphNode(id: _nextNodeId++, value: value);
    nodes.add(newNode);
    return newNode;
  }

  void addEdge(int sourceId, int destinationId, {double weight = 1.0}) {
    // Ensure nodes exist before adding an edge
    if (!nodes.any((node) => node.id == sourceId) ||
        !nodes.any((node) => node.id == destinationId)) {
      throw ArgumentError('Source or destination node does not exist.');
    }
    final newEdge = GraphEdge(
      sourceId: sourceId,
      destinationId: destinationId,
      weight: weight,
    );
    // Prevent duplicate edges if it's an undirected graph or if directed and we don't want parallel edges
    if (!edges.contains(newEdge)) {
      edges.add(newEdge);
    }
  }

  void removeNode(int nodeId) {
    nodes.removeWhere((node) => node.id == nodeId);
    edges.removeWhere(
      (edge) => edge.sourceId == nodeId || edge.destinationId == nodeId,
    );
  }

  void removeEdge(int sourceId, int destinationId) {
    edges.removeWhere(
      (edge) =>
          edge.sourceId == sourceId && edge.destinationId == destinationId,
    );
  }

  List<GraphNode> getNeighbors(int nodeId) {
    final neighborNodes = <GraphNode>[];
    for (var edge in edges) {
      if (edge.sourceId == nodeId) {
        final neighbor = nodes.firstWhere(
          (node) => node.id == edge.destinationId,
        );
        neighborNodes.add(neighbor);
      }
      // If undirected graph, also check destination
      // if (edge.destinationId == nodeId) {
      //   final neighbor = nodes.firstWhere((node) => node.id == edge.sourceId);
      //   neighborNodes.add(neighbor);
      // }
    }
    return neighborNodes
        .toSet()
        .toList(); // Remove duplicates for undirected graphs
  }
}
