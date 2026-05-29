import 'dart:async';
import 'dart:convert';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  static const _fallbackLimit = 650 * 1024;

  Future<String> uploadImage({
    required XFile file,
    required String path,
  }) async {
    final ref = _storage.ref(path);
    final bytes = await file.readAsBytes();
    final contentType = file.mimeType ?? 'image/jpeg';
    if (kIsWeb) return _fallbackDataUrl(bytes, contentType);

    try {
      await ref
          .putData(bytes, SettableMetadata(contentType: contentType))
          .timeout(const Duration(seconds: 20));
      return ref.getDownloadURL().timeout(const Duration(seconds: 10));
    } on TimeoutException {
      return _fallbackDataUrl(bytes, contentType);
    } on FirebaseException catch (e) {
      return _fallbackDataUrl(bytes, contentType, e);
    }
  }

  String _fallbackDataUrl(
    List<int> bytes,
    String contentType, [
    FirebaseException? error,
  ]) {
    if (bytes.length > _fallbackLimit) {
      if (error != null) throw error;
      throw FirebaseException(
        plugin: 'firebase_storage',
        code: 'upload-timeout',
        message: 'Image upload timed out. Please choose a smaller image.',
      );
    }
    return 'data:$contentType;base64,${base64Encode(bytes)}';
  }
}
