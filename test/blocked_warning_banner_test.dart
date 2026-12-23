import 'package:ebike_customer/presentation/common/rental_design.dart';
import 'package:ebike_customer/presentation/dashboard/blocked_warning_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'warning text keeps accessible contrast throughout background pulse',
    () {
      final text = RentalDesign.danger.computeLuminance();
      for (var step = 0; step <= 10; step++) {
        final background = Color.lerp(
          RentalDesign.dangerTint,
          RentalDesign.dangerPulseTint,
          step / 10,
        )!.computeLuminance();
        expect((background + 0.05) / (text + 0.05), greaterThanOrEqualTo(4.5));
      }
    },
  );

  testWidgets(
    'blocked background pulse is isolated, stable and respects reduced motion',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.view.physicalSize = const Size(320, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const message =
          'Your cycle has been blocked. For details, please contact the admin.';
      Widget surface({bool reduced = false, bool visible = true}) =>
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: TickerMode(
                enabled: visible,
                child: const Center(
                  child: BlockedWarningBanner(child: Text(message)),
                ),
              ),
            ),
          );
      await tester.pumpWidget(surface());
      final before = tester.getRect(find.text(message));
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(tester.getRect(find.text(message)), before);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(tester.getRect(find.text(message)), before);

      await tester.pumpWidget(surface(reduced: true));
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.getRect(find.text(message)), before);

      await tester.pumpWidget(surface());
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpWidget(surface(visible: false));
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
