import 'package:dsv/models/hash_table.dart';
import 'package:flutter/material.dart';

class HashEntryWidget extends StatelessWidget {
  final HashEntry entry;
  const HashEntryWidget({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.lightBlue,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.blueAccent, width: 1),
      ),
      child: Text(
        '${entry.key}: ${entry.value ?? 'null'}',
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
