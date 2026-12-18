import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/testing.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadBrandFonts();
  await testMain();
}
