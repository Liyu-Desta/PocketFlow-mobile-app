import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocketflow/screens/settings_screen.dart';

void main() {
  test('the version shown in Settings matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version:\s*([^+\s]+)', multiLine: true).firstMatch(pubspec)!.group(1);
    expect(appVersion, version, reason: 'update appVersion in settings_screen.dart when the version changes');
  });
}
