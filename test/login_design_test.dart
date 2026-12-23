import 'package:ebike_customer/presentation/auth/login_screen.dart';
import 'package:ebike_customer/presentation/common/rental_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Figma login renders on standard phone with editable credentials',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())),
      );
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Cycle Rider'), findsOneWidget);
      final logo = tester.widget<Image>(find.byType(Image));
      expect(
        (logo.image as AssetImage).assetName,
        'assets/image/rental_launcher_logo.png',
      );
      expect(logo.width, 32);
      expect(logo.height, 32);
      expect(find.text('RIDER'), findsOneWidget);
      expect(find.text('CUSTOMER'), findsNothing);
      expect(find.text('Login'), findsOneWidget);
      final first = tester.widget<TextField>(find.byType(TextField).at(0));
      final password = tester.widget<TextField>(find.byType(TextField).at(1));
      expect(first.decoration?.hintText, 'Enter your username');
      expect(password.obscureText, true);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).obscureText,
        false,
      );
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
        isNull,
      );
      expect(
        Theme.of(tester.element(find.byType(Scaffold))).scaffoldBackgroundColor,
        RentalDesign.background,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'compact phone login scrolls to primary action without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 560);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())),
      );
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('Login').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
