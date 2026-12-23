import 'package:ebike_customer/presentation/auth/login_hero.dart';
import 'package:ebike_customer/presentation/auth/login_screen.dart';
import 'package:ebike_customer/presentation/common/rental_design.dart';
import 'package:ebike_customer/presentation/common/widgets/developer_credit.dart';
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
      expect(
        tester.getSize(find.byType(LoginHero)).height,
        lessThanOrEqualTo(215),
      );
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
      expect(find.text('Developed by'), findsOneWidget);
      expect(find.text('Tricode Lab'), findsOneWidget);
      final creditTop = tester.getRect(find.text('Developed by'));
      final creditName = tester.getRect(find.text('Tricode Lab'));
      expect(creditTop.bottom, lessThanOrEqualTo(creditName.top));
      final arrow = tester.getRect(find.byIcon(Icons.chevron_right));
      expect(creditTop.right, closeTo(creditName.right, 1));
      expect(arrow.right, greaterThan(350));
      expect(arrow.left - creditName.right, closeTo(4, 1));
      expect(
        arrow.center.dy,
        closeTo((creditTop.top + creditName.bottom) / 2, 1),
      );
      expect(creditName.bottom, greaterThan(780));
      expect(
        tester.getRect(find.byType(DeveloperCredit)).bottom,
        closeTo(832, 1),
      );
      expect(
        creditName.top,
        greaterThan(tester.getRect(find.text('Login')).bottom),
      );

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
      expect(tester.getSize(find.byType(LoginHero)).height, lessThan(220));
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      expect(find.text('Login').hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.text('Tricode Lab'));
      await tester.pumpAndSettle();
      expect(find.text('Tricode Lab').hitTestable(), findsOneWidget);
      expect(
        tester.getRect(find.text('Tricode Lab')).top,
        greaterThan(tester.getRect(find.text('Login')).bottom),
      );

      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('hero uses only leftover space across real and popup windows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
    tester.platformDispatcher.textScaleFactorTestValue = .8;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    double height() => tester.getSize(find.byType(LoginHero)).height;
    ScrollPosition position() => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(SingleChildScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    expect(height(), inInclusiveRange(100, 184));
    final fullHeight = height();
    expect(position().maxScrollExtent, closeTo(0, 1));
    debugPrint('411×891, 0.8 text: ${height()}dp');
    for (final size in [
      const Size(411, 700),
      const Size(411, 500),
      const Size(580, 400),
      const Size(320, 560),
      const Size(280, 350),
      const Size(280, 891),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      debugPrint(
        '${size.width}×${size.height}, 0.8 text: ${height()}dp; scroll ${position().maxScrollExtent}',
      );
      expect(height(), lessThanOrEqualTo(fullHeight));
      if (position().maxScrollExtent > 1) expect(height(), 0);
      expect(find.text('Developed by').hitTestable(), findsOneWidget);
      expect(find.text('Tricode Lab').hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Login').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    tester.view.physicalSize = const Size(411, 891);
    await tester.pumpAndSettle();
    expect(height(), closeTo(fullHeight, 1));
    expect(position().maxScrollExtent, closeTo(0, 1));
  });

  testWidgets('Pixel 5 full window and smaller phone fit mandatory content', (
    tester,
  ) async {
    // Real emulator configuration measured via ADB: 1080×2340, density 440.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    tester.view.padding = const FakeViewPadding(top: 144, bottom: 132);
    tester.view.viewPadding = const FakeViewPadding(top: 144, bottom: 132);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    void checkMandatory() {
      expect(find.text('Sign in').hitTestable(), findsOneWidget);
      expect(find.byType(TextField).first.hitTestable(), findsOneWidget);
      expect(find.byType(TextField).last.hitTestable(), findsOneWidget);
      expect(find.text('Login').hitTestable(), findsOneWidget);
      expect(find.text('Developed by').hitTestable(), findsOneWidget);
      expect(find.text('Tricode Lab').hitTestable(), findsOneWidget);
      final position = tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(SingleChildScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      expect(position.maxScrollExtent, closeTo(0, 1));
    }

    checkMandatory();
    final hero = tester.getSize(find.byType(LoginHero)).height;
    debugPrint('Pixel 5 hero: ${hero}dp');
    expect(hero, lessThanOrEqualTo(184));
    final credit = tester.getRect(find.byType(DeveloperCredit));
    expect(credit.bottom, closeTo((2340 - 132) / 2.75 - 12, 1));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
    await tester.pumpAndSettle();
    checkMandatory();
    debugPrint(
      '320×640 hero: ${tester.getSize(find.byType(LoginHero)).height}dp',
    );
    expect(tester.getSize(find.byType(LoginHero)).height, lessThan(hero));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Credit remains scrollable above the keyboard and safe inset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(bottom: 24);
    tester.view.padding = const FakeViewPadding(bottom: 24);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    await tester.tap(find.byType(TextField).first);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    tester.view.padding = const FakeViewPadding();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tricode Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Tricode Lab').hitTestable(), findsOneWidget);
    expect(
      tester.getRect(find.text('Tricode Lab')).bottom,
      lessThanOrEqualTo(544),
    );
    await tester.ensureVisible(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Login').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Compact hero and login remain usable at enlarged font and narrow display',
    (tester) async {
      tester.view.physicalSize = const Size(320, 660);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(LoginHero)).height,
        lessThanOrEqualTo(184),
      );
      await tester.ensureVisible(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Login').hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.text('Tricode Lab'));
      await tester.pumpAndSettle();
      expect(find.text('Tricode Lab').hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.byType(TextField).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField).first);
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Login').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
