import 'package:ebike_customer/presentation/common/widgets/developer_credit.dart';
import 'package:ebike_customer/presentation/common/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  testWidgets('Developer credit opens the exact website externally', (
    tester,
  ) async {
    Uri? opened;
    LaunchMode? launchMode;
    int calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: DeveloperCredit(
            launch: (url, {required mode}) async {
              calls++;
              opened = url;
              launchMode = mode;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Tricode Lab'));
    await tester.pumpAndSettle();
    expect(opened, Uri.parse('https://tricodelab.com'));
    expect(launchMode, LaunchMode.externalApplication);
    final arrow = tester.widget<Icon>(find.byIcon(Icons.chevron_right));
    expect(arrow.size, 16);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(opened, Uri.parse('https://tricodelab.com'));
    expect(launchMode, LaunchMode.externalApplication);
    expect(find.byType(SnackBar), findsNothing);
  });
  for (final throwsError in [false, true]) {
    testWidgets(
      'Unavailable website launcher presents friendly feedback ($throwsError)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: buildAppTheme(),
            home: Scaffold(
              body: DeveloperCredit(
                launch: (url, {required mode}) async {
                  if (throwsError) {
                    throw StateError('PlatformException: internal error');
                  }
                  return false;
                },
              ),
            ),
          ),
        );
        await tester.tap(find.text('Tricode Lab'));
        await tester.pumpAndSettle();
        expect(
          find.text('Could not open the website. Please try again.'),
          findsOneWidget,
        );
        expect(find.textContaining('PlatformException'), findsNothing);
      },
    );
  }
}
