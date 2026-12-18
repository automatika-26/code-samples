/// Помощники для виджет-тестов.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

/// Загружает фирменные шрифты вместо тестового Ahem, чтобы тесты
/// измеряли текст так же, как устройство, и ловили реальные переполнения.
///
/// Вызывается из `test/flutter_test_config.dart` пакета.
Future<void> loadBrandFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<Object?>;
  for (final entry in manifest.cast<Map<String, Object?>>()) {
    final family = entry['family']! as String;
    if (!family.startsWith('packages/ui_kit/')) continue;
    final loader = FontLoader(family);
    for (final font in (entry['fonts']! as List<Object?>).cast<Map<String, Object?>>()) {
      loader.addFont(rootBundle.load(font['asset']! as String));
    }
    await loader.load();
  }
}
