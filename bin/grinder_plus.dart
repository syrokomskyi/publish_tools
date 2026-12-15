import 'package:grinder/grinder.dart';
import 'package:publish_tools/publish_tools.dart';

Future<void> main(List<String> args) async {
  PublishTools.addAllTasks();

  await grind(args);
}
