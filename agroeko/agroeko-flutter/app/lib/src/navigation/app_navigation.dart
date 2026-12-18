import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

import '../shell/app_tab.dart';

/// Состояние навигации приложения: стек экранов, текущая вкладка, подсказки.
///
/// Единственный владелец ключей навигатора и вкладки: меню и роутер
/// меняют их только через методы этого объекта.
final class AppNavigation {
  final navigatorKey = GlobalKey<NavigatorState>();
  final messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _tab = ValueNotifier(AppTab.home);

  ValueListenable<AppTab> get currentTab => _tab;

  void selectTab(AppTab tab) => _tab.value = tab;

  void push(Widget screen) => navigatorKey.currentState?.push(MaterialPageRoute<void>(builder: (_) => screen));

  void pop() => navigatorKey.currentState?.maybePop();

  void showNotice(String text) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void dispose() => _tab.dispose();
}
