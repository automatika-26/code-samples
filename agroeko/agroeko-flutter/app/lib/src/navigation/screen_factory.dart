import 'package:flutter/widgets.dart';

/// Экраны, которые открываются поверх вкладок.
abstract interface class ScreenFactory {
  Widget category({required String categoryId, required String title});

  Widget product(String productId);
}
