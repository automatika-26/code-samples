import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'src/agroeco_app.dart';
import 'src/composition_root.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(AgroecoApp(composition: AppComposition.demo()));
}
