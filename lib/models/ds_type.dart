import 'package:flutter/material.dart';

enum DSType {
  linkedList,
  stack,
  queue,
  binarySearchTree,
  graph,
  hashTable,
  heap,
}

class DSInfo {
  final DSType type;
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  DSInfo({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });
}

final Map<DSType, DSInfo> dsRegistry = {
  DSType.linkedList: DSInfo(
    type: DSType.linkedList,
    name: 'Linked List',
    description:
        'A linear collection of data elements whose order is not given by their physical placement in memory.',
    icon: Icons.link,
    color: Colors.blueAccent,
  ),
  DSType.stack: DSInfo(
    type: DSType.stack,
    name: 'Stack',
    description:
        'A collection of elements with two principal operations: push, which adds an element to the collection, and pop, which removes the most recently added element.',
    icon: Icons.layers_outlined,
    color: Colors.deepPurpleAccent,
  ),
  DSType.queue: DSInfo(
    type: DSType.queue,
    name: 'Queue',
    description:
        'A collection of entities that are maintained in a sequence and can be modified by the addition of entities at one end of the sequence and the removal of entities from the other end of the sequence.',
    icon: Icons.swap_horiz,
    color: Colors.teal,
  ),
  DSType.binarySearchTree: DSInfo(
    type: DSType.binarySearchTree,
    name: 'Binary Search Tree',
    description:
        'A rooted binary tree whose internal nodes each store a key greater than all the keys in the node\'s left subtree and less than those in its right subtree.',
    icon: Icons.account_tree_outlined,
    color: Colors.orange,
  ),
  DSType.graph: DSInfo(
    type: DSType.graph,
    name: 'Graph',
    description:
        'A structure amounting to a set of objects in which some pairs of the objects are in some sense "related".',
    icon: Icons.share_outlined,
    color: Colors.green,
  ),
  DSType.hashTable: DSInfo(
    type: DSType.hashTable,
    name: 'Hash Table',
    description:
        'A data structure that implements an associative array abstract data type, a structure that can map keys to values.',
    icon: Icons.grid_on_outlined,
    color: Colors.red,
  ),
  DSType.heap: DSInfo(
    type: DSType.heap,
    name: 'Heap',
    description:
        'A specialized tree-based data structure that satisfies the heap property: in a max heap, for any given node C, if P is a parent node of C, then the key (the value) of P is greater than or equal to the key of C.',
    icon: Icons.stacked_line_chart_outlined,
    color: Colors.purple,
  ),
};
