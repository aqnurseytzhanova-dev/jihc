import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/app_user.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({required this.firestore, required this.storage});

  final FirestoreService firestore;
  final StorageService storage;
  bool isLoading = false;
  String? error;

  Future<bool> saveProfile(AppUser user, {XFile? photo}) async {
    return _run(() async {
      var updated = user;
      if (photo != null) {
        final url = await storage.uploadImage(
          file: photo,
          path: 'profile_images/${user.uid}.jpg',
        );
        updated = AppUser(
          uid: user.uid,
          fullName: user.fullName,
          email: user.email,
          department: user.department,
          profileImage: url,
          bio: user.bio,
        );
      }
      await firestore.updateUser(updated);
    });
  }

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseException catch (e) {
      error = e.message ?? e.code;
      return false;
    } catch (e) {
      error = 'Could not save. Please try again.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
