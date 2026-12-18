import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../domain/home_models.dart';

/// Карусель баннеров акций: следующий баннер выглядывает справа.
class PromoCarousel extends StatefulWidget {
  const PromoCarousel({
    super.key,
    required this.promotions,
    required this.page,
    required this.onPageChanged,
    required this.onTap,
  });

  final List<Promotion> promotions;
  final int page;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<Promotion> onTap;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  static const _inset = 20.0;
  static const _gap = 12.0;
  static const _peek = 40.0;

  PageController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width;
    // Страница — баннер плюс зазор; отступ слева даёт сам элемент.
    final fraction = (width - _inset - _peek + _gap) / width;
    if (_controller?.viewportFraction != fraction) {
      _controller?.dispose();
      _controller = PageController(viewportFraction: fraction, initialPage: widget.page);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 168,
        child: PageView.builder(
          controller: _controller,
          padEnds: false,
          itemCount: widget.promotions.length,
          onPageChanged: widget.onPageChanged,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.only(left: _inset, right: _inset - _gap),
            child: _PromoBanner(
              promotion: widget.promotions[index],
              onTap: () => widget.onTap(widget.promotions[index]),
            ),
          ),
        ),
      ),
      if (widget.promotions.length > 1) ...[
        const SizedBox(height: 14),
        PageDots(count: widget.promotions.length, current: widget.page),
      ],
    ],
  );
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.promotion, required this.onTap});

  static const _photoWidth = 168.0;

  final Promotion promotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tappable(
    onTap: onTap,
    semanticLabel: promotion.title,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(18)),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: _photoWidth,
            child: ClipPath(clipper: const _SlantClipper(), child: AppImage(promotion.imageUrl)),
          ),
          const Positioned(
            top: 0,
            bottom: 0,
            right: _photoWidth - 50,
            width: 50,
            child: CustomPaint(painter: _EdgePainter()),
          ),
          Positioned(
            left: 18,
            top: 18,
            bottom: 18,
            width: 134,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(6)),
                  child: Text(promotion.badge, style: AppText.tag11.copyWith(color: AppColors.greenDeep)),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promotion.title.toUpperCase(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bannerTitle.copyWith(color: AppColors.surface),
                      ),
                      const SizedBox(height: 4),
                      Flexible(
                        child: Text(
                          promotion.subtitle,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption12.copyWith(color: const Color(0xCCFFFFFF), height: 16 / 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Фото баннера обрезано диагональю, как в макете: `M46 0 h122 v168 h-168 z`.
class _SlantClipper extends CustomClipper<Path> {
  const _SlantClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width * 46 / 168, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_SlantClipper oldClipper) => false;
}

/// Лаймовая кромка вдоль диагонали фото.
class _EdgePainter extends CustomPainter {
  const _EdgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(46, 0)
      ..lineTo(50, 0)
      ..lineTo(4, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = AppColors.lime);
  }

  @override
  bool shouldRepaint(_EdgePainter oldDelegate) => false;
}
