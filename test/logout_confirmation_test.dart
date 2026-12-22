import 'package:ebike_customer/core/di/dependencies.dart';
import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/presentation/auth/login_screen.dart';
import 'package:ebike_customer/presentation/auth/session_actions.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:ebike_customer/presentation/dashboard/dashboard_screen.dart';
import 'package:ebike_customer/presentation/onboarding/info_form_screen.dart';
import 'package:ebike_customer/presentation/onboarding/pending_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'customer_design_test.dart' show DesignFixture;

class _SessionActionsFake implements SessionActions {
  int logouts = 0;
  String? username;
  @override
  Future<void> logout({String? username}) async {
    logouts++;
    this.username = username;
  }

  @override
  Future<void> accountRemoved() async => throw StateError('unexpected');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    final dispatcher = TestWidgetsFlutterBinding.instance.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final status in [
    ClientStatus.active,
    ClientStatus.blocked,
    ClientStatus.inactive,
    ClientStatus.pendingConfirmation,
    ClientStatus.pendingInfo,
  ]) {
    testWidgets(
      'logout asks confirmation, cancel/back preserve account: $status',
      (tester) async {
        final actions = _SessionActionsFake();
        final client = ClientModel(
          id: 'sample',
          username: 'alice',
          status: status,
        );
        final screen = client.requiresOnboarding
            ? InfoFormScreen(client: client)
            : DashboardScreen(client: client);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sessionActionsProvider.overrideWithValue(actions),
              customerRepositoryProvider.overrideWithValue(DesignFixture()),
            ],
            child: MaterialApp(theme: buildAppTheme(), home: screen),
          ),
        );
        await tester.pumpAndSettle();
        final logout = find.byTooltip('Logout');
        await tester.tap(logout);
        await tester.pumpAndSettle();
        expect(find.text('Are you sure you want to log out?'), findsOneWidget);
        expect(actions.logouts, 0);
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(actions.logouts, 0);
        expect(find.byType(LoginScreen), findsNothing);
        await tester.tap(logout);
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(actions.logouts, 0);
        await tester.tap(logout);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
        await tester.pumpAndSettle();
        expect(actions.logouts, 1);
        expect(actions.username, 'alice');
        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );
  }
  testWidgets('pending screen button uses same confirmation', (tester) async {
    final actions = _SessionActionsFake();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionActionsProvider.overrideWithValue(actions)],
        child: MaterialApp(theme: buildAppTheme(), home: const PendingScreen()),
      ),
    );
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(actions.logouts, 0);
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
    await tester.pumpAndSettle();
    expect(actions.logouts, 1);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
