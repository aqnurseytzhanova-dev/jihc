import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/study_group.dart';
import '../../providers/group_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/state_widgets.dart';
import '../chat/chat_screen.dart';
import 'edit_group_screen.dart';
import 'group_members_screen.dart';

class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({super.key, required this.group});

  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<StudyGroup?>(
      stream: context.read<FirestoreService>().groupStream(group.groupId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(body: ErrorBanner(snapshot.error.toString()));
        }
        if (!snapshot.hasData) {
          return const Scaffold(body: LoadingView());
        }
        final liveGroup = snapshot.data;
        if (liveGroup == null) {
          return const Scaffold(
            body: EmptyView(
              icon: Icons.delete_outline,
              title: 'Group deleted',
              message: 'This study group is no longer available.',
            ),
          );
        }
        return _GroupDetailContent(group: liveGroup);
      },
    );
  }
}

class _GroupDetailContent extends StatelessWidget {
  const _GroupDetailContent({required this.group});

  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final joined = group.members.contains(uid);
    final isCreator = group.createdBy == uid;
    final provider = context.watch<GroupProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(group.title),
        actions: [
          if (isCreator)
            IconButton(
              tooltip: 'Edit group',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditGroupScreen(group: group),
                ),
              ),
              icon: const Icon(Icons.edit_outlined),
            ),
          if (isCreator)
            IconButton(
              tooltip: 'Delete group',
              onPressed: provider.isLoading
                  ? null
                  : () => _confirmDelete(context, provider),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _GroupCover(url: group.coverImage),
          ),
          const SizedBox(height: 16),
          Text(group.subject, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(group.description),
          const SizedBox(height: 18),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: Text('${group.members.length} members'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GroupMembersScreen(group: group),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: provider.isLoading
                ? null
                : () => joined
                      ? provider.leave(group.groupId, uid)
                      : provider.join(group.groupId, uid),
            icon: Icon(joined ? Icons.logout : Icons.group_add_outlined),
            label: Text(joined ? 'Leave Group' : 'Join Group'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: joined
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ChatScreen(group: group)),
                  )
                : null,
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('Open Chat'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    GroupProvider provider,
  ) async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete group?'),
        content: const Text(
          'This removes the study group for everyone. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (delete != true) return;
    final ok = await provider.delete(group.groupId);
    if (ok && context.mounted) Navigator.pop(context);
  }
}

class _GroupCover extends StatelessWidget {
  const _GroupCover({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      height: 180,
      width: double.infinity,
      color: const Color(0xFFEAF4FF),
      child: const Icon(Icons.groups_2_outlined, size: 64),
    );
    return AppImage(
      source: url,
      height: 180,
      width: double.infinity,
      fit: BoxFit.cover,
      placeholder: placeholder,
    );
  }
}
