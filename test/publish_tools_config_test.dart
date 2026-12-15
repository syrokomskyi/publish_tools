import 'dart:io';

import 'package:publish_tools/publish_tools.dart';
import 'package:test/test.dart';

void main() {
  test('fromYamlStrings preserves simple dependency constraints in JSON', () {
    final config = PublishToolsConfig.fromYamlStrings(
      pubspecYaml: '''
name: sample_tool
version: 1.2.3+4
environment:
  sdk: ">=3.8.0 <4.0.0"
dependencies:
  grinder: ^0.10.2
dev_dependencies:
  lints: ^6.1.0
''',
      configYaml: '''
commit: test commit
github:
  repoUser: example
''',
    );

    expect(config.pubSpec.name, 'sample_tool');
    expect(config.pubSpec.version?.canonicalizedVersion, '1.2.3+4');
    expect(config.pubSpecJson['dependencies']['grinder'], '^0.10.2');
    expect(config.pubSpecJson['dev_dependencies']['lints'], '^6.1.0');
  });

  test('init reads a custom config path relative to the project directory', () {
    final projectDir = Directory.systemTemp.createTempSync(
      'publish_tools_test_',
    );
    try {
      File('${projectDir.path}/pubspec.yaml').writeAsStringSync('''
name: sample_tool
version: 1.2.3
publish_tools: tool/custom.yaml
''');
      Directory('${projectDir.path}/tool').createSync();
      File('${projectDir.path}/tool/custom.yaml').writeAsStringSync('''
commit: custom commit
github:
  repoUser: example
  repoName: sample_tool
''');

      final config = PublishToolsConfig.init(projectDir);

      expect(config.commit, 'custom commit');
      expect(config.pubSpec.name, 'sample_tool');
      expect(config.github.repoName, 'sample_tool');
    } finally {
      projectDir.deleteSync(recursive: true);
    }
  });

  test('config JSON does not leak a configured GitHub bearer token', () {
    final config = PublishToolsConfig.fromYamlStrings(
      pubspecYaml: 'name: sample_tool\n',
      configYaml: '''
commit: test commit
github:
  repoUser: example
  bearerToken: secret-token
''',
    );

    expect(config.toString(), isNot(contains('secret-token')));
    expect(
      config.toJson()['github'],
      isNot(containsPair('bearerToken', 'secret-token')),
    );
  });
}
