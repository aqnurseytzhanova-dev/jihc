import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_router.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/state_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final department = TextEditingController();
  final password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                ErrorBanner(auth.error),
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: email,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: department,
                  decoration: const InputDecoration(labelText: 'Department'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: auth.isLoading
                      ? null
                      : () async {
                          final ok = await auth.register(
                            name: name.text,
                            email: email.text,
                            password: password.text,
                            department: department.text,
                          );
                          if (ok && context.mounted) {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRouter.shell,
                            );
                          }
                        },
                  child: Text(
                    auth.isLoading ? 'Creating...' : 'Create Account',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
