import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/auth/session_notifier.dart';
import 'core/di/dependencies.dart';
import 'data/datasources/remote/firebase_bootstrap.dart';
import 'presentation/auth/push_service.dart';
import 'presentation/auth/home_router_screen.dart';
import 'presentation/auth/login_screen.dart';
import 'presentation/common/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeFirebase();
  final container = ProviderContainer();
  await container.read(sessionRepositoryProvider).init();
  try {
    await container.read(pushServiceProvider).initialize();
  } catch (_) {}
  runApp(UncontrolledProviderScope(
      container: container, child: const CustomerApp()));
}

class CustomerApp extends ConsumerWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      navigatorKey: PushService.navigatorKey,
      title: 'E-Bike Customer',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: ref.read(sessionProvider).isLoggedIn
          ? const HomeRouterScreen()
          : const LoginScreen(),
    );
  }
}
