import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_user.dart';
import '../../models/study_group.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/state_widgets.dart';

class GroupMembersScreen extends StatelessWidget {
  const GroupMembersScreen({super.key, required this.group});

  final StudyGroup group;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Members')),
      body: StreamBuilder<List<AppUser>>(
        stream: context.read<FirestoreService>().membersStream(group.members),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingView();
          final members = snapshot.data!;
          if (members.isEmpty) {
            return const EmptyView(
              icon: Icons.people_outline,
              title: 'No members found',
              message: 'Members will appear here after they join.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: members.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final member = members[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: member.profileImage.isEmpty
                      ? null
                      : appImageProvider(member.profileImage),
                  child: member.profileImage.isEmpty
                      ? Text(member.fullName.isEmpty ? '?' : member.fullName[0])
                      : null,
                ),
                title: Text(member.fullName),
                subtitle: Text(
                  member.department.isEmpty ? member.email : member.department,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
