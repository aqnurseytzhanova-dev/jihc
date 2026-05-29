import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/study_group.dart';
import '../../services/firestore_service.dart';
import '../../widgets/state_widgets.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: StreamBuilder<List<StudyGroup>>(
        stream: context.read<FirestoreService>().joinedGroupsStream(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingView();
          final groups = snapshot.data!;
          if (groups.isEmpty) {
            return const EmptyView(
              icon: Icons.chat_bubble_outline,
              title: 'No chats yet',
              message: 'Join a study group to start chatting.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: groups.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final group = groups[index];
              return ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.groups_2_outlined),
                ),
                title: Text(group.title),
                subtitle: Text(group.subject),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ChatScreen(group: group)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
