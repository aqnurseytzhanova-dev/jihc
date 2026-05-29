import 'package:flutter/material.dart';

import '../../models/study_group.dart';
import '../../widgets/group_card.dart';
import '../../widgets/state_widgets.dart';

class JoinedGroupsScreen extends StatelessWidget {
  const JoinedGroupsScreen({super.key, required this.groups});

  final List<StudyGroup> groups;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const EmptyView(
        icon: Icons.bookmark_border,
        title: 'No joined groups',
        message: 'Groups you join will appear on your profile.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Joined Groups', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        for (final group in groups) ...[
          GroupCard(group: group, compact: true),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
