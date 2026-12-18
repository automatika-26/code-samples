import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'product_state.dart';
import 'widgets/photo_header.dart';
import 'widgets/product_details_section.dart';
import 'widgets/product_main_info.dart';

class ProductView extends StatelessWidget {
  const ProductView({super.key, required this.state, required this.onEvent});

  final ProductState state;
  final ValueChanged<ProductEvent> onEvent;

  @override
  Widget build(BuildContext context) => StatusBarScrim(
    // Material даёт тексту стиль по умолчанию: экран открывается вне Scaffold.
    child: Material(
      color: AppColors.background,
      child: Column(
        children: [
          ProductToolbar(onBack: () => onEvent(const BackTapped())),
          Expanded(
            child: switch (state) {
              final ProductReady ready => ListView(
                padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 8),
                children: [
                  PhotoGallery(
                    imageUrls: ready.details.imageUrls,
                    photoIndex: ready.photoIndex,
                    discountPercent: ready.details.price.discountPercent,
                    onPhotoChanged: (index) => onEvent(PhotoChanged(index)),
                  ),
                  ProductMainInfo(state: ready, onEvent: onEvent),
                  ProductDetailsSection(details: ready.details),
                ],
              ),
              ProductInProgress() => const LoadingView(),
              ProductFailed(:final message) => ErrorView(
                message: message,
                onRetry: () => onEvent(const ProductRetried()),
              ),
            },
          ),
        ],
      ),
    ),
  );
}
