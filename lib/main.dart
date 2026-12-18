import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/repositories.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repos = Repositories.fromEnv();
  await repos.applySavedServer();
  runApp(FootwearApp(repos: repos));
}
