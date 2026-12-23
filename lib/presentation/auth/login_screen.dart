import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session_notifier.dart';
import 'login_notifier.dart';
import '../common/rental_design.dart';
import '../common/widgets/rental_primary_button.dart';
import '../common/widgets/developer_credit.dart';

import 'dart:math' as math;

import 'login_hero.dart';

import 'package:flutter/services.dart';
import 'package:ebike_customer/presentation/auth/home_router_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final _usernameCtrl = TextEditingController(
    text: ref.read(sessionProvider).lastUsername ?? '',
  );
  final _passwordCtrl = TextEditingController();

  Future<void> _login() async {
    final username = _usernameCtrl.text;
    final password = _passwordCtrl.text;
    if (await ref.read(loginProvider.notifier).login(username, password) &&
        mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeRouterScreen()),
      );
    }
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final login = ref.watch(loginProvider);
    return Theme(
      data: RentalDesign.lightTheme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
          systemNavigationBarColor: RentalDesign.background,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Respond to actual window constraints, including Android
                  // multi-window and pop-up mode, not the physical display.
                  final roominess = math
                      .min(
                        ((constraints.maxWidth - 280) / 110).clamp(0.0, 1.0),
                        ((constraints.maxHeight - 440) / 340).clamp(0.0, 1.0),
                      )
                      .toDouble();
                  final topPadding = 12 + 8 * roominess;
                  const bottomPadding = 12.0;
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      topPadding,
                      20,
                      bottomPadding,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: 450,
                        minHeight: math.max(
                          0,
                          constraints.maxHeight - topPadding - bottomPadding,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              LoginHero(roominess: roominess),
                              const SizedBox(height: 20),
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: RentalDesign.surface,
                                  borderRadius: BorderRadius.circular(
                                    RentalDesign.radius,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const Text(
                                      'Sign in',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                        color: RentalDesign.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Use your username and password.',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: RentalDesign.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    const _FieldLabel('Username'),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _usernameCtrl,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.username,
                                      ],
                                      decoration: const InputDecoration(
                                        hintText: 'Enter your username',
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    const _FieldLabel('Password'),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: _passwordCtrl,
                                      obscureText: login.obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      decoration: InputDecoration(
                                        hintText: 'Enter password',
                                        suffixIcon: IconButton(
                                          tooltip: login.obscurePassword
                                              ? 'Show password'
                                              : 'Hide password',
                                          icon: Icon(
                                            login.obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: RentalDesign.muted,
                                          ),
                                          onPressed: () => ref
                                              .read(loginProvider.notifier)
                                              .togglePasswordVisibility(),
                                        ),
                                      ),
                                      onSubmitted: (_) => _login(),
                                    ),
                                    if (login.error != null) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        login.error!,
                                        style: const TextStyle(
                                          color: RentalDesign.danger,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 16),
                                    RentalPrimaryButton(
                                      label: 'Login',
                                      loading: login.loading,
                                      onPressed: _login,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 28),
                              const Text(
                                'Use the login details provided by your rental admin.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: RentalDesign.muted,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(top: 24),
                            child: DeveloperCredit(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: RentalDesign.ink,
    ),
  );
}
