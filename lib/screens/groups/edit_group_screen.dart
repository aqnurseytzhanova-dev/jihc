import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/study_group.dart';
import '../../providers/group_provider.dart';
import '../../widgets/app_image.dart';
import '../../widgets/state_widgets.dart';

class EditGroupScreen extends StatefulWidget {
  const EditGroupScreen({super.key, required this.group});

  final StudyGroup group;

  @override
  State<EditGroupScreen> createState() => _EditGroupScreenState();
}

class _EditGroupScreenState extends State<EditGroupScreen> {
  late final TextEditingController title;
  late final TextEditingController subject;
  late final TextEditingController description;
  XFile? cover;
  Uint8List? coverBytes;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.group.title);
    subject = TextEditingController(text: widget.group.subject);
    description = TextEditingController(text: widget.group.description);
  }

  Future<void> pickCover(ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 900,
      imageQuality: 70,
    );
    if (image == null) return;
    final bytes = await image.readAsBytes();
    setState(() {
      cover = image;
      coverBytes = bytes;
    });
  }

  Future<void> chooseCoverSource() async {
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
    if (source != null) await pickCover(source);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GroupProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Study Group')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ErrorBanner(provider.error),
          InkWell(
            onTap: chooseCoverSource,
            child: Container(
              height: 160,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: cover != null
                  ? Image.memory(
                      coverBytes!,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    )
                  : widget.group.coverImage.isEmpty
                  ? const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined, size: 40),
                        Text('Change cover image'),
                        Text('Camera or gallery'),
                      ],
                    )
                  : AppImage(
                      source: widget.group.coverImage,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: 160,
                      placeholder: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, size: 40),
                          Text('Change cover image'),
                          Text('Camera or gallery'),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Group title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: subject,
            decoration: const InputDecoration(labelText: 'Subject'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: description,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: provider.isLoading
                ? null
                : () async {
                    final uid = FirebaseAuth.instance.currentUser!.uid;
                    final ok = await provider.updateGroup(
                      groupId: widget.group.groupId,
                      title: title.text,
                      subject: subject.text,
                      description: description.text,
                      cover: cover,
                      existingCover: widget.group.coverImage,
                      uid: uid,
                    );
                    if (ok && context.mounted) Navigator.pop(context);
                    if (!ok && context.mounted && provider.error != null) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(provider.error!)));
                    }
                  },
            child: Text(provider.isLoading ? 'Saving...' : 'Save Changes'),
          ),
        ],
      ),
    );
  }
}
