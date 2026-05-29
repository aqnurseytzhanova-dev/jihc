import 'package:flutter/material.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FAQ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ExpansionTile(
            leading: Icon(Icons.group_add_outlined),
            title: Text('How do I create a study group?'),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(
                'Open the Home tab, tap the plus button, add a title, subject, description, and optional cover photo.',
              ),
            ],
          ),
          ExpansionTile(
            leading: Icon(Icons.lock_outline),
            title: Text('Who can edit a group?'),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(
                'The student who created the group can update its details and cover image.',
              ),
            ],
          ),
          ExpansionTile(
            leading: Icon(Icons.insights_outlined),
            title: Text('Where is my progress saved?'),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(
                'Progress logs are saved to your account so you can review your study history later.',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
