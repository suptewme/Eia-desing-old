import 'package:flutter/material.dart';

/// Шахматный клетчатый фон — им изображают «настоящую» прозрачность
/// (как в Figma / Alight Motion / Photoshop).
class Checkerboard extends StatelessWidget {
  final double cell;
  final Color light;
  final Color dark;
  final BorderRadius? borderRadius;

  const Checkerboard({
    super.key,
    this.cell = 8,
    this.light = const Color(0xFFFFFFFF),
    this.dark = const Color(0xFFD9D9D9),
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget box = CustomPaint(
      painter: _CheckerPainter(cell: cell, light: light, dark: dark),
      child: const SizedBox.expand(),
    );
    if (borderRadius != null) {
      box = ClipRRect(borderRadius: borderRadius!, child: box);
    }
    return box;
  }
}

class _CheckerPainter extends CustomPainter {
  final double cell;
  final Color light;
  final Color dark;

  const _CheckerPainter({
    required this.cell,
    required this.light,
    required this.dark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = light);
    final p = Paint()..color = dark;
    var row = 0;
    for (double y = 0; y < size.height; y += cell) {
      var col = row % 2 == 0 ? 0 : 1;
      for (double x = 0; x < size.width; x += cell) {
        if (col % 2 == 1) {
          final w = (size.width - x).clamp(0.0, cell);
          final h = (size.height - y).clamp(0.0, cell);
          canvas.drawRect(Rect.fromLTWH(x, y, w, h), p);
        }
        col++;
      }
      row++;
    }
  }

  @override
  bool shouldRepaint(covariant _CheckerPainter old) =>
      old.cell != cell || old.light != light || old.dark != dark;
}
