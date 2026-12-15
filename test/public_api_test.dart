import 'package:publish_tools/publish_tools.dart';
import 'package:test/test.dart';

void main() {
  test('configuration model types are exported', () {
    final github = GithubConfig(repoUser: 'user', repoName: 'repo');
    final homebrew = HomebrewConfig();

    expect(github.repoPath, 'user/repo');
    expect(homebrew.binFolder, 'bin');

    final Pubspec pubspec = Pubspec.parse('name: exported_api');
    expect(pubspec.name, 'exported_api');
  });
}
