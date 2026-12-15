import 'dart:io';

import 'package:publish_tools/meta.dart' as meta;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  test('generated metadata matches pubspec dependency constraints', () {
    final pubspec =
        loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;

    expect(
      meta.pubSpec['dependencies']['grinder'],
      pubspec['dependencies']['grinder'],
    );
    expect(
      meta.pubSpec['dev_dependencies']['lints'],
      pubspec['dev_dependencies']['lints'],
    );
    expect(meta.pubSpec['version'], pubspec['version']);
    expect(meta.pubSpec['environment']['sdk'], pubspec['environment']['sdk']);
    expect(
      meta.pubSpec['dependencies']['pubspec_parse'],
      pubspec['dependencies']['pubspec_parse'],
    );
  });
}
