import 'package:flutter/material.dart';

/// Режим обводки рамки.
enum BorderMode {
  /// Без обводки.
  none,

  /// Двойная рамка (и снаружи, и внутри).
  doubleBorder,

  /// Обводка снаружи холста (внешняя сторона).
  outer,

  /// Обводка внутри холста (внутренняя сторона).
  inner,
}

/// Прямоугольник (квадрат) обводки для холста размером [size].
///
/// - [outer] рисуется снаружи границ холста, [inner] — внутри,
///   [doubleBorder] — обе линии.
/// Кисти [paint] уже задают цвет/толщину.
/// [corner] — радиус углов холста, [t] — толщина обводки.
void paintCanvasBorder(
  Canvas canvas,
  Rect rect,
  double corner,
  double t,
  BorderMode mode,
  Paint paint, {
  Radius Function(double inset)? radiusFor,
}) {
  if (mode == BorderMode.none || t <= 0) return;

  RRect rrect(double inset) => RRect.fromRectAndRadius(
        rect.deflate(inset),
        radiusFor?.call(inset) ?? Radius.circular(corner + inset),
      );

  if (mode == BorderMode.outer || mode == BorderMode.doubleBorder) {
    // Линия целиком снаружи от края холста.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = t;
    canvas.drawRRect(rrect(-t), paint);
  }
  if (mode == BorderMode.inner || mode == BorderMode.doubleBorder) {
    // Линия целиком внутри холста.
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = t;
    canvas.drawRRect(rrect(t), paint);
  }
}
