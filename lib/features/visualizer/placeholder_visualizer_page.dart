import 'package:dsv/models/ds_type.dart';
import 'package:flutter/material.dart';

class PlaceholderVisualizerPage extends StatelessWidget {
  final DSInfo ds;
  const PlaceholderVisualizerPage({super.key, required this.ds});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(ds.name)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ds.icon, color: ds.color, size: 64),
            const SizedBox(height: 24),
            Text(
              '${ds.name} Visualizer',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            const Text(
              'This visualizer has not been implemented yet.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
