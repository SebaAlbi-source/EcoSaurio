import 'dart:io';

import 'package:ecosaurio/core/app_info.dart';
import 'package:ecosaurio/features/settings/application/privacy_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la versión visible coincide con pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([0-9.]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });

  test('docs/PRIVACY_POLICY.md repite el texto de la app', () {
    final doc = File('../docs/PRIVACY_POLICY.md').readAsStringSync();
    expect(doc, PrivacyPolicy.markdown());
  });
}
