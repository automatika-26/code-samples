import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../foundation/colors.dart';

/// Зелёная подложка под системной строкой поверх прокручиваемого экрана,
/// чтобы белые часы и индикаторы оставались читаемыми.
class StatusBarScrim extends StatelessWidget {
  const StatusBarScrim({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        children: [
          child,
          Positioned(left: 0, right: 0, top: 0, height: top, child: const ColoredBox(color: AppColors.green)),
        ],
      ),
    );
  }
}
