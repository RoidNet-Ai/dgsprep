import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/pro_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProService.init();
  runApp(const LetPrepApp());
}
