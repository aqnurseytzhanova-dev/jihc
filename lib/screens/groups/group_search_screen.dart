import 'package:flutter/material.dart';

import '../../models/study_group.dart';
import '../../widgets/group_card.dart';
import '../../widgets/state_widgets.dart';

class GroupSearchScreen extends StatefulWidget {
  const GroupSearchScreen({super.key, required this.groups});

  final List<StudyGroup> groups;

  @override
  State<GroupSearchScreen> createState() => _GroupSearchScreenState();
}

class _GroupSearchScreenState extends State<GroupSearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final results = widget.groups.where((group) {
      final q = query.toLowerCase();
      return group.title.toLowerCase().contains(q) ||
          group.subject.toLowerCase().contains(q);
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Search Groups')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            autofocus: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search groups',
            ),
            onChanged: (value) => setState(() => query = value),
          ),
          const SizedBox(height: 16),
          if (results.isEmpty)
            const EmptyView(
              icon: Icons.search_off,
              title: 'No matches',
              message: 'Try another title or subject.',
            )
          else
            for (final group in results) ...[
              GroupCard(group: group),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
