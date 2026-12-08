import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Горизонтальный скролл, который работает и с колесиком мыши / тачпада
/// (по вертикали), и с перетаскиванием мышью.
///
/// Оборачивайте им горизонтальные ленты (пресеты ориентации, форматы,
/// список слоёв и т.п.) — иначе на ПК они не прокручиваются.
class HorizontalWheelScroll extends StatelessWidget {
  final Widget child;
  final ScrollController controller;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;

  const HorizontalWheelScroll({
    super.key,
    required this.child,
    required this.controller,
    this.padding = EdgeInsets.zero,
    this.physics,
  });

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerSignal: (event) {
        if (event is PointerScrollEvent) {
          // Вертикальное колесо прокручивает горизонтальную ленту.
          final delta = event.scrollDelta.dy != 0
              ? event.scrollDelta.dy
              : event.scrollDelta.dx;
          if (delta != 0) {
            final pos = controller.hasClients ? controller.position : null;
            if (pos != null) {
              final next = (controller.offset + delta)
                  .clamp(pos.minScrollExtent, pos.maxScrollExtent);
              controller.jumpTo(next.toDouble());
            }
          }
        }
      },
      child: ScrollConfiguration(
        behavior: const _DragScrollBehavior(),
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: Axis.horizontal,
          padding: padding,
          physics: physics,
          child: child,
        ),
      ),
    );
  }
}

/// Разрешает перетаскивание горизонтальных списков мышью (на web/desktop).
class _DragScrollBehavior extends MaterialScrollBehavior {
  const _DragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}
