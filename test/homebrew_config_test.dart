import 'package:publish_tools/src/model/homebrew_config.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  test('fromYamlMap reads documented snake_case keys', () {
    final yaml =
        loadYaml('''
class_name: CustomTool
description: Custom description
home_page: https://example.com
bin_src_file: custom_tool.dart
executable_name: custom-tool
''')
            as YamlMap;

    final config = HomebrewConfig.fromYamlMap(yaml);

    expect(config.optionalClassName, 'CustomTool');
    expect(config.optionalDescription, 'Custom description');
    expect(config.optionalHomePage, 'https://example.com');
    expect(config.optionalBinSrc, 'custom_tool.dart');
    expect(config.optionalExecutableName, 'custom-tool');
  });
}
