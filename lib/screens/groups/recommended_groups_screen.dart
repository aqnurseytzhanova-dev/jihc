import 'package:flutter/material.dart';

import '../../models/study_group.dart';
import '../../widgets/group_card.dart';

class RecommendedGroupsScreen extends StatelessWidget {
  const RecommendedGroupsScreen({super.key, required this.groups});

  final List<StudyGroup> groups;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Recommended', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        SizedBox(
          height: 168,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: groups.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) => SizedBox(
              width: 310,
              child: GroupCard(group: groups[index], compact: true),
            ),
          ),
        ),
      ],
    );
  }
}
