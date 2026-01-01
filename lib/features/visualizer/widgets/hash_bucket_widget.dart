import 'package:dsv/features/visualizer/widgets/hash_entry_widget.dart';
import 'package:dsv/models/hash_table.dart';
import 'package:flutter/material.dart';

class HashBucketWidget extends StatelessWidget {
  final int bucketIndex;
  final HashEntry? head; // Head of the linked list in this bucket
  const HashBucketWidget({super.key, required this.bucketIndex, this.head});

  @override
  Widget build(BuildContext context) {
    List<Widget> entries = [];
    HashEntry? current = head;
    while (current != null) {
      entries.add(HashEntryWidget(entry: current));
      current = current.next;
      if (current != null) {
        entries.add(
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 2),
            child: Icon(Icons.arrow_downward, size: 16, color: Colors.grey),
          ),
        );
      }
    }

    return Container(
      width: 120, // Fixed width for each bucket
      decoration: BoxDecoration(
        color: Colors.grey[800],
        border: Border.all(color: Colors.grey, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Bucket $bucketIndex',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.grey),
          if (entries.isEmpty)
            const Text(
              'Empty',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ...entries,
        ],
      ),
    );
  }
}
