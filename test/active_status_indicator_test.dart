import 'package:ebike_customer/presentation/dashboard/active_status_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'active ripple repeats in its fixed region and stops on reduced motion, hiding, and removal',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      Widget surface({bool reduced = false, bool visible = true}) =>
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: TickerMode(
                enabled: visible,
                child: const Center(child: ActiveStatusIndicator()),
              ),
            ),
          );

      await tester.pumpWidget(surface());
      await tester.pump(const Duration(milliseconds: 450));
      expect(
        tester.getSize(find.byType(ActiveStatusIndicator)),
        const Size(23, 23),
      );
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(surface(reduced: true));
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(find.byType(ActiveStatusIndicator), findsOneWidget);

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
