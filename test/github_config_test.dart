import 'package:publish_tools/src/model/github_config.dart';
import 'package:test/test.dart';

void main() {
  group('GithubConfig.fromUrl', () {
    test('parses an HTTPS GitHub remote', () {
      final config = GithubConfig.fromUrl(
        'https://github.com/syrokomskyi/publish_tools.git',
      );

      expect(config.repoUser, 'syrokomskyi');
      expect(config.repoName, 'publish_tools');
    });

    test('parses an SCP-style GitHub remote', () {
      final config = GithubConfig.fromUrl(
        'git@github.com:syrokomskyi/publish_tools.git',
      );

      expect(config.repoUser, 'syrokomskyi');
      expect(config.repoName, 'publish_tools');
    });

    test('parses an SSH URI GitHub remote', () {
      final config = GithubConfig.fromUrl(
        'ssh://git@github.com/syrokomskyi/publish_tools.git',
      );

      expect(config.repoUser, 'syrokomskyi');
      expect(config.repoName, 'publish_tools');
    });

    test('rejects malformed remotes as argument errors', () {
      expect(
        () => GithubConfig.fromUrl('not-a-repository-url'),
        throwsArgumentError,
      );
    });
  });

  test('toJson and toString do not serialize bearer tokens', () {
    final config = GithubConfig(
      repoUser: 'syrokomskyi',
      repoName: 'publish_tools',
      optionalBearerToken: 'secret-token',
    );

    expect(config.toJson(), isNot(containsPair('bearerToken', 'secret-token')));
    expect(config.toJson().containsKey('bearerToken'), isFalse);
    expect(config.toString(), isNot(contains('secret-token')));
  });
}
