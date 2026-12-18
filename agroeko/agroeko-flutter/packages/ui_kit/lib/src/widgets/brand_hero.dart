import 'package:flutter/widgets.dart';

import '../foundation/colors.dart';

/// Диагональная полоса фирменной шапки.
///
/// Линия задана в координатах экрана шириной 390 pt, как в макете:
/// верхняя точка на 300 pt, наклон — 76 pt на 250 pt высоты.
/// [origin] — смещение области рисования от верхнего левого угла шапки:
/// так полоса на бонусной карте продолжает линию фона.
class BrandDiagonal extends CustomPainter {
  const BrandDiagonal({required this.color, this.origin = Offset.zero, this.screenWidth});

  final Color color;
  final Offset origin;
  final double? screenWidth;

  static const _designWidth = 390.0;
  static const _topX = 300.0;
  static const _slope = 76 / 250;

  @override
  void paint(Canvas canvas, Size size) {
    final width = screenWidth ?? size.width;
    double lineX(double y) => width * _topX / _designWidth - (y + origin.dy) * _slope - origin.dx;
    final path = Path()
      ..moveTo(lineX(0), 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(lineX(size.height), size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(BrandDiagonal oldDelegate) =>
      oldDelegate.color != color || oldDelegate.origin != origin || oldDelegate.screenWidth != screenWidth;
}

/// Зелёная шапка с фирменной диагональю.
class BrandHero extends StatelessWidget {
  const BrandHero({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.green,
    child: CustomPaint(
      painter: const BrandDiagonal(color: Color(0x0FFFFFFF)),
      child: child,
    ),
  );
}
