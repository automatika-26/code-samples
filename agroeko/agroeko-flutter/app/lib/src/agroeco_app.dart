import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'composition_root.dart';
import 'shell/app_shell.dart';

/// Корневой виджет. Владеет композицией и закрывает её вместе с приложением.
class AgroecoApp extends StatefulWidget {
  const AgroecoApp({super.key, required this.composition});

  final AppComposition composition;

  @override
  State<AgroecoApp> createState() => _AgroecoAppState();
}

class _AgroecoAppState extends State<AgroecoApp> {
  late final _tabs = widget.composition.tabScreens();

  @override
  void dispose() {
    widget.composition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final navigation = widget.composition.navigation;
    return MaterialApp(
      title: 'АГРОЭКО',
      debugShowCheckedModeBanner: false,
      theme: buildAgroecoTheme(),
      navigatorKey: navigation.navigatorKey,
      scaffoldMessengerKey: navigation.messengerKey,
      builder: (context, child) => ImageResolverScope(resolve: widget.composition.imageResolver, child: child!),
      home: AppShell(currentTab: navigation.currentTab, onSelect: navigation.selectTab, screens: _tabs),
    );
  }
}
