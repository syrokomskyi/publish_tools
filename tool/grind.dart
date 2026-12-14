import 'package:grinder/grinder.dart';
import 'package:publish_tools/publish_tools.dart';

void main(List<String> args) async {
  PublishTools.addAllTasks();

  grind(args);
}

@DefaultTask('publish to github and pub.dev')
@Depends('pt-commit', 'pt-publish')
void build() {
  log('commit and publish completed');
}
