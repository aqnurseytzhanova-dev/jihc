import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.groups_2_outlined),
            title: Text('Joining groups'),
            subtitle: Text(
              'Open a group and tap Join Group to become a member.',
            ),
          ),
          ListTile(
            leading: Icon(Icons.add_chart),
            title: Text('Tracking progress'),
            subtitle: Text(
              'Use the Progress tab to log completed study sessions.',
            ),
          ),
          ListTile(
            leading: Icon(Icons.chat_bubble_outline),
            title: Text('Chat'),
            subtitle: Text('Group chat is available after joining a group.'),
          ),
        ],
      ),
    );
  }
}
