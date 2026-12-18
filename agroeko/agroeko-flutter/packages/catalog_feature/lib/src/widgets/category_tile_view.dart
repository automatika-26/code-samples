import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../domain/catalog_models.dart';

/// Плитка раздела каталога.
class CategoryTileView extends StatelessWidget {
  const CategoryTileView({super.key, required this.tile, required this.onTap});

  final CategoryTile tile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    semanticLabel: tile.title,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: switch (tile.style) {
        CategoryTileStyle.promo => _PromoTile(tile.title),
        CategoryTileStyle.photo => _PhotoTile(tile),
      },
    ),
  );
}

class _PromoTile extends StatelessWidget {
  const _PromoTile(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.lime,
    child: CustomPaint(
      painter: const _TileDiagonal(),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(12)),
              child: const Icon(LucideIcons.percent, size: 24, color: AppColors.lime),
            ),
            Text(
              title,
              maxLines: 2,
              style: AppText.tileLabel.copyWith(color: AppColors.greenDeep, height: 22 / 21),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile(this.tile);

  final CategoryTile tile;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (tile.imageUrl case final url?) AppImage(url) else const ColoredBox(color: AppColors.green),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.35, 1],
            colors: [Color(0x00000000), Color(0xA6000000)],
          ),
        ),
      ),
      Positioned(
        left: 14,
        right: 14,
        bottom: 12,
        child: Text(
          tile.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppText.tileLabel.copyWith(color: AppColors.surface),
        ),
      ),
    ],
  );
}

/// Тёмная диагональ на лаймовой плитке: `M110 0 h55 v150 h-105 z`.
class _TileDiagonal extends CustomPainter {
  const _TileDiagonal();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 110 / 165, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width * 60 / 165, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0x14000000));
  }

  @override
  bool shouldRepaint(_TileDiagonal oldDelegate) => false;
}
