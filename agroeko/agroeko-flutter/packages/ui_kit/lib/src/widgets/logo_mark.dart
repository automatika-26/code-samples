import 'package:flutter/widgets.dart';

/// Знак «А» из логотипа АГРОЭКО.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.width = 34, this.height = 25, this.opacity = 1});

  final double width;
  final double height;
  final double opacity;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: opacity,
    child: Image.asset(
      'assets/brand/logo-mark.png',
      package: 'ui_kit',
      width: width,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'АГРОЭКО',
      errorBuilder: (context, error, stackTrace) => SizedBox(width: width, height: height),
    ),
  );
}
