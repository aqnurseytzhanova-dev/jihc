import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressItem {
  const ProgressItem({
    required this.id,
    required this.title,
    required this.subject,
    required this.minutes,
    required this.completedAt,
  });

  final String id;
  final String title;
  final String subject;
  final int minutes;
  final DateTime completedAt;

  factory ProgressItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ProgressItem(
      id: doc.id,
      title: data['title'] ?? '',
      subject: data['subject'] ?? '',
      minutes: data['minutes'] ?? 0,
      completedAt:
          (data['completedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
