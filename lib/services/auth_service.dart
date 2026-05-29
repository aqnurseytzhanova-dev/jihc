import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'firestore_service.dart';

class AuthService {
  AuthService(this._firestore);

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestore;

  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
    required String department,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(name.trim());
    await _firestore.upsertUser(
      uid: credential.user!.uid,
      fullName: name.trim(),
      email: email.trim(),
      department: department.trim(),
    );
    return credential;
  }

  Future<UserCredential> login(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile');
      final userCredential = await _auth.signInWithPopup(provider);
      final user = userCredential.user!;
      await _firestore.upsertUser(
        uid: user.uid,
        fullName: user.displayName ?? 'Student',
        email: user.email ?? '',
        department: '',
        profileImage: user.photoURL ?? '',
      );
      return userCredential;
    }

    final account = await _googleSignIn.signIn();
    if (account == null) {
      throw FirebaseAuthException(
        code: 'google-cancelled',
        message: 'Google sign-in was cancelled.',
      );
    }
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: auth.accessToken,
      idToken: auth.idToken,
    );
    final userCredential = await _auth.signInWithCredential(credential);
    final user = userCredential.user!;
    await _firestore.upsertUser(
      uid: user.uid,
      fullName: user.displayName ?? account.displayName ?? 'Student',
      email: user.email ?? account.email,
      department: '',
      profileImage: user.photoURL ?? account.photoUrl ?? '',
    );
    return userCredential;
  }

  Future<void> sendPasswordReset(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
