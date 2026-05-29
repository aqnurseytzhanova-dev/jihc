import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';
import 'group_provider.dart';
import 'profile_provider.dart';
import 'progress_provider.dart';

class AppProviders {
  static List<SingleChildWidget> get items => [
    Provider(create: (_) => FirestoreService()),
    Provider(create: (_) => StorageService()),
    ChangeNotifierProxyProvider<FirestoreService, AuthProvider>(
      create: (context) =>
          AuthProvider(AuthService(context.read<FirestoreService>())),
      update: (context, service, provider) => provider!,
    ),
    ChangeNotifierProxyProvider2<
      FirestoreService,
      StorageService,
      GroupProvider
    >(
      create: (context) => GroupProvider(
        firestore: context.read<FirestoreService>(),
        storage: context.read<StorageService>(),
      ),
      update: (context, firestore, storage, provider) => provider!,
    ),
    ChangeNotifierProxyProvider2<
      FirestoreService,
      StorageService,
      ProfileProvider
    >(
      create: (context) => ProfileProvider(
        firestore: context.read<FirestoreService>(),
        storage: context.read<StorageService>(),
      ),
      update: (context, firestore, storage, provider) => provider!,
    ),
    ChangeNotifierProxyProvider<FirestoreService, ProgressProvider>(
      create: (context) => ProgressProvider(context.read<FirestoreService>()),
      update: (context, service, provider) => provider!,
    ),
  ];
}
