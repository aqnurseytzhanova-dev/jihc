import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/progress_item.dart';
import '../../services/firestore_service.dart';
import '../../widgets/state_widgets.dart';
import 'add_progress_screen.dart';
import 'progress_history_screen.dart';
import 'progress_stats_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddProgressScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<ProgressItem>>(
        stream: context.read<FirestoreService>().progressStream(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingView();
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const EmptyView(
              icon: Icons.show_chart,
              title: 'No sessions tracked',
              message: 'Add completed sessions to visualize your progress.',
            );
          }
          final total = items.fold<int>(0, (sum, item) => sum + item.minutes);
          final percent = (total / 600).clamp(0, 1).toDouble();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ProgressStatsScreen(items: items),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Goal',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: percent, minHeight: 12),
                      const SizedBox(height: 8),
                      Text('$total / 600 minutes completed'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ProgressHistoryScreen(items: items),
            ],
          );
        },
      ),
    );
  }
}

class ProgressTile extends StatelessWidget {
  const ProgressTile({super.key, required this.item});

  final ProgressItem item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(child: Icon(Icons.check)),
      title: Text(item.title),
      subtitle: Text(
        '${item.subject} • ${DateFormat.yMMMd().format(item.completedAt)}',
      ),
      trailing: Text('${item.minutes}m'),
    );
  }
}
