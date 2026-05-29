import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/student_identity.dart';
import '../../models/app_user.dart';
import '../../providers/profile_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_image.dart';
import '../../widgets/state_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final name = TextEditingController();
  final department = TextEditingController();
  final bio = TextEditingController();
  XFile? photo;
  Uint8List? photoBytes;

  Future<void> pickPhoto(ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 512,
      imageQuality: 70,
    );
    if (image == null) return;
    final bytes = await image.readAsBytes();
    setState(() {
      photo = image;
      photoBytes = bytes;
    });
  }

  Future<void> choosePhotoSource() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) await pickPhoto(source);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final provider = context.watch<ProfileProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: StreamBuilder<AppUser?>(
        stream: context.read<FirestoreService>().userStream(uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingView();
          final user = snapshot.data!;
          if (name.text.isEmpty) {
            name.text = StudentIdentity.fullName;
            department.text = user.department;
            bio.text = user.bio;
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ErrorBanner(provider.error),
              Center(
                child: InkWell(
                  onTap: choosePhotoSource,
                  child: CircleAvatar(
                    radius: 48,
                    backgroundImage: photo != null
                        ? MemoryImage(photoBytes!)
                        : (user.profileImage.isEmpty
                              ? null
                              : appImageProvider(user.profileImage)),
                    child: photo == null && user.profileImage.isEmpty
                        ? const Icon(Icons.add_a_photo_outlined)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: department,
                decoration: const InputDecoration(labelText: 'Department'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bio,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: provider.isLoading
                    ? null
                    : () async {
                        final updated = AppUser(
                          uid: user.uid,
                          fullName: StudentIdentity.fullName,
                          email: user.email,
                          department: department.text,
                          profileImage: user.profileImage,
                          bio: bio.text,
                        );
                        final ok = await provider.saveProfile(
                          updated,
                          photo: photo,
                        );
                        if (ok && context.mounted) Navigator.pop(context);
                      },
                child: const Text('Save Profile'),
              ),
            ],
          );
        },
      ),
    );
  }
}
