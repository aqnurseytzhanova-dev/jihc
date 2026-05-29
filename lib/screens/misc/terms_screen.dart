import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.verified_user_outlined),
            title: Text('Use your real student account'),
            subtitle: Text(
              'Study groups work best when classmates can identify each other clearly.',
            ),
          ),
          ListTile(
            leading: Icon(Icons.chat_outlined),
            title: Text('Keep chats study-focused'),
            subtitle: Text(
              'Messages should support lessons, assignments, projects, and group planning.',
            ),
          ),
          ListTile(
            leading: Icon(Icons.image_outlined),
            title: Text('Upload appropriate images'),
            subtitle: Text(
              'Group cover photos should match the subject and be suitable for college use.',
            ),
          ),
        ],
      ),
    );
  }
}
