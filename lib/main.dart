import 'package:material_ui/material_ui.dart';

import 'app/bootstrap.dart';

export 'app/campus_app.dart' show CampusLife;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusBootstrap());
}
