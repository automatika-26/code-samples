import 'package:flutter/widgets.dart';
import 'package:udf/udf.dart';
import 'package:udf/widgets.dart';

import 'domain/product_ports.dart';
import 'presentation/product_effect_handler.dart';
import 'presentation/product_reducer.dart';
import 'presentation/product_state.dart';
import 'presentation/product_view.dart';

/// Карточка товара [productId].
Widget buildProductScreen({
  required String productId,
  required ProductLoader loader,
  required ProductNavigate navigate,
}) => StoreHost<ProductState, ProductEvent, ProductEffect>(
  create: () => Store(
    initial: ProductInProgress(productId),
    reducer: const ProductReducer(),
    effectHandler: ProductEffectHandler(loader: loader, navigate: navigate),
  ),
  onStart: const ProductAppeared(),
  builder: (context, state, send) => ProductView(state: state, onEvent: send),
);
