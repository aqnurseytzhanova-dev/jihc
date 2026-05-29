import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_router.dart';
import '../../models/study_group.dart';
import '../../services/firestore_service.dart';
import '../../widgets/group_card.dart';
import '../../widgets/state_widgets.dart';
import '../groups/group_search_screen.dart';
import '../groups/recommended_groups_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Study Groups'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () =>
                Navigator.pushNamed(context, AppRouter.notifications),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRouter.createGroup),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<StudyGroup>>(
        stream: context.read<FirestoreService>().groupsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorBanner(snapshot.error.toString());
          }
          if (!snapshot.hasData) {
            return const LoadingView(message: 'Loading groups...');
          }
          final groups = snapshot.data!;
          if (groups.isEmpty) {
            return const EmptyView(
              icon: Icons.groups_2_outlined,
              title: 'No study groups yet',
              message: 'Create the first group and invite classmates to join.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SearchBar(groups: groups),
              const SizedBox(height: 16),
              RecommendedGroupsScreen(groups: groups.take(5).toList()),
              const SizedBox(height: 18),
              Text('All Groups', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              for (final group in groups) ...[
                GroupCard(group: group),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.groups});
  final List<StudyGroup> groups;

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => GroupSearchScreen(groups: groups)),
      ),
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.search),
        hintText: 'Search by subject or group title',
      ),
    );
  }
}
