import 'package:flutter/material.dart';

import '../../widgets/state_widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = const [
      (
        'New group suggestion',
        'Algorithms study circle matches your interests.',
      ),
      ('Progress reminder', 'You are 90 minutes away from your weekly goal.'),
      ('Chat update', 'Joined groups will show real-time chat messages.'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: items.isEmpty
          ? const EmptyView(
              icon: Icons.notifications_none,
              title: 'No notifications',
              message: 'Updates about groups and progress will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) => ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.notifications_none),
                ),
                title: Text(items[index].$1),
                subtitle: Text(items[index].$2),
              ),
            ),
    );
  }
}
