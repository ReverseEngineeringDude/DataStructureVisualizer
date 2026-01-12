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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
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
                  hintText: "Enter a value to add",
                  filled: true,
                  fillColor: Theme.of(context).scaffoldBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
                onSubmitted: (_) => onAdd(),
              ),
            ),
            const SizedBox(width: 12),
            IconButton(
              onPressed: onAdd,
              style: IconButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.add),
              tooltip: addText,
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: onRemove,
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.error.withValues(alpha: 0.1),
                foregroundColor: Theme.of(context).colorScheme.error,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.remove),
              tooltip: removeText,
            ),
          ],
        ),
      ),
    );
  }
}
