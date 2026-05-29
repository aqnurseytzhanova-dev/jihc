import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_router.dart';
import '../../core/student_identity.dart';
import '../../models/app_user.dart';
import '../../models/study_group.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/state_widgets.dart';
import 'joined_groups_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final service = context.read<FirestoreService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () =>
                Navigator.pushNamed(context, AppRouter.editProfile),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: StreamBuilder<AppUser?>(
        stream: service.userStream(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingView();
          final user = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 48,
                  backgroundImage: user.profileImage.isEmpty
                      ? null
                      : appImageProvider(user.profileImage),
                  child: user.profileImage.isEmpty
                      ? Text(StudentIdentity.fullName[0])
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                StudentIdentity.fullName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Student ID: ${StudentIdentity.studentId}',
                textAlign: TextAlign.center,
              ),
              Text(
                'Accent color: ${StudentIdentity.accentColorName} ${StudentIdentity.accentColorHex}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                user.bio.isEmpty ? 'No bio yet.' : user.bio,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              StreamBuilder<List<StudyGroup>>(
                stream: service.joinedGroupsStream(uid),
                builder: (context, joined) {
                  if (!joined.hasData) return const LoadingView();
                  return JoinedGroupsScreen(groups: joined.data!);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
