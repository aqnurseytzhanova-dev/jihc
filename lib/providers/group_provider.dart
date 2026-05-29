import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class GroupProvider extends ChangeNotifier {
  GroupProvider({required this.firestore, required this.storage});

  final FirestoreService firestore;
  final StorageService storage;
  bool isLoading = false;
  String? error;

  Future<bool> createGroup({
    required String title,
    required String subject,
    required String description,
    required String uid,
    XFile? cover,
  }) async {
    return _run(() async {
      var coverUrl = '';
      if (cover != null) {
        coverUrl = await storage.uploadImage(
          file: cover,
          path:
              'group_covers/$uid-${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }
      await firestore.createGroup(
        title: title,
        subject: subject,
        description: description,
        uid: uid,
        coverImage: coverUrl,
      );
    });
  }

  Future<bool> join(String groupId, String uid) =>
      _run(() => firestore.joinGroup(groupId, uid));

  Future<bool> leave(String groupId, String uid) =>
      _run(() => firestore.leaveGroup(groupId, uid));

  Future<bool> updateGroup({
    required String groupId,
    required String title,
    required String subject,
    required String description,
    XFile? cover,
    String? existingCover,
    required String uid,
  }) async {
    return _run(() async {
      String? coverUrl = existingCover;
      if (cover != null) {
        coverUrl = await storage.uploadImage(
          file: cover,
          path:
              'group_covers/$uid-${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
      }
      await firestore.updateGroup(
        groupId: groupId,
        title: title,
        subject: subject,
        description: description,
        coverImage: coverUrl,
      );
    });
  }

  Future<bool> delete(String groupId) =>
      _run(() => firestore.deleteGroup(groupId));

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action().timeout(const Duration(seconds: 35));
      return true;
    } on TimeoutException {
      error = 'Saving took too long. Please try a smaller photo.';
      return false;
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
