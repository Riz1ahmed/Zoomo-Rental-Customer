import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Firebase and persistence SDKs stay in the data layer', () {
    final violations = <String>[];
    const forbidden = [
      'package:cloud_firestore/',
      'package:firebase_core/',
      'package:firebase_storage/',
      'package:firebase_messaging/',
      'package:shared_preferences/',
    ];
    for (final layer in ['presentation', 'domain']) {
      for (final file in Directory('lib/$layer')
          .listSync(recursive: true)
          .whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        final source = file.readAsStringSync();
        if (forbidden.any(source.contains)) violations.add(file.path);
      }
    }
    expect(violations, isEmpty);
  });
}
