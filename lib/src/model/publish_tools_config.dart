import 'dart:convert';

import 'package:grinder/grinder.dart';
import 'package:publish_tools/src/util/ext.dart';
import 'package:path/path.dart' as p;
import 'package:pubspec_parse/pubspec_parse.dart';
import 'package:universal_io/io.dart';
import 'package:yaml/yaml.dart';

import 'github_config.dart';
import 'homebrew_config.dart';
import 'markdown_template.dart';

typedef PubSpec = Pubspec;

class PublishToolsConfig {
  final PubSpec pubSpec;
  final GithubConfig github;
  final HomebrewConfig homebrew;
  final String? optionalMetaFilePath;
  final List<MarkdownTemplate> templates;
  final String commit;
  final String? optionalChangeList;

  PublishToolsConfig({
    required this.pubSpec,
    required this.github,
    required this.homebrew,
    this.optionalMetaFilePath,
    required this.templates,
    required this.commit,
    this.optionalChangeList,
  });

  String get metaFilePath =>
      optionalMetaFilePath ?? ['lib', 'meta.dart'].join(p.separator);

  String get changeList => optionalChangeList ?? commit;

  Map<String, dynamic> get pubSpecJson {
    final json = Map<String, dynamic>.from(pubSpec.toJson())
      ..removeWhere(
        (key, value) =>
            value == null ||
            (value is Map && value.isEmpty) ||
            (value is List && value.isEmpty),
      );

    for (final section in [
      'dependencies',
      'dev_dependencies',
      'dependency_overrides',
    ]) {
      final dependencies = json[section];
      if (dependencies is! Map) {
        continue;
      }

      json[section] = dependencies.map((name, dependency) {
        if (dependency is Map &&
            dependency.length == 1 &&
            dependency.containsKey('version')) {
          return MapEntry(name, dependency['version']);
        }

        return MapEntry(name, dependency);
      });
    }

    return json;
  }

  factory PublishToolsConfig.init(Directory projectDir) {
    final pubspecYaml = joinFile(projectDir, [
      'pubspec.yaml',
    ]).readAsStringSync();
    final pubspecDocument = loadYaml(pubspecYaml);

    final configuredPath = pubspecDocument is YamlMap
        ? pubspecDocument['publish_tools']
        : null;
    final defaultConfigPath = joinFile(projectDir, [
      'tool',
      'publish_tools.yaml',
    ]).path;
    final grinderConfigFile = configuredPath is String
        ? p.isAbsolute(configuredPath)
              ? configuredPath
              : p.join(projectDir.path, configuredPath)
        : defaultConfigPath;

    return PublishToolsConfig.fromYamlFile(
      grinderConfigFile,
      projectDir: projectDir,
    );
  }

  factory PublishToolsConfig.fromYamlFile(
    String filePath, {
    Directory? projectDir,
  }) {
    final effectiveProjectDir = projectDir ?? Directory.current;
    final pubspecYaml = joinFile(effectiveProjectDir, [
      'pubspec.yaml',
    ]).readAsStringSync();

    return PublishToolsConfig.fromYamlStrings(
      pubspecYaml: pubspecYaml,
      configYaml: File(filePath).readAsStringSync(),
    );
  }

  factory PublishToolsConfig.fromYamlStrings({
    required String pubspecYaml,
    required String configYaml,
  }) {
    final pubSpec = Pubspec.parse(pubspecYaml);
    final parsedConfig = loadYaml(configYaml);
    if (parsedConfig is! YamlMap) {
      throw const FormatException('The config file must contain a YAML map.');
    }
    final config = parsedConfig;

    final checkKeys = <String>['commit'];

    if (!config.mapContainsKeys(checkKeys)) {
      throw Exception('The config file is missing a top level key.');
    }

    return PublishToolsConfig(
      pubSpec: pubSpec,
      github: config.containsKey('github')
          ? GithubConfig.fromYamlMap(config['github'], pubSpec)
          : GithubConfig.fromGitFolder(),
      homebrew: HomebrewConfig.fromYamlMap(config['homebrew'] ?? YamlMap()),
      optionalMetaFilePath: config['meta'],
      templates: config.containsKey('templates')
          ? (config['templates'] as List)
                .map((template) => MarkdownTemplate.fromYamlMap(template))
                .toList()
          : [
                  YamlMap.wrap({'name': 'README.md', 'type': 'overwrite'}),
                  YamlMap.wrap({'name': 'CHANGELOG.md', 'type': 'prepend'}),
                ]
                .map((template) => MarkdownTemplate.fromYamlMap(template))
                .toList(),
      commit: config['commit'],
      optionalChangeList: config['changes'],
    );
  }

  Map<String, dynamic> toJson() =>
      <String, dynamic>{
          'pubspec': pubSpecJson,
          'github': github.toJson(),
          'homebrew': homebrew,
          'meta_path': optionalMetaFilePath,
          'templates': templates,
          'commit': commit,
          'change_list': optionalChangeList,
        }
        ..removeWhere((key, value) => value == null)
        ..putIfAbsent('metaFilePath', () => metaFilePath)
        ..putIfAbsent('changeList', () => changeList);

  @override
  String toString() => json.encode(toJson());
}
