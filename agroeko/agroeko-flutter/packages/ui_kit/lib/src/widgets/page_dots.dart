import 'package:flutter/widgets.dart';

import '../foundation/colors.dart';

/// Точки листания: текущая — вытянутая.
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.current,
    this.inactiveColor = AppColors.dotInactive,
  });

  final int count;
  final int current;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 0; i < count; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: i == current ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == current ? AppColors.green : inactiveColor,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ],
    ],
  );
}
