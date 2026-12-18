import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

/// Неподвижная фирменная шапка с кнопкой «назад»: видна при любой прокрутке.
class ProductToolbar extends StatelessWidget {
  const ProductToolbar({super.key, required this.onBack});

  static const height = 56.0;

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => BrandHero(
    child: Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: Alignment.centerLeft,
            child: GlassIconButton(icon: LucideIcons.arrowLeft, semanticLabel: 'Назад', onTap: onBack),
          ),
        ),
      ),
    ),
  );
}

/// Галерея фото товара на всю ширину.
class PhotoGallery extends StatefulWidget {
  const PhotoGallery({
    super.key,
    required this.imageUrls,
    required this.photoIndex,
    required this.discountPercent,
    required this.onPhotoChanged,
  });

  static const photoHeight = 305.0;
  static const dotsArea = 27.0;

  final List<String> imageUrls;
  final int photoIndex;
  final int? discountPercent;
  final ValueChanged<int> onPhotoChanged;

  @override
  State<PhotoGallery> createState() => _PhotoGalleryState();
}

class _PhotoGalleryState extends State<PhotoGallery> {
  late final _controller = PageController(initialPage: widget.photoIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final discount = widget.discountPercent;
    return Container(
      height: PhotoGallery.photoHeight + PhotoGallery.dotsArea,
      color: AppColors.surface,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: PhotoGallery.photoHeight,
            child: PageView.builder(
              controller: _controller,
              itemCount: widget.imageUrls.length,
              onPageChanged: widget.onPhotoChanged,
              itemBuilder: (context, index) => AppImage(widget.imageUrls[index], fit: BoxFit.contain),
            ),
          ),
          if (discount != null) Positioned(left: 0, top: 24, child: SalePlate(percent: discount)),
          if (widget.imageUrls.length > 1)
            Positioned(
              left: 0,
              right: 0,
              top: PhotoGallery.photoHeight + 9,
              child: PageDots(
                count: widget.imageUrls.length,
                current: widget.photoIndex,
                inactiveColor: AppColors.dotInactiveOnWhite,
              ),
            ),
        ],
      ),
    );
  }
}
