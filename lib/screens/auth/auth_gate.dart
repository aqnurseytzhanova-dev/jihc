import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/auth_provider.dart';
import '../../widgets/state_widgets.dart';
import 'login_screen.dart';
import '../home/main_shell.dart';
import '../onboarding/onboarding_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<bool> _seenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('seenOnboarding') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _seenOnboarding(),
      builder: (context, seen) {
        if (!seen.hasData) return const Scaffold(body: LoadingView());
        if (!seen.data!) return const OnboardingScreen();
        return StreamBuilder<User?>(
          stream: context.read<AuthProvider>().authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: LoadingView());
            }
            return snapshot.hasData ? const MainShell() : const LoginScreen();
          },
        );
      },
    );
  }
}

class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.text,
    required this.action,
    required this.route,
  });

  final String text;
  final String action;
  final String route;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.pushNamed(context, route),
      child: Text('$text $action'),
    );
  }
}
