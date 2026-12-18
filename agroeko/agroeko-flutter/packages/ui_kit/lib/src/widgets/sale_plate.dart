import 'package:flutter/widgets.dart';

import '../foundation/colors.dart';
import '../foundation/typography.dart';

enum SalePlateSize { large, small }

/// Красная плашка скидки со скошенным правым краем: «−20%».
class SalePlate extends StatelessWidget {
  const SalePlate({super.key, required this.percent, this.size = SalePlateSize.large});

  final int percent;
  final SalePlateSize size;

  @override
  Widget build(BuildContext context) {
    final large = size == SalePlateSize.large;
    return CustomPaint(
      painter: _PlatePainter(bevel: large ? 16 : 10),
      child: Padding(
        padding: large ? const EdgeInsets.fromLTRB(20, 6, 28, 6) : const EdgeInsets.fromLTRB(10, 4, 16, 4),
        child: Text(
          '−$percent%',
          style: (large ? AppText.sectionTitle : AppText.plateSmall).copyWith(color: AppColors.surface),
        ),
      ),
    );
  }
}

class _PlatePainter extends CustomPainter {
  const _PlatePainter({required this.bevel});

  final double bevel;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width - bevel, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.sale);
  }

  @override
  bool shouldRepaint(_PlatePainter oldDelegate) => oldDelegate.bevel != bevel;
}
