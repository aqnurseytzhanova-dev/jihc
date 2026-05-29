import 'package:flutter/material.dart';

import '../../core/student_identity.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.school_outlined),
            title: Text('Project author'),
            subtitle: Text(StudentIdentity.fullName),
          ),
          ListTile(
            leading: Icon(Icons.badge_outlined),
            title: Text('Student ID'),
            subtitle: Text(StudentIdentity.studentId),
          ),
          ListTile(
            leading: Icon(Icons.support_agent_outlined),
            title: Text('Support'),
            subtitle: Text(
              'For project demo questions, open Help or ask the app author during review.',
            ),
          ),
        ],
      ),
    );
  }
}
