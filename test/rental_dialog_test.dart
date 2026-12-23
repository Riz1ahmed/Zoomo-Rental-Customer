import 'package:ebike_customer/presentation/common/rental_design.dart';
import 'package:ebike_customer/presentation/common/widgets/rental_dialog.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'shared confirmation supports labels and dismissal at narrow viewport',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
      addTearDown(tester.view.reset);
      bool? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () async {
                    result = await showRentalConfirmation(
                      context,
                      title: 'Confirm',
                      message: 'Are you sure?',
                      confirmLabel: 'Continue',
                      cancelLabel: 'Go back',
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(RentalDialog), findsOneWidget);
      expect(
        tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
        true,
      );
      final shell = tester.widget<AlertDialog>(find.byType(AlertDialog));
      expect(shell.titleTextStyle?.color, RentalDesign.ink);
      expect(shell.titleTextStyle?.fontWeight, FontWeight.w800);
      expect(shell.backgroundColor, RentalDesign.surface);
      final primary = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Continue'),
      );
      final secondary = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Go back'),
      );
      expect(primary.style?.backgroundColor?.resolve({}), RentalDesign.lime);
      expect(secondary.style?.side?.resolve({})?.color, RentalDesign.border);
      final primaryRect = tester.getRect(
        find.widgetWithText(FilledButton, 'Continue'),
      );
      final secondaryRect = tester.getRect(
        find.widgetWithText(OutlinedButton, 'Go back'),
      );
      expect(primaryRect.width, closeTo(secondaryRect.width, 0.1));
      expect(primaryRect.height, greaterThanOrEqualTo(48));
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();
      expect(result, false);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(result, true);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(result, false);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'information modal shares shell and scrolls long messages with safe bounds',
    (tester) async {
      tester.view.physicalSize = const Size(320, 400);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 24);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => RentalDialog(
                      title: 'Message',
                      content: Text(List.filled(90, 'Long text ').join()),
                      actions: [
                        RentalDialogAction(
                          label: 'Close',
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(RentalDialog), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsWidgets);
      final close = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Close'),
      );
      expect(close.style?.backgroundColor?.resolve({}), RentalDesign.lime);
      expect(
        tester.getSize(find.widgetWithText(FilledButton, 'Close')).width,
        greaterThan(200),
      );
      expect(find.text('Close').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(RentalDialog), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
