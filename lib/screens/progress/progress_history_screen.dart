import 'package:flutter/material.dart';

import '../../models/progress_item.dart';
import 'progress_screen.dart';

class ProgressHistoryScreen extends StatelessWidget {
  const ProgressHistoryScreen({super.key, required this.items});

  final List<ProgressItem> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text(
              'History',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final item in items) ProgressTile(item: item),
        ],
      ),
    );
  }
}
