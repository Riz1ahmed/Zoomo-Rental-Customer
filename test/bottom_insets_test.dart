import 'package:ebike_customer/domain/entities/client_model.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:ebike_customer/presentation/onboarding/info_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final bottom in [0.0, 24.0]) {
    testWidgets(
      'customer floating snackbar respects bottom safe inset $bottom',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(bottom: bottom);
        tester.view.viewPadding = FakeViewPadding(bottom: bottom);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved successfully')),
                    ),
                    child: const Text('Show'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Show'));
        await tester.pumpAndSettle();
        final bar = tester.getRect(find.byType(SnackBar));
        expect(bar.bottom, closeTo(844 - bottom, 1));
        expect(
          tester.getRect(find.text('Saved successfully')).bottom,
          lessThan(844 - bottom),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'onboarding focused input, keyboard, and snackbar use safe viewport without double insets',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(bottom: 24);
      addTearDown(tester.view.reset);
      final client = ClientModel(
        id: 'c',
        username: 'alice',
        fullName: 'Alice',
        phone: '1234567890',
        address: 'Berlin',
      );
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildAppTheme(),
            home: InfoFormScreen(client: client),
          ),
        ),
      );
      final submit = find.text('Submit');
      final scrollable = find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(submit, 200, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(tester.getRect(submit).bottom, lessThan(820));
      await tester.scrollUntilVisible(
        find.byType(TextFormField).first,
        -200,
        scrollable: scrollable,
      );
      await tester.enterText(find.byType(TextFormField).first, 'Alice');
      // Simulate real Android metrics: gesture viewPadding stays fixed while
      // padding becomes zero once keyboard obscures that area.
      tester.view.padding = const FakeViewPadding();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.testTextInput.hasAnyClients, true);
      await tester.scrollUntilVisible(submit, 200, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(tester.getRect(submit).bottom, lessThan(544));
      await tester.tap(submit);
      await tester.pumpAndSettle();
      // Missing documents leads to the real form's validation snackbar.
      expect(find.text('All three documents are required.'), findsOneWidget);
      expect(tester.getRect(find.byType(SnackBar)).bottom, closeTo(544, 1));
      expect(tester.takeException(), isNull);
    },
  );
}
