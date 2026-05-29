import 'package:cloud_firestore/cloud_firestore.dart';

class StudyGroup {
  const StudyGroup({
    required this.groupId,
    required this.title,
    required this.subject,
    required this.description,
    required this.createdBy,
    required this.members,
    required this.createdAt,
    this.coverImage = '',
  });

  final String groupId;
  final String title;
  final String subject;
  final String description;
  final String createdBy;
  final List<String> members;
  final DateTime createdAt;
  final String coverImage;

  factory StudyGroup.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return StudyGroup(
      groupId: data['groupId'] ?? doc.id,
      title: data['title'] ?? '',
      subject: data['subject'] ?? '',
      description: data['description'] ?? '',
      createdBy: data['createdBy'] ?? '',
      members: List<String>.from(data['members'] ?? const []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      coverImage: (data['coverImage'] ?? '').toString().trim(),
    );
  }

  Map<String, dynamic> toMap() => {
    'groupId': groupId,
    'title': title,
    'subject': subject,
    'description': description,
    'createdBy': createdBy,
    'members': members,
    'createdAt': Timestamp.fromDate(createdAt),
    'coverImage': coverImage,
  };
}
