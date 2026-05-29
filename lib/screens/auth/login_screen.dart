import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/state_widgets.dart';
import 'auth_gate.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppLogo(size: 84),
                  const SizedBox(height: 16),
                  Text(
                    'Study Partner App',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  ErrorBanner(auth.error),
                  TextField(
                    controller: email,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRouter.forgot),
                      child: const Text('Forgot password?'),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: auth.isLoading
                        ? null
                        : () async {
                            final ok = await auth.login(
                              email.text,
                              password.text,
                            );
                            if (ok && context.mounted) {
                              Navigator.pushReplacementNamed(
                                context,
                                AppRouter.shell,
                              );
                            }
                          },
                    child: Text(auth.isLoading ? 'Signing in...' : 'Login'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: auth.isLoading
                        ? null
                        : () async {
                            final ok = await auth.signInWithGoogle();
                            if (ok && context.mounted) {
                              Navigator.pushReplacementNamed(
                                context,
                                AppRouter.shell,
                              );
                            }
                          },
                    icon: const Icon(Icons.g_mobiledata),
                    label: const Text('Continue with Google'),
                  ),
                  AuthLink(
                    text: 'New here?',
                    action: 'Create account',
                    route: AppRouter.register,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
