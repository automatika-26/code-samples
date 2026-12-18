import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';

import '../foundation/colors.dart';

/// QR-код карты лояльности, который сканирует касса.
class QrCodeView extends StatelessWidget {
  const QrCodeView({super.key, required this.data, required this.size, this.color = AppColors.ink});

  final String data;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'QR-код карты',
    child: CustomPaint(
      size: Size.square(size),
      painter: _QrPainter(QrImage(QrCode(payload: QrPayload.fromString(data))), color),
    ),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this._image, this._color);

  final QrImage _image;
  final Color _color;

  @override
  void paint(Canvas canvas, Size size) {
    final count = _image.moduleCount;
    final cell = size.width / count;
    final paint = Paint()
      ..color = _color
      ..isAntiAlias = false;
    for (var row = 0; row < count; row++) {
      for (var col = 0; col < count; col++) {
        if (_image.isDark(row, col)) {
          canvas.drawRect(Rect.fromLTWH(col * cell, row * cell, cell + 0.3, cell + 0.3), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter oldDelegate) => oldDelegate._image != _image || oldDelegate._color != _color;
}
