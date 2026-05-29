import 'package:flutter/material.dart';

import '../../models/progress_item.dart';

class ProgressStatsScreen extends StatelessWidget {
  const ProgressStatsScreen({super.key, required this.items});

  final List<ProgressItem> items;

  @override
  Widget build(BuildContext context) {
    final minutes = items.fold<int>(0, (sum, item) => sum + item.minutes);
    final subjects = items.map((item) => item.subject).toSet().length;
    return Row(
      children: [
        Expanded(
          child: _StatCard(label: 'Sessions', value: '${items.length}'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(label: 'Minutes', value: '$minutes'),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(label: 'Subjects', value: '$subjects'),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(label),
          ],
        ),
      ),
    );
  }
}
