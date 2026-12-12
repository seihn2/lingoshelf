import 'package:flutter/services.dart';
import 'package:pubspec_parse/pubspec_parse.dart';

Future<String> getAppVersion() async {
  final pubspecContent = await rootBundle.loadString('pubspec.yaml');
  final pubspec = Pubspec.parse(pubspecContent);
  return displayAppVersion(pubspec.version.toString());
}

/// Keep the two-part Android release name while preserving build identifiers.
String displayAppVersion(String version) => version.replaceFirstMapped(
    RegExp(r'^(\d+\.\d+)\.0(?=\+|$)'), (m) => m.group(1)!);
