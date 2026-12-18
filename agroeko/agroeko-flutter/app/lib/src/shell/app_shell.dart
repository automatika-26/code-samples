import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'app_tab.dart';

/// Нижнее меню и экраны разделов. Состояние каждой вкладки сохраняется
/// при переключении; вложенные экраны открываются поверх меню.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.currentTab, required this.onSelect, required this.screens});

  final ValueListenable<AppTab> currentTab;
  final ValueChanged<AppTab> onSelect;
  final Map<AppTab, Widget> screens;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AppTab>(
    valueListenable: currentTab,
    builder: (context, current, _) => Scaffold(
      body: IndexedStack(
        index: current.index,
        children: [for (final tab in AppTab.values) screens[tab]!],
      ),
      bottomNavigationBar: BrandTabBar(
        items: [for (final tab in AppTab.values) tab.item],
        currentIndex: current.index,
        onSelect: (index) => onSelect(AppTab.values[index]),
      ),
    ),
  );
}
