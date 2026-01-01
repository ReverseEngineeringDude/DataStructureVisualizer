// ignore_for_file: deprecated_member_use

import 'package:dsv/models/ds_type.dart';
import 'package:flutter/material.dart';

class NodeWidget extends StatelessWidget {
  final int val;
  final Color color;
  final int index;
  final DSType type;
  final bool isFirst;
  final bool isLast;

  const NodeWidget({
    super.key,
    required this.val,
    required this.color,
    required this.index,
    required this.type,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    String label = "";
    if (type == DSType.stack && isLast) label = "TOP";
    if (type == DSType.stack && isFirst) label = "BASE";
    if (type == DSType.queue && isFirst) label = "FRONT";
    if (type == DSType.queue && isLast) label = "REAR";
    if (type == DSType.linkedList && isFirst) label = "HEAD";

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Labels on the left side
          SizedBox(
            width: 60,
            child: Text(
              label,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // The Memory Block
          Column(
            children: [
              Container(
                width: 100,
                height: 80,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color, width: 2),
                ),
                child: Center(
                  child: Text(
                    '$val',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "0x${(0x7FFEE0 + index * 4).toRadixString(16).toUpperCase()}",
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
