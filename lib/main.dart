import 'package:dsv/features/dashboard/dashboard_page.dart';
import 'package:dsv/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const DSVisualizerApp());
}

class DSVisualizerApp extends StatelessWidget {
  const DSVisualizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'C DS Visualizer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const DashboardPage(),
    );
  }
}
