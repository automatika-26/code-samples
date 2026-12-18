import 'package:flutter/widgets.dart';
import 'package:udf/udf.dart';
import 'package:udf/widgets.dart';

import 'catalog/catalog_effect_handler.dart';
import 'catalog/catalog_reducer.dart';
import 'catalog/catalog_state.dart';
import 'catalog/catalog_view.dart';
import 'category/category_effect_handler.dart';
import 'category/category_reducer.dart';
import 'category/category_state.dart';
import 'category/category_view.dart';
import 'domain/catalog_ports.dart';

/// Корневой экран каталога (вкладка «Каталог»).
Widget buildCatalogScreen({required CatalogLoader loader, required CatalogNavigate navigate}) =>
    StoreHost<CatalogState, CatalogEvent, CatalogEffect>(
      create: () => Store(
        initial: const CatalogInProgress(),
        reducer: const CatalogReducer(),
        effectHandler: CatalogEffectHandler(loader: loader, navigate: navigate),
      ),
      onStart: const CatalogAppeared(),
      builder: (context, state, send) => CatalogView(state: state, onEvent: send),
    );

/// Товары раздела. [title] показывается сразу, до загрузки.
Widget buildCategoryScreen({
  required String categoryId,
  required String title,
  required CategoryLoader loader,
  required CatalogNavigate navigate,
}) => StoreHost<CategoryState, CategoryEvent, CategoryEffect>(
  create: () => Store(
    initial: CategoryInProgress(CategoryHeader(id: categoryId, title: title)),
    reducer: const CategoryReducer(),
    effectHandler: CategoryEffectHandler(loader: loader, navigate: navigate),
  ),
  onStart: const CategoryAppeared(),
  builder: (context, state, send) => CategoryView(state: state, onEvent: send),
);
