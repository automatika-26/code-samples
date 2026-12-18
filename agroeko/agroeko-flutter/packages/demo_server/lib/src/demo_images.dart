import 'package:flutter/painting.dart';

/// Схема адресов демо-сервера: `demo://<файл>` — фото, встроенное в сборку.
const demoImageScheme = 'demo';

/// Картинка демо-сервера из ассетов пакета; прочие адреса — из сети.
ImageProvider resolveDemoImage(String url) {
  final uri = Uri.parse(url);
  return uri.scheme == demoImageScheme
      ? AssetImage('assets/images/${uri.host}${uri.path}', package: 'demo_server')
      : NetworkImage(url);
}
