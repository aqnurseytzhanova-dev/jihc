import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'providers/app_providers.dart';
import 'screens/auth/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const StudyPartnerApp());
}

class StudyPartnerApp extends StatelessWidget {
  const StudyPartnerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.items,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Study Partner App',
        theme: AppTheme.light,
        routes: AppRouter.routes,
        home: const AuthGate(),
      ),
    );
  }
}

@Deprecated('Use StudyPartnerApp instead.')
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const StudyPartnerApp();
  }
}
