import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Esquinas florales de Inicio (solo tema claro): las dos acuarelas arriba,
/// mezcladas con el fondo crema en multiply al 90 %, sin recibir toques.
/// Se dibuja tras el contenido (primer hijo de un Stack).
class FloralCorners extends StatelessWidget {
  const FloralCorners({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: _MultiplyLayer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset('assets/images/floral_top_left.webp',
                    width: 170, height: 170, fit: BoxFit.cover,
                    alignment: Alignment.topLeft),
                Image.asset('assets/images/floral_top_right.webp',
                    width: 170, height: 170, fit: BoxFit.cover,
                    alignment: Alignment.topRight),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MultiplyLayer extends SingleChildRenderObjectWidget {
  const _MultiplyLayer({required Widget child}) : super(child: child);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMultiply();
}

class _RenderMultiply extends RenderProxyBox {
  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas;
    canvas.saveLayer(
        offset & size,
        Paint()
          ..blendMode = BlendMode.multiply
          ..color = const Color.fromRGBO(255, 255, 255, 0.9));
    super.paint(context, offset);
    canvas.restore();
  }
}
