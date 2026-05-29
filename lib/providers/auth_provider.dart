import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authService);

  final AuthService _authService;
  bool isLoading = false;
  String? error;

  Stream<User?> get authStateChanges => _authService.authStateChanges;
  User? get user => _authService.currentUser;

  Future<bool> login(String email, String password) {
    return _run(() => _authService.login(email, password));
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String department,
  }) {
    return _run(
      () => _authService.register(
        name: name,
        email: email,
        password: password,
        department: department,
      ),
    );
  }

  Future<bool> signInWithGoogle() {
    return _run(_authService.signInWithGoogle);
  }

  Future<bool> resetPassword(String email) {
    return _run(() => _authService.sendPasswordReset(email));
  }

  Future<void> logout() => _authService.logout();

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      error = e.message ?? e.code;
      return false;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
