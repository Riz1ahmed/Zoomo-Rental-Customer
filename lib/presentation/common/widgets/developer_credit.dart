import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../rental_design.dart';

typedef WebsiteLauncher = Future<bool> Function(
  Uri url, {
  required LaunchMode mode,
});

/// Small clickable developer credit, aligned to the bottom-right of login.
class DeveloperCredit extends StatelessWidget {
  final WebsiteLauncher launch;
  const DeveloperCredit({super.key, this.launch = launchUrl});

  Future<void> _openWebsite(BuildContext context) async {
    var opened = false;
    try {
      opened = await launch(
        Uri.parse('https://tricodelab.com'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // A device may not have a browser available.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the website. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: Semantics(
      link: true,
      label: 'Tricode Lab website',
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _openWebsite(context),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 5, horizontal: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Developed by',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: RentalDesign.muted,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        'Tricode Lab',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: RentalDesign.green,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 16, color: RentalDesign.green),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
