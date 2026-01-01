import 'package:dsv/models/ds_type.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class InputBar extends StatelessWidget {
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final DSType dsType;
  final Color color;

  const InputBar({
    super.key,
    required this.onAdd,
    required this.onRemove,
    required this.dsType,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    String addText = dsType == DSType.stack
        ? "PUSH"
        : (dsType == DSType.queue ? "ENQUEUE" : "INSERT");
    String removeText = dsType == DSType.stack
        ? "POP"
        : (dsType == DSType.queue ? "DEQUEUE" : "REMOVE");

    final controller = Provider.of<TextEditingController>(context);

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
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "Enter value...",
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                onSubmitted: (_) => onAdd(),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: onAdd,
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.add),
              label: Text(addText),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onRemove,
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
              ),
              icon: const Icon(Icons.remove_circle_outline),
              label: Text(removeText),
            ),
          ],
        ),
      ),
    );
  }
}
