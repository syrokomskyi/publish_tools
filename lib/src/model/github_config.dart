import 'dart:convert';

import 'package:grinder/grinder.dart';
import 'package:publish_tools/src/util/ext.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pubspec_parse/pubspec_parse.dart';
import 'package:universal_io/io.dart';
import 'package:yaml/yaml.dart';

part 'github_config.g.dart';

@JsonSerializable()
class GithubConfig {
  final String repoUser;
  final String repoName;
  @JsonKey(name: 'bearerToken')
  final String? optionalBearerToken;

  GithubConfig({
    required this.repoUser,
    required this.repoName,
    this.optionalBearerToken,
  });

  String get bearerToken =>
      Platform.environment.containsKey('githubConfig_bearer_token')
      ? Platform.environment['githubConfig_bearer_token']!
      : optionalBearerToken ?? '';

  String get repoPath => '$repoUser/$repoName';

  factory GithubConfig.fromGitFolder() {
    final originUrl = run(
      'git',
      arguments: ['config', '--get', 'remote.origin.url'],
    );

    return GithubConfig.fromUrl(originUrl);
  }

  factory GithubConfig.fromUrl(String repositoryUrl) {
    var value = repositoryUrl.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    if (value.endsWith('.git')) {
      value = value.substring(0, value.length - '.git'.length);
    }

    final scpStyle = RegExp(
      r'^[^@\s]+@[^:\s]+:([^/]+)/([^/]+)$',
    ).firstMatch(value);
    if (scpStyle != null) {
      return GithubConfig(
        repoUser: scpStyle.group(1)!,
        repoName: scpStyle.group(2)!,
      );
    }

    final uri = Uri.tryParse(value);
    final segments = uri?.path
        .split('/')
        .where((segment) => segment.isNotEmpty)
        .toList();
    if (uri != null && segments != null && segments.length >= 2) {
      return GithubConfig(
        repoUser: segments[segments.length - 2],
        repoName: segments.last,
      );
    }

    throw ArgumentError.value(
      repositoryUrl,
      'repositoryUrl',
      'Expected a GitHub repository URL.',
    );
  }

  factory GithubConfig.fromYamlMap(YamlMap template, Pubspec pubspec) {
    final checkKeys = <String>['repoUser'];

    if (!template.mapContainsKeys(checkKeys)) {
      throw Exception('The config file is missing a template key.');
    }

    return GithubConfig(
      repoUser: template['repoUser'],
      repoName: template['repoName'] ?? pubspec.name,
      optionalBearerToken: template['bearerToken'],
    );
  }

  factory GithubConfig.fromJson(Map<String, dynamic> json) =>
      _$GithubConfigFromJson(json);

  Map<String, dynamic> toJson() => _$GithubConfigToJson(this)
    ..removeWhere((key, value) => value == null || key == 'bearerToken')
    ..putIfAbsent('repoPath', () => repoPath);

  @override
  String toString() => json.encode(toJson());
}
