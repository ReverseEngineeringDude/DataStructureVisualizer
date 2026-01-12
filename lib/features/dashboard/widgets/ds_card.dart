// ignore_for_file: deprecated_member_use

import 'package:dsv/features/visualizer/bst_visualizer_page.dart';
import 'package:dsv/features/visualizer/graph_visualizer_page.dart';
import 'package:dsv/features/visualizer/hash_table_visualizer_page.dart';
import 'package:dsv/features/visualizer/heap_visualizer_page.dart';
import 'package:dsv/features/visualizer/linked_list_visualizer_page.dart';
import 'package:dsv/features/visualizer/queue_visualizer_page.dart';
import 'package:dsv/features/visualizer/stack_visualizer_page.dart';
import 'package:dsv/models/ds_type.dart';
import 'package:flutter/material.dart';

class DSCard extends StatefulWidget {
  final DSInfo ds;
  const DSCard({super.key, required this.ds});

  @override
  State<DSCard> createState() => _DSCardState();
}

class _DSCardState extends State<DSCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..scale(_isHovered ? 1.05 : 1.0),
        child: Card(
          elevation: _isHovered ? 8 : 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () {
              Widget page;
              switch (widget.ds.type) {
                case DSType.linkedList:
                  page = LinkedListVisualizerPage(ds: widget.ds);
                  break;
                case DSType.stack:
                  page = StackVisualizerPage(ds: widget.ds);
                  break;
                case DSType.queue:
                  page = QueueVisualizerPage(ds: widget.ds);
                  break;
                case DSType.binarySearchTree:
                  page = BSTVisualizerPage(ds: widget.ds);
                  break;
                case DSType.graph:
                  page = GraphVisualizerPage(ds: widget.ds);
                  break;
                case DSType.hashTable:
                  page = HashTableVisualizerPage(ds: widget.ds);
                  break;
                case DSType.heap:
                  page = HeapVisualizerPage(ds: widget.ds);
                  break;
              }
              Navigator.push(context, MaterialPageRoute(builder: (_) => page));
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [
                    widget.ds.color.withAlpha(25),
                    Theme.of(context).cardColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.ds.icon, color: widget.ds.color, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    widget.ds.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      widget.ds.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
