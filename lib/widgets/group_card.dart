import 'package:flutter/material.dart';

import '../models/study_group.dart';
import '../screens/groups/group_detail_screen.dart';
import 'app_image.dart';

class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.group, this.compact = false});

  final StudyGroup group;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => GroupDetailScreen(group: group)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Cover(url: group.coverImage),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(group.subject),
                    if (!compact) ...[
                      const SizedBox(height: 6),
                      Text(
                        group.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text('${group.members.length} members'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.groups_2_outlined),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AppImage(
        source: url,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        placeholder: placeholder,
      ),
    );
  }
}
