import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/study_group.dart';
import '../../services/firestore_service.dart';
import '../../widgets/group_card.dart';
import '../../widgets/state_widgets.dart';

class GroupDiscoverScreen extends StatelessWidget {
  const GroupDiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: StreamBuilder<List<StudyGroup>>(
        stream: context.read<FirestoreService>().groupsStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingView();
          final groups = snapshot.data!;
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: groups.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) => GroupCard(group: groups[index]),
          );
        },
      ),
    );
  }
}
