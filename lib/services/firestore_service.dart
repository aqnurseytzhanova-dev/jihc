import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/chat_message.dart';
import '../models/progress_item.dart';
import '../models/study_group.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<AppUser?> userStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return AppUser.fromMap(doc.data()!);
    });
  }

  Future<void> upsertUser({
    required String uid,
    required String fullName,
    required String email,
    required String department,
    String profileImage = '',
    String bio = '',
  }) {
    return _db.collection('users').doc(uid).set({
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'department': department,
      'profileImage': profileImage,
      'bio': bio,
    }, SetOptions(merge: true));
  }

  Future<void> updateUser(AppUser user) {
    return _db
        .collection('users')
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }

  Stream<List<StudyGroup>> groupsStream() {
    return _db
        .collection('study_groups')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(StudyGroup.fromDoc).toList());
  }

  Stream<StudyGroup?> groupStream(String groupId) {
    return _db.collection('study_groups').doc(groupId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return StudyGroup.fromDoc(doc);
    });
  }

  Stream<List<StudyGroup>> joinedGroupsStream(String uid) {
    return _db
        .collection('study_groups')
        .where('members', arrayContains: uid)
        .snapshots()
        .map((snap) => snap.docs.map(StudyGroup.fromDoc).toList());
  }

  Future<String> createGroup({
    required String title,
    required String subject,
    required String description,
    required String uid,
    String coverImage = '',
  }) async {
    final ref = _db.collection('study_groups').doc();
    final group = StudyGroup(
      groupId: ref.id,
      title: title.trim(),
      subject: subject.trim(),
      description: description.trim(),
      createdBy: uid,
      members: [uid],
      createdAt: DateTime.now(),
      coverImage: coverImage,
    );
    await ref.set(group.toMap());
    return ref.id;
  }

  Future<void> joinGroup(String groupId, String uid) {
    return _db.collection('study_groups').doc(groupId).update({
      'members': FieldValue.arrayUnion([uid]),
    });
  }

  Future<void> leaveGroup(String groupId, String uid) {
    return _db.collection('study_groups').doc(groupId).update({
      'members': FieldValue.arrayRemove([uid]),
    });
  }

  Future<void> updateGroup({
    required String groupId,
    required String title,
    required String subject,
    required String description,
    String? coverImage,
  }) {
    final data = <String, dynamic>{
      'title': title.trim(),
      'subject': subject.trim(),
      'description': description.trim(),
    };
    if (coverImage != null) data['coverImage'] = coverImage;
    return _db.collection('study_groups').doc(groupId).update(data);
  }

  Future<void> deleteGroup(String groupId) {
    return _db.collection('study_groups').doc(groupId).delete();
  }

  Stream<List<AppUser>> membersStream(List<String> memberIds) {
    if (memberIds.isEmpty) return Stream.value([]);
    return _db
        .collection('users')
        .where(FieldPath.documentId, whereIn: memberIds.take(30).toList())
        .snapshots()
        .map(
          (snap) =>
              snap.docs.map((doc) => AppUser.fromMap(doc.data())).toList(),
        );
  }

  Stream<List<ChatMessage>> messagesStream(String groupId) {
    return _db
        .collection('study_groups')
        .doc(groupId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .map((snap) => snap.docs.map(ChatMessage.fromDoc).toList());
  }

  Future<void> sendMessage({
    required String groupId,
    required String senderId,
    required String senderName,
    required String text,
  }) {
    return _db
        .collection('study_groups')
        .doc(groupId)
        .collection('messages')
        .add({
          'senderId': senderId,
          'senderName': senderName,
          'text': text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
          'readBy': [senderId],
        });
  }

  Future<void> markMessagesAsRead({
    required String groupId,
    required String uid,
    required Iterable<ChatMessage> messages,
  }) {
    final batch = _db.batch();
    var hasUpdates = false;

    for (final message in messages) {
      if (message.senderId == uid || message.readBy.contains(uid)) continue;
      final ref = _db
          .collection('study_groups')
          .doc(groupId)
          .collection('messages')
          .doc(message.id);
      batch.update(ref, {
        'readBy': FieldValue.arrayUnion([uid]),
      });
      hasUpdates = true;
    }

    if (!hasUpdates) return Future.value();
    return batch.commit();
  }

  Future<void> deleteMessage({
    required String groupId,
    required String messageId,
  }) {
    return _db
        .collection('study_groups')
        .doc(groupId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  Future<void> deleteMessages({
    required String groupId,
    required Iterable<String> messageIds,
  }) {
    final batch = _db.batch();
    var hasDeletes = false;

    for (final messageId in messageIds) {
      final ref = _db
          .collection('study_groups')
          .doc(groupId)
          .collection('messages')
          .doc(messageId);
      batch.delete(ref);
      hasDeletes = true;
    }

    if (!hasDeletes) return Future.value();
    return batch.commit();
  }

  Stream<List<ProgressItem>> progressStream(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('progress')
        .orderBy('completedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ProgressItem.fromDoc).toList());
  }

  Future<void> addProgress({
    required String uid,
    required String title,
    required String subject,
    required int minutes,
  }) {
    return _db.collection('users').doc(uid).collection('progress').add({
      'title': title.trim(),
      'subject': subject.trim(),
      'minutes': minutes,
      'completedAt': FieldValue.serverTimestamp(),
    });
  }
}
