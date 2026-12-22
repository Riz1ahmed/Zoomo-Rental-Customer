import 'dart:async';
import 'login_screen.dart';
import '../services/push_service.dart';
import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../services/firestore_service.dart';
import '../services/session.dart';
import 'info_form_screen.dart';
import 'dashboard_screen.dart';

/// Single entry point after login. Listens to the client's status and
/// routes to whichever screen matches — so an admin confirming or
/// blocking the client updates this app live, no refresh needed.
class HomeRouterScreen extends StatefulWidget {
  const HomeRouterScreen({super.key});

  @override
  State<HomeRouterScreen> createState() => _HomeRouterScreenState();
}

class _HomeRouterScreenState extends State<HomeRouterScreen> {
  final _firestore = FirestoreService();
  late final _clientStream = _firestore.watchClient(Session.instance.clientId!);

  bool _removingSession = false;
  Future<void> _accountRemoved() async {
    if (_removingSession) return;
    _removingSession = true;
    // Clear the session immediately; token revocation may need a network retry.
    final revoke = PushService.instance.logout();
    await Session.instance.logout();
    unawaited(revoke);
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
    _registerPushToken();
  }

  Future<void> _registerPushToken() =>
      PushService.instance.bindClient(Session.instance.clientId!);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ClientModel?>(
      stream: _clientStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
              body: Center(
                  child: Text(
                      'Unable to load your account. Check your connection.')));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final client = snapshot.data;
        if (client == null) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _accountRemoved());
          return const Scaffold(
              body: Center(child: Text('Account removed. Signing out…')));
        }
        switch (client.status) {
          case ClientStatus.pendingInfo:
          case ClientStatus.pendingConfirmation:
            return InfoFormScreen(client: client);
          case ClientStatus.inactive:
          case ClientStatus.active:
          case ClientStatus.blocked:
            return DashboardScreen(client: client);
        }
      },
    );
  }
}
