import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'client_provider.dart';
import 'session_notifier.dart';
import 'session_actions.dart';
import 'package:ebike_customer/presentation/auth/login_screen.dart';
import 'package:ebike_customer/presentation/auth/push_service.dart';
import 'package:flutter/material.dart';
import 'package:ebike_customer/presentation/onboarding/info_form_screen.dart';
import 'package:ebike_customer/presentation/dashboard/dashboard_screen.dart';

/// Single entry point after login. Listens to the client's status and
/// routes to whichever screen matches — so an admin confirming or
/// blocking the client updates this app live, no refresh needed.
class HomeRouterScreen extends ConsumerStatefulWidget {
  const HomeRouterScreen({super.key});

  @override
  ConsumerState<HomeRouterScreen> createState() => _HomeRouterScreenState();
}

class _HomeRouterScreenState extends ConsumerState<HomeRouterScreen> {
  late final _clientId = ref.read(sessionProvider).clientId!;

  bool _removingSession = false;
  Future<void> _accountRemoved() async {
    if (_removingSession) return;
    _removingSession = true;
    // Clear the session immediately; token revocation may need a network retry.
    await ref.read(sessionActionsProvider).accountRemoved();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content:
            Text('This account has been removed. Please contact the admin.')));
  }

  @override
  void initState() {
    super.initState();
    unawaited(ref.read(pushServiceProvider).bindClient(_clientId));
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(clientProvider(_clientId));
    return account.when(
      error: (_, __) => const Scaffold(
          body: Center(
              child:
                  Text('Unable to load your account. Check your connection.'))),
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      data: (client) {
        if (client == null) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _accountRemoved());
          return const Scaffold(
              body: Center(child: Text('Account removed. Signing out…')));
        }
        return client.requiresOnboarding
            ? InfoFormScreen(client: client)
            : DashboardScreen(client: client);
      },
    );
  }
}
