import 'package:flutter/foundation.dart';

import '../services/firestore_service.dart';

class ProgressProvider extends ChangeNotifier {
  ProgressProvider(this.firestore);

  final FirestoreService firestore;
  bool isLoading = false;
  String? error;

  Future<bool> addSession({
    required String uid,
    required String title,
    required String subject,
    required int minutes,
  }) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await firestore.addProgress(
        uid: uid,
        title: title,
        subject: subject,
        minutes: minutes,
      );
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
